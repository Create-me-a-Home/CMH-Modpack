param(
    [string]$PackDir = ".",
    # CurseForge en pause (voir CURSEFORGE.md) : le zip CurseForge n'est construit qu'avec ce switch.
    [switch]$CurseForge
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$ScriptsDir = $PSScriptRoot
$dist = Join-Path $PackDir "dist"
$cache = Join-Path $PackDir ".packwiz-cache"
$packToml = Join-Path $PackDir "pack.toml"

function Get-PackTomlValue($Path, $Key) {
    $match = Select-String -LiteralPath $Path -Pattern ("(?m)^{0}\s*=\s*`"([^`"]+)`"" -f [regex]::Escape($Key)) | Select-Object -First 1
    if (-not $match) { throw "Valeur $Key introuvable dans $Path" }
    return $match.Matches[0].Groups[1].Value
}

$version = Get-PackTomlValue $packToml "version"
$curseforgePack = Join-Path $dist "Create-Me-a-Home-$version-curseforge.zip"
$curseforgeReport = Join-Path $dist "curseforge-audit.csv"

foreach ($dir in @($dist, $cache)) {
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

# Un build echoue ne doit jamais laisser un ancien ZIP comme resultat courant.
if (Test-Path -LiteralPath $curseforgePack) { Remove-Item -LiteralPath $curseforgePack -Force }

Push-Location $PackDir
try {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "cmh-version-check.ps1") -PackDir $PackDir
    if ($LASTEXITCODE -ne 0) { throw "cmh-version-check a echoue." }

    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "cmh-resourcepacks-check.ps1") -PackDir $PackDir
    if ($LASTEXITCODE -ne 0) { throw "cmh-resourcepacks-check a echoue." }

    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "cmh-datapacks-check.ps1") -PackDir $PackDir -SkipArtifacts
    if ($LASTEXITCODE -ne 0) { throw "cmh-datapacks-check a echoue." }

    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "cmh-fluvial-static-check.ps1") -PackDir $PackDir
    if ($LASTEXITCODE -ne 0) { throw "cmh-fluvial-static-check a echoue." }

    & packwiz --cache $cache refresh
    if ($LASTEXITCODE -ne 0) { throw "packwiz refresh a echoue." }

    $rawPack = Join-Path $dist ".raw-$version.mrpack"
    & packwiz --cache $cache modrinth export -o $rawPack
    if (($LASTEXITCODE -ne 0) -or (-not (Test-Path -LiteralPath $rawPack))) {
        throw "Export packwiz introuvable: $rawPack"
    }

    $exportArgs = @()
    if ($CurseForge) {
        & python (Join-Path $PackDir "tools/curseforge_audit.py") $PackDir --report $curseforgeReport
        if ($LASTEXITCODE -ne 0) { throw "Pre-controle CurseForge bloque: consulter $curseforgeReport." }
        $exportArgs += "--curseforge"
    }

    # mrpack (overrides/client-overrides/server-overrides), zip serveur = installation serveur du mrpack,
    # zip CurseForge (avec -CurseForge) = installation client du mrpack avec references verifiees.
    & python (Join-Path $PackDir "tools/release_exports.py") $PackDir --raw-mrpack $rawPack --dist $dist @exportArgs
    if ($LASTEXITCODE -ne 0) { throw "Exports de release echoues." }
    Remove-Item -LiteralPath $rawPack -Force
}
finally {
    Pop-Location
}
