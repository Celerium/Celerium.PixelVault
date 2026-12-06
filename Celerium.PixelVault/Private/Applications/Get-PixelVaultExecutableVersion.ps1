function Get-PixelVaultExecutableVersion {
<#
    .SYNOPSIS
        Runs an application executable & returns its version

    .DESCRIPTION
        The Get-PixelVaultExecutableVersion function runs an application with
        its version argument and reads the version from the output

        It is also used as a health check, it throws when the executable does
        not start, returns a non-zero exit code, or does not report a version

    .PARAMETER Name
        The application the executable belongs to

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER Path
        The full path of the executable

    .EXAMPLE
        Get-PixelVaultExecutableVersion -Name OxiPNG -Path 'C:\Tools\oxipng.exe'

        Returns the version of the OxiPNG executable

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultExecutableVersion.html
#>

    [CmdletBinding()]
    [Alias('Get-PVExecutableVersion')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('FullName', 'Executable')]
        [string]$Path
    )

    process {

        $Definition = (Get-PixelVaultPreset -Section Applications)[$Name]

        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            throw "The [ $Name ] executable was not found at [ $Path ]"
        }

        $PreviousPreference     = $ErrorActionPreference
        $ErrorActionPreference  = 'Continue'
        try {
            $VersionArguments = @($Definition.VersionArguments)
            $Output   = (& $Path @VersionArguments 2>&1 | ForEach-Object { "$_" }) -join [Environment]::NewLine
            $ExitCode = $LASTEXITCODE
        }
        catch {
            throw "The [ $Name ] executable at [ $Path ] could not be started [ $($_.Exception.Message) ]"
        }
        finally {
            $ErrorActionPreference = $PreviousPreference
        }

        if ($ExitCode -ne 0 -or $Output -notmatch $Definition.VersionPattern) {
            throw "Could not read the [ $Name ] version from [ $Path ] exit code [ $ExitCode ] output [ $Output ]"
        }

        [PSCustomObject]@{
            Name        = $Name
            VersionText = $Matches['Version']
            Version     = [version]($Matches['Version'] -replace '-', '.')
            Path        = $Path
        }

    }

}
