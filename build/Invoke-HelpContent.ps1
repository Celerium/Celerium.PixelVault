<#
.SYNOPSIS
    Regenerates the Celerium.PixelVault documentation

.DESCRIPTION
    The Invoke-HelpContent script loads build\Update-HelpContent.ps1 and runs it
    to regenerate the GitHub Pages documentation in the docs folder with
    Microsoft.PowerShell.PlatyPS. It runs on Windows, Linux, & macOS

.PARAMETER ModuleName
    The name of the module to document

.PARAMETER GitHubPageUri
    The base URL of the GitHub Pages site

.EXAMPLE
    .\Invoke-HelpContent.ps1 -Verbose

    Regenerates the documentation & shows the progress

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-HelpContent.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2022-11-26
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-05
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Microsoft.PowerShell.PlatyPS'; ModuleVersion = '1.0.0' }

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$GitHubPageUri = 'https://celerium.github.io/Celerium.PixelVault'
)

try {

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Update-HelpContent.ps1')

    $Parameters = @{
        ModuleName      = $ModuleName
        HelpDocsPath    = Join-Path -Path $RootPath -ChildPath 'docs'
        CsvFilePath     = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'functions.csv'
        GitHubPageUri   = $GitHubPageUri
    }

    Update-HelpContent @Parameters

}
catch {
    Write-Error $_
    exit 1
}
