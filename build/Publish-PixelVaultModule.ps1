<#
.SYNOPSIS
    Packages a built module as a zip & optionally publishes it to the PowerShell Gallery

.DESCRIPTION
    The Publish-PixelVaultModule script checks a built module
    (build\{ModuleName}\{Version}) and creates build\{ModuleName}-{Version}.zip
    for offline installs & GitHub releases

    With -Publish it also publishes the build to the PowerShell Gallery.
    Publishing is a manual step, the API key is read from -NuGetApiKey or the
    PSGALLERY_API_KEY environment variable and is never written to the output

.PARAMETER ModuleName
    The name of the module

.PARAMETER Version
    The built version to package

.PARAMETER Publish
    Also publishes the module to the PowerShell Gallery

.PARAMETER NuGetApiKey
    The PowerShell Gallery API key, if not defined the PSGALLERY_API_KEY
    environment variable is used

.EXAMPLE
    .\Publish-PixelVaultModule.ps1 -Version 1.0.0

    Creates build\Celerium.PixelVault-1.0.0.zip

.EXAMPLE
    .\Publish-PixelVaultModule.ps1 -Version 1.0.0 -Publish -WhatIf

    Shows what would be published to the PowerShell Gallery

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Publish-PixelVaultModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-05
#>

#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [switch]$Publish,

    [Parameter(Mandatory = $false)]
    [string]$NuGetApiKey
)

try {

    $ModulePath = Join-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath $ModuleName) -ChildPath $Version
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
    $ZipPath    = Join-Path -Path $PSScriptRoot -ChildPath "$ModuleName-$Version.zip"

    $Manifest = Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop
    if ($Manifest.Version -ne [version]$Version) {
        throw "The built manifest version [ $($Manifest.Version) ] does not match [ $Version ]"
    }

    $Forbidden = @(Get-ChildItem -LiteralPath $ModulePath -File -Recurse | Where-Object { $_.Extension -in @('.exe', '.dll', '.so', '.dylib') -or $_.Length -gt 1MB })
    if ($Forbidden) { throw "The build must not include portable applications [ $($Forbidden.FullName -join ', ') ]" }

    if ($PSCmdlet.ShouldProcess($ZipPath, "Create the release archive of [ $ModuleName ] [ $Version ]")) {
        if (Test-Path -LiteralPath $ZipPath) { Remove-Item -LiteralPath $ZipPath -Force }
        Compress-Archive -Path (Join-Path -Path $ModulePath -ChildPath '*') -DestinationPath $ZipPath
        Write-Verbose "Created [ $ZipPath ]"
    }

    if ($Publish) {

        $ApiKey = if ($NuGetApiKey) { $NuGetApiKey } else { $env:PSGALLERY_API_KEY }
        if (-not $ApiKey) { throw 'A PowerShell Gallery API key is required, use -NuGetApiKey or the PSGALLERY_API_KEY environment variable' }

        if ($PSCmdlet.ShouldProcess('PSGallery', "Publish [ $ModuleName ] [ $Version ]")) {
            Publish-Module -Path $ModulePath -NuGetApiKey $ApiKey -Repository PSGallery -ErrorAction Stop
        }

    }

    Get-Item -LiteralPath $ZipPath -ErrorAction SilentlyContinue

}
catch {
    Write-Error $_
    exit 1
}
