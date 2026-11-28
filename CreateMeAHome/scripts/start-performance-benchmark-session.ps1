# start-performance-benchmark-session.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1
#
# Prepare une session serveur/client gardee ouverte pour remplir
# test-reports/performance-benchmark-results.csv selon PERFORMANCE_BENCHMARK.md.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$ProfileName = "cmh-performance-benchmark",
    [string]$ResultsCsv = ".\test-reports\performance-benchmark-results.csv",
    [int]$ClientWaitSeconds = 420,
    [int]$StableConnectionSeconds = 30,
    [string]$BenchmarkRconPassword = "cmh-local-benchmark",
    [switch]$RegenerateTemplate,
    [switch]$ResetBenchmarkWorld,
    [switch]$EnableBenchmarkRcon,
    [Alias("?","h")]
    [switch]$Help
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

if ($Help) {
    Write-Host "Usage:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -ProfileName <name>        Profil Modrinth dedie a synchroniser. Defaut: cmh-performance-benchmark."
    Write-Host "  -ResultsCsv <path>         CSV de mesures a creer/remplir."
    Write-Host "  -RegenerateTemplate        Recree le CSV meme s'il existe deja."
    Write-Host "  -ResetBenchmarkWorld       Recree le monde runtime avec la seed benchmark, apres backup."
    Write-Host "  -EnableBenchmarkRcon       Active RCON dans le runtime genere pour envoyer /spark tps depuis PowerShell."
    Write-Host "  -BenchmarkRconPassword     Mot de passe RCON local. Defaut: cmh-local-benchmark."
    Write-Host "  -ClientWaitSeconds <sec>   Attente max avant verification du join client."
    Write-Host "  -StableConnectionSeconds <sec> Observation stable apres join."
    exit 0
}

$PackDir = (Resolve-Path $PackDir).Path
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$ResultsCsvPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)

Set-Location $PackDir

if ($RegenerateTemplate -or (-not (Test-Path $ResultsCsvPath))) {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "performance-benchmark.ps1") -Template -ResultsCsv $ResultsCsvPath
    if ($LASTEXITCODE -ne 0) {
        throw "Generation du template benchmark echouee."
    }
}

Write-Host "Session benchmark CMH" -ForegroundColor Cyan
Write-Host "Pack: $PackDir"
Write-Host "Profil client: $ProfileName"
Write-Host "CSV mesures: $ResultsCsvPath"
Write-Host "Protocole: $(Join-Path $PackDir "PERFORMANCE_BENCHMARK.md")"
Write-Host ""
Write-Host "Demarrage serveur/client; la session restera ouverte apres validation du join." -ForegroundColor Yellow
Write-Host "Conseil: garder le profil dedie par defaut pour eviter de mirrorer un profil joueur existant." -ForegroundColor Yellow
if ($ResetBenchmarkWorld) {
    Write-Host "Reset monde benchmark demande: le monde runtime sera sauvegarde puis regenere avec la seed 6420260828." -ForegroundColor Yellow
}
if ($EnableBenchmarkRcon) {
    Write-Host "RCON benchmark demande: disponible sur localhost:25575 apres redemarrage serveur." -ForegroundColor Yellow
}

$smokeArgs = @(
    "-PackDir", $PackDir,
    "-ServerDir", $ServerDir,
    "-ProfileName", $ProfileName,
    "-StableConnectionSeconds", "$StableConnectionSeconds",
    "-ClientWaitSeconds", "$ClientWaitSeconds",
    "-BenchmarkRconPassword", $BenchmarkRconPassword,
    "-RequireBenchmarkMarker",
    "-MarkBenchmarkProfile",
    "-KeepRunning"
)

if (-not $ResetBenchmarkWorld) {
    $smokeArgs += "-NoResetWorld"
}
else {
    $smokeArgs += "-BackupWorldBeforeReset"
}

if ($EnableBenchmarkRcon) {
    $smokeArgs += "-EnableBenchmarkRcon"
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "run-client-server-smoke.ps1") @smokeArgs

if ($LASTEXITCODE -ne 0) {
    throw "Le smoke serveur/client benchmark a echoue."
}

$latestSmoke = Get-ChildItem (Join-Path $PackDir "test-reports") -File -Filter "client-server-smoke-*.md" |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

Write-Host ""
Write-Host "Session prete pour mesures FPS/MSPT." -ForegroundColor Green
if ($latestSmoke) {
    Write-Host "Rapport smoke: $($latestSmoke.FullName)"
}
Write-Host "Remplir ensuite: $ResultsCsvPath"
if ($EnableBenchmarkRcon) {
    Write-Host "Commande serveur assistee: powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password <mot_de_passe> -Command `"spark tps`""
}
Write-Host "Valider: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv `"$ResultsCsvPath`""
Write-Host "Arreter: powershell -ExecutionPolicy Bypass -File .\stop-performance-benchmark-session.ps1 -ProfileName $ProfileName -ServerDir `"$ServerDir`""
