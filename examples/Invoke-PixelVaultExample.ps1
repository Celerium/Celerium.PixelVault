<#
.SYNOPSIS
    Converts the example images with Celerium.PixelVault

.DESCRIPTION
    The Invoke-PixelVaultExample script shows the basic Celerium.PixelVault
    workflow on the images in examples\Images\Original:

        1. Downloads the portable applications if they are not installed
        2. Shows the aspect ratios of the example images
        3. Shows the size presets of the chosen display
        4. Converts every image to each chosen size

    The results are written to examples\Images\Original\converted. The original
    images are never changed

.PARAMETER Path
    The folder of images to convert

.PARAMETER Display
    The display profile to convert for

.PARAMETER Size
    The size presets to convert to

.EXAMPLE
    .\Invoke-PixelVaultExample.ps1

    Converts the example images to every size of the Nexus 7 (2013)

.EXAMPLE
    .\Invoke-PixelVaultExample.ps1 -Display Card -Size Medium -Verbose

    Converts the example images to the Medium archival card canvas

.LINK
    https://celerium.github.io/Celerium.PixelVault/
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$Path = (Join-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath 'Images') -ChildPath 'Original'),

    [Parameter(Mandatory = $false)]
    [string]$Display = 'Nexus7-2013',

    [Parameter(Mandatory = $false)]
    [string[]]$Size = @('Small', 'Medium', 'Large', 'ExtraLarge')
)

Import-Module -Name (Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Celerium.PixelVault') -ChildPath 'Celerium.PixelVault.psd1') -Force

# 1. Applications are downloaded once per user
Install-PixelVaultApplication | Format-Table -Property Name, Status, Version, Source -AutoSize

# 2. What sizes & aspect ratios are in the folder
Get-PixelVaultAspectRatio -Path $Path -Summary | Format-Table -Property Count, AspectRatioCommon, Width, Height, NearestStandard, Animated -AutoSize

# 3. What each size gives on the chosen display
Get-PixelVaultSizePreset -Display $Display | Format-Table -Property Size, CanvasWidth, CanvasHeight, CardWidth, CardHeight, ApproximateDpi -AutoSize

# 4. Convert to every chosen size
foreach ($Preset in $Size) {
    $Results = Invoke-PixelVaultTransform -Path $Path -Display $Display -Size $Preset
    $Results | Group-Object -Property Status | Format-Table -Property Name, Count -AutoSize
}
