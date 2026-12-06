function Resolve-PixelVaultExecutable {
<#
    .SYNOPSIS
        Finds the working executable of a portable application

    .DESCRIPTION
        The Resolve-PixelVaultExecutable function returns the executable that
        Celerium.PixelVault uses for an application

        With the default 'Auto' version the latest installed version is used.
        When the latest version fails its health check the previous version is
        used & a warning is written. Set-PixelVaultApplicationVersion pins an
        application to its latest or previous version

        The result is cached for the session, use -NoCache to check again

    .PARAMETER Name
        The application to find

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER Version
        Which version to use, if not defined the pinned version is used

        Acceptable values:
            'Auto', 'Latest', 'Previous'

    .PARAMETER NoCache
        Ignores the cached result & checks the executables again

    .EXAMPLE
        Resolve-PixelVaultExecutable -Name ImageMagick

        Returns the ImageMagick executable that will be used

    .EXAMPLE
        Resolve-PixelVaultExecutable -Name OxiPNG -Version Previous -NoCache

        Returns the previous OxiPNG version if it works

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultExecutable.html
#>

    [CmdletBinding()]
    [Alias('Resolve-PVExecutable')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Auto', 'Latest', 'Previous')]
        [string]$Version,

        [Parameter(Mandatory = $false)]
        [switch]$NoCache
    )

    begin {
        if (-not $script:PixelVaultExecutableCache) { $script:PixelVaultExecutableCache = @{} }
    }

    process {

        # The cache is cleared when an application is installed, updated, or pinned
        $Key = if ($Version) { "$Name|$Version" } else { "$Name|Pinned" }

        if (-not $NoCache -and $script:PixelVaultExecutableCache.ContainsKey($Key)) {
            return $script:PixelVaultExecutableCache[$Key]
        }

        $State  = Get-PixelVaultApplicationState -Name $Name
        $Choice = if ($Version) { $Version } else { $State.Pin }

        $Indexes = switch ($Choice) {
            'Latest'    { @(0) }
            'Previous'  { @(1) }
            default     { @(0, 1) }
        }

        $Candidates = foreach ($Index in $Indexes) {
            if ($State.Versions.Count -gt $Index) {
                $Item = $State.Versions[$Index]
                [PSCustomObject]@{
                    Name        = $Name
                    Role        = if ($Index -eq 0) { 'Latest' } else { 'Previous' }
                    VersionText = $Item.VersionText
                    Path        = $Item.Executable
                    Directory   = $Item.Directory
                }
            }
        }

        $Failures = [System.Collections.Generic.List[string]]::new()

        foreach ($Candidate in @($Candidates)) {

            try {
                $Detected = Get-PixelVaultExecutableVersion -Name $Name -Path $Candidate.Path
                $Candidate.VersionText = $Detected.VersionText

                if ($Failures.Count -gt 0) {
                    Write-PixelVaultLog -Message "Using the [ $($Candidate.Role) ] [ $Name ] [ $($Candidate.VersionText) ] because [ $($Failures -join '; ') ]" -Level Warning
                }

                $script:PixelVaultExecutableCache[$Key] = $Candidate
                return $Candidate
            }
            catch {
                $Failures.Add("$($Candidate.Role) failed: $($_.Exception.Message)")
            }

        }

        if ($Failures.Count -gt 0) {
            throw "No working [ $Name ] version was found [ $($Failures -join '; ') ], run [ Update-PixelVaultApplication -Name $Name -Force ] to reinstall it"
        }

        if ($Choice -ne 'Auto' -and $State.Versions.Count -gt 0) {
            throw "There is no [ $Choice ] version of [ $Name ] installed, run [ Get-PixelVaultApplication -Name $Name ] to see the installed versions"
        }

        throw "The [ $Name ] application is not installed, run [ Install-PixelVaultApplication -Name $Name ] first"

    }

}
