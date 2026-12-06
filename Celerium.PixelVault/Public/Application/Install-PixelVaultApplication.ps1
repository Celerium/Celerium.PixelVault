function Install-PixelVaultApplication {
<#
    .SYNOPSIS
        Downloads the portable applications that Celerium.PixelVault needs

    .DESCRIPTION
        The Install-PixelVaultApplication function downloads the portable
        builds of ImageMagick, OxiPNG, and Gifsicle for this computer. Run it
        once after the module is installed, the image commands do not work
        until the applications are installed

        Applications that are already installed are left as they are, use
        Update-PixelVaultApplication to check for newer versions

        Downloads are stored in a per-user folder that needs no admin rights.
        Gifsicle is optional, it is only used for GIF output

    .PARAMETER Name
        The applications to install, if not defined all applications are
        installed

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER Force
        Downloads & installs the latest version even when one is installed

    .EXAMPLE
        Install-PixelVaultApplication

        Installs every application that is not installed yet

    .EXAMPLE
        Install-PixelVaultApplication -Name ImageMagick, OxiPNG -Verbose

        Installs ImageMagick & OxiPNG & shows the progress

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Application/Install-PixelVaultApplication.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Install-PVApplication')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string[]]$Name = @('ImageMagick', 'OxiPNG', 'Gifsicle'),

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    process {

        foreach ($ApplicationName in $Name) {

            $State = Get-PixelVaultApplicationState -Name $ApplicationName

            if (-not $Force -and $State.Versions.Count -gt 0) {

                $Current = $State.Versions | Select-Object -First 1

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.ApplicationUpdate'
                    Name            = $ApplicationName
                    Status          = 'AlreadyInstalled'
                    Version         = $Current.VersionText
                    PreviousVersion = $null
                    Source          = $Current.Source
                    Path            = $Current.Executable
                    Message         = 'Run Update-PixelVaultApplication to check for a newer version'
                }

                continue

            }

            if ($PSCmdlet.ShouldProcess((Get-PixelVaultApplicationPath -Name $ApplicationName), "Install the portable [ $ApplicationName ]")) {
                # Confirmed once here, so the update does not ask again
                Update-PixelVaultApplication -Name $ApplicationName -Force:$Force -Confirm:$false
            }
            else {
                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.ApplicationUpdate'
                    Name            = $ApplicationName
                    Status          = 'Skipped'
                    Version         = $null
                    PreviousVersion = $null
                    Source          = $null
                    Path            = $null
                    Message         = $null
                }
            }

        }

    }

}
