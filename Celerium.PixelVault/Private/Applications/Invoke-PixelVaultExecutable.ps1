function Invoke-PixelVaultExecutable {
<#
    .SYNOPSIS
        Runs a portable application with arguments

    .DESCRIPTION
        The Invoke-PixelVaultExecutable function runs the working executable of
        an application, as found by Resolve-PixelVaultExecutable, and returns
        its output as strings

        It throws when the application returns an exit code that is not allowed

    .PARAMETER Name
        The application to run

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER ArgumentList
        The arguments to pass to the application

    .PARAMETER AllowExitCode
        Exit codes other than 0 that do not count as a failure

    .EXAMPLE
        Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList '-version'

        Runs ImageMagick & returns its version output

    .EXAMPLE
        Invoke-PixelVaultExecutable -Name OxiPNG -ArgumentList '-o', '4', 'C:\Images\card.png'

        Optimizes a PNG file in place with OxiPNG

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Invoke-PixelVaultExecutable.html
#>

    [CmdletBinding()]
    [Alias('Invoke-PVExecutable')]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name,

        [Parameter(Mandatory = $true, Position = 1)]
        [string[]]$ArgumentList,

        [Parameter(Mandatory = $false)]
        [int[]]$AllowExitCode = @()
    )

    process {

        $Executable = Resolve-PixelVaultExecutable -Name $Name

        Write-PixelVaultLog -Message "Running [ $Name ] [ $($ArgumentList -join ' ') ]" -Level Debug

        $PreviousPreference     = $ErrorActionPreference
        $ErrorActionPreference  = 'Continue'
        try {
            $Output   = @(& $Executable.Path @ArgumentList 2>&1 | ForEach-Object { "$_" })
            $ExitCode = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $PreviousPreference
        }

        if ($ExitCode -ne 0 -and $ExitCode -notin $AllowExitCode) {
            throw "The [ $Name ] command failed with exit code [ $ExitCode ] [ $($Output -join ' ') ]"
        }

        $Output

    }

}
