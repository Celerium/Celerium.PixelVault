function Get-PixelVaultDisplayProfile {
<#
    .SYNOPSIS
        Lists the display device profiles that images can be converted for

    .DESCRIPTION
        The Get-PixelVaultDisplayProfile function returns the display profiles
        from the PixelVaultPresets.psd1 data file. A display profile sets the
        aspect ratio & native resolution of the canvas the card is centered on

        The 'Card' profile is an archival canvas with the aspect ratio of the
        card itself. Add your own devices to the data file

    .PARAMETER Name
        The profile names to return, wildcards are supported, if not defined
        every profile is returned

    .PARAMETER CardType
        The card type used to work out the width of the 'Card' profile, if not
        defined the default card type from the data file is used

    .PARAMETER Orientation
        Returns the width & height for this orientation

        Acceptable values:
            'Portrait', 'Landscape'

    .EXAMPLE
        Get-PixelVaultDisplayProfile

        Lists every display profile

    .EXAMPLE
        Get-PixelVaultDisplayProfile -Name 'Nexus7*'

        Returns the Asus Google Nexus 7 (2013) profile

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultDisplayProfile.html
#>

    [CmdletBinding()]
    [Alias('Get-PVDisplayProfile')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('Display')]
        [string[]]$Name = '*',

        [Parameter(Mandatory = $false)]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Portrait', 'Landscape')]
        [string]$Orientation = 'Portrait'
    )

    begin {

        $Presets = Get-PixelVaultPreset
        if (-not $CardType) { $CardType = $Presets.DefaultCardType }

        $Card = $Presets.CardTypes[$CardType]
        if (-not $Card) {
            throw "The card type [ $CardType ] was not found, the card types are [ $($Presets.CardTypes.Keys -join ', ') ]"
        }

    }

    process {

        foreach ($Pattern in $Name) {

            $Found = @($Presets.Displays | Where-Object { $_.Name -like $Pattern })

            if ($Found.Count -eq 0) {
                Write-Error -Message "The display profile [ $Pattern ] was not found, the profiles are [ $(($Presets.Displays.Name) -join ', ') ]"
                continue
            }

            foreach ($Display in $Found) {

                $Width  = if ($Display.UseCardAspect) { [int][Math]::Round($Display.Height * $Card.WidthMm / $Card.HeightMm) } else { [int]$Display.Width }
                $Height = [int]$Display.Height

                if ($Orientation -eq 'Landscape') { $Width, $Height = $Height, $Width }

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.DisplayProfile'
                    Name            = $Display.Name
                    Description     = $Display.Description
                    Width           = $Width
                    Height          = $Height
                    Orientation     = $Orientation
                    AspectRatio     = if ($Display.UseCardAspect) { "$($Card.WidthMm):$($Card.HeightMm)" } else { $Display.AspectRatio }
                    DiagonalInch    = $Display.DiagonalInch
                    Ppi             = $Display.Ppi
                    MarginPercent   = [double]$Display.MarginPercent
                    UseCardAspect   = [bool]$Display.UseCardAspect
                    Source          = $Display.Source
                }

            }

        }

    }

}
