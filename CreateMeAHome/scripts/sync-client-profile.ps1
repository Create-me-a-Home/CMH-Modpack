# sync-client-profile.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\sync-client-profile.ps1 -ProfileName release-candidate-current
#
# Cree ou synchronise un profil client Modrinth local a partir des metas Packwiz actives.

param(
    [string]$PackDir = ".",
    [string]$ProfileName = "release-candidate-current",
    [string]$TemplateProfileName,
    [switch]$RequireBenchmarkMarker,
    [switch]$MarkBenchmarkProfile
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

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

$PackDir = (Resolve-Path $PackDir).Path
$profilesRoot = Join-Path $env:APPDATA "ModrinthApp\profiles"
$profileDir = Join-Path $profilesRoot $ProfileName
$benchmarkMarkerPath = Join-Path $profileDir ".cmh-benchmark-profile"

if (-not (Test-Path $profilesRoot)) {
    throw "Dossier profils Modrinth introuvable: $profilesRoot"
}

if (-not $TemplateProfileName) {
    $template = Get-ChildItem $profilesRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^release-candidate-' } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}
else {
    $templatePath = Join-Path $profilesRoot $TemplateProfileName
    $template = Get-Item -LiteralPath $templatePath -ErrorAction SilentlyContinue
}

$profileExisted = Test-Path $profileDir
if ($RequireBenchmarkMarker -and $profileExisted -and (-not (Test-Path $benchmarkMarkerPath))) {
    throw "Refus de synchroniser le profil existant '$ProfileName': marqueur benchmark absent ($benchmarkMarkerPath). Utiliser un profil dedie ou ajouter explicitement le marqueur."
}

if (-not $profileExisted) {
    if (-not $template) {
        throw "Aucun profil modele trouve pour creer $ProfileName."
    }
    Sync-DirectoryMirror $template.FullName $profileDir "profil modele"
}

if ($MarkBenchmarkProfile -and $profileExisted -and (-not (Test-Path $benchmarkMarkerPath))) {
    throw "Refus de marquer le profil existant '$ProfileName' comme benchmark sans marqueur preexistant. Utiliser un nouveau ProfileName dedie."
}

if ($MarkBenchmarkProfile) {
    Set-Content -LiteralPath $benchmarkMarkerPath -Value "Create Me a Home benchmark profile. Safe to mirror from pack scripts."
}

$modsDir = Join-Path $profileDir "mods"
$resourcePacksDir = Join-Path $profileDir "resourcepacks"
$resourcePacksSrc = Join-Path $PackDir "resourcepacks"
$shaderPacksSrc = Join-Path $PackDir "shaderpacks"
$shaderPacksDst = Join-Path $profileDir "shaderpacks"
$configSrc = Join-Path $PackDir "config"
$configDst = Join-Path $profileDir "config"
$yosbrOptionsSrc = Join-Path $PackDir "config\yosbr\options.txt"
$profileOptionsDst = Join-Path $profileDir "options.txt"
$kubeJsSrc = Join-Path $PackDir "kubejs"
$kubeJsDst = Join-Path $profileDir "kubejs"
New-Item -ItemType Directory -Path $modsDir -Force | Out-Null
New-Item -ItemType Directory -Path $resourcePacksDir -Force | Out-Null

Sync-DirectoryMirror $configSrc $configDst "config"
if (Test-Path $yosbrOptionsSrc) {
    Copy-Item -LiteralPath $yosbrOptionsSrc -Destination $profileOptionsDst -Force
}
Sync-DirectoryMirror $kubeJsSrc $kubeJsDst "kubejs"
# Shaders are Packwiz metafiles: download the zips (Euphoria Patcher needs them) instead of mirroring .pw.toml files.
New-Item -ItemType Directory -Path $shaderPacksDst -Force | Out-Null
Get-ChildItem $shaderPacksDst -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue | Remove-Item

$staleProfilePaths = @(
    "Distant_Horizons_server_data",
    "Distant_Horizons",
    "config\DistantHorizons.toml",
    "config\DistantHorizons.json",
    "config\levelz.json5",
    "config\letsdocompatlevelz.json5",
    "config\roadarchitect.json",
    "config\roadweaver",
    "config\betterend",
    "config\betternether"
)
foreach ($staleRelative in $staleProfilePaths) {
    $stalePath = Join-Path $profileDir $staleRelative
    if (Test-Path $stalePath) {
        Remove-Item -LiteralPath $stalePath -Recurse -Force
    }
}

# metadata:curseforge metafiles have no url: the CurseForge CDN path comes from the file id (as in tools/release_exports.py).
function Get-CurseForgeUrl($Content, $Filename) {
    $id = [regex]::Match($Content, '(?m)^\s*file-id\s*=\s*(\d+)')
    if (-not $id.Success) { return $null }
    $n = [long]$id.Groups[1].Value
    return "https://edge.forgecdn.net/files/$([math]::Floor($n / 1000))/$($n % 1000)/$([uri]::EscapeDataString($Filename))"
}

$expected = @{}
foreach ($meta in Get-ChildItem (Join-Path $PackDir "mods") -File -Filter "*.pw.toml") {
    $content = Get-Content -LiteralPath $meta.FullName -Raw -Encoding UTF8
    $filename = [regex]::Match($content, '(?m)^filename\s*=\s*"([^"]+)"')
    $side = [regex]::Match($content, '(?m)^side\s*=\s*"([^"]+)"')
    $url = [regex]::Match($content, '(?m)^url\s*=\s*"([^"]+)"')
    if ($filename.Success -and $side.Success -and $side.Groups[1].Value -ne "server") {
        $expected[$filename.Groups[1].Value] = [pscustomobject]@{
            filename = $filename.Groups[1].Value
            url = if ($url.Success) { $url.Groups[1].Value } else { Get-CurseForgeUrl $content $filename.Groups[1].Value }
            source = $null
        }
    }
}

foreach ($localJar in Get-ChildItem (Join-Path $PackDir "mods") -File -Filter "*.jar" -ErrorAction SilentlyContinue) {
    $expected[$localJar.Name] = [pscustomobject]@{
        filename = $localJar.Name
        url = $null
        source = $localJar.FullName
    }
}

function Get-ExpectedPacks($packSubDir) {
    $result = @{}
    if (-not (Test-Path $packSubDir)) { return $result }
    foreach ($meta in Get-ChildItem $packSubDir -File -Filter "*.pw.toml") {
        $content = Get-Content -LiteralPath $meta.FullName -Raw -Encoding UTF8
        $filename = [regex]::Match($content, '(?m)^filename\s*=\s*"([^"]+)"')
        $side = [regex]::Match($content, '(?m)^side\s*=\s*"([^"]+)"')
        $url = [regex]::Match($content, '(?m)^url\s*=\s*"([^"]+)"')
        if ($filename.Success -and $side.Success -and $side.Groups[1].Value -ne "server") {
            $result[$filename.Groups[1].Value] = [pscustomobject]@{
                filename = $filename.Groups[1].Value
                url = if ($url.Success) { $url.Groups[1].Value } else { $null }
            }
        }
    }
    return $result
}
$expectedResourcePacks = Get-ExpectedPacks (Join-Path $PackDir "resourcepacks")
$expectedShaderPacks = Get-ExpectedPacks $shaderPacksSrc

$removed = 0
foreach ($jar in Get-ChildItem $modsDir -File -Filter "*.jar" -ErrorAction SilentlyContinue) {
    if (-not $expected.ContainsKey($jar.Name)) {
        Remove-Item -LiteralPath $jar.FullName
        $removed++
    }
}

$removedResourcePacks = 0
foreach ($zip in Get-ChildItem $resourcePacksDir -File -Filter "*.zip" -ErrorAction SilentlyContinue) {
    if (-not $expectedResourcePacks.ContainsKey($zip.Name)) {
        Remove-Item -LiteralPath $zip.FullName
        $removedResourcePacks++
    }
}

$downloaded = 0
$downloadedResourcePacks = 0
$syncedLocalResourcePacks = 0
$missingUrls = New-Object System.Collections.Generic.List[string]
$client = [System.Net.WebClient]::new()
try {
    foreach ($entry in $expected.Values) {
        $target = Join-Path $modsDir $entry.filename
        if (Test-Path $target) {
            continue
        }
        if ($entry.source) {
            Copy-Item -LiteralPath $entry.source -Destination $target -Force
            $downloaded++
            continue
        }
        if (-not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        $tmp = Join-Path $env:TEMP ([guid]::NewGuid().ToString() + ".jar")
        $client.DownloadFile($entry.url, $tmp)
        Move-Item -LiteralPath $tmp -Destination $target -Force
        $downloaded++
    }

    foreach ($entry in $expectedResourcePacks.Values) {
        $target = Join-Path $resourcePacksDir $entry.filename
        if (Test-Path $target) {
            continue
        }
        if (-not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        $tmp = Join-Path $env:TEMP ([guid]::NewGuid().ToString() + ".zip")
        $client.DownloadFile($entry.url, $tmp)
        Move-Item -LiteralPath $tmp -Destination $target -Force
        $downloadedResourcePacks++
    }

    foreach ($entry in $expectedShaderPacks.Values) {
        $target = Join-Path $shaderPacksDst $entry.filename
        if (Test-Path $target) {
            continue
        }
        if (-not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        $tmp = Join-Path $env:TEMP ([guid]::NewGuid().ToString() + ".zip")
        $client.DownloadFile($entry.url, $tmp)
        Move-Item -LiteralPath $tmp -Destination $target -Force
    }

    if (Test-Path $resourcePacksSrc) {
        foreach ($localPack in Get-ChildItem $resourcePacksSrc -Directory -ErrorAction SilentlyContinue) {
            $target = Join-Path $resourcePacksDir $localPack.Name
            Sync-DirectoryMirror $localPack.FullName $target "resourcepack $($localPack.Name)"
            $syncedLocalResourcePacks++
        }
    }
}
finally {
    $client.Dispose()
}

if ($missingUrls.Count -gt 0) {
    Write-Host "Jars sans URL de telechargement:" -ForegroundColor Red
    $missingUrls | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

Write-Host "Profil: $profileDir" -ForegroundColor Cyan
Write-Host "Jars attendus: $($expected.Count)"
Write-Host "Telecharges: $downloaded"
Write-Host "Retires: $removed"
Write-Host "Resource packs attendus: $($expectedResourcePacks.Count)"
Write-Host "Resource packs telecharges: $downloadedResourcePacks"
Write-Host "Resource packs retires: $removedResourcePacks"
Write-Host "Resource packs locaux synchronises: $syncedLocalResourcePacks"
