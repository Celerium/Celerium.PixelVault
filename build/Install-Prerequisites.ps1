<#
.SYNOPSIS
    Installs the PowerShell modules needed to build, test, & document Celerium.PixelVault

.DESCRIPTION
    The Install-Prerequisites script installs the latest version of each module
    used by the scripts in the build folder for the current user

        ModuleBuilder                   - builds the combined module
        Pester                          - unit tests
        Microsoft.PowerShell.PlatyPS    - markdown & GitHub Pages documentation
        PSScriptAnalyzer                - code analysis

    The portable image applications (ImageMagick, OxiPNG, Gifsicle) are not
    installed here, they are installed with the module's own
    Install-PixelVaultApplication command

.PARAMETER Modules
    Defines one or more modules to install

.PARAMETER Update
    Updates modules that are already installed to their latest version

.EXAMPLE
    .\Install-Prerequisites.ps1

    Installs any of the prerequisite modules that are missing

.EXAMPLE
    .\Install-Prerequisites.ps1 -Update -Verbose

    Installs missing modules & updates the installed ones to their latest version

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Install-Prerequisites.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-05
#>

#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
    [ValidateNotNullOrEmpty()]
    [string[]]$Modules = @('ModuleBuilder', 'Pester', 'Microsoft.PowerShell.PlatyPS', 'PSScriptAnalyzer'),

    [Parameter(Mandatory = $false)]
    [switch]$Update
)

begin {

    $StartDate = Get-Date
    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Checking the package provider"

    if ($PSVersionTable.PSEdition -eq 'Desktop') {

        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

        if (-not (Get-PackageProvider -ListAvailable -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'NuGet' })) {
            if ($PSCmdlet.ShouldProcess('NuGet', 'Install the package provider')) {
                Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force | Out-Null
            }
        }

    }

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Installing modules"

}

process {

    foreach ($Module in $Modules) {

        $Found = Find-Module -Name $Module -Repository PSGallery -ErrorAction SilentlyContinue
        if (-not $Found) {
            Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $Module ] was not found in the PowerShell Gallery"
            continue
        }

        $Installed = Get-Module -Name $Module -ListAvailable | Sort-Object -Property Version -Descending | Select-Object -First 1

        if (-not $Installed -or ($Update -and $Installed.Version -lt $Found.Version)) {

            if ($PSCmdlet.ShouldProcess($Module, "Install version [ $($Found.Version) ]")) {

                Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Installing [ $Module ] [ $($Found.Version) ]"

                # SkipPublisherCheck lets Pester replace the copy built into Windows PowerShell
                Install-Module -Name $Module -RequiredVersion $Found.Version -Repository PSGallery -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck

            }

        }
        else {
            Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Already installed [ $Module ] [ $($Installed.Version) ]"
        }

    }

}

end {

    $TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
    Write-Verbose "Time to complete [ $([Math]::Round($TimeToComplete.TotalSeconds, 1)) ] seconds"

}
