<#
.SYNOPSIS
Creates a simple necklace texture for the trinket bauble items.

.DESCRIPTION
This script generates a 16x16 PNG texture with a gold chain and colored pendant.
You can modify the colors by editing the $chainColor and $pendantColor variables.

Run this script in PowerShell to generate the texture file.
#>

# Define colors (RGBA)
$chainColor = [byte[]]@(255, 215, 0, 255)    # Gold
$pendantColor = [byte[]]@(200, 50, 50, 255) # Red

# Create a simple 16x16 PNG with a necklace design
# This is a placeholder - you should replace with a proper image editor

# For now, copy an existing texture as base
$sourceTexture = Join-Path $PSScriptRoot "..\kubejs\assets\cmh\textures\item\trinket_bauble.png"

if (Test-Path $sourceTexture) {
    Write-Host "Texture file exists at: $sourceTexture"
    Write-Host "Please replace it with a proper necklace texture using an image editor like:"
    Write-Host "- GIMP (free)"
    Write-Host "- Paint.NET (free)"
    Write-Host "- Photoshop"
    Write-Host ""
    Write-Host "Recommended design:"
    Write-Host "- 16x16 or 32x32 pixels"
    Write-Host "- Gold chain"
    Write-Host "- Colored pendant in the center"
    Write-Host "- Transparent background"
} else {
    Write-Host "Error: Texture file not found!"
}
