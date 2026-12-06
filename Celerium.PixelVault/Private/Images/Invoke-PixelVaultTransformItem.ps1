function Invoke-PixelVaultTransformItem {
<#
    .SYNOPSIS
        Runs the whole conversion workflow on one image

    .DESCRIPTION
        The Invoke-PixelVaultTransformItem function is the worker behind
        Invoke-PixelVaultTransform. It converts one image to one output file:

            1. Copies the source into a temporary workspace
            2. Makes the background transparent (Set-PixelVaultTransparent)
            3. Rounds square corners (Set-PixelVaultRoundedCorners)
            4. Scales & centers it on the canvas (Resize-PixelVaultImage)
            5. Compresses it (Compress-PixelVaultImage)
            6. Moves the result to the destination

        Steps 2 & 3 write lossless PNG (stills) or WebP (animations) so no
        detail is lost between steps. Use Invoke-PixelVaultTransform instead of
        calling this function directly

    .PARAMETER SourcePath
        The image to convert

    .PARAMETER DestinationPath
        The full path of the output file, including its extension

    .PARAMETER Size
        The size preset

    .PARAMETER Display
        The display profile

    .PARAMETER Orientation
        The canvas orientation

        Acceptable values:
            'Portrait', 'Landscape'

    .PARAMETER Width
        The width of a custom canvas, used with -Height instead of a preset

    .PARAMETER Height
        The height of a custom canvas, used with -Width instead of a preset

    .PARAMETER MarginPercent
        The transparent margin kept on each side as a percentage of the canvas

    .PARAMETER CardType
        The card type used for rounded corners & the 'Card' display profile

    .PARAMETER StillFormat
        The output format for images with one frame

        Acceptable values:
            'PNG', 'WebP'

    .PARAMETER AnimationFormat
        The output format for images with more than one frame

        Acceptable values:
            'WebP', 'GIF'

    .PARAMETER BackgroundColor
        The background color to remove, 'Auto' detects it

    .PARAMETER Fuzz
        How far, as a percentage, a color may be from the background color and
        still be removed

    .PARAMETER CornerRadius
        The corner radius in pixels, if not defined it is worked out from the
        card type

    .PARAMETER ResizeFilter
        The scaling filter

        Acceptable values:
            'Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom'

    .PARAMETER NoUpscale
        Never scales an image up

    .PARAMETER NoTrim
        Does not trim transparent space before scaling

    .PARAMETER SkipTransparent
        Skips the transparent background step

    .PARAMETER SkipRoundedCorners
        Skips the rounded corners step

    .PARAMETER SkipCompress
        Skips the compression step

    .PARAMETER Lossy
        Uses lossy compression

    .PARAMETER Quality
        With -Lossy, how much detail to keep from 1 to 100

    .EXAMPLE
        Invoke-PixelVaultTransformItem -SourcePath 'C:\Images\card.png' -DestinationPath 'C:\Images\converted\card.png'

        Converts one card with the default size & display

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Invoke-PixelVaultTransformItem.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Invoke-PVTransformItem')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [string]$SourcePath,

        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [string]$DestinationPath,

        [Parameter(Mandatory = $false)]
        [string]$Size,

        [Parameter(Mandatory = $false)]
        [string]$Display,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Portrait', 'Landscape')]
        [string]$Orientation = 'Portrait',

        [Parameter(Mandatory = $false)]
        [int]$Width,

        [Parameter(Mandatory = $false)]
        [int]$Height,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 45)]
        [double]$MarginPercent,

        [Parameter(Mandatory = $false)]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('PNG', 'WebP')]
        [string]$StillFormat = 'PNG',

        [Parameter(Mandatory = $false)]
        [ValidateSet('WebP', 'GIF')]
        [string]$AnimationFormat = 'WebP',

        [Parameter(Mandatory = $false)]
        [string]$BackgroundColor = 'Auto',

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [double]$Fuzz = 2,

        [Parameter(Mandatory = $false)]
        [int]$CornerRadius,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom')]
        [string]$ResizeFilter = 'Auto',

        [Parameter(Mandatory = $false)]
        [switch]$NoUpscale,

        [Parameter(Mandatory = $false)]
        [switch]$NoTrim,

        [Parameter(Mandatory = $false)]
        [switch]$SkipTransparent,

        [Parameter(Mandatory = $false)]
        [switch]$SkipRoundedCorners,

        [Parameter(Mandatory = $false)]
        [switch]$SkipCompress,

        [Parameter(Mandatory = $false)]
        [switch]$Lossy,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int]$Quality = 80
    )

    process {

        $Source = Get-Item -LiteralPath $SourcePath -ErrorAction Stop

        $Result = [PSCustomObject]@{
            PSTypeName          = 'PixelVault.TransformResult'
            Name                = Split-Path -Path $DestinationPath -Leaf
            Status              = 'Failed'
            Width               = $null
            Height              = $null
            Format              = $null
            SourceWidth         = $null
            SourceHeight        = $null
            SourceBytes         = $Source.Length
            Bytes               = $null
            Transparent         = $null
            RoundedCorners      = $null
            Resize              = $null
            Compress            = $null
            OriginalRemoved     = $false
            Error               = $null
            SourcePath          = $Source.FullName
            FullName            = $DestinationPath
        }

        if (-not $PSCmdlet.ShouldProcess($DestinationPath, "Convert [ $($Source.FullName) ]")) {
            $Result.Status = 'Skipped'
            return $Result
        }

        $Workspace = $null

        try {

            $Workspace  = New-PixelVaultWorkspace -SourcePath $Source.FullName -Confirm:$false -WhatIf:$false
            $Current    = $Workspace.InputPath
            $StepCommon = @{ Force = $true; Confirm = $false; WhatIf = $false; ErrorAction = 'Stop' }

            $SourceInfo             = Get-PixelVaultAspectRatio -Path $Current -ErrorAction Stop
            $Result.SourceWidth     = $SourceInfo.Width
            $Result.SourceHeight    = $SourceInfo.Height

            if (-not $SkipTransparent) {
                $Step = Set-PixelVaultTransparent -Path $Current -OutputPath (Join-Path -Path $Workspace.Path -ChildPath '1-Transparent') -BackgroundColor $BackgroundColor -Fuzz $Fuzz -StillFormat PNG -AnimationFormat WebP @StepCommon
                $Current            = $Step.FullName
                $Result.Transparent = $Step.Status
            }
            else { $Result.Transparent = 'Skipped' }

            if (-not $SkipRoundedCorners) {
                $RoundParameters = @{}
                if ($CardType)      { $RoundParameters['CardType'] = $CardType }
                if ($CornerRadius)  { $RoundParameters['CornerRadius'] = $CornerRadius }

                # -Force is not passed here, on this step it would also skip the already rounded & card shape checks
                $Step = Set-PixelVaultRoundedCorners -Path $Current -OutputPath (Join-Path -Path $Workspace.Path -ChildPath '2-Rounded') -StillFormat PNG -AnimationFormat WebP @RoundParameters -Confirm:$false -WhatIf:$false -ErrorAction Stop
                $Current                = $Step.FullName
                $Result.RoundedCorners  = $Step.Status
            }
            else { $Result.RoundedCorners = 'Skipped' }

            $ResizeParameters = @{ ResizeFilter = $ResizeFilter; NoUpscale = $NoUpscale; NoTrim = $NoTrim; StillFormat = $StillFormat; AnimationFormat = $AnimationFormat }
            if ($Width -and $Height) {
                $ResizeParameters['Width']  = $Width
                $ResizeParameters['Height'] = $Height
            }
            else {
                if ($Size)      { $ResizeParameters['Size'] = $Size }
                if ($Display)   { $ResizeParameters['Display'] = $Display }
                if ($CardType)  { $ResizeParameters['CardType'] = $CardType }
                $ResizeParameters['Orientation'] = $Orientation
            }
            if ($PSBoundParameters.ContainsKey('MarginPercent')) { $ResizeParameters['MarginPercent'] = $MarginPercent }

            $Step           = Resize-PixelVaultImage -Path $Current -OutputPath (Join-Path -Path $Workspace.Path -ChildPath '3-Resized') @ResizeParameters @StepCommon
            $Current        = $Step.FullName
            $Result.Resize  = "$($Step.ContentWidth)x$($Step.ContentHeight) $($Step.Filter)"
            $Result.Width   = $Step.Width
            $Result.Height  = $Step.Height
            $Result.Format  = $Step.Format

            if (-not $SkipCompress) {
                $Step = Compress-PixelVaultImage -Path $Current -OutputPath (Join-Path -Path $Workspace.Path -ChildPath '4-Compressed') -Lossy:$Lossy -Quality $Quality @StepCommon
                $Current            = $Step.FullName
                $Result.Compress    = $Step.Status
            }
            else { $Result.Compress = 'Skipped' }

            New-Item -Path (Split-Path -Path $DestinationPath -Parent) -ItemType Directory -Force | Out-Null
            Move-Item -LiteralPath $Current -Destination $DestinationPath -Force

            $Result.Bytes   = (Get-Item -LiteralPath $DestinationPath).Length
            $Result.Status  = 'Converted'

        }
        catch {
            $Result.Error = $_.Exception.Message
            Write-Error -Message "Converting [ $($Source.FullName) ] failed [ $($_.Exception.Message) ]"
        }
        finally {
            if ($Workspace -and (Test-Path -LiteralPath $Workspace.Path)) {
                Remove-Item -LiteralPath $Workspace.Path -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        $Result

    }

}
