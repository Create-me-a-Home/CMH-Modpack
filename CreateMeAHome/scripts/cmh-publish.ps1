# Equivalent local de .github/workflows/publish-packs.yml : build verifie puis envoi Modrinth et CurseForge.
# Tokens lus dans l'environnement : $env:MODRINTH_TOKEN, $env:CURSEFORGE_TOKEN.
param(
    [string]$PackDir = (Join-Path $PSScriptRoot ".."),
    [Parameter(Mandatory = $true)][string]$ModrinthProjectId,
    [string]$CurseForgeProjectId,
    # Pour relancer une seule plateforme apres un echec (CurseForge n'a pas de protection anti-doublon).
    # CurseForge en pause (voir CURSEFORGE.md) : Modrinth seul par defaut.
    [ValidateSet("Modrinth", "CurseForge")][string[]]$Platforms = @("Modrinth")
)
$withCurseForge = $Platforms -contains "CurseForge"
if ($withCurseForge -and -not $CurseForgeProjectId) { throw "CurseForgeProjectId requis pour publier sur CurseForge." }

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$repoRoot = Split-Path $PackDir -Parent
$utf8 = New-Object System.Text.UTF8Encoding $false

foreach ($v in @("MODRINTH_TOKEN") + @(if ($withCurseForge) { "CURSEFORGE_TOKEN" })) {
    if ([string]::IsNullOrEmpty([Environment]::GetEnvironmentVariable($v))) { throw "$v manquant dans l'environnement." }
}

function Get-PackTomlValue($Key) {
    $m = Select-String -LiteralPath (Join-Path $PackDir "pack.toml") -Pattern ("^{0}\s*=\s*`"([^`"]+)`"" -f $Key) | Select-Object -First 1
    if (-not $m) { throw "$Key introuvable dans pack.toml" }
    return $m.Matches[0].Groups[1].Value
}

$version = Get-PackTomlValue "version"
$mc = Get-PackTomlValue "minecraft"
$type = if ($version -match "alpha") { "alpha" } elseif ($version -match "beta|rc") { "beta" } else { "release" }

# Section "## <version>" ou "## <version> — <titre>" du CHANGELOG, jusqu'a la section suivante.
$lines = Get-Content -LiteralPath (Join-Path $repoRoot "CHANGELOG.md") -Encoding UTF8
$titled = "## $version $([char]0x2014) "
$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq "## $version" -or $lines[$i].StartsWith($titled)) { $start = $i; break }
}
if ($start -lt 0) { throw "Section ## $version absente de CHANGELOG.md" }
$end = $start + 1
while ($end -lt $lines.Count -and $lines[$end] -notmatch "^## ") { $end++ }
$changelog = ($lines[($start + 1)..($end - 1)] -join "`n").Trim()

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "cmh-build.ps1") -PackDir $PackDir @(if ($withCurseForge) { "-CurseForge" })
if ($LASTEXITCODE -ne 0) { throw "cmh-build a echoue, rien n'est publie." }

$dist = Join-Path $PackDir "dist"
$mrpack = Join-Path $dist "Create-Me-a-Home-$version-client.mrpack"
$cfZip = Join-Path $dist "Create-Me-a-Home-$version-curseforge.zip"
$tmp = Join-Path $dist ".publish"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

function Invoke-Upload([string[]]$CurlArgs) {
    $out = & curl.exe -sS --fail-with-body @CurlArgs
    if ($LASTEXITCODE -ne 0) { Write-Host $out }
    if ($LASTEXITCODE -ne 0) { throw "Envoi echoue (curl $LASTEXITCODE)." }
    return $out | ConvertFrom-Json
}

if ($Platforms -contains "Modrinth") {
    $api = "https://api.modrinth.com/v2"
    $headers = @{ Authorization = $env:MODRINTH_TOKEN }
    $existing = Invoke-RestMethod -Uri "$api/project/$ModrinthProjectId/version" -Headers $headers
    if ($existing | Where-Object { $_.version_number -eq $version }) {
        Write-Host "Modrinth: $version existe deja, ignore."
    }
    else {
        $data = [ordered]@{
            project_id = $ModrinthProjectId; name = "Create Me a Home $version"; version_number = $version
            changelog = $changelog; game_versions = @($mc); loaders = @("fabric"); version_type = $type
            featured = $true; dependencies = @(); file_parts = @("mrpack"); primary_file = "mrpack"
        }
        $dataFile = Join-Path $tmp "modrinth.json"
        [IO.File]::WriteAllText($dataFile, ($data | ConvertTo-Json -Depth 5), $utf8)
        $r = Invoke-Upload @("-X", "POST", "$api/version", "-H", "Authorization: $env:MODRINTH_TOKEN",
            "-F", "data=<$dataFile;type=application/json",
            "-F", "mrpack=@$mrpack;type=application/x-modrinth-modpack+zip")
        Write-Host "Modrinth: version $($r.version_number) creee ($($r.id))."
    }
}

if ($withCurseForge) {
    $api = "https://minecraft.curseforge.com/api/projects/$CurseForgeProjectId/upload-file"
    $metaFile = Join-Path $tmp "curseforge.json"
    [IO.File]::WriteAllText($metaFile, ([ordered]@{
        displayName = "Create Me a Home $version"; changelog = $changelog; changelogType = "markdown"
        releaseType = $type; gameVersionNames = @($mc, "Fabric")
    } | ConvertTo-Json), $utf8)
    $main = Invoke-Upload @("-X", "POST", $api, "-H", "X-Api-Token: $env:CURSEFORGE_TOKEN",
        "-F", "metadata=<$metaFile", "-F", "file=@$cfZip")
    Write-Host "CurseForge: fichier principal $($main.id)."
    # Pas de pack serveur sur CurseForge : il contiendrait des jars dont les auteurs interdisent la
    # redistribution (Balm, Serene Seasons, Sophisticated...). Le zip serveur reste sur la Release GitHub.
}

Remove-Item -LiteralPath $tmp -Recurse -Force
