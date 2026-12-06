function Set-PixelVaultRoundedCorners {
<#
    .SYNOPSIS
        Rounds the square corners of a card to match a real trading card

    .DESCRIPTION
        The Set-PixelVaultRoundedCorners function makes the corners of a card
        image transparent with a rounded mask, so square-cornered scans look like
        a real card. The result is written to a new file, the source is not
        changed

        The mask is drawn from the round_corner.mvg template in the module
        Resources folder at the image's own resolution. The radius is worked out
        from the card type (CornerRadiusMm / WidthMm of the card width) unless
        -CornerRadius is given

        Transparent space around the card is trimmed before its corners are
        checked, so a card on a transparent canvas is rounded too. Images that
        are not rounded keep their original size

        Unless -Force is used, images are left as they are when:
            - Their corners are already transparent (already rounded)
            - Their aspect ratio is not within -Tolerance of the card type, such
              as sprites & artwork

    .PARAMETER Path
        One or more images

    .PARAMETER OutputPath
        The folder to write to, if not defined a "converted" folder next to each
        source image is used

    .PARAMETER CardType
        The card type used for the aspect ratio check & the corner radius, if
        not defined the default card type from the presets data file is used

    .PARAMETER CornerRadius
        The corner radius in pixels, if not defined it is worked out from the
        card type & the image width

    .PARAMETER Tolerance
        How far, as a percentage, the image aspect ratio may be from the card
        type and still be rounded

    .PARAMETER StillFormat
        The output format for images with one frame

        Acceptable values:
            'PNG', 'WebP'

    .PARAMETER AnimationFormat
        The output format for images with more than one frame

        Acceptable values:
            'WebP', 'GIF'

    .PARAMETER Force
        Rounds every image even when it is already rounded or not card shaped,
        & allows the output file to replace the source file. Only use it on
        working copies, never on originals

    .EXAMPLE
        Set-PixelVaultRoundedCorners -Path 'C:\Images\Original'

        Rounds the corners of every square-cornered card & writes the results
        to C:\Images\Original\converted

    .EXAMPLE
        Set-PixelVaultRoundedCorners -Path 'C:\Images\card.png' -CornerRadius 20 -OutputPath 'C:\Images\Rounded'

        Rounds the corners with a 20 pixel radius

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultRoundedCorners.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Set-PVRoundedCorners')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$OutputPath,

        [Parameter(Mandatory = $false)]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 10000)]
        [int]$CornerRadius,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [double]$Tolerance = 3,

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
        if (-not $CardType) { $CardType = $Presets.DefaultCardType }

        $Card = $Presets.CardTypes[$CardType]
        if (-not $Card) {
            throw "The card type [ $CardType ] was not found, the card types are [ $($Presets.CardTypes.Keys -join ', ') ]"
        }

        $TemplatePath = Join-Path -Path (Join-Path -Path $ExecutionContext.SessionState.Module.ModuleBase -ChildPath 'Resources') -ChildPath 'round_corner.mvg'
        if (-not (Test-Path -LiteralPath $TemplatePath -PathType Leaf)) {
            throw "The rounded corner template was not found at [ $TemplatePath ]"
        }
        $Template = Get-Content -LiteralPath $TemplatePath -Raw

        $CardRatio = $Card.WidthMm / $Card.HeightMm

    }

    process {

        foreach ($Item in @(Get-PixelVaultAspectRatio -Path $Path)) {

            $Workspace = $null

            try {

                $OutputFormat   = Get-PixelVaultOutputFormat -IsAnimated $Item.IsAnimated -StillFormat $StillFormat -AnimationFormat $AnimationFormat
                $Destination    = Resolve-PixelVaultOutputFile -SourcePath $Item.FullName -OutputPath $OutputPath -Extension $OutputFormat.Extension -Force:$Force

                if (-not $PSCmdlet.ShouldProcess($Destination, "Round the corners of [ $($Item.Name) ]")) { continue }

                Write-PixelVaultLog -Message "Rounding the corners of [ $($Item.Name) ]"

                $Workspace  = New-PixelVaultWorkspace -SourcePath $Item.FullName -Confirm:$false -WhatIf:$false
                $WorkOutput = Join-Path -Path $Workspace.Path -ChildPath ('output' + $OutputFormat.Extension)

                # Transparent space around the card is trimmed so the corners of the card itself are checked
                $Content    = $Item
                $CardInput  = $Workspace.InputPath

                if ($Item.HasAlpha) {

                    $Bounds = Get-PixelVaultContentBounds -Path $Workspace.InputPath -Width $Item.Width -Height $Item.Height

                    if ($Bounds) {

                        $LosslessFormat = Get-PixelVaultOutputFormat -IsAnimated $Item.IsAnimated -StillFormat PNG -AnimationFormat WebP
                        $CardInput      = Join-Path -Path $Workspace.Path -ChildPath ('cropped' + $LosslessFormat.Extension)

                        $CropArguments = @($Workspace.InputPath)
                        if ($Item.IsAnimated) { $CropArguments += '-coalesce' }
                        $CropArguments += @('-crop', $Bounds.Geometry, '+repage') + $LosslessFormat.EncoderArguments + "$($LosslessFormat.Prefix)$CardInput"

                        Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $CropArguments | Out-Null
                        $Content = Get-PixelVaultAspectRatio -Path $CardInput

                        Write-PixelVaultLog -Message "Trimmed to [ $($Bounds.Geometry) ]" -Indent

                    }

                }

                $ImageRatio = [Math]::Min($Content.Width, $Content.Height) / [Math]::Max($Content.Width, $Content.Height)
                $Deviation  = [Math]::Abs($ImageRatio - $CardRatio) / $CardRatio * 100
                $Radius     = if ($CornerRadius) { $CornerRadius } else { [int][Math]::Max(1, [Math]::Round([Math]::Min($Content.Width, $Content.Height) * $Card.CornerRadiusMm / $Card.WidthMm)) }

                $Status = if ($Force) { $null }
                    elseif ($Content.CornerAlpha -lt 0.5) { 'AlreadyRounded' }
                    elseif ($Deviation -gt $Tolerance) { 'NotCardShaped' }
                    else { $null }

                if (-not $Status) {

                    $MaskPath = Join-Path -Path $Workspace.Path -ChildPath 'mask.mvg'
                    $Template.Replace('{{Width}}', "$($Content.Width)").Replace('{{Height}}', "$($Content.Height)").
                        Replace('{{Right}}', "$($Content.Width - 1)").Replace('{{Bottom}}', "$($Content.Height - 1)").
                        Replace('{{Radius}}', "$Radius") | Set-Content -LiteralPath $MaskPath -Encoding Ascii

                    $Arguments = [System.Collections.Generic.List[string]]::new()
                    $Arguments.Add($CardInput)
                    if ($Item.IsAnimated) { $Arguments.Add('-coalesce') }
                    # The mask is composited onto every frame, DstIn keeps the image only where the mask is white
                    foreach ($Argument in @('-alpha', 'set', 'null:', '(', '-size', "$($Content.Width)x$($Content.Height)", 'xc:none', '-draw', "@$MaskPath", ')', '-compose', 'DstIn', '-layers', 'composite')) {
                        $Arguments.Add($Argument)
                    }
                    foreach ($Argument in $OutputFormat.EncoderArguments) { $Arguments.Add($Argument) }
                    $Arguments.Add("$($OutputFormat.Prefix)$WorkOutput")

                    Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $Arguments.ToArray() | Out-Null
                    $Status = 'Rounded'

                    Write-PixelVaultLog -Message "Rounded with a [ $Radius ] pixel radius" -Indent

                }
                else {
                    $Radius = $null
                    Write-PixelVaultLog -Message "[ $($Item.Name) ] was not changed [ $Status ]" -Indent
                    Copy-PixelVaultImage -SourcePath $Workspace.InputPath -DestinationPath $WorkOutput -OutputFormat $OutputFormat -IsAnimated $Item.IsAnimated -Confirm:$false -WhatIf:$false
                }

                New-Item -Path (Split-Path -Path $Destination -Parent) -ItemType Directory -Force | Out-Null
                Move-Item -LiteralPath $WorkOutput -Destination $Destination -Force

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.ImageResult'
                    Name            = Split-Path -Path $Destination -Leaf
                    Step            = 'RoundedCorners'
                    Status          = $Status
                    CornerRadius    = $Radius
                    Format          = $OutputFormat.Format
                    Bytes           = (Get-Item -LiteralPath $Destination).Length
                    SourcePath      = $Item.FullName
                    FullName        = $Destination
                }

            }
            catch {
                Write-Error -Message "Rounding the corners of [ $($Item.FullName) ] failed [ $($_.Exception.Message) ]"
            }
            finally {
                if ($Workspace -and (Test-Path -LiteralPath $Workspace.Path)) {
                    Remove-Item -LiteralPath $Workspace.Path -Recurse -Force -ErrorAction SilentlyContinue
                }
            }

        }

    }

}
