# rebuild-from-target-list.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\rebuild-from-target-list.ps1
#   powershell -ExecutionPolicy Bypass -File .\rebuild-from-target-list.ps1 -SkipInstall -NoExport
#
# Objectif:
# - Repartir de mods.txt, la liste cible complete du modpack
# - Recuperer/installer les entrees Modrinth manquantes avec packwiz
# - Reclasser les mods actifs par paliers de stabilisation
# - Garder un index packwiz propre via .packwizignore

param(
    [string]$PackDir = ".",
    [switch]$SkipInstall,
    [switch]$NoExport,
    [switch]$NoBackup
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

function Write-Title($Text) {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
}

function Write-Ok($Text) {
    Write-Host "[OK] $Text" -ForegroundColor Green
}

function Write-Warn($Text) {
    Write-Host "[WARN] $Text" -ForegroundColor Yellow
}

function Require-Packwiz {
    if (-not (Get-Command packwiz -ErrorAction SilentlyContinue)) {
        throw "packwiz est introuvable dans le PATH."
    }
}

function Get-SlugFromUrl($Url) {
    if ($Url -notmatch '^https?://') {
        return $null
    }

    $clean = ($Url -split '[?#]')[0].TrimEnd("/")
    return ($clean -split "/")[-1]
}

function Get-ModFile($Slug) {
    $roots = @($ModsDir, $AllDisabledDir, $KnownBadDir, $ManualDisabledDir, $BackupModsDir) |
        Where-Object { $_ -and (Test-Path $_) }

    foreach ($root in $roots) {
        $exact = Join-Path $root "$Slug.pw.toml"
        if (Test-Path $exact) {
            return (Resolve-Path $exact).Path
        }
    }

    foreach ($root in $roots) {
        $found = Get-ChildItem -Path $root -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue |
            Where-Object { ($_.BaseName -replace '\.pw$', '') -ieq $Slug } |
            Select-Object -First 1

        if ($found) {
            return $found.FullName
        }
    }

    return $null
}

function Move-ModTo($Slug, $TargetDir) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir | Out-Null
    }

    $file = Get-ModFile $Slug
    if (-not $file) {
        Write-Warn "Metafichier introuvable : $Slug"
        return $false
    }

    $current = (Resolve-Path (Split-Path $file -Parent)).Path
    $targetResolved = (Resolve-Path $TargetDir).Path

    if ($current -eq $targetResolved) {
        return $true
    }

    $target = Join-Path $TargetDir (Split-Path $file -Leaf)
    if (Test-Path $target) {
        Remove-Item -LiteralPath $target -Force
    }

    Move-Item -LiteralPath $file -Destination $target
    return $true
}

function Set-ModSide($Slug, $Side) {
    $file = Get-ModFile $Slug
    if (-not $file) {
        return
    }

    $content = Get-Content -LiteralPath $file -Raw

    if ($content -match '(?m)^side\s*=') {
        $content = $content -replace '(?m)^side\s*=\s*".*"', "side = `"$Side`""
    }
    elseif ($content -match '(?m)^name\s*=.*$') {
        $content = $content -replace '(?m)^(name\s*=.*)$', "`$1`nside = `"$Side`""
    }
    else {
        $content = "side = `"$Side`"`n" + $content
    }

    Set-Content -LiteralPath $file -Value $content -NoNewline
}

function Activate-Group($GroupName, $Mods, $Side) {
    Write-Title "Activation : $GroupName"

    foreach ($slug in $Mods) {
        if (Move-ModTo $slug $ModsDir) {
            Set-ModSide $slug $Side
            Write-Ok "Actif : $slug"
        }
    }
}

function Disable-Group($Reason, $Mods) {
    Write-Title "Isolation : $Reason"

    $target = Join-Path $DisabledDir $Reason
    foreach ($slug in $Mods) {
        if (Move-ModTo $slug $target) {
            Write-Ok "Desactive : $slug"
        }
    }
}

function Install-MissingTargets($TargetUrls) {
    Write-Title "Installation des entrees manquantes depuis mods.txt"

    $failures = @()

    foreach ($url in $TargetUrls) {
        $slug = Get-SlugFromUrl $url
        if (-not $slug) {
            continue
        }

        if (Get-ModFile $slug) {
            continue
        }

        Write-Host "packwiz modrinth add $url" -ForegroundColor Gray
        $output = & packwiz -y modrinth add $url 2>&1
        $output | ForEach-Object { Write-Host $_ }

        if (($LASTEXITCODE -ne 0) -or (($output -join "`n") -match "Failed to add project")) {
            $failures += "$slug :: $($output -join ' ')"
        }
    }

    return $failures
}

$PackDir = (Resolve-Path $PackDir).Path
$ModsDir = Join-Path $PackDir "mods"
$DisabledDir = Join-Path $PackDir "mods-disabled"
$AllDisabledDir = Join-Path $DisabledDir "00-all-disabled"
$KnownBadDir = Join-Path $DisabledDir "99-known-bad"
$ManualDisabledDir = Join-Path $DisabledDir "manual-disabled"
$BackupModsDir = Join-Path $PackDir "backup-before-stabilize-20260517-170331\mods"
$ExportsDir = Join-Path $PackDir "exports"
$ReportPath = Join-Path $PackDir "rebuild-report.txt"

Set-Location $PackDir
Require-Packwiz

if (-not (Test-Path (Join-Path $PackDir "pack.toml"))) {
    throw "Aucun pack.toml trouve dans $PackDir."
}

