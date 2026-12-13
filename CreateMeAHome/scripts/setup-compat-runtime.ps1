# setup-compat-runtime.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\setup-compat-runtime.ps1
#
# Prepare un serveur Fabric isole pour tester la compatibilite serveur du pack actif.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [int]$ServerPort = 25565,
    [string]$JavaPath = $(if ($env:CMH_JAVA) { $env:CMH_JAVA } else { "java" }),
    [string]$FabricInstallerVersion = "1.1.2",
    [string]$BenchmarkRconPassword = "cmh-local-benchmark",
    [switch]$ResetWorld,
    [switch]$BackupWorldBeforeReset,
    [switch]$EnableBenchmarkRcon,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

function Get-TomlValue($Path, $Key) {
    $match = Select-String -Path $Path -Pattern ("^\s*" + [regex]::Escape($Key) + "\s*=\s*`"([^`"]+)`"") | Select-Object -First 1
    if ($match) {
        return $match.Matches[0].Groups[1].Value
    }
    return $null
}

function Get-MetafileValue($Content, $Key) {
    $match = [regex]::Match($Content, "(?m)^\s*$([regex]::Escape($Key))\s*=\s*`"([^`"]+)`"")
    if ($match.Success) {
        return $match.Groups[1].Value
    }
    return $null
}

# metadata:curseforge metafiles have no url: the CurseForge CDN path comes from the file id (as in tools/release_exports.py).
function Get-CurseForgeUrl($Content, $Filename) {
    $id = [regex]::Match($Content, '(?m)^\s*file-id\s*=\s*(\d+)')
    if (-not $id.Success) { return $null }
    $n = [long]$id.Groups[1].Value
    return "https://edge.forgecdn.net/files/$([math]::Floor($n / 1000))/$($n % 1000)/$([uri]::EscapeDataString($Filename))"
}

function Download-File($Url, $OutFile) {
    if ((Test-Path -LiteralPath $OutFile) -and (-not $Force)) {
        return
    }

    Write-Host "Download: $Url" -ForegroundColor Gray
    $tmp = Join-Path $env:TEMP ([guid]::NewGuid().ToString() + ".download")
    try {
        $client = [System.Net.WebClient]::new()
        try {
            $client.DownloadFile($Url, $tmp)
        }
        finally {
            $client.Dispose()
        }
        Move-Item -LiteralPath $tmp -Destination $OutFile -Force
    }
    finally {
        if (Test-Path $tmp) {
            Remove-Item -LiteralPath $tmp -Force
        }
    }
}

function Sync-DirectoryMirror([string]$Source, [string]$Destination, [string]$Label) {
    if (-not (Test-Path $Source)) {
        return
    }

    if (-not (Test-Path $Destination)) {
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    }

    $output = & robocopy.exe $Source $Destination /MIR /R:2 /W:1 /NFL /NDL /NJH /NJS /NP 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -gt 7) {
        $details = ($output | Select-Object -Last 20) -join "`n"
        throw "Synchronisation $Label echouee via robocopy (code $exitCode). Fermer Minecraft/Modrinth si des fichiers sont verrouilles.`n$details"
    }
}

$serverDirWasProvided = $PSBoundParameters.ContainsKey("ServerDir")
$PackDir = (Resolve-Path $PackDir).Path
if ($serverDirWasProvided) {
    $ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
}
else {
    $ServerDir = Join-Path $PackDir "test-profiles\server-current"
}
$ModsDir = Join-Path $PackDir "mods"
$PackPath = Join-Path $PackDir "pack.toml"
$PackConfigDir = Join-Path $PackDir "config"
$PackDefaultConfigsDir = Join-Path $PackDir "defaultconfigs"
$PackKubeJsDir = Join-Path $PackDir "kubejs"
$ServerModsDir = Join-Path $ServerDir "mods"
$ServerConfigDir = Join-Path $ServerDir "config"
$ServerDefaultConfigsDir = Join-Path $ServerDir "defaultconfigs"
$ServerKubeJsDir = Join-Path $ServerDir "kubejs"
$LogsDir = Join-Path $ServerDir "logs"
$WorldDir = Join-Path $ServerDir "world"
$WorldServerConfigDir = Join-Path $WorldDir "serverconfig"

# CMH_JAVA, sinon le Java du PATH, sinon JAVA_HOME. Test-Path "java" seul ne trouve jamais le Java du PATH.
if (-not (Test-Path -LiteralPath $JavaPath -PathType Leaf)) {
    $javaCommand = Get-Command $JavaPath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $javaHome = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME "bin\java.exe" } else { $null }
    if ($javaCommand) { $JavaPath = $javaCommand.Source }
    elseif ($javaHome -and (Test-Path -LiteralPath $javaHome)) { $JavaPath = $javaHome }
    else { throw "Java introuvable: $JavaPath. Installe Java 17+ ou definis CMH_JAVA (chemin de java.exe)." }
}

if (-not (Test-Path $PackPath)) {
    throw "pack.toml introuvable: $PackPath"
}

if (-not (Test-Path $ModsDir)) {
    throw "mods/ introuvable: $ModsDir"
}

$minecraftVersion = Get-TomlValue $PackPath "minecraft"
$fabricLoader = Get-TomlValue $PackPath "fabric"

if (-not $minecraftVersion -or -not $fabricLoader) {
    throw "Impossible de lire minecraft/fabric dans pack.toml."
}

foreach ($dir in @($ServerDir, $ServerModsDir, $ServerConfigDir, $LogsDir)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

if ($ResetWorld -and (Test-Path $WorldDir)) {
    $resolvedServer = (Resolve-Path $ServerDir).Path
    $resolvedWorld = (Resolve-Path $WorldDir).Path
    if (-not $resolvedWorld.StartsWith($resolvedServer, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refus de supprimer un monde hors du runtime serveur: $resolvedWorld"
    }
    if ($BackupWorldBeforeReset) {
        $backupRoot = Join-Path $ServerDir "world-backups"
        if (-not (Test-Path $backupRoot)) {
            New-Item -ItemType Directory -Path $backupRoot | Out-Null
        }
        $backupPath = Join-Path $backupRoot ("world-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
        Write-Host "Backup world avant reset: $backupPath" -ForegroundColor Gray
        Copy-Item -LiteralPath $WorldDir -Destination $backupPath -Recurse -Force
    }
    Write-Host "Reset world: $WorldDir" -ForegroundColor Gray
    Remove-Item -LiteralPath $WorldDir -Recurse -Force
}

Write-Host "Preparation serveur Fabric $minecraftVersion / loader $fabricLoader" -ForegroundColor Cyan
Write-Host "Serveur: $ServerDir"

$serverJarName = "fabric-server-mc.$minecraftVersion-loader.$fabricLoader-launcher.$FabricInstallerVersion.jar"
$serverJarPath = Join-Path $ServerDir $serverJarName
$serverJarUrl = "https://meta.fabricmc.net/v2/versions/loader/$minecraftVersion/$fabricLoader/$FabricInstallerVersion/server/jar"
Download-File $serverJarUrl $serverJarPath

Set-Content -LiteralPath (Join-Path $ServerDir "eula.txt") -Value "eula=true"

$serverProperties = @(
    "motd=Create Me a Home compat test",
    "server-port=$ServerPort",
    "online-mode=false",
    "enforce-secure-profile=false",
    "max-players=2",
    "level-seed=6420260828",
    "gamemode=creative",
    "force-gamemode=true",
    "view-distance=14",
    "simulation-distance=6",
    "entity-broadcast-range-percentage=75",
    "sync-chunk-writes=false",
    "spawn-protection=0",
    "enable-command-block=true",
    "op-permission-level=4",
    "allow-flight=true"
)
if ($EnableBenchmarkRcon) {
    $serverProperties += @(
        "enable-rcon=true",
        "rcon.port=25575",
        "rcon.password=$BenchmarkRconPassword",
        "broadcast-rcon-to-ops=false"
    )
}
Set-Content -LiteralPath (Join-Path $ServerDir "server.properties") -Value $serverProperties

$ops = @(
    [ordered]@{
        uuid = "d1e9d366-89ea-4003-b3bc-3a5b83053f73"
        name = "Peyrlac"
        level = 4
        bypassesPlayerLimit = $false
    },
    [ordered]@{
        uuid = "02c6c513-6a76-32f3-80de-abb443578d85"
        name = "Peyrlac"
        level = 4
        bypassesPlayerLimit = $false
    }
)
ConvertTo-Json -InputObject $ops -Depth 4 | Set-Content -LiteralPath (Join-Path $ServerDir "ops.json")

$serverModFiles = @()
$clientOnlyFiles = @()

foreach ($meta in Get-ChildItem -Path $ModsDir -File -Filter "*.pw.toml" | Sort-Object Name) {
    $content = Get-Content -LiteralPath $meta.FullName -Raw
    $side = Get-MetafileValue $content "side"
    $filename = Get-MetafileValue $content "filename"
    $url = Get-MetafileValue $content "url"
    if (-not $url -and $filename) { $url = Get-CurseForgeUrl $content $filename }

    if (-not $filename -or -not $url) {
        Write-Host "Ignore metadata incomplete: $($meta.Name)" -ForegroundColor Yellow
        continue
    }

    if ($side -eq "client") {
        $clientOnlyFiles += $filename
        continue
    }

    $target = Join-Path $ServerModsDir $filename
    Download-File $url $target
    $serverModFiles += $filename
}

foreach ($localJar in Get-ChildItem -Path $ModsDir -File -Filter "*.jar" -ErrorAction SilentlyContinue | Sort-Object Name) {
    $target = Join-Path $ServerModsDir $localJar.Name
    Copy-Item -LiteralPath $localJar.FullName -Destination $target -Force
    $serverModFiles += $localJar.Name
}

$expectedServerMods = New-Object System.Collections.Generic.HashSet[string]
foreach ($name in $serverModFiles) {
    $null = $expectedServerMods.Add($name)
}

foreach ($jar in Get-ChildItem -Path $ServerModsDir -File -Filter "*.jar" -ErrorAction SilentlyContinue) {
    if (-not $expectedServerMods.Contains($jar.Name)) {
        Write-Host "Remove stale server mod: $($jar.Name)" -ForegroundColor Gray
        Remove-Item -LiteralPath $jar.FullName
    }
}

if (Test-Path $PackConfigDir) {
    Write-Host "Sync config pack -> runtime" -ForegroundColor Gray
    Sync-DirectoryMirror $PackConfigDir $ServerConfigDir "config"

    $ServerPaxiDatapacksDir = Join-Path $ServerConfigDir "paxi\datapacks"
    foreach ($meta in Get-ChildItem -Path $ServerPaxiDatapacksDir -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue | Sort-Object Name) {
        $content = Get-Content -LiteralPath $meta.FullName -Raw
        $filename = Get-MetafileValue $content "filename"
        $url = Get-MetafileValue $content "url"
        if (-not $filename -or -not $url) {
            Write-Host "Ignore datapack metadata incomplete: $($meta.Name)" -ForegroundColor Yellow
            continue
        }

        $target = Join-Path $ServerPaxiDatapacksDir $filename
        Download-File $url $target
    }
}

if (Test-Path $PackDefaultConfigsDir) {
    Write-Host "Sync defaultconfigs pack -> runtime" -ForegroundColor Gray
    if (Test-Path $ServerDefaultConfigsDir) {
        Remove-Item -LiteralPath $ServerDefaultConfigsDir -Recurse -Force
    }
    Copy-Item -Path $PackDefaultConfigsDir -Destination $ServerDefaultConfigsDir -Recurse -Force

    if ($ResetWorld -or (-not (Test-Path $WorldServerConfigDir))) {
        Write-Host "Seed world serverconfig from defaultconfigs" -ForegroundColor Gray
        if (-not (Test-Path $WorldServerConfigDir)) {
            New-Item -ItemType Directory -Path $WorldServerConfigDir -Force | Out-Null
        }
        Copy-Item -Path (Join-Path $PackDefaultConfigsDir "*") -Destination $WorldServerConfigDir -Recurse -Force
    }
}

$staleRuntimeConfigs = @(
    "roadarchitect.json",
    "DistantHorizons.toml",
    "DistantHorizons.json",
    "attributefix.json",
    "levelz.json5",
    "letsdocompatlevelz.json5",
    "manure",
    "roadweaver",
    "soulsweapons",
    "betterend",
    "betternether",
    "betterendisland-fabric-1_20.toml",
    "betterstrongholds-fabric-1_20.toml",
    "convenientdecor.json5",
    "convenientnametags.json",
    "chunkloaders-common.toml",
    "openpartiesandclaims-server.toml",
    "simplenicknames",
    "trade_cycling.json5",
    "veinmining",
    "exposure-client.toml",
    "exposure-server.toml",
    "exposure_polaroid-server.toml"
)
foreach ($staleConfig in $staleRuntimeConfigs) {
    $stalePath = Join-Path $ServerConfigDir $staleConfig
    if (Test-Path $stalePath) {
        Write-Host "Remove stale runtime config: $staleConfig" -ForegroundColor Gray
        Remove-Item -LiteralPath $stalePath -Recurse -Force
    }
}

$staleRuntimeRoots = @(
    "Distant_Horizons_server_data",
    "Distant_Horizons"
)
foreach ($staleRoot in $staleRuntimeRoots) {
    $staleRootPath = Join-Path $ServerDir $staleRoot
    if (Test-Path $staleRootPath) {
        Write-Host "Remove stale runtime data: $staleRoot" -ForegroundColor Gray
        Remove-Item -LiteralPath $staleRootPath -Recurse -Force
    }
}

if (Test-Path $PackKubeJsDir) {
    Write-Host "Sync kubejs pack -> runtime" -ForegroundColor Gray
    if (Test-Path $ServerKubeJsDir) {
        Remove-Item -LiteralPath $ServerKubeJsDir -Recurse -Force
    }
    Copy-Item -Path $PackKubeJsDir -Destination $ServerKubeJsDir -Recurse -Force
}

$report = New-Object System.Collections.Generic.List[string]
@(
    "Create Me a Home server runtime",
    "Generated: $(Get-Date -Format s)",
    "Minecraft: $minecraftVersion",
    "Fabric loader: $fabricLoader",
    "Fabric launcher: $FabricInstallerVersion",
    "Server jar: $serverJarName",
    "Server mods: $($serverModFiles.Count)",
    "Client-only skipped: $($clientOnlyFiles.Count)",
    "",
    "Server mods:"
) | ForEach-Object { $report.Add($_) | Out-Null }
($serverModFiles | Sort-Object) | ForEach-Object { $report.Add($_) | Out-Null }
@(
    "",
    "Client-only skipped:"
) | ForEach-Object { $report.Add($_) | Out-Null }
($clientOnlyFiles | Sort-Object) | ForEach-Object { $report.Add($_) | Out-Null }

Set-Content -LiteralPath (Join-Path $ServerDir "runtime-report.txt") -Value $report
Write-Host "Runtime pret. Mods serveur: $($serverModFiles.Count), client-only ignores: $($clientOnlyFiles.Count)" -ForegroundColor Green
