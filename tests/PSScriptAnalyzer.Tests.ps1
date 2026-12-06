<#
.SYNOPSIS
    Pester tests for PSScriptAnalyzer

.DESCRIPTION
    Runs every PSScriptAnalyzer rule with a Warning or Error severity against
    every PowerShell file of the module (source or build)

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\PSScriptAnalyzer.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the analyzer tests against the source module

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

BeforeDiscovery {

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $FileCases = foreach ($File in (Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1', '*.psd1' -File -Recurse | Sort-Object -Property FullName)) {
        @{ FullName = $File.FullName; Name = $File.Name }
    }

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with PSScriptAnalyzer" {

    It '[ <Name> ] passes every Warning & Error rule' -ForEach $FileCases {

        $AnalyzerParameters = @{
            Path        = $FullName
            Severity    = 'Warning', 'Error'
            # Nouns such as RoundedCorners are plural by design
            ExcludeRule = 'PSUseSingularNouns'
        }
        $Results = @(Invoke-ScriptAnalyzer @AnalyzerParameters)

        ($Results | ForEach-Object { "$($_.RuleName) line $($_.Line): $($_.Message)" }) | Should -BeNullOrEmpty

    }

}