foreach ($dir in @($ModsDir, $DisabledDir, $AllDisabledDir, $KnownBadDir, $ManualDisabledDir, $ExportsDir)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

if (-not $NoBackup) {
    Write-Title "Backup avant reconstruction"
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupDir = Join-Path $PackDir "backup-before-rebuild-$stamp"
    New-Item -ItemType Directory -Path $backupDir | Out-Null
    Copy-Item -LiteralPath (Join-Path $PackDir "pack.toml") -Destination $backupDir -Force
    if (Test-Path (Join-Path $PackDir "index.toml")) {
        Copy-Item -LiteralPath (Join-Path $PackDir "index.toml") -Destination $backupDir -Force
    }
    Copy-Item -LiteralPath $ModsDir -Destination $backupDir -Recurse -Force
    Copy-Item -LiteralPath $DisabledDir -Destination $backupDir -Recurse -Force
    Write-Ok "Backup cree : $backupDir"
}

$targetUrls = Get-Content (Join-Path $PackDir "mods.txt") |
    Where-Object { $_ -match '^https?://' } |
    ForEach-Object { $_.Trim() } |
    Sort-Object -Unique

$installFailures = @()
if (-not $SkipInstall) {
    $installFailures = @(Install-MissingTargets $targetUrls)
}

Write-Title "Reset des mods actifs"
Get-ChildItem -Path $ModsDir -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue | ForEach-Object {
    $target = Join-Path $AllDisabledDir $_.Name
    if (Test-Path $target) {
        Remove-Item -LiteralPath $target -Force
    }
    Move-Item -LiteralPath $_.FullName -Destination $target
}
Write-Ok "Tous les mods actifs ont ete remis en attente."

$KnownBad = @(
    "farmers-delight-fabric",
    "sodium-extras",
    "jei",
    "log-begone",
    "log-cleaner",
    "more-enchantment-info",
    "geckoanimfix",
    "sooty-chimneys-fabric",
    "create-power-loader-fabric",
    "create-contraption-creatures",
    "polymorphic-toms-simple-storag",
    "c2me-fabric",
    "eldritch-end",
    "qraftys-end-villages",
    "mouse-wheelie",
    "inventory-management",
    "clientsort"
)

$Libraries = @(
    "fabric-api", "fabric-language-kotlin", "architectury-api", "cloth-config", "yacl",
    "modmenu", "owo-lib", "patchouli", "geckolib", "azurelib", "moonlight",
    "resourceful-lib", "resourceful-config", "balm", "bookshelf-lib",
    "supermartijn642s-core-lib", "supermartijn642s-config-lib", "forge-config-api-port",
    "puzzles-lib", "konkrete", "iceberg", "midnightlib", "creativecore", "frozenlib",
    "libz", "jamlib", "kiwi", "cristel-lib", "corgilib", "glitchcore", "cicada",
    "do-api", "mavapi", "mcpitanlibarch", "necronomicon", "octo-lib", "prism-lib",
    "platform", "omnilib", "pandalib", "carrasconlib", "deltaboxlib", "library-ferret",
    "lavender", "melody", "faux-custom-entity-data", "ranged-weapon-api", "lithostitched"
)

$OptimisationClient = @(
    "sodium", "sodium-extra", "reeses-sodium-options", "sodium-options-api",
    "sodium-options-mod-compat", "indium", "iris", "iris-flw-compat", "immediatelyfast",
    "entityculling", "moreculling", "badoptimizations", "rrls", "fastquit"
)

$OptimisationBoth = @(
    "lithium", "ferrite-core"
)

$OptimisationServer = @(
    "modernfix", "debugify", "noisium", "lazydfu", "faster-random"
)

Disable-Group "99-known-bad" $KnownBad
Activate-Group "01-base-libraries" $Libraries "both"
Activate-Group "02-optimisation-client" $OptimisationClient "client"
Activate-Group "02-optimisation-both" $OptimisationBoth "both"
Activate-Group "02-optimisation-server" $OptimisationServer "server"

Write-Title "Refresh packwiz"
packwiz refresh
Write-Ok "Index rafraichi"

$targetSlugs = $targetUrls | ForEach-Object { Get-SlugFromUrl $_ } | Where-Object { $_ } | Sort-Object -Unique
$localSlugs = Get-ChildItem -Path @($ModsDir, $DisabledDir) -Recurse -File -Filter "*.pw.toml" |
    ForEach-Object { $_.BaseName -replace '\.pw$', '' } |
    Sort-Object -Unique
$missing = Compare-Object $localSlugs $targetSlugs |
    Where-Object SideIndicator -eq "=>" |
    Select-Object -ExpandProperty InputObject
$extra = Compare-Object $localSlugs $targetSlugs |
    Where-Object SideIndicator -eq "<=" |
    Select-Object -ExpandProperty InputObject

$activeCount = (Get-ChildItem $ModsDir -File -Filter "*.pw.toml").Count
$disabledCount = (Get-ChildItem $DisabledDir -Recurse -File -Filter "*.pw.toml").Count

$report = @(
    "Create Me a Home - rebuild report",
    "Generated: $(Get-Date -Format s)",
    "",
    "Target URLs in mods.txt: $($targetUrls.Count)",
    "Target unique slugs: $($targetSlugs.Count)",
    "Local unique metafiles: $($localSlugs.Count)",
    "Active metafiles: $activeCount",
    "Disabled metafiles: $disabledCount",
    "",
    "Missing from local metadata:",
    ($missing -join "`n"),
    "",
    "Packwiz install failures:",
    ($installFailures -join "`n"),
    "",
    "Local metadata not present in mods.txt:",
    ($extra -join "`n")
)

Set-Content -LiteralPath $ReportPath -Value ($report -join "`n")
Write-Ok "Rapport cree : $ReportPath"

if (-not $NoExport) {
    Write-Title "Export Modrinth"
    $exportName = Join-Path $ExportsDir ("02-rebuilt-base-optimisation-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".mrpack")
    packwiz modrinth export -o $exportName
    Write-Ok "Export cree : $exportName"
}
