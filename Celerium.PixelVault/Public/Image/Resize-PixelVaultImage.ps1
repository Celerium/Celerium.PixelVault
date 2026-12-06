function Resize-PixelVaultImage {
<#
    .SYNOPSIS
        Scales an image & centers it on a transparent canvas of a standard size

    .DESCRIPTION
        The Resize-PixelVaultImage function scales an image to fit a canvas
        from a size preset & display profile (see Get-PixelVaultSizePreset), or
        a custom canvas, and centers it on a transparent background. The result
        is written to a new file, the source is not changed

        Transparent space around the image is trimmed first, so the visible
        card or sprite is what gets centered. For animations one trim box that
        covers every frame is used, so the animation does not move

        With the default 'Auto' filter, small pixel art (256 pixels or less)
        that is scaled up uses nearest neighbor scaling by a whole number, which
        keeps every pixel sharp. Everything else uses the Lanczos filter

    .PARAMETER Path
        One or more images

    .PARAMETER OutputPath
        The folder to write to, if not defined a "converted" folder next to each
        source image is used

    .PARAMETER Size
        The size preset, if not defined the default size from the presets data
        file is used (Medium)

    .PARAMETER Display
        The display profile, if not defined the default display from the
        presets data file is used (Nexus7-2013)

    .PARAMETER Orientation
        The canvas orientation

        Acceptable values:
            'Portrait', 'Landscape'

    .PARAMETER Width
        The width of a custom canvas in pixels, used with -Height instead of a
        size preset

    .PARAMETER Height
        The height of a custom canvas in pixels, used with -Width instead of a
        size preset

    .PARAMETER MarginPercent
        The transparent margin kept on each side as a percentage of the canvas,
        if not defined the margin of the display profile is used (0 for a
        custom canvas)

    .PARAMETER CardType
        The card type used by the 'Card' display profile, if not defined the
        default card type from the presets data file is used

    .PARAMETER ResizeFilter
        The scaling filter

        Acceptable values:
            'Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom'

    .PARAMETER NoUpscale
        Never scales an image up, smaller images are centered at their own size

    .PARAMETER NoTrim
        Does not trim transparent space before scaling

    .PARAMETER StillFormat
        The output format for images with one frame

        Acceptable values:
            'PNG', 'WebP'

    .PARAMETER AnimationFormat
        The output format for images with more than one frame

        Acceptable values:
            'WebP', 'GIF'

    .PARAMETER Force
        Allows the output file to replace the source file. Only use it on
        working copies, never on originals

    .EXAMPLE
        Resize-PixelVaultImage -Path 'C:\Images\Original' -Size Large

        Centers every image on a 900x1440 transparent canvas (Nexus7-2013, Large)

    .EXAMPLE
        Resize-PixelVaultImage -Path 'C:\Images\card.png' -Display Card -Size ExtraLarge -OutputPath 'C:\Images\Archive'

        Scales the card to the 1512x2112 archival canvas

    .EXAMPLE
        Resize-PixelVaultImage -Path 'C:\Images\Sprites' -Width 512 -Height 512 -NoUpscale

        Centers every sprite on a 512x512 canvas without scaling it up

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Resize-PixelVaultImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, DefaultParameterSetName = 'Preset')]
    [Alias('Resize-PVImage')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$OutputPath,

        [Parameter(Mandatory = $false, ParameterSetName = 'Preset')]
        [string]$Size,

        [Parameter(Mandatory = $false, ParameterSetName = 'Preset')]
        [string]$Display,

        [Parameter(Mandatory = $false, ParameterSetName = 'Preset')]
        [ValidateSet('Portrait', 'Landscape')]
        [string]$Orientation = 'Portrait',

        [Parameter(Mandatory = $true, ParameterSetName = 'Custom')]
        [ValidateRange(1, 65000)]
        [int]$Width,

        [Parameter(Mandatory = $true, ParameterSetName = 'Custom')]
        [ValidateRange(1, 65000)]
        [int]$Height,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 45)]
        [double]$MarginPercent,

        [Parameter(Mandatory = $false, ParameterSetName = 'Preset')]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom')]
        [string]$ResizeFilter = 'Auto',

        [Parameter(Mandatory = $false)]
        [switch]$NoUpscale,

        [Parameter(Mandatory = $false)]
        [switch]$NoTrim,

        [Parameter(Mandatory = $false)]
        [ValidateSet('PNG', 'WebP')]
        [string]$StillFormat = 'PNG',

        [Parameter(Mandatory = $false)]
        [ValidateSet('WebP', 'GIF')]
        [string]$AnimationFormat = 'WebP',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    begin {

        $Presets = Get-PixelVaultPreset

        if ($PSCmdlet.ParameterSetName -eq 'Custom') {

            $Margin         = if ($PSBoundParameters.ContainsKey('MarginPercent')) { $MarginPercent } else { 0 }
            $CanvasWidth    = $Width
            $CanvasHeight   = $Height
            $CanvasName     = "Custom-$($Width)x$($Height)"

        }
        else {

            $PresetParameters = @{
                Size        = if ($Size) { $Size } else { $Presets.DefaultSize }
                Display     = if ($Display) { $Display } else { $Presets.DefaultDisplay }
                Orientation = $Orientation
            }
            if ($CardType) { $PresetParameters['CardType'] = $CardType }
            if ($PSBoundParameters.ContainsKey('MarginPercent')) { $PresetParameters['MarginPercent'] = $MarginPercent }

            $Canvas         = Get-PixelVaultSizePreset @PresetParameters
            $Margin         = $Canvas.MarginPercent
            $CanvasWidth    = $Canvas.CanvasWidth
            $CanvasHeight   = $Canvas.CanvasHeight
            $CanvasName     = $Canvas.FolderName

        }

        $FitWidth   = $CanvasWidth - 2 * [int][Math]::Round($CanvasWidth * $Margin / 100)
        $FitHeight  = $CanvasHeight - 2 * [int][Math]::Round($CanvasHeight * $Margin / 100)

        Write-PixelVaultLog -Message "Canvas [ $CanvasName ] [ $($CanvasWidth)x$($CanvasHeight) ] fit area [ $($FitWidth)x$($FitHeight) ]"

    }

    process {

        foreach ($Item in @(Get-PixelVaultAspectRatio -Path $Path)) {

            $Workspace = $null

            try {

                $OutputFormat   = Get-PixelVaultOutputFormat -IsAnimated $Item.IsAnimated -StillFormat $StillFormat -AnimationFormat $AnimationFormat
                $Destination    = Resolve-PixelVaultOutputFile -SourcePath $Item.FullName -OutputPath $OutputPath -Extension $OutputFormat.Extension -Force:$Force

                if (-not $PSCmdlet.ShouldProcess($Destination, "Center [ $($Item.Name) ] on a [ $($CanvasWidth)x$($CanvasHeight) ] canvas")) { continue }

                Write-PixelVaultLog -Message "Resizing [ $($Item.Name) ] [ $($Item.Width)x$($Item.Height) ]"

                $Workspace  = New-PixelVaultWorkspace -SourcePath $Item.FullName -Confirm:$false -WhatIf:$false
                $WorkOutput = Join-Path -Path $Workspace.Path -ChildPath ('output' + $OutputFormat.Extension)

                #Region     [ Trim ]

                $Crop           = $null
                $ContentWidth   = $Item.Width
                $ContentHeight  = $Item.Height

                if (-not $NoTrim -and $Item.HasAlpha) {

                    $Bounds = Get-PixelVaultContentBounds -Path $Workspace.InputPath -Width $Item.Width -Height $Item.Height

                    if ($Bounds) {
                        $Crop           = $Bounds.Geometry
                        $ContentWidth   = $Bounds.Width
                        $ContentHeight  = $Bounds.Height
                        Write-PixelVaultLog -Message "Trimmed to [ $Crop ]" -Indent
                    }

                }

                #EndRegion  [ Trim ]

                #Region     [ Scale ]

                $Scale = [Math]::Min($FitWidth / $ContentWidth, $FitHeight / $ContentHeight)
                if ($NoUpscale -and $Scale -gt 1) { $Scale = 1 }

                $Filter = $ResizeFilter
                if ($Filter -eq 'Auto') {
                    $IsPixelArt = [Math]::Max($ContentWidth, $ContentHeight) -le 256
                    $Filter = if ($IsPixelArt -and $Scale -ge 1) { 'Point' } else { 'Lanczos' }
                }

                # Point scaling uses a whole number when scaling up so every source pixel becomes an equal block
                if ($Filter -eq 'Point' -and $Scale -ge 1) { $Scale = [Math]::Floor($Scale) }

                $TargetWidth    = [int][Math]::Max(1, [Math]::Round($ContentWidth * $Scale))
                $TargetHeight   = [int][Math]::Max(1, [Math]::Round($ContentHeight * $Scale))

                $Arguments = [System.Collections.Generic.List[string]]::new()
                $Arguments.Add($Workspace.InputPath)
                if ($Item.IsAnimated) { $Arguments.Add('-coalesce') }
                if ($Crop) { foreach ($Argument in @('-crop', $Crop, '+repage')) { $Arguments.Add($Argument) } }

                if ($TargetWidth -ne $ContentWidth -or $TargetHeight -ne $ContentHeight) {
                    $ScaleArguments = if ($Filter -eq 'Point') {
                        @('-sample', "$($TargetWidth)x$($TargetHeight)!")
                    }
                    else {
                        @('-filter', $Filter, '-resize', "$($TargetWidth)x$($TargetHeight)!")
                    }
                    foreach ($Argument in $ScaleArguments) { $Arguments.Add($Argument) }
                }

                foreach ($Argument in @('-background', 'none', '-gravity', 'center', '-extent', "$($CanvasWidth)x$($CanvasHeight)", '+repage')) {
                    $Arguments.Add($Argument)
                }
                foreach ($Argument in $OutputFormat.EncoderArguments) { $Arguments.Add($Argument) }
                $Arguments.Add("$($OutputFormat.Prefix)$WorkOutput")

                Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $Arguments.ToArray() | Out-Null

                Write-PixelVaultLog -Message "Scaled to [ $($TargetWidth)x$($TargetHeight) ] with [ $Filter ] on [ $($CanvasWidth)x$($CanvasHeight) ]" -Indent

                #EndRegion  [ Scale ]

                New-Item -Path (Split-Path -Path $Destination -Parent) -ItemType Directory -Force | Out-Null
                Move-Item -LiteralPath $WorkOutput -Destination $Destination -Force

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.ImageResult'
                    Name            = Split-Path -Path $Destination -Leaf
                    Step            = 'Resize'
                    Status          = 'Resized'
                    Canvas          = $CanvasName
                    Width           = $CanvasWidth
                    Height          = $CanvasHeight
                    ContentWidth    = $TargetWidth
                    ContentHeight   = $TargetHeight
                    Filter          = $Filter
                    Format          = $OutputFormat.Format
                    Bytes           = (Get-Item -LiteralPath $Destination).Length
                    SourcePath      = $Item.FullName
                    FullName        = $Destination
                }

            }
            catch {
                Write-Error -Message "Resizing [ $($Item.FullName) ] failed [ $($_.Exception.Message) ]"
            }
            finally {
                if ($Workspace -and (Test-Path -LiteralPath $Workspace.Path)) {
                    Remove-Item -LiteralPath $Workspace.Path -Recurse -Force -ErrorAction SilentlyContinue
                }
            }

        }

    }

}
