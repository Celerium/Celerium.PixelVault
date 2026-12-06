function Get-PixelVaultApplicationRelease {
<#
    .SYNOPSIS
        Gets the latest portable release of an application for this platform

    .DESCRIPTION
        The Get-PixelVaultApplicationRelease function reads the download source
        of an application from the PixelVaultPresets.psd1 data file and returns
        the newest portable 64-bit Windows (x64) build

        GitHub releases are read with the GitHub API. When the GITHUB_TOKEN
        environment variable is set it is sent to avoid API rate limits

    .PARAMETER Name
        The application to look up

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .EXAMPLE
        Get-PixelVaultApplicationRelease -Name OxiPNG

        Returns the version & download URL of the newest OxiPNG build

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationRelease.html
#>

    [CmdletBinding()]
    [Alias('Get-PVApplicationRelease')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name
    )

    process {

        $Definition = (Get-PixelVaultPreset -Section Applications)[$Name]
        $Platform   = Get-PixelVaultPlatform
        $Pattern    = $Definition.Assets[$Platform.Key]

        if (-not $Pattern) {
            throw "There is no portable [ $Name ] build for [ $($Platform.Key) ], the supported platforms are [ $($Definition.Assets.Keys -join ', ') ]"
        }

        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $PreviousProgress   = $ProgressPreference
        $ProgressPreference = 'SilentlyContinue'

        try {

            $Assets = switch ($Definition.ReleaseType) {

                'GitHub' {
                    $Uri        = "https://api.github.com/repos/$($Definition.Repository)/releases/latest"
                    $Headers    = @{ Accept = 'application/vnd.github+json'; 'User-Agent' = 'Celerium.PixelVault' }
                    if ($env:GITHUB_TOKEN) { $Headers['Authorization'] = "Bearer $env:GITHUB_TOKEN" }

                    Write-PixelVaultLog -Message "Reading the latest [ $Name ] release from [ $Uri ]" -Indent
                    $Release = Invoke-RestMethod -Uri $Uri -Headers $Headers -UseBasicParsing -ErrorAction Stop

                    foreach ($Asset in $Release.assets) {
                        [PSCustomObject]@{ Name = $Asset.name; Url = $Asset.browser_download_url }
                    }
                }

                'HtmlIndex' {
                    Write-PixelVaultLog -Message "Reading [ $Name ] downloads from [ $($Definition.Url) ]" -Indent
                    $Page = Invoke-WebRequest -Uri $Definition.Url -UseBasicParsing -Headers @{ 'User-Agent' = 'Celerium.PixelVault' } -ErrorAction Stop

                    foreach ($Link in $Page.Links) {

                        $Href = "$($Link.href)"
                        if (-not $Href -or $Href -match '^(mailto|javascript):') { continue }

                        # Links that are not valid URIs are skipped
                        try {
                            [PSCustomObject]@{
                                Name    = [System.IO.Path]::GetFileName(($Href -split '\?')[0])
                                Url     = ([uri]::new([uri]$Definition.Url, $Href)).AbsoluteUri
                            }
                        }
                        catch { Write-PixelVaultLog -Message "Skipping the link [ $Href ] [ $($_.Exception.Message) ]" -Level Debug }

                    }
                }

                default { throw "The release type [ $($Definition.ReleaseType) ] of [ $Name ] is not supported" }

            }

        }
        finally {
            $ProgressPreference = $PreviousProgress
        }

        $Matched = foreach ($Asset in $Assets) {
            if ($Asset.Name -match $Pattern) {
                [PSCustomObject]@{
                    FileName    = $Asset.Name
                    Url         = $Asset.Url
                    VersionText = $Matches['Version']
                    Version     = [version]($Matches['Version'] -replace '-', '.')
                }
            }
        }

        $Latest = $Matched | Sort-Object -Property Version -Descending | Select-Object -First 1

        if (-not $Latest) {
            throw "No [ $Name ] download for [ $($Platform.Key) ] matched [ $Pattern ]"
        }

        [PSCustomObject]@{
            PSTypeName  = 'PixelVault.ApplicationRelease'
            Name        = $Name
            PlatformKey = $Platform.Key
            VersionText = $Latest.VersionText
            Version     = $Latest.Version
            FileName    = $Latest.FileName
            Url         = $Latest.Url
        }

    }

}
