function Get-PixelVaultOutputFormat {
<#
    .SYNOPSIS
        Gets the file format & ImageMagick encoder settings for an output image

    .DESCRIPTION
        The Get-PixelVaultOutputFormat function picks the output format of an
        image from whether it is animated, and returns the file extension, the
        ImageMagick format prefix, and the encoder arguments

        Every format is written losslessly

            PNG  - stills, lossless with full alpha
            WebP - stills or animations, written with webp:lossless & webp:exact
                   so every pixel, including fully transparent ones, is kept
            GIF  - animations, limited to 256 colors & 1-bit transparency, it is
                   only lossless for images that already fit those limits

        APNG is not offered, ImageMagick needs the external ffmpeg delegate to
        write it & the portable builds do not include it

    .PARAMETER IsAnimated
        Whether the image has more than one frame

    .PARAMETER StillFormat
        The format for images with one frame

        Acceptable values:
            'PNG', 'WebP'

    .PARAMETER AnimationFormat
        The format for images with more than one frame

        Acceptable values:
            'WebP', 'GIF'

    .EXAMPLE
        Get-PixelVaultOutputFormat -IsAnimated $true

        Returns the lossless WebP settings for an animation

    .EXAMPLE
        Get-PixelVaultOutputFormat -IsAnimated $false -StillFormat WebP

        Returns the lossless WebP settings for a still image

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultOutputFormat.html
#>

    [CmdletBinding()]
    [Alias('Get-PVOutputFormat')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [bool]$IsAnimated,

        [Parameter(Mandatory = $false)]
        [ValidateSet('PNG', 'WebP')]
        [string]$StillFormat = 'PNG',

        [Parameter(Mandatory = $false)]
        [ValidateSet('WebP', 'GIF')]
        [string]$AnimationFormat = 'WebP'
    )

    process {

        $Format = if ($IsAnimated) { $AnimationFormat } else { $StillFormat }

        switch ($Format) {
            'PNG' {
                [PSCustomObject]@{ Format = 'PNG';  Extension = '.png';  Prefix = 'PNG:';  EncoderArguments = @() }
            }
            'WebP' {
                [PSCustomObject]@{
                    Format              = 'WEBP'
                    Extension           = '.webp'
                    Prefix              = 'WEBP:'
                    EncoderArguments    = @('-define', 'webp:lossless=true', '-define', 'webp:exact=true', '-define', 'webp:method=4', '-quality', '100')
                }
            }
            'GIF' {
                [PSCustomObject]@{
                    Format              = 'GIF'
                    Extension           = '.gif'
                    Prefix              = 'GIF:'
                    EncoderArguments    = if ($IsAnimated) { @('-layers', 'Optimize') } else { @() }
                }
            }
        }

    }

}
