<#
.SYNOPSIS
    Unit tests for the presets data file & the preset functions

.DESCRIPTION
    Tests Get-PixelVaultPreset, Get-PixelVaultDisplayProfile, &
    Get-PixelVaultSizePreset, including the size table & the Nexus 7 (2013)
    display profile

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Unit\Preset.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the preset tests against the source module

.LINK
    https://github.com/Celerium/Celerium.PixelVault
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    . (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] presets" {

    Context 'Get-PixelVaultPreset' {

        It 'Loads every section of the data file' {
            $Presets = Get-PixelVaultPreset -Force
            $Presets.DefaultDisplay | Should -Be 'Nexus7-2013'
            $Presets.DefaultSize | Should -Be 'Medium'
            @($Presets.SizePresets).Count | Should -Be 4
            $Presets.Applications.Keys | Sort-Object | Should -Be @('Gifsicle', 'ImageMagick', 'OxiPNG')
        }

        It 'Returns one section' {
            (Get-PixelVaultPreset -Section SizePresets).Name | Should -Be @('Small', 'Medium', 'Large', 'ExtraLarge')
        }

        It 'Uses the file in PIXELVAULT_PRESET_PATH' {
            $Custom = Join-Path -Path $TestDrive -ChildPath 'Custom.psd1'
            $Source = Join-Path -Path (Join-Path -Path $ModulePath -ChildPath 'Resources') -ChildPath 'PixelVaultPresets.psd1'
            (Get-Content -LiteralPath $Source -Raw).Replace("DefaultSize         = 'Medium'", "DefaultSize         = 'Large'") | Set-Content -LiteralPath $Custom

            $Previous = $env:PIXELVAULT_PRESET_PATH
            try {
                $env:PIXELVAULT_PRESET_PATH = $Custom
                (Get-PixelVaultPreset -Force).DefaultSize | Should -Be 'Large'
            }
            finally {
                $env:PIXELVAULT_PRESET_PATH = $Previous
                Get-PixelVaultPreset -Force | Out-Null
            }
        }

    }

    Context 'Get-PixelVaultDisplayProfile' {

        It 'Has the Nexus 7 (2013) specs' {
            $Display = Get-PixelVaultDisplayProfile -Name 'Nexus7-2013'
            $Display.Width | Should -Be 1200
            $Display.Height | Should -Be 1920
            $Display.Ppi | Should -Be 323
            $Display.DiagonalInch | Should -Be 7.0
            $Display.AspectRatio | Should -Be '16:10'
        }

        It 'Works out the Card profile width from the card type' {
            (Get-PixelVaultDisplayProfile -Name Card).Width | Should -Be 1512
            (Get-PixelVaultDisplayProfile -Name Card -CardType YuGiOh).Width | Should -Be 1449
        }

        It 'Swaps the width & height for landscape' {
            $Display = Get-PixelVaultDisplayProfile -Name 'Nexus7-2013' -Orientation Landscape
            $Display.Width | Should -Be 1920
            $Display.Height | Should -Be 1200
        }

        It 'Supports wildcards' {
            @(Get-PixelVaultDisplayProfile -Name '*HD').Name | Sort-Object | Should -Be @('FHD', 'QHD', 'UHD')
        }

        It 'Writes an error for an unknown profile' {
            { Get-PixelVaultDisplayProfile -Name 'NoSuchDevice' -ErrorAction Stop } | Should -Throw '*NoSuchDevice*'
        }

    }

    Context 'Get-PixelVaultSizePreset' {

        It 'Gives the <Size> Nexus7-2013 canvas <CanvasWidth>x<CanvasHeight> & card <CardWidth>x<CardHeight>' -ForEach @(
            @{ Size = 'Small';      CanvasWidth = 300;  CanvasHeight = 480;  CardWidth = 276;  CardHeight = 385 }
            @{ Size = 'Medium';     CanvasWidth = 600;  CanvasHeight = 960;  CardWidth = 552;  CardHeight = 771 }
            @{ Size = 'Large';      CanvasWidth = 900;  CanvasHeight = 1440; CardWidth = 828;  CardHeight = 1156 }
            @{ Size = 'ExtraLarge'; CanvasWidth = 1200; CanvasHeight = 1920; CardWidth = 1104; CardHeight = 1542 }
        ) {
            $Preset = Get-PixelVaultSizePreset -Size $Size
            $Preset.Display | Should -Be 'Nexus7-2013'
            $Preset.CanvasWidth | Should -Be $CanvasWidth
            $Preset.CanvasHeight | Should -Be $CanvasHeight
            $Preset.CardWidth | Should -Be $CardWidth
            $Preset.CardHeight | Should -Be $CardHeight
        }

        It 'Gives the <Size> Card canvas <CanvasWidth>x<CanvasHeight> at about <Dpi> DPI' -ForEach @(
            @{ Size = 'Small';      CanvasWidth = 378;  CanvasHeight = 528;  Dpi = 152 }
            @{ Size = 'Medium';     CanvasWidth = 756;  CanvasHeight = 1056; Dpi = 305 }
            @{ Size = 'Large';      CanvasWidth = 1134; CanvasHeight = 1584; Dpi = 457 }
            @{ Size = 'ExtraLarge'; CanvasWidth = 1512; CanvasHeight = 2112; Dpi = 610 }
        ) {
            $Preset = Get-PixelVaultSizePreset -Display Card -Size $Size
            $Preset.CanvasWidth | Should -Be $CanvasWidth
            $Preset.CanvasHeight | Should -Be $CanvasHeight
            $Preset.CardWidth | Should -Be $CanvasWidth
            $Preset.ApproximateDpi | Should -Be $Dpi
        }

        It 'Returns every preset when no size is given' {
            @(Get-PixelVaultSizePreset).Count | Should -Be 4
        }

        It 'Uses -MarginPercent instead of the profile margin' {
            $Preset = Get-PixelVaultSizePreset -Size Medium -MarginPercent 0
            $Preset.FitWidth | Should -Be $Preset.CanvasWidth
            $Preset.FitHeight | Should -Be $Preset.CanvasHeight
        }

        It 'Names the output folder after the display & size' {
            (Get-PixelVaultSizePreset -Size Large -Display Card).FolderName | Should -Be 'Card-Large'
        }

        It 'Throws for an unknown size' {
            { Get-PixelVaultSizePreset -Size Huge } | Should -Throw '*Huge*'
        }

    }

}
