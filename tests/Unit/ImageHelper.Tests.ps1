<#
.SYNOPSIS
    Unit tests for the image helper functions

.DESCRIPTION
    Tests the output format, output path, workspace, & log helpers, and checks
    that the image commands refuse to run before the portable applications are
    installed. No portable application is needed

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Unit\ImageHelper.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the image helper tests against the source module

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
    $PreviousHome = $env:PIXELVAULT_HOME
}

AfterAll {
    $env:PIXELVAULT_HOME = $PreviousHome
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] image helpers" {

    Context 'Get-PixelVaultOutputFormat' {

        It 'Writes stills as PNG by default' {
            $Format = Get-PixelVaultOutputFormat -IsAnimated $false
            $Format.Extension | Should -Be '.png'
            $Format.Prefix | Should -Be 'PNG:'
        }

        It 'Writes animations as lossless WebP by default' {
            $Format = Get-PixelVaultOutputFormat -IsAnimated $true
            $Format.Extension | Should -Be '.webp'
            $Format.EncoderArguments | Should -Contain 'webp:lossless=true'
            $Format.EncoderArguments | Should -Contain 'webp:exact=true'
        }

        It 'Writes optimized GIF animations' {
            $Format = Get-PixelVaultOutputFormat -IsAnimated $true -AnimationFormat GIF
            $Format.Extension | Should -Be '.gif'
            $Format.EncoderArguments | Should -Be @('-layers', 'Optimize')
        }

        It 'Writes stills as WebP when asked' {
            (Get-PixelVaultOutputFormat -IsAnimated $false -StillFormat WebP).Extension | Should -Be '.webp'
        }

    }

    Context 'Resolve-PixelVaultOutputFile' {

        BeforeAll {
            $Source = Join-Path -Path $TestDrive -ChildPath 'card.png'
            Set-Content -LiteralPath $Source -Value 'x'
        }

        It 'Uses a converted folder next to the source by default' {
            Resolve-PixelVaultOutputFile -SourcePath $Source -Extension '.webp' | Should -Be ([System.IO.Path]::GetFullPath((Join-Path -Path (Join-Path -Path $TestDrive -ChildPath 'converted') -ChildPath 'card.webp')))
        }

        It 'Uses the given output folder' {
            Resolve-PixelVaultOutputFile -SourcePath $Source -OutputPath (Join-Path -Path $TestDrive -ChildPath 'out') -Extension '.png' | Should -BeLike '*out*card.png'
        }

        It 'Refuses to overwrite the source image' {
            { Resolve-PixelVaultOutputFile -SourcePath $Source -OutputPath $TestDrive -Extension '.png' } | Should -Throw '*overwrite the source*'
        }

        It 'Allows overwriting a working copy with -Force' {
            Resolve-PixelVaultOutputFile -SourcePath $Source -OutputPath $TestDrive -Extension '.png' -Force | Should -Be ([System.IO.Path]::GetFullPath($Source))
        }

    }

    Context 'New-PixelVaultWorkspace' {

        It 'Copies the source to a temporary folder with a plain name & leaves the source alone' {
            $Source = Join-Path -Path $TestDrive -ChildPath 'Pokémon [card] #1.PNG'
            Set-Content -LiteralPath $Source -Value 'original'

            $Workspace = New-PixelVaultWorkspace -SourcePath $Source
            try {
                Split-Path -Path $Workspace.InputPath -Leaf | Should -Be 'input.png'
                Get-Content -LiteralPath $Workspace.InputPath | Should -Be 'original'
                Get-Content -LiteralPath $Source | Should -Be 'original'
            }
            finally {
                Remove-Item -LiteralPath $Workspace.Path -Recurse -Force
            }
        }

    }

    Context 'Write-PixelVaultLog' {

        It 'Writes a timestamped verbose message' {
            $Message = Write-PixelVaultLog -Message 'Processing [ card.png ]' -Verbose 4>&1
            "$Message" | Should -Match '^ - \d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} - Processing \[ card\.png \]$'
        }

        It 'Indents a message' {
            "$(Write-PixelVaultLog -Message 'Step' -Indent -Verbose 4>&1)" | Should -BeLike ' -       - *'
        }

    }

    Context 'Applications must be installed first' {

        BeforeAll {
            $env:PIXELVAULT_HOME = Join-Path -Path $TestDrive -ChildPath 'empty-home'
            InModuleScope -ModuleName $ModuleName { $script:PixelVaultExecutableCache = @{} }

            $Images = Join-Path -Path $TestDrive -ChildPath 'images'
            New-Item -Path $Images -ItemType Directory -Force | Out-Null
            Set-Content -LiteralPath (Join-Path -Path $Images -ChildPath 'card.png') -Value 'x'
        }

        It 'Invoke-PixelVaultTransform throws with the install command' {
            { Invoke-PixelVaultTransform -Path $Images } | Should -Throw '*Install-PixelVaultApplication*'
        }

        It 'Get-PixelVaultAspectRatio writes an error with the install command' {
            { Get-PixelVaultAspectRatio -Path $Images -ErrorAction Stop } | Should -Throw '*Install-PixelVaultApplication*'
        }

        It 'Invoke-PixelVaultTransform warns when a folder has no images' {
            $Empty = Join-Path -Path $TestDrive -ChildPath 'no-images'
            New-Item -Path $Empty -ItemType Directory -Force | Out-Null
            Invoke-PixelVaultTransform -Path $Empty -WarningVariable Warnings -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            "$Warnings" | Should -BeLike '*No images*'
        }

    }

}
