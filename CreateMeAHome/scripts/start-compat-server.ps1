# start-compat-server.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\start-compat-server.ps1

param(
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$JavaPath = $(if ($env:CMH_JAVA) { $env:CMH_JAVA } else { "java" }),
    [int]$MemoryMb = 4096,
    [int]$TimeoutSeconds = 600
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$PackDir = Split-Path -Parent $ScriptsDir
$LogsDir = Join-Path $ServerDir "logs"
$PidPath = Join-Path $ServerDir "server.pid"
$NativeGitSetup = Join-Path $ScriptsDir "setup-native-git.ps1"
$NativeGitDir = Join-Path $PackDir "test-profiles\native-git"
$JGitConfigDir = Join-Path $ServerDir ".jgit-config"

if (-not (Test-Path $ServerDir)) {
    throw "Serveur introuvable. Lance setup-compat-runtime.ps1 d'abord."
}

# CMH_JAVA, sinon le Java du PATH, sinon JAVA_HOME. Test-Path "java" seul ne trouve jamais le Java du PATH.
if (-not (Test-Path -LiteralPath $JavaPath -PathType Leaf)) {
    $javaCommand = Get-Command $JavaPath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $javaHome = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME "bin\java.exe" } else { $null }
    if ($javaCommand) { $JavaPath = $javaCommand.Source }
    elseif ($javaHome -and (Test-Path -LiteralPath $javaHome)) { $JavaPath = $javaHome }
    else { throw "Java introuvable: $JavaPath. Installe Java 17+ ou definis CMH_JAVA (chemin de java.exe)." }
}

& powershell -NoProfile -ExecutionPolicy Bypass -File $NativeGitSetup -PackDir $PackDir
if ($LASTEXITCODE -ne 0) {
    throw "Installation du runtime Git/Git LFS echouee."
}
$env:Path = "$(Join-Path $NativeGitDir 'cmd');$(Join-Path $NativeGitDir 'mingw64\bin');$env:Path"
$env:XDG_CONFIG_HOME = $JGitConfigDir
if (-not (Test-Path $JGitConfigDir)) {
    New-Item -ItemType Directory -Path $JGitConfigDir | Out-Null
}
$gitVersion = & (Join-Path $NativeGitDir "cmd\git.exe") --version
$gitLfsVersion = & (Join-Path $NativeGitDir "cmd\git-lfs.exe") version
Write-Host "FastBack native Git: $gitVersion" -ForegroundColor Gray
Write-Host "FastBack native Git LFS: $gitLfsVersion" -ForegroundColor Gray

$serverJar = Get-ChildItem -Path $ServerDir -File -Filter "fabric-server-*.jar" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $serverJar) {
    throw "Aucun fabric-server-*.jar trouve. Lance setup-compat-runtime.ps1 d'abord."
}

if (-not (Test-Path $LogsDir)) {
    New-Item -ItemType Directory -Path $LogsDir | Out-Null
}

if (Test-Path $PidPath) {
    $oldPid = Get-Content $PidPath -ErrorAction SilentlyContinue
    if ($oldPid) {
        $oldProcess = Get-Process -Id ([int]$oldPid) -ErrorAction SilentlyContinue
        if ($oldProcess) {
            Write-Host "Serveur deja lance: PID $oldPid" -ForegroundColor Yellow
            exit 0
        }
    }
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$stdout = Join-Path $LogsDir "server-$stamp.out.log"
$stderr = Join-Path $LogsDir "server-$stamp.err.log"
$stdin = Join-Path $LogsDir "server-stdin.txt"
if (-not (Test-Path $stdin)) {
    Set-Content -LiteralPath $stdin -Value "" -Encoding ASCII
}

$args = @("-Xms1024M", "-Xmx${MemoryMb}M", "-Dowo.handshake.disable=true", "-jar", $serverJar.Name, "nogui")

Write-Host "Demarrage serveur: $($serverJar.Name)" -ForegroundColor Cyan
$process = Start-Process -FilePath $JavaPath `
    -ArgumentList $args `
    -WorkingDirectory $ServerDir `
    -RedirectStandardInput $stdin `
    -RedirectStandardOutput $stdout `
    -RedirectStandardError $stderr `
    -WindowStyle Hidden `
    -PassThru

Set-Content -LiteralPath $PidPath -Value $process.Id

$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
$ready = $false
$failed = $false

while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2

    $running = Get-Process -Id $process.Id -ErrorAction SilentlyContinue
    $logText = ""

    if (Test-Path $stdout) {
        $logText += Get-Content -LiteralPath $stdout -Raw -ErrorAction SilentlyContinue
    }

    if (Test-Path $stderr) {
        $logText += "`n" + (Get-Content -LiteralPath $stderr -Raw -ErrorAction SilentlyContinue)
    }

    if ($logText -match 'Done \([0-9\.,]+s\)! For help, type "help"') {
        $ready = $true
        break
    }

    if ($logText -match 'Server resource reload complete!' -and (Test-NetConnection -ComputerName 'localhost' -Port 25565 -InformationLevel Quiet -WarningAction SilentlyContinue)) {
        $ready = $true
        break
    }

    if ($logText -match '(?i)(Failed to start the minecraft server|A crash report has been saved|Could not execute entrypoint|Mod resolution failed|Caused by: net\.fabricmc\.loader\.impl\.FormattedException)') {
        $failed = $true
        break
    }

    if (-not $running) {
        $failed = $true
        break
    }
}

if ($ready) {
    Write-Host "Serveur pret sur localhost:25565 (PID $($process.Id))." -ForegroundColor Green
    Write-Host "Logs: $stdout"
    exit 0
}

Write-Host "Le serveur n'a pas atteint l'etat pret." -ForegroundColor Red
Write-Host "STDOUT: $stdout"
Write-Host "STDERR: $stderr"

if ($failed) {
    exit 1
}

exit 2
