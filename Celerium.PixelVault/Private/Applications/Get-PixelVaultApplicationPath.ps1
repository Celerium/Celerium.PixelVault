function Get-PixelVaultApplicationPath {
<#
    .SYNOPSIS
        Gets the per-user folder where the portable applications are stored

    .DESCRIPTION
        The Get-PixelVaultApplicationPath function returns the folder that holds
        the downloaded portable applications. The folder is in the user profile
        so no admin rights are needed

            %LOCALAPPDATA%\Celerium.PixelVault\Applications

        Set the PIXELVAULT_HOME environment variable to use another folder

    .PARAMETER Name
        The application to return the folder of, if not defined the root
        Applications folder is returned

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .EXAMPLE
        Get-PixelVaultApplicationPath

        Returns the root Applications folder

    .EXAMPLE
        Get-PixelVaultApplicationPath -Name ImageMagick

        Returns the folder that holds the ImageMagick versions

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationPath.html
#>

    [CmdletBinding()]
    [Alias('Get-PVApplicationPath')]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name
    )

    process {

        $BasePath = if ($env:PIXELVAULT_HOME) {
            $env:PIXELVAULT_HOME
        }
        else {
            $LocalAppData = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path -Path $HOME -ChildPath 'AppData\Local' }
            Join-Path -Path $LocalAppData -ChildPath 'Celerium.PixelVault'
        }

        $ApplicationPath = Join-Path -Path $BasePath -ChildPath 'Applications'

        if ($Name) { return (Join-Path -Path $ApplicationPath -ChildPath $Name) }

        return $ApplicationPath

    }

}
