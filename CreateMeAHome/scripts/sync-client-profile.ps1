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
$kubeJsSrc = Join-Path $PackDir "kubejs"
$kubeJsDst = Join-Path $profileDir "kubejs"
New-Item -ItemType Directory -Path $modsDir -Force | Out-Null
New-Item -ItemType Directory -Path $resourcePacksDir -Force | Out-Null

Sync-DirectoryMirror $configSrc $configDst "config"
# /MIR deletes the files yosbr copied on first launch (config/iris.properties...): put its defaults back as on a fresh install.
# options.txt is always reset, as before; a config file the pack also ships outside yosbr keeps the pack's version.
$yosbrSrc = Join-Path $configSrc "yosbr"
foreach ($yosbrFile in Get-ChildItem $yosbrSrc -File -Recurse -ErrorAction SilentlyContinue) {
    $relative = $yosbrFile.FullName.Substring($yosbrSrc.Length + 1)
    $yosbrTarget = Join-Path $profileDir $relative
    if ($relative -eq "options.txt" -or -not (Test-Path -LiteralPath $yosbrTarget)) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $yosbrTarget) -Force | Out-Null
        Copy-Item -LiteralPath $yosbrFile.FullName -Destination $yosbrTarget -Force
    }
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

function Get-DownloadHash($Content) {
    $section = [regex]::Match($Content, '(?ms)^\[download\]\s*\r?\n(.*?)(?=^\[|\z)').Groups[1].Value
    $format = [regex]::Match($section, '(?m)^\s*hash-format\s*=\s*"([^"]+)"')
    $hash = [regex]::Match($section, '(?m)^\s*hash\s*=\s*"([^"]+)"')
    if ($format.Success -ne $hash.Success) { throw "Hash de telechargement incomplet." }
    if ($hash.Success) {
        if ($format.Groups[1].Value -notin @('sha1', 'sha256', 'sha512', 'md5')) { throw "Format de hash inconnu: $($format.Groups[1].Value)" }
        return @{ algorithm = $format.Groups[1].Value; value = $hash.Groups[1].Value }
    }
    return $null
}

function Test-EntryHash($Path, $Entry) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    if ($Entry.hash) { return (Get-FileHash -LiteralPath $Path -Algorithm $Entry.hash.algorithm).Hash -eq $Entry.hash.value }
    if ($Entry.source) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $Entry.source -Algorithm SHA256).Hash }
    return $false
}

function Save-Entry($Entry, $Target) {
    $tmp = Join-Path (Split-Path -Parent $Target) ([guid]::NewGuid().ToString() + '.tmp')
    try {
        if ($Entry.source) { Copy-Item -LiteralPath $Entry.source -Destination $tmp }
        else { $client.DownloadFile($Entry.url, $tmp) }
        if (($Entry.hash -or $Entry.source) -and -not (Test-EntryHash $tmp $Entry)) { throw "Hash incorrect pour $($Entry.filename)." }
        Move-Item -LiteralPath $tmp -Destination $Target -Force
    }
    finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force }
    }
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
            hash = Get-DownloadHash $content
        }
    }
}

foreach ($localJar in Get-ChildItem (Join-Path $PackDir "mods") -File -Filter "*.jar" -ErrorAction SilentlyContinue) {
    $expected[$localJar.Name] = [pscustomobject]@{
        filename = $localJar.Name
        url = $null
        source = $localJar.FullName
        hash = $null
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
                source = $null
                hash = Get-DownloadHash $content
            }
        }
    }
    return $result
}
$expectedResourcePacks = Get-ExpectedPacks (Join-Path $PackDir "resourcepacks")
$expectedShaderPacks = Get-ExpectedPacks $shaderPacksSrc
foreach ($localPack in Get-ChildItem $resourcePacksSrc -File -Filter "*.zip" -ErrorAction SilentlyContinue) {
    $expectedResourcePacks[$localPack.Name] = [pscustomobject]@{
        filename = $localPack.Name
        url = $null
        source = $localPack.FullName
        hash = $null
    }
}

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
foreach ($profilePackDir in Get-ChildItem $resourcePacksDir -Directory -ErrorAction SilentlyContinue) {
    if (-not (Test-Path -LiteralPath (Join-Path $resourcePacksSrc $profilePackDir.Name) -PathType Container)) {
        Remove-Item -LiteralPath $profilePackDir.FullName -Recurse -Force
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
        if (Test-EntryHash $target $entry) { continue }
        if (-not $entry.source -and -not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        Save-Entry $entry $target
        $downloaded++
    }

    foreach ($entry in $expectedResourcePacks.Values) {
        $target = Join-Path $resourcePacksDir $entry.filename
        if (Test-EntryHash $target $entry) { continue }
        if (-not $entry.source -and -not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        Save-Entry $entry $target
        $downloadedResourcePacks++
    }

    foreach ($entry in $expectedShaderPacks.Values) {
        $target = Join-Path $shaderPacksDst $entry.filename
        if (Test-EntryHash $target $entry) { continue }
        if (-not $entry.url) {
            $missingUrls.Add($entry.filename) | Out-Null
            continue
        }
        Save-Entry $entry $target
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
