function Get-PixelVaultSizePreset {
<#
    .SYNOPSIS
        Shows the canvas & card sizes of each size preset for a display

    .DESCRIPTION
        The Get-PixelVaultSizePreset function returns the output sizes that the
        Small, Medium, Large, and ExtraLarge presets give for a display profile

        Each size is a scale of the display's native resolution. The card is
        fitted inside the canvas, less the margin of the profile, and centered.
        ApproximateDpi is the card width in pixels divided by the physical card
        width in inches

        The presets are read from the PixelVaultPresets.psd1 data file

    .PARAMETER Size
        The size presets to return, if not defined every preset is returned

    .PARAMETER Display
        The display profile, if not defined the default display from the data
        file is used (Nexus7-2013)

    .PARAMETER Orientation
        The canvas orientation

        Acceptable values:
            'Portrait', 'Landscape'

    .PARAMETER CardType
        The card type used for the card aspect ratio, if not defined the
        default card type from the data file is used

    .PARAMETER MarginPercent
        The transparent margin kept on each side of the card as a percentage of
        the canvas, if not defined the margin of the display profile is used

    .EXAMPLE
        Get-PixelVaultSizePreset

        Shows every size preset for the default display (Nexus7-2013)

    .EXAMPLE
        Get-PixelVaultSizePreset -Display Card -Size Medium

        Shows the archival card canvas size of the Medium preset

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultSizePreset.html
#>

    [CmdletBinding()]
    [Alias('Get-PVSizePreset')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [string[]]$Size,

        [Parameter(Mandatory = $false, ValueFromPipelineByPropertyName = $true)]
        [string]$Display,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Portrait', 'Landscape')]
        [string]$Orientation = 'Portrait',

        [Parameter(Mandatory = $false)]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 45)]
        [double]$MarginPercent
    )

    begin {

        $Presets = Get-PixelVaultPreset
        if (-not $CardType) { $CardType = $Presets.DefaultCardType }
        if (-not $Display)  { $Display = $Presets.DefaultDisplay }

        $Card = $Presets.CardTypes[$CardType]
        if (-not $Card) {
            throw "The card type [ $CardType ] was not found, the card types are [ $($Presets.CardTypes.Keys -join ', ') ]"
        }

        $DisplayProfile = @(Get-PixelVaultDisplayProfile -Name $Display -CardType $CardType -Orientation $Orientation -ErrorAction Stop) | Where-Object { $_.Name -eq $Display } | Select-Object -First 1
        if (-not $DisplayProfile) {
            throw "The display profile [ $Display ] was not found, the profiles are [ $(($Presets.Displays.Name) -join ', ') ]"
        }

        $Margin     = if ($PSBoundParameters.ContainsKey('MarginPercent')) { $MarginPercent } else { $DisplayProfile.MarginPercent }
        $CardRatio  = $Card.WidthMm / $Card.HeightMm
        $CardInches = $Card.WidthMm / 25.4

    }

    process {

        $Selected = if ($Size) {
            foreach ($Name in $Size) {
                $Match = $Presets.SizePresets | Where-Object { $_.Name -eq $Name }
                if (-not $Match) {
                    throw "The size preset [ $Name ] was not found, the size presets are [ $(($Presets.SizePresets.Name) -join ', ') ]"
                }
                $Match
            }
        }
        else { $Presets.SizePresets }

        foreach ($Preset in $Selected) {

            $CanvasWidth    = [int][Math]::Round($DisplayProfile.Width * $Preset.Scale)
            $CanvasHeight   = [int][Math]::Round($DisplayProfile.Height * $Preset.Scale)
            $FitWidth       = $CanvasWidth - 2 * [int][Math]::Round($CanvasWidth * $Margin / 100)
            $FitHeight      = $CanvasHeight - 2 * [int][Math]::Round($CanvasHeight * $Margin / 100)

            if (($FitWidth / $FitHeight) -gt $CardRatio) {
                $CardHeight = $FitHeight
                $CardWidth  = [int][Math]::Floor($FitHeight * $CardRatio)
            }
            else {
                $CardWidth  = $FitWidth
                $CardHeight = [int][Math]::Floor($FitWidth / $CardRatio)
            }

            [PSCustomObject]@{
                PSTypeName      = 'PixelVault.SizePreset'
                Display         = $DisplayProfile.Name
                Size            = $Preset.Name
                Scale           = $Preset.Scale
                Orientation     = $Orientation
                CanvasWidth     = $CanvasWidth
                CanvasHeight    = $CanvasHeight
                MarginPercent   = $Margin
                FitWidth        = $FitWidth
                FitHeight       = $FitHeight
                CardType        = $CardType
                CardWidth       = $CardWidth
                CardHeight      = $CardHeight
                ApproximateDpi  = [int][Math]::Round($CardWidth / $CardInches)
                FolderName      = "$($DisplayProfile.Name)-$($Preset.Name)"
            }

        }

    }

}
