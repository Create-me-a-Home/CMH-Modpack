# launch-client-direct.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\launch-client-direct.ps1 -ProfileName release-candidate-20260822-133419
#
# Lance directement le client Minecraft du profil Modrinth local pour test de compatibilite.
# Les tokens Minecraft sont lus depuis la base Modrinth en memoire et ne sont pas affiches.

param(
    [string]$ProfileName = "release-candidate-20260822-133419",
    [string]$Server = "localhost:25565",
    [string]$VersionId = "",
    [int]$MemoryMb = 12288,
    [int]$Width = 854,
    [int]$Height = 480,
    [switch]$UseJavaConsole
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

if (-not $VersionId) {
    # Derive from pack.toml so the loader never drifts from the pack (0.19.2 was hardcoded here).
    $packToml = Get-Content -LiteralPath (Join-Path $ScriptsDir "..\pack.toml") -Raw
    $mc = [regex]::Match($packToml, '(?m)^minecraft\s*=\s*"([^"]+)"').Groups[1].Value
    $fabric = [regex]::Match($packToml, '(?m)^fabric\s*=\s*"([^"]+)"').Groups[1].Value
    if (-not $mc -or -not $fabric) { throw "Versions minecraft/fabric introuvables dans pack.toml." }
    $VersionId = "$mc-$fabric"
}

$script = @'
import json
import os
import platform
import shlex
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

profile_name = sys.argv[1]
server = sys.argv[2]
version_id = sys.argv[3]
memory_mb = int(sys.argv[4])
width = sys.argv[5]
height = sys.argv[6]
use_java_console = sys.argv[7].lower() == "true"
# Default to the Modrinth App launch (no GC flag, so G1): Serial GC caused multi-second pauses on this pack.
extra_jvm_args = os.environ.get("CMH_JVM_ARGS", "").split()
# Game arguments, e.g. "--borderless" (Cubes Without Borders) for benchmarks in borderless fullscreen.
extra_game_args = os.environ.get("CMH_GAME_ARGS", "").split()

appdata = Path(os.environ["APPDATA"])
root = appdata / "ModrinthApp"
db_path = root / "app.db"
con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
con.row_factory = sqlite3.Row
cur = con.cursor()

instance = cur.execute(
    "select * from instances where path=? order by modified desc limit 1",
    (profile_name,),
).fetchone()

user = cur.execute(
    "select * from minecraft_users where active=1 order by expires desc limit 1"
).fetchone()
if not user:
    raise SystemExit("Aucun compte Minecraft actif dans Modrinth App.")

java = cur.execute(
    "select * from java_versions where major_version=17 limit 1"
).fetchone()
if not java:
    raise SystemExit("Java 17 introuvable dans Modrinth App.")

settings = cur.execute("select * from settings limit 1").fetchone()
con.close()

profile_dir = root / "profiles" / (instance["path"] if instance else profile_name)
if not profile_dir.exists():
    raise SystemExit(f"Profil Modrinth introuvable: {profile_name}")

version_dir = root / "meta" / "versions" / version_id
version_json = version_dir / f"{version_id}.json"
version_jar = version_dir / f"{version_id}.jar"
libraries_root = root / "meta" / "libraries"
natives_dir = root / "meta" / "natives" / version_id
assets_root = root / "meta" / "assets"
logs_dir = profile_dir / "logs"
logs_dir.mkdir(parents=True, exist_ok=True)

with version_json.open("r", encoding="utf-8") as f:
    manifest = json.load(f)

def os_matches(rule_os):
    if not rule_os:
        return True
    current = "windows" if platform.system().lower().startswith("win") else platform.system().lower()
    if "name" in rule_os and rule_os["name"] != current:
        return False
    if "arch" in rule_os:
        arch = platform.machine().lower()
        want = rule_os["arch"].lower()
        if want == "x86" and arch not in ("x86", "i386", "i686"):
            return False
    return True

features = {
    "has_custom_resolution": True,
    "has_quick_plays_support": True,
    "is_quick_play_multiplayer": True,
    "is_quick_play_singleplayer": False,
    "is_quick_play_realms": None,
    "is_demo_user": False,
}

def features_match(rule_features):
    if not rule_features:
        return True
    for key, value in rule_features.items():
        if features.get(key) != value:
            return False
    return True

def allowed(item):
    rules = item.get("rules")
    if not rules:
        return True
    result = False
    for rule in rules:
        if os_matches(rule.get("os")) and features_match(rule.get("features")):
            result = rule.get("action") == "allow"
    return result

def flatten_args(items):
    out = []
    for item in items:
        if isinstance(item, str):
            out.append(item)
        elif isinstance(item, dict) and allowed(item):
            value = item.get("value")
            if isinstance(value, list):
                out.extend(value)
            elif isinstance(value, str):
                out.append(value)
    return out

classpath = []
missing = []
def maven_path(name):
    parts = name.split(":")
    if len(parts) < 3:
        return None
    group, artifact, version = parts[:3]
    classifier = parts[3] if len(parts) > 3 else None
    filename = f"{artifact}-{version}"
    if classifier:
        filename += f"-{classifier}"
    filename += ".jar"
    return Path(*group.split(".")) / artifact / version / filename

for lib in manifest.get("libraries", []):
    if isinstance(lib, dict) and not allowed(lib):
        continue
    if lib.get("include_in_classpath") is False:
        continue
    artifact = lib.get("downloads", {}).get("artifact", {})
    rel = artifact.get("path")
    if not rel:
        rel = maven_path(lib.get("name", ""))
    if rel:
        path = libraries_root / Path(rel)
        if path.exists():
            classpath.append(str(path))
        else:
            missing.append(str(path))

if not version_jar.exists():
    missing.append(str(version_jar))
else:
    classpath.append(str(version_jar))

if missing:
    raise SystemExit("Libraries manquantes:\\n" + "\\n".join(missing[:40]))

java_path = Path(java["path"])
if java_path.is_dir():
    java_bin = java_path / "bin" / ("java.exe" if use_java_console else "javaw.exe")
else:
    java_bin = java_path
    if not use_java_console and java_bin.name.lower() == "java.exe":
        candidate = java_bin.with_name("javaw.exe")
        if candidate.exists():
            java_bin = candidate

if not java_bin.exists():
    raise SystemExit(f"Java introuvable: {java_bin}")

quickplay_path = profile_dir / "quickPlay"
if quickplay_path.exists() and not quickplay_path.is_dir():
    quickplay_path.unlink()
quickplay_path.mkdir(exist_ok=True)

subs = {
    "natives_directory": str(natives_dir),
    "launcher_name": "modrinth-direct-compat",
    "launcher_version": "1.0",
    "classpath": os.pathsep.join(classpath),
    "auth_player_name": user["username"],
    "version_name": version_id,
    "game_directory": str(profile_dir),
    "assets_root": str(assets_root),
    "assets_index_name": manifest.get("assetIndex", {}).get("id", "5"),
    "auth_uuid": user["uuid"].replace("-", ""),
    "auth_access_token": user["access_token"],
    "clientid": user["uuid"],
    "auth_xuid": "",
    "user_type": "msa",
    "version_type": "release",
    "resolution_width": str(width),
    "resolution_height": str(height),
    "quickPlayPath": str(quickplay_path),
    "quickPlayMultiplayer": server,
}

def expand(arg):
    for key, value in subs.items():
        arg = arg.replace("${" + key + "}", str(value))
    return arg

jvm_args = [expand(a) for a in flatten_args(manifest.get("arguments", {}).get("jvm", []))]
game_args = [expand(a) for a in flatten_args(manifest.get("arguments", {}).get("game", []))]
cmd = [str(java_bin), f"-Xmx{memory_mb}M", f"-Xms1024M"] + extra_jvm_args + jvm_args + [manifest["mainClass"]] + game_args + extra_game_args

stamp = time.strftime("%Y%m%d-%H%M%S")
stdout_path = logs_dir / f"direct-client-{stamp}.out.log"
stderr_path = logs_dir / f"direct-client-{stamp}.err.log"
pid_path = profile_dir / "direct-client.pid"

stdout = stdout_path.open("wb")
stderr = stderr_path.open("wb")
proc = subprocess.Popen(cmd, cwd=str(profile_dir), stdout=stdout, stderr=stderr)
pid_path.write_text(str(proc.pid), encoding="utf-8")

print(f"Profile: {profile_dir}")
print(f"PID: {proc.pid}")
print(f"STDOUT: {stdout_path}")
print(f"STDERR: {stderr_path}")
print(f"Version: {version_id}")
print(f"Server: {server}")
'@

$tempScript = Join-Path $env:TEMP "create-me-a-home-launch-client.py"
Set-Content -LiteralPath $tempScript -Value $script -Encoding UTF8

python $tempScript $ProfileName $Server $VersionId $MemoryMb $Width $Height ([string]$UseJavaConsole)
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
