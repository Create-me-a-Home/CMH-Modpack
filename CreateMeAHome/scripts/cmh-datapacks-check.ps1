param(
    [string]$PackDir = ".",
    [switch]$SkipArtifacts
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$errors = New-Object System.Collections.Generic.List[string]

function Add-Error($Message) {
    $script:errors.Add($Message) | Out-Null
}

function Get-MetafileValue($Content, $Key) {
    $match = [regex]::Match($Content, "(?m)^$([regex]::Escape($Key))\s*=\s*`"([^`"]+)`"")
    if ($match.Success) { return $match.Groups[1].Value }
    return $null
}

$expected = @(
    [pscustomobject]@{ id = "trek"; file = "config/paxi/datapacks/Trek 1.19-1.20.6 B0.6.2.zip"; kind = "metafile"; meta = "config/paxi/datapacks/trek.pw.toml" }
)

$indexPath = Join-Path $PackDir "index.toml"
$indexText = Get-Content -LiteralPath $indexPath -Raw

foreach ($pack in $expected) {
    if ($pack.kind -eq "override") {
        if (-not (Test-Path -LiteralPath (Join-Path $PackDir $pack.file))) {
            Add-Error "Datapack local manquant: $($pack.file)"
        }
        if ($indexText -notmatch [regex]::Escape($pack.file)) {
            Add-Error "Datapack local absent de index.toml: $($pack.file)"
        }
    }
    else {
        $metaPath = Join-Path $PackDir $pack.meta
        if (-not (Test-Path -LiteralPath $metaPath)) {
            Add-Error "Metafile datapack manquant: $($pack.meta)"
            continue
        }
        $metaText = Get-Content -LiteralPath $metaPath -Raw
        $filename = Get-MetafileValue $metaText "filename"
        $side = Get-MetafileValue $metaText "side"
        if ($side -ne "both") {
            Add-Error "$($pack.meta) doit etre side = `"both`"; actuel: $side"
        }
        if ($filename -ne (Split-Path $pack.file -Leaf)) {
            Add-Error "$($pack.meta) filename inattendu: $filename"
        }
        if ($indexText -notmatch [regex]::Escape($pack.meta)) {
            Add-Error "Metafile datapack absent de index.toml: $($pack.meta)"
        }
    }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

if (-not $SkipArtifacts) {
    $mrpack = Get-ChildItem -LiteralPath (Join-Path $PackDir "dist") -Filter "Create-Me-a-Home-*-client.mrpack" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    $serverZip = Get-ChildItem -LiteralPath (Join-Path $PackDir "dist") -Filter "Create-Me-a-Home-*-server.zip" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

if ((-not $SkipArtifacts) -and $mrpack) {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($mrpack.FullName)
    try {
        $entries = @($zip.Entries | ForEach-Object { $_.FullName })
        $idxEntry = $zip.GetEntry("modrinth.index.json")
        if (-not $idxEntry) {
            Add-Error ".mrpack sans modrinth.index.json"
        }
        else {
            $reader = [IO.StreamReader]::new($idxEntry.Open())
            $idx = ($reader.ReadToEnd() | ConvertFrom-Json)
            $reader.Close()
            $paths = @($idx.files | ForEach-Object { $_.path })
            $distPaths = @($paths | Where-Object { $_ -match '^(dist|exports|test-reports|test-profiles)/' })
            if ($distPaths.Count -gt 0) {
                Add-Error ".mrpack contient des artefacts locaux interdits: $($distPaths[0..([Math]::Min($distPaths.Count - 1, 9))] -join ', ')"
            }
            foreach ($pack in $expected) {
                if ($pack.kind -eq "override") {
                    if ("overrides/$($pack.file)" -notin $entries) {
                        Add-Error ".mrpack ne contient pas l'override $($pack.file)"
                    }
                }
                elseif ($pack.file -notin $paths) {
                    Add-Error ".mrpack ne declare pas le telechargement $($pack.file)"
                }
            }
        }
    }
    finally {
        $zip.Dispose()
    }
}
elseif (-not $SkipArtifacts) {
    Write-Host "Info: aucun .mrpack local trouve; verification artefact client ignoree." -ForegroundColor Yellow
}

if ((-not $SkipArtifacts) -and $serverZip) {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($serverZip.FullName)
    try {
        $entries = @($zip.Entries | ForEach-Object { $_.FullName -replace '\\','/' })
        foreach ($pack in $expected) {
            if ($pack.file -notin $entries) {
                Add-Error "server.zip ne contient pas $($pack.file)"
            }
        }
    }
    finally {
        $zip.Dispose()
    }
}
elseif (-not $SkipArtifacts) {
    Write-Host "Info: aucun server.zip local trouve; verification artefact serveur ignoree." -ForegroundColor Yellow
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

if ($SkipArtifacts) {
    Write-Host "Datapacks Paxi OK: $($expected.Count) critiques declares."
}
else {
    Write-Host "Datapacks Paxi OK: $($expected.Count) critiques declares et presents dans les artefacts disponibles."
}
