function Get-PixelVaultApplicationState {
<#
    .SYNOPSIS
        Gets the installed versions & settings of a portable application

    .DESCRIPTION
        The Get-PixelVaultApplicationState function reads the per-user folder of
        a portable application and returns its installed versions, newest
        first, along with its pinned version

        Each version folder holds a PixelVaultVersion.json file written when it
        was installed. Folders without that file are ignored

    .PARAMETER Name
        The application to read

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .EXAMPLE
        Get-PixelVaultApplicationState -Name ImageMagick

        Returns the installed ImageMagick versions & settings

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationState.html
#>

    [CmdletBinding()]
    [Alias('Get-PVApplicationState')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string]$Name
    )

    process {

        $ApplicationDir = Get-PixelVaultApplicationPath -Name $Name
        $StateFile      = Join-Path -Path $ApplicationDir -ChildPath 'PixelVaultApplication.json'

        $Pin = 'Auto'

        if (Test-Path -LiteralPath $StateFile -PathType Leaf) {
            try {
                $Saved = Get-Content -LiteralPath $StateFile -Raw | ConvertFrom-Json
                if ($Saved.Pin -in @('Auto', 'Latest', 'Previous')) { $Pin = $Saved.Pin }
            }
            catch { Write-PixelVaultLog -Message "Could not read [ $StateFile ] [ $($_.Exception.Message) ]" -Level Warning }
        }

        $Versions = [System.Collections.Generic.List[object]]::new()

        if (Test-Path -LiteralPath $ApplicationDir -PathType Container) {

            $VersionDirectories = @(Get-ChildItem -LiteralPath $ApplicationDir -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '.*' })

            foreach ($Directory in $VersionDirectories) {

                $ManifestPath = Join-Path -Path $Directory.FullName -ChildPath 'PixelVaultVersion.json'
                if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) { continue }

                try {
                    $Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json

                    $Versions.Add([PSCustomObject]@{
                        VersionText = $Manifest.VersionText
                        Version     = [version]($Manifest.VersionText -replace '-', '.')
                        Directory   = $Directory.FullName
                        Executable  = Join-Path -Path $Directory.FullName -ChildPath $Manifest.Executable
                        Source      = $Manifest.Source
                        InstalledOn = $Manifest.InstalledOn
                    })
                }
                catch { Write-PixelVaultLog -Message "Skipping [ $($Directory.FullName) ] [ $($_.Exception.Message) ]" -Level Debug }

            }

        }

        [PSCustomObject]@{
            PSTypeName  = 'PixelVault.ApplicationState'
            Name        = $Name
            Path        = $ApplicationDir
            StateFile   = $StateFile
            Pin         = $Pin
            Versions    = @($Versions | Sort-Object -Property Version -Descending)
        }

    }

}
