<#
.SYNOPSIS
    Shared setup for the Celerium.PixelVault Pester tests

.DESCRIPTION
    The Initialize-PixelVaultTest script is dot-sourced by every test file. It
    works out the repository root & the path of the module under test (the
    source folder or a build), removes any loaded copy, and imports it

    It sets these variables in the caller's scope:
        $RootPath       - the repository root
        $ModulePath     - the folder of the module under test
        $ModulePsd1     - the manifest of the module under test
        $ExamplePath    - examples\Images\Original

.PARAMETER ModuleName
    The name of the module to import

.PARAMETER Version
    The version of the module to import

.PARAMETER BuildTarget
    Which version of the module to import

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    . (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Imports the module under test

.LINK
    https://github.com/Celerium/Celerium.PixelVault
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$ModuleName,

    [Parameter(Mandatory = $true)]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget
)

$RootPath = $PSScriptRoot
while ($RootPath -and -not (Test-Path -LiteralPath (Join-Path -Path $RootPath -ChildPath 'AGENTS.md'))) {
    $RootPath = Split-Path -Path $RootPath -Parent
}
if (-not $RootPath) { throw 'The repository root was not found' }

$ModulePath = switch ($BuildTarget) {
    'built'     { Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
    'notBuilt'  { Join-Path -Path $RootPath -ChildPath $ModuleName }
}

$ModulePsd1     = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
$ExamplePath    = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'examples') -ChildPath 'Images') -ChildPath 'Original'

if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop
