<#
.SYNOPSIS
    Runs the Pester tests against the source or built module

.DESCRIPTION
    The Invoke-PesterTests script runs every test in the tests folder against
    the source module ({ModuleName}) or a built module
    (build\{ModuleName}\{Version}) and writes an NUnit XML result file to the
    build folder

    Tests tagged 'Online' check the GitHub Pages links & are excluded by
    default. Tests tagged 'Integration' run the portable applications, they are
    skipped when the applications are not installed
    (see Install-PixelVaultApplication)

.PARAMETER ModuleName
    The name of the module to test

.PARAMETER Version
    The version of the module to test

.PARAMETER IncludeTag
    Only runs tests with these tags

.PARAMETER ExcludeTag
    Skips tests with these tags

.PARAMETER BuildTarget
    Which version of the module to test

    Allowed values:
        'built', 'notBuilt'

.PARAMETER Output
    How detailed the Pester output is

    Allowed values:
        'Detailed', 'Diagnostic', 'Minimal', 'None', 'Normal'

.EXAMPLE
    .\Invoke-PesterTests.ps1 -Version 1.0.0

    Runs the tests against the source module

.EXAMPLE
    .\Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget built -ExcludeTag @()

    Runs every test, including the Online tests, against the built module

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-PesterTests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-05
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

    [Parameter(Mandatory = $false)]
    [string[]]$IncludeTag = @(),

    [Parameter(Mandatory = $false)]
    [string[]]$ExcludeTag = @('Online'),

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt',

    [Parameter(Mandatory = $false)]
    [ValidateSet('Detailed', 'Diagnostic', 'Minimal', 'None', 'Normal')]
    [string]$Output = 'Normal'
)

$RootPath = Split-Path -Path $PSScriptRoot -Parent
$TestPath = Join-Path -Path $RootPath -ChildPath 'tests'

$PesterContainer = New-PesterContainer -Path $TestPath -Data @{
    ModuleName  = $ModuleName
    Version     = $Version
    BuildTarget = $BuildTarget
}

$PesterOptions = @{
    Run         = @{ Container = $PesterContainer; PassThru = $true }
    Filter      = @{ Tag = $IncludeTag; ExcludeTag = $ExcludeTag }
    TestResult  = @{
        Enabled         = $true
        OutputFormat    = 'NUnitXml'
        OutputPath      = Join-Path -Path $PSScriptRoot -ChildPath "$($ModuleName)_$($BuildTarget)_Results.xml"
        OutputEncoding  = 'UTF8'
    }
    Should      = @{ ErrorAction = 'Continue' }
    Output      = @{ Verbosity = $Output }
}

$PesterResults = Invoke-Pester -Configuration (New-PesterConfiguration -Hashtable $PesterOptions)

if ($PesterResults.FailedCount -gt 0 -or $PesterResults.Result -ne 'Passed') {
    Write-Error "[ $($PesterResults.FailedCount) ] tests failed"
    exit 1
}
