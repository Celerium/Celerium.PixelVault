<#
.SYNOPSIS
    Builds the Celerium.PixelVault module for release

.DESCRIPTION
    The Invoke-ModuleBuild script combines every function in the Private &
    Public folders into one psm1 file with ModuleBuilder and writes the build to
    build\{ModuleName}\{Version}

    The Windows-only platform check of the development loader is placed at
    the top of the combined psm1

    A build contains only:
        {ModuleName}.psd1
        {ModuleName}.psm1
        Resources\         (copied from {ModuleName}\Resources)

    Portable applications are never part of a build. The script fails when the
    build holds an executable, a library, or a file larger than 1 MB

.PARAMETER ModuleName
    The name of the module to build

.PARAMETER Version
    The module version, a valid System.Version such as 1.2.3

.PARAMETER UnversionedOutputDirectory
    Writes the build to build\{ModuleName} without a version folder

.EXAMPLE
    .\Invoke-ModuleBuild.ps1 -Version 1.0.0

    Builds the module into build\Celerium.PixelVault\1.0.0

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-ModuleBuild.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-05
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'ModuleBuilder'; ModuleVersion = '3.1.0' }

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [switch]$UnversionedOutputDirectory
)

$StartDate = Get-Date

try {

    $RootPath           = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath         = Join-Path -Path $RootPath -ChildPath $ModuleName
    $SourcePath         = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
    $OutputDirectory    = $PSScriptRoot
    $BuildPath          = if ($UnversionedOutputDirectory) { Join-Path -Path $OutputDirectory -ChildPath $ModuleName } else { Join-Path -Path (Join-Path -Path $OutputDirectory -ChildPath $ModuleName) -ChildPath $Version }

    if (-not $PSCmdlet.ShouldProcess($BuildPath, "Build [ $ModuleName ] [ $Version ]")) { return }

    if (Test-Path -LiteralPath $BuildPath) {
        Remove-Item -LiteralPath $BuildPath -Recurse -Force
    }

    # The platform check of the development loader is placed at the top of the combined psm1
    $LoaderContent  = Get-Content -LiteralPath (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1") -Raw
    $PlatformCheck  = [regex]::Match($LoaderContent, '(?s)#Region\s+\[ Platform check \].*?#EndRegion\s+\[ Platform check \]').Value
    if (-not $PlatformCheck) { throw "The platform check region was not found in [ $ModuleName.psm1 ]" }

    # Every function is exported, the filters are applied recursively by ModuleBuilder
    $BuildParameters = @{
        Prefix                      = $PlatformCheck
        SourcePath                  = $SourcePath
        OutputDirectory             = $OutputDirectory
        Version                     = $Version
        PublicFilter                = @('Private/*.ps1', 'Public/*.ps1')
        CopyPaths                   = @('Resources')
        UnversionedOutputDirectory  = $UnversionedOutputDirectory
    }

    Build-Module @BuildParameters

    #Region     [ Verify the build ]

    $AllowedRoot = @("$ModuleName.psd1", "$ModuleName.psm1", 'Resources')
    $Unexpected  = @(Get-ChildItem -LiteralPath $BuildPath | Where-Object { $_.Name -notin $AllowedRoot })
    if ($Unexpected) {
        throw "The build has unexpected items [ $($Unexpected.Name -join ', ') ]"
    }

    $Forbidden = @(
        Get-ChildItem -LiteralPath $BuildPath -File -Recurse |
            Where-Object { $_.Extension -in @('.exe', '.dll', '.so', '.dylib', '.7z', '.zip') -or $_.Length -gt 1MB }
    )
    if ($Forbidden) {
        throw "The build must not include portable applications [ $($Forbidden.FullName -join ', ') ]"
    }

    Test-ModuleManifest -Path (Join-Path -Path $BuildPath -ChildPath "$ModuleName.psd1") -ErrorAction Stop | Out-Null

    Write-Verbose "Built [ $ModuleName ] [ $Version ] at [ $BuildPath ]"

    #EndRegion  [ Verify the build ]

}
catch {
    Write-Error $_
    exit 1
}

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose "Time to complete [ $([Math]::Round($TimeToComplete.TotalSeconds, 1)) ] seconds"
