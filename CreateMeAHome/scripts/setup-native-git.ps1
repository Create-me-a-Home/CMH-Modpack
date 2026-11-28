# setup-native-git.ps1
# Installe Git et Git LFS en mode portable depuis leurs releases GitHub.

param(
    [string]$PackDir = ".",
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$RuntimeDir = Join-Path $PackDir "test-profiles\native-git"
$DownloadDir = Join-Path $PackDir ".packwiz-cache\native-git"
$GitVersion = "2.55.0.5"
$GitLfsVersion = "3.8.0"
$GitArchive = "MinGit-$GitVersion-64-bit.zip"
$GitLfsArchive = "git-lfs-windows-amd64-v$GitLfsVersion.zip"
$GitUrl = "https://github.com/git-for-windows/git/releases/download/v2.55.0.windows.5/$GitArchive"
$GitLfsUrl = "https://github.com/git-lfs/git-lfs/releases/download/v$GitLfsVersion/$GitLfsArchive"
$GitHash = "56d7b226b7693196cfc71fef26568f536c4a021ab6c37ff2db4287bed908e96e"
$GitLfsHash = "b62e7b8ceddee635f691233d77de8eaa4b213e9209e0173811d8cfa77f7882c1"

function Download-Verified([string]$Url, [string]$Path, [string]$ExpectedHash) {
    if ((Test-Path -LiteralPath $Path) -and (-not $Force)) {
        $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
        if ($actual -eq $ExpectedHash) { return }
        Remove-Item -LiteralPath $Path -Force
    }

    Write-Host "Download: $Url" -ForegroundColor Gray
    New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force | Out-Null
    Invoke-WebRequest -Uri $Url -OutFile $Path -UseBasicParsing
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
    if ($actual -ne $ExpectedHash) {
        Remove-Item -LiteralPath $Path -Force
        throw "Hash SHA-256 invalide pour $Url : $actual"
    }
}

$gitExe = Join-Path $RuntimeDir "cmd\git.exe"
$gitLfsExe = Join-Path $RuntimeDir "cmd\git-lfs.exe"
if ($Force -or (-not (Test-Path $gitExe)) -or (-not (Test-Path $gitLfsExe))) {
    New-Item -ItemType Directory -Path $DownloadDir -Force | Out-Null
    $gitZip = Join-Path $DownloadDir $GitArchive
    $gitLfsZip = Join-Path $DownloadDir $GitLfsArchive
    Download-Verified $GitUrl $gitZip $GitHash
    Download-Verified $GitLfsUrl $gitLfsZip $GitLfsHash

    if (Test-Path $RuntimeDir) { Remove-Item -LiteralPath $RuntimeDir -Recurse -Force }
    New-Item -ItemType Directory -Path $RuntimeDir -Force | Out-Null
    Expand-Archive -LiteralPath $gitZip -DestinationPath $RuntimeDir -Force

    $lfsTemp = Join-Path $DownloadDir "git-lfs"
    if (Test-Path $lfsTemp) { Remove-Item -LiteralPath $lfsTemp -Recurse -Force }
    Expand-Archive -LiteralPath $gitLfsZip -DestinationPath $lfsTemp -Force
    $lfsBinary = Get-ChildItem -LiteralPath $lfsTemp -Recurse -File -Filter "git-lfs.exe" | Select-Object -First 1
    if (-not $lfsBinary) { throw "git-lfs.exe introuvable dans $GitLfsArchive" }
    Copy-Item -LiteralPath $lfsBinary.FullName -Destination (Join-Path $RuntimeDir "cmd\git-lfs.exe") -Force
}

if (-not (Test-Path $gitExe) -or -not (Test-Path $gitLfsExe)) {
    throw "Runtime Git portable incomplet : $RuntimeDir"
}

$env:Path = "$(Join-Path $RuntimeDir 'cmd');$(Join-Path $RuntimeDir 'mingw64\bin');$env:Path"
$gitVersionOutput = & $gitExe --version
$gitLfsVersionOutput = & $gitLfsExe version
Write-Host "Git portable: $gitVersionOutput" -ForegroundColor Green
Write-Host "Git LFS portable: $gitLfsVersionOutput" -ForegroundColor Green
Write-Output $RuntimeDir
