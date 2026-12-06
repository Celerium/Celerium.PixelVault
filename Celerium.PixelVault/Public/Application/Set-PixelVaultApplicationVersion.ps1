function Set-PixelVaultApplicationVersion {
<#
    .SYNOPSIS
        Chooses which installed version of an application is used

    .DESCRIPTION
        The Set-PixelVaultApplicationVersion function pins an application to
        its latest or its previous installed version

        Use it to fall back to the previous version when the latest version has
        an issue. The default, 'Auto', uses the latest version & falls back to
        the previous version automatically when the latest version does not
        start

        The chosen version is checked before it is saved

    .PARAMETER Name
        The application to pin

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER Version
        The version to use

        Acceptable values:
            'Auto', 'Latest', 'Previous'

    .EXAMPLE
        Set-PixelVaultApplicationVersion -Name ImageMagick -Version Previous

        Uses the previous ImageMagick version until it is set back to Auto

    .EXAMPLE
        Set-PixelVaultApplicationVersion -Name ImageMagick -Version Auto

        Uses the latest ImageMagick version again

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Application/Set-PixelVaultApplicationVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Set-PVApplicationVersion')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateSet('Auto', 'Latest', 'Previous')]
        [string]$Version
    )

    process {

        $State = Get-PixelVaultApplicationState -Name $Name

        if ($Version -ne 'Auto') {
            # Throws when the chosen version is not installed or does not work
            $Target = Resolve-PixelVaultExecutable -Name $Name -Version $Version -NoCache
            Write-PixelVaultLog -Message "[ $Name ] [ $Version ] is [ $($Target.VersionText) ] at [ $($Target.Path) ]"
        }

        if ($PSCmdlet.ShouldProcess($Name, "Use the [ $Version ] version")) {

            New-Item -Path $State.Path -ItemType Directory -Force | Out-Null
            [PSCustomObject]@{ Pin = $Version } |
                ConvertTo-Json | Set-Content -LiteralPath $State.StateFile -Encoding UTF8

            if ($script:PixelVaultExecutableCache) { $script:PixelVaultExecutableCache.Clear() }

        }

        Get-PixelVaultApplication -Name $Name

    }

}
