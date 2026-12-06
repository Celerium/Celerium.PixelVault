function Get-PixelVaultPreset {
<#
    .SYNOPSIS
        Gets the Celerium.PixelVault presets data file

    .DESCRIPTION
        The Get-PixelVaultPreset function loads the PixelVaultPresets.psd1 data
        file from the module Resources folder and returns it, or one section of
        it, as a hashtable

        The file holds the size presets, display profiles, card types, and the
        portable application sources. It is cached for the session, use -Force
        to read it again

        Set the PIXELVAULT_PRESET_PATH environment variable to the path of your
        own copy of the file to use it instead of the copy in the module

    .PARAMETER Section
        The section of the data file to return, if not defined the whole file
        is returned

        Acceptable values:
            'All', 'CardTypes', 'SizePresets', 'Displays',
            'StandardRatios', 'Applications'

    .PARAMETER Force
        Reads the data file again instead of using the cached copy

    .EXAMPLE
        Get-PixelVaultPreset -Section Displays

        Returns the display profiles

    .EXAMPLE
        Get-PixelVaultPreset -Force

        Reads the data file again & returns all of it

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPreset.html
#>

    [CmdletBinding()]
    [Alias('Get-PVPreset')]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateSet('All', 'CardTypes', 'SizePresets', 'Displays', 'StandardRatios', 'Applications')]
        [string]$Section = 'All',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    process {

        if ($Force -or -not $script:PixelVaultPresetCache) {

            $PresetPath = if ($env:PIXELVAULT_PRESET_PATH) {
                $env:PIXELVAULT_PRESET_PATH
            }
            else {
                Join-Path -Path (Join-Path -Path $ExecutionContext.SessionState.Module.ModuleBase -ChildPath 'Resources') -ChildPath 'PixelVaultPresets.psd1'
            }

            if (-not (Test-Path -LiteralPath $PresetPath -PathType Leaf)) {
                throw "The presets data file was not found at [ $PresetPath ]"
            }

            Write-PixelVaultLog -Message "Loading presets from [ $PresetPath ]" -Level Debug
            $script:PixelVaultPresetCache = Import-PowerShellDataFile -LiteralPath $PresetPath

        }

        if ($Section -eq 'All') { return $script:PixelVaultPresetCache }

        return $script:PixelVaultPresetCache[$Section]

    }

}
