<#
.SYNOPSIS
    Pester tests for the Celerium.PixelVault module manifest & module files

.DESCRIPTION
    Checks the manifest data, the exported functions & aliases, & that the
    module (source or build) contains no portable applications

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Celerium.PixelVault.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the manifest tests against the source module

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

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $Module         = Get-Module -Name $ModuleName
    $ModuleFiles    = @(Get-ChildItem -LiteralPath $ModulePath -File -Recurse)
    $SourceRoot     = Join-Path -Path $RootPath -ChildPath $ModuleName
    $SourceScripts  = @(Get-ChildItem -Path (Join-Path -Path $SourceRoot -ChildPath 'Private'), (Join-Path -Path $SourceRoot -ChildPath 'Public') -Filter '*.ps1' -File -Recurse)

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] manifest" {

    Context 'Manifest data' {

        It 'RootModule is the psm1 file' {
            $Module.RootModule | Should -Be "$ModuleName.psm1"
        }

        It 'ModuleVersion is at least the tested version' {
            $Module.Version | Should -BeGreaterOrEqual ([version]$Version)
        }

        It 'GUID matches the module identity' {
            $Module.Guid | Should -Be 'c12452b8-dfdd-4f4e-9aea-794ba50d873b'
        }

        It 'Author & CompanyName are set' {
            $Module.Author | Should -Be 'David Schulte'
            $Module.CompanyName | Should -Be 'Celerium'
        }

        It 'Copyright points to the license' {
            $Module.Copyright | Should -Be 'https://github.com/Celerium/Celerium.PixelVault/blob/master/LICENSE'
        }

        It 'Description is set' {
            $Module.Description | Should -Not -BeNullOrEmpty
        }

        It 'Supports Windows PowerShell 5.1 & PowerShell 7+' {
            $Module.PowerShellVersion | Should -Be ([version]'5.1')
            $Module.CompatiblePSEditions | Should -Contain 'Desktop'
            $Module.CompatiblePSEditions | Should -Contain 'Core'
        }

        It 'Has no nested modules' {
            @($Module.NestedModules).Count | Should -Be 0
        }

        It 'Exports every function in Private & Public' {
            $Module.ExportedFunctions.Count | Should -Be $SourceScripts.Count
            foreach ($Script in $SourceScripts) {
                $Module.ExportedFunctions.Keys | Should -Contain $Script.BaseName
            }
        }

        It 'Exports one PV alias for every function' {
            $Module.ExportedAliases.Count | Should -Be $Module.ExportedFunctions.Count
            foreach ($Function in $Module.ExportedFunctions.Values) {
                $Verb, $Noun    = $Function.Name -split '-', 2
                $ExpectedAlias  = "$Verb-PV$($Noun -replace '^PixelVault', '')"
                $Module.ExportedAliases.Keys | Should -Contain $ExpectedAlias -Because "[ $($Function.Name) ] needs the [ $ExpectedAlias ] alias"
            }
        }

        It 'Every function uses the PixelVault noun prefix' {
            foreach ($Name in $Module.ExportedFunctions.Keys) {
                $Name | Should -Match '^[A-Z][a-z]+-PixelVault[A-Za-z]*$'
            }
        }

        It 'Exports no cmdlets or variables' {
            $Module.ExportedCmdlets.Count | Should -Be 0
            $Module.ExportedVariables.Count | Should -Be 0
        }

        It 'Stops on anything other than 64-bit (x64) Windows' {
            $Content = Get-Content -LiteralPath (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1") -Raw
            $Content | Should -Match "throw 'Celerium.PixelVault supports Windows only'"
            $Content | Should -Match 'Celerium\.PixelVault supports 64-bit \(x64\) Windows only'
        }

        It 'Tags are set' {
            $Module.PrivateData.PSData.Tags | Should -Contain 'Celerium'
            $Module.PrivateData.PSData.Tags | Should -Contain 'Windows'
            $Module.PrivateData.PSData.Tags | Should -Not -Contain 'Linux'
            $Module.PrivateData.PSData.Tags | Should -Not -Contain 'MacOS'
            @($Module.PrivateData.PSData.Tags).Count | Should -BeGreaterOrEqual 10
        }

        It 'Project links are set' {
            $Module.LicenseUri | Should -Be 'https://github.com/Celerium/Celerium.PixelVault/blob/master/LICENSE'
            $Module.ProjectUri | Should -Be 'https://github.com/Celerium/Celerium.PixelVault'
            $Module.IconUri | Should -Be 'https://raw.githubusercontent.com/Celerium/Celerium.PixelVault/refs/heads/main/.github/images/PoSHGallery_Celerium.PixelVault.png'
            $Module.ReleaseNotes | Should -Be 'https://github.com/Celerium/Celerium.PixelVault/blob/master/README.md'
        }

        It 'HelpInfoUri is empty' {
            $Module.HelpInfoUri | Should -BeNullOrEmpty
        }

    }

    Context 'Module files' {

        It 'The psd1 & psm1 files exist' {
            $ModulePsd1 | Should -Exist
            Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1" | Should -Exist
        }

        It 'Passes Test-ModuleManifest' {
            { Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop } | Should -Not -Throw
        }

        It 'The Resources folder holds the presets & the rounded corner template' {
            Join-Path -Path (Join-Path -Path $ModulePath -ChildPath 'Resources') -ChildPath 'PixelVaultPresets.psd1' | Should -Exist
            Join-Path -Path (Join-Path -Path $ModulePath -ChildPath 'Resources') -ChildPath 'round_corner.mvg' | Should -Exist
        }

        It 'Contains no portable applications or large files' {
            $Forbidden = @($ModuleFiles | Where-Object { $_.Extension -in @('.exe', '.dll', '.so', '.dylib', '.7z', '.zip') -or $_.Length -gt 1MB })
            $Forbidden.FullName | Should -BeNullOrEmpty
        }

        It 'Only holds PowerShell files & the Resources data files' {
            ($ModuleFiles.Extension | Sort-Object -Unique) | ForEach-Object { $_ | Should -BeIn @('.ps1', '.psd1', '.psm1', '.mvg') }
        }

        It 'A build only holds the psd1, the psm1, & Resources' -Skip:($BuildTarget -ne 'built') {
            (Get-ChildItem -LiteralPath $ModulePath).Name | Sort-Object | Should -Be (@("$ModuleName.psd1", "$ModuleName.psm1", 'Resources') | Sort-Object)
        }

    }

}
