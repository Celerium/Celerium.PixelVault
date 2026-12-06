function Get-PixelVaultContentBounds {
<#
    .SYNOPSIS
        Finds the box around the visible pixels of an image

    .DESCRIPTION
        The Get-PixelVaultContentBounds function returns the smallest box that
        holds every pixel that is not fully transparent. For animations the
        alpha channels of every frame are combined, so one box covers the whole
        animation

        Nothing is returned when the image has no transparent border

    .PARAMETER Path
        The image to read

    .PARAMETER Width
        The width of the image (the canvas width for animations)

    .PARAMETER Height
        The height of the image (the canvas height for animations)

    .EXAMPLE
        Get-PixelVaultContentBounds -Path 'C:\Temp\sprite.png' -Width 96 -Height 96

        Returns the box around the visible part of the sprite, such as 35x33+30+40

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultContentBounds.html
#>

    [CmdletBinding()]
    [Alias('Get-PVContentBounds')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string]$Path,

        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [int]$Width,

        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [int]$Height
    )

    process {

        $Bounds = (@(Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @(
            $Path, '-coalesce', '-alpha', 'extract', '-evaluate-sequence', 'max', '-format', '%@', 'info:'
        ))[-1]).Trim()

        if ($Bounds -notmatch '^(?<W>\d+)x(?<H>\d+)\+(?<X>\d+)\+(?<Y>\d+)$') { return }

        $BoxWidth   = [int]$Matches.W
        $BoxHeight  = [int]$Matches.H

        if ($BoxWidth -le 0 -or $BoxHeight -le 0) { return }
        if ($BoxWidth -eq $Width -and $BoxHeight -eq $Height) { return }

        [PSCustomObject]@{
            Geometry    = $Bounds
            Width       = $BoxWidth
            Height      = $BoxHeight
            X           = [int]$Matches.X
            Y           = [int]$Matches.Y
        }

    }

}
