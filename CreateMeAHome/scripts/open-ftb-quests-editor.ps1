# open-ftb-quests-editor.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\open-ftb-quests-editor.ps1
#   powershell -ExecutionPolicy Bypass -File .\open-ftb-quests-editor.ps1 -NoOpen
#
# Ouvre l'editeur statique FTB Quests et rappelle le dossier de quetes a selectionner.

param(
    [string]$PackDir = ".",
    [string]$EditorDir = "..\ftb-quests-editor-main",
    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = if ($PackDir -eq ".") {
    $PSScriptRoot
}
else {
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($PackDir)
}
$EditorDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath((Join-Path $PSScriptRoot $EditorDir))
$EditorPath = Join-Path $EditorDir "index.html"
$QuestsDir = Join-Path $PackDir "config\ftbquests\quests"

if (-not (Test-Path -LiteralPath $EditorPath)) {
    throw "Editeur introuvable: $EditorPath"
}

if (-not (Test-Path -LiteralPath $QuestsDir)) {
    throw "Dossier FTB Quests introuvable: $QuestsDir"
}

Write-Host "Editeur FTB Quests: $EditorPath" -ForegroundColor Cyan
Write-Host "Dans Chrome, cliquez sur 'Ouvrir le dossier' puis selectionnez:" -ForegroundColor Cyan
Write-Host $QuestsDir -ForegroundColor Green

if (-not $NoOpen) {
    Start-Process -FilePath $EditorPath
}
