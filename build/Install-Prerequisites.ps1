<#
.SYNOPSIS
    Installs the PowerShell modules needed to build, test, & document Celerium.PixelVault

.DESCRIPTION
    The Install-Prerequisites script makes sure the latest version of each
    module used by the scripts in the build folder is installed for the current
    user. A module that is missing, or older than the latest version in the
    PowerShell Gallery, is installed. This matters on build agents that ship an
    older copy, such as the Pester 5 on GitHub's Windows runners, because the
    test scripts require Pester 6

        ModuleBuilder                   - builds the combined module
        Pester                          - unit tests
        Microsoft.PowerShell.PlatyPS    - markdown & GitHub Pages documentation
        PSScriptAnalyzer                - code analysis

    The portable image applications (ImageMagick, OxiPNG, Gifsicle) are not
    installed here, they are installed with the module's own
    Install-PixelVaultApplication command

.PARAMETER Modules
    Defines one or more modules to install

.EXAMPLE
    .\Install-Prerequisites.ps1

    Installs the latest version of any prerequisite module that is missing or
    out of date

.EXAMPLE
    .\Install-Prerequisites.ps1 -Modules Pester -Verbose

    Installs the latest Pester if it is missing or out of date & shows the progress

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
    [string[]]$Modules = @('ModuleBuilder', 'Pester', 'Microsoft.PowerShell.PlatyPS', 'PSScriptAnalyzer', 'Microsoft.PowerShell.PSResourceGet')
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

        # Missing or older than the latest version, AGENTS.md requires the latest version of each module
        if (-not $Installed -or $Installed.Version -lt $Found.Version) {

            if ($PSCmdlet.ShouldProcess($Module, "Install version [ $($Found.Version) ]")) {

                Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Installing [ $Module ] [ $($Found.Version) ]"

                # SkipPublisherCheck lets Pester replace the copy built into Windows PowerShell
                Install-Module -Name $Module -RequiredVersion $Found.Version -Repository PSGallery -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck -ErrorAction Stop

                # Fail here, not later in a script that requires the module
                $Available = Get-Module -Name $Module -ListAvailable | Sort-Object -Property Version -Descending | Select-Object -First 1
                if (-not $Available -or $Available.Version -lt $Found.Version) {
                    throw "[ $Module ] [ $($Found.Version) ] was installed but is not available, the newest available version is [ $($Available.Version) ]"
                }

            }

        }
        else {
            Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - The latest version is installed [ $Module ] [ $($Installed.Version) ]"
        }

    }

}

end {

    $TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
    Write-Verbose "Time to complete [ $([Math]::Round($TimeToComplete.TotalSeconds, 1)) ] seconds"

}
