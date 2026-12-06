function Invoke-PixelVaultTransform {
<#
    .SYNOPSIS
        Converts a folder of card images to a standard size in one step

    .DESCRIPTION
        The Invoke-PixelVaultTransform function runs the whole Celerium.PixelVault
        workflow on every image in the given files & folders:

            1. Analyze    - reads the size & aspect ratio of each image
            2. Transparent - removes a solid background around the card
            3. Corners    - rounds square card corners
            4. Resize     - scales the card & centers it on a transparent canvas
            5. Compress   - compresses the result, losslessly by default

        The canvas comes from a size preset (Small, Medium, Large, ExtraLarge)
        and a display profile (Nexus7-2013 by default), see
        Get-PixelVaultSizePreset & Get-PixelVaultDisplayProfile. The card is
        always centered on the canvas

        Originals are never changed. Results are written to
        "converted\<Display>-<Size>" next to the source images (or -OutputPath),
        keeping the subfolder layout. Stills are written as PNG & animations as
        lossless WebP unless other formats are chosen

        On PowerShell 7+ images are converted in parallel, on Windows
        PowerShell 5.1 they are converted one at a time

        The portable applications must be installed first, see
        Install-PixelVaultApplication

    .PARAMETER Path
        One or more image files or folders

    .PARAMETER Recurse
        Also converts images in subfolders

    .PARAMETER OutputPath
        The folder to write to, if not defined "converted\<Display>-<Size>" is
        created next to the source images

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
        if not defined the margin of the display profile is used

    .PARAMETER CardType
        The card type used for rounded corners & the 'Card' display profile, if
        not defined the default card type from the presets data file is used

    .PARAMETER StillFormat
        The output format for images with one frame

        Acceptable values:
            'PNG', 'WebP'

    .PARAMETER AnimationFormat
        The output format for images with more than one frame. WebP is lossless
        with full transparency, GIF is limited to 256 colors & 1-bit
        transparency

        Acceptable values:
            'WebP', 'GIF'

    .PARAMETER BackgroundColor
        The background color to remove, such as 'white'. With 'Auto' the color
        is detected

    .PARAMETER Fuzz
        How far, as a percentage, a color may be from the background color and
        still be removed

    .PARAMETER CornerRadius
        The corner radius in pixels, if not defined it is worked out from the
        card type

    .PARAMETER ResizeFilter
        The scaling filter, 'Auto' uses sharp whole number scaling for pixel art
        & Lanczos for everything else

        Acceptable values:
            'Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom'

    .PARAMETER NoUpscale
        Never scales an image up, smaller images are centered at their own size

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
        With -Lossy, how much detail to keep from 1 (smallest) to 100 (best)

    .PARAMETER ThrottleLimit
        The number of images converted at the same time on PowerShell 7+

    .PARAMETER RemoveOriginal
        DATA LOSS WARNING: permanently deletes each original image after it was
        converted successfully. Deleted files are not sent to the recycle bin.
        Only images whose output file exists & can be read are deleted. Asks
        for confirmation unless -Force is used, supports -WhatIf & -Confirm

    .PARAMETER Force
        With -RemoveOriginal, deletes the originals without asking

    .EXAMPLE
        Invoke-PixelVaultTransform -Path 'C:\Images\Original'

        Converts every image to the Medium size of the Nexus 7 (2013), a
        600x960 canvas, & writes the results to
        C:\Images\Original\converted\Nexus7-2013-Medium

    .EXAMPLE
        Invoke-PixelVaultTransform -Path 'C:\Images\Original' -Recurse -Display Card -Size ExtraLarge

        Converts every image in the folder & its subfolders to the 1512x2112
        archival card canvas

    .EXAMPLE
        Get-PixelVaultAspectRatio -Path 'C:\Images\Original' | Where-Object IsAnimated | Invoke-PixelVaultTransform -AnimationFormat GIF -Size Small

        Converts only the animated images to small GIF files

    .EXAMPLE
        Invoke-PixelVaultTransform -Path 'C:\Images\Original' -RemoveOriginal -WhatIf

        Shows which images would be converted & which originals would be deleted

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Invoke-PixelVaultTransform.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium', DefaultParameterSetName = 'Preset')]
    [Alias('Invoke-PVTransform')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false)]
        [switch]$Recurse,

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

        [Parameter(Mandatory = $false)]
        [string]$CardType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('PNG', 'WebP')]
        [string]$StillFormat = 'PNG',

        [Parameter(Mandatory = $false)]
        [ValidateSet('WebP', 'GIF')]
        [string]$AnimationFormat = 'WebP',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BackgroundColor = 'Auto',

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [double]$Fuzz = 2,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 10000)]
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
        [int]$Quality = 80,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 64)]
        [int]$ThrottleLimit = 4,

        [Parameter(Mandatory = $false)]
        [switch]$RemoveOriginal,

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    begin {

        $StartDate  = Get-Date
        $Presets    = Get-PixelVaultPreset
        $Inputs     = [System.Collections.Generic.List[object]]::new()
        $Seen       = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

        $ResolvedOutput = if ($OutputPath) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath) } else { $null }

    }

    process {

        foreach ($Item in $Path) {

            if (Test-Path -LiteralPath $Item -PathType Container) {

                $Root = (Get-Item -LiteralPath $Item).FullName

                foreach ($File in @(Get-ChildItem -LiteralPath $Root -File -Recurse:$Recurse -ErrorAction Stop | Sort-Object -Property FullName)) {

                    if ($File.Extension.ToLowerInvariant() -notin $Presets.SupportedExtensions) { continue }

                    $Segments = @($File.DirectoryName.Substring($Root.Length) -split '[\\/]' | Where-Object { $_ })
                    if (@($Segments | Where-Object { $_ -in $Presets.ExcludedFolderNames }).Count -gt 0) { continue }
                    if ($ResolvedOutput -and $File.FullName.StartsWith($ResolvedOutput, [System.StringComparison]::OrdinalIgnoreCase)) { continue }

                    if ($Seen.Add($File.FullName)) { $Inputs.Add([PSCustomObject]@{ File = $File; Root = $Root }) }

                }

            }
            elseif (Test-Path -LiteralPath $Item -PathType Leaf) {
                $File = Get-Item -LiteralPath $Item
                if ($Seen.Add($File.FullName)) { $Inputs.Add([PSCustomObject]@{ File = $File; Root = $File.DirectoryName }) }
            }
            else {
                Write-Error -Message "The path [ $Item ] was not found"
            }

        }

    }

    end {

        if ($Inputs.Count -eq 0) {
            Write-PixelVaultLog -Message 'No images were found' -Level Warning
            return
        }

        #Region     [ Prerequisites ]

        # Throws with the install command when an application is missing
        Resolve-PixelVaultExecutable -Name ImageMagick | Out-Null
        if (-not $SkipCompress) { Resolve-PixelVaultExecutable -Name OxiPNG | Out-Null }

        if ($PSCmdlet.ParameterSetName -eq 'Custom') {
            $FolderName = "Custom-$($Width)x$($Height)"
        }
        else {
            $PresetParameters = @{
                Size        = if ($Size) { $Size } else { $Presets.DefaultSize }
                Display     = if ($Display) { $Display } else { $Presets.DefaultDisplay }
                Orientation = $Orientation
            }
            if ($CardType) { $PresetParameters['CardType'] = $CardType }

            $Canvas     = Get-PixelVaultSizePreset @PresetParameters
            $FolderName = $Canvas.FolderName
            if ($Orientation -eq 'Landscape') { $FolderName = "$FolderName-Landscape" }

            Write-PixelVaultLog -Message "Canvas [ $FolderName ] [ $($Canvas.CanvasWidth)x$($Canvas.CanvasHeight) ] card [ $($Canvas.CardWidth)x$($Canvas.CardHeight) ]"
        }

        #EndRegion  [ Prerequisites ]

        #Region     [ Plan ]

        Write-PixelVaultLog -Message "Analyzing [ $($Inputs.Count) ] images"

        $Planned    = [System.Collections.Generic.List[object]]::new()
        $Taken      = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

        foreach ($Entry in $Inputs) {

            $Info = Get-PixelVaultAspectRatio -Path $Entry.File.FullName -ErrorAction SilentlyContinue -ErrorVariable InfoError
            if (-not $Info) {
                Write-Error -Message "Skipping [ $($Entry.File.FullName) ] it could not be read [ $($InfoError -join ' ') ]"
                continue
            }

            $OutputFormat   = Get-PixelVaultOutputFormat -IsAnimated $Info.IsAnimated -StillFormat $StillFormat -AnimationFormat $AnimationFormat
            $RelativeFolder = $Entry.File.DirectoryName.Substring($Entry.Root.Length).TrimStart('\', '/')

            $BaseFolder = if ($ResolvedOutput) { $ResolvedOutput } else { Join-Path -Path (Join-Path -Path $Entry.Root -ChildPath 'converted') -ChildPath $FolderName }
            if ($RelativeFolder) { $BaseFolder = Join-Path -Path $BaseFolder -ChildPath $RelativeFolder }

            # Two sources with the same base name, such as card.png & card.gif, get different output names
            $Destination = Join-Path -Path $BaseFolder -ChildPath ($Entry.File.BaseName + $OutputFormat.Extension)
            if (-not $Taken.Add($Destination)) {
                $Destination = Join-Path -Path $BaseFolder -ChildPath ("$($Entry.File.BaseName)-$($Entry.File.Extension.TrimStart('.').ToLowerInvariant())" + $OutputFormat.Extension)
                $Taken.Add($Destination) | Out-Null
            }

            if ($PSCmdlet.ShouldProcess($Destination, "Convert [ $($Entry.File.FullName) ]")) {
                $Planned.Add([PSCustomObject]@{ SourcePath = $Entry.File.FullName; DestinationPath = $Destination })
            }
            elseif ($RemoveOriginal -and $WhatIfPreference) {
                # Nothing is converted with -WhatIf, so show the deletes that a real run would ask for
                $PSCmdlet.ShouldProcess($Entry.File.FullName, 'Permanently delete the original image after it is converted') | Out-Null
            }

        }

        #EndRegion  [ Plan ]

        #Region     [ Convert ]

        $ItemParameterNames = @(
            'Size', 'Display', 'Orientation', 'Width', 'Height', 'MarginPercent', 'CardType', 'StillFormat', 'AnimationFormat',
            'BackgroundColor', 'Fuzz', 'CornerRadius', 'ResizeFilter', 'NoUpscale', 'NoTrim', 'SkipTransparent',
            'SkipRoundedCorners', 'SkipCompress', 'Lossy', 'Quality'
        )
        $ItemParameters = @{}
        foreach ($ParameterName in $ItemParameterNames) {
            if ($PSBoundParameters.ContainsKey($ParameterName)) { $ItemParameters[$ParameterName] = $PSBoundParameters[$ParameterName] }
        }

        $UseParallel = $PSVersionTable.PSVersion.Major -ge 7 -and $ThrottleLimit -gt 1 -and $Planned.Count -gt 1

        Write-PixelVaultLog -Message "Converting [ $($Planned.Count) ] images [ $(if ($UseParallel) { "$ThrottleLimit at a time" } else { 'one at a time' }) ]"

        $Results = [System.Collections.Generic.List[object]]::new()

        if ($UseParallel) {

            $ModuleManifest = Join-Path -Path $ExecutionContext.SessionState.Module.ModuleBase -ChildPath "$($ExecutionContext.SessionState.Module.Name).psd1"
            $ParentVerbose  = $VerbosePreference

            $ParallelResults = $Planned | ForEach-Object -ThrottleLimit $ThrottleLimit -Parallel {
                $VerbosePreference = $using:ParentVerbose
                Import-Module -Name $using:ModuleManifest -Verbose:$false
                $Parameters = $using:ItemParameters
                Invoke-PixelVaultTransformItem -SourcePath $_.SourcePath -DestinationPath $_.DestinationPath @Parameters -Confirm:$false -WhatIf:$false
            }

            foreach ($Result in @($ParallelResults)) { $Results.Add($Result) }

        }
        else {

            $Index = 0
            foreach ($Plan in $Planned) {
                $Index++
                Write-Progress -Activity 'Converting images' -Status "$Index of $($Planned.Count)" -CurrentOperation $Plan.SourcePath -PercentComplete ($Index / $Planned.Count * 100)
                $Results.Add((Invoke-PixelVaultTransformItem -SourcePath $Plan.SourcePath -DestinationPath $Plan.DestinationPath @ItemParameters -Confirm:$false -WhatIf:$false))
            }
            Write-Progress -Activity 'Converting images' -Completed

        }

        #EndRegion  [ Convert ]

        #Region     [ Remove originals ]

        $Converted = @($Results | Where-Object { $_.Status -eq 'Converted' })

        if ($RemoveOriginal -and $Converted.Count -gt 0) {

            Write-PixelVaultLog -Message "DATA LOSS: -RemoveOriginal permanently deletes up to [ $($Converted.Count) ] original images. They are not sent to the recycle bin & cannot be recovered" -Level Warning

            $YesToAll   = $false
            $NoToAll    = $false

            foreach ($Result in $Converted) {

                try {
                    # Only delete when the output exists, is not empty, & can be read as an image
                    $Output = Get-Item -LiteralPath $Result.FullName -ErrorAction Stop
                    if ($Output.Length -le 0) { throw "The output [ $($Result.FullName) ] is empty" }
                    Get-PixelVaultAspectRatio -Path $Result.FullName -ErrorAction Stop | Out-Null
                }
                catch {
                    Write-Error -Message "The original [ $($Result.SourcePath) ] was kept, its output could not be verified [ $($_.Exception.Message) ]"
                    continue
                }

                if ($PSCmdlet.ShouldProcess($Result.SourcePath, 'Permanently delete the original image')) {
                    if ($Force -or $PSCmdlet.ShouldContinue("Permanently delete the original [ $($Result.SourcePath) ]? It was converted to [ $($Result.FullName) ] & cannot be recovered", 'Delete original image', [ref]$YesToAll, [ref]$NoToAll)) {
                        Remove-Item -LiteralPath $Result.SourcePath -Force
                        $Result.OriginalRemoved = $true
                        Write-PixelVaultLog -Message "Deleted the original [ $($Result.SourcePath) ]" -Indent
                    }
                }

            }

        }

        #EndRegion  [ Remove originals ]

        $Failed         = @($Results | Where-Object { $_.Status -eq 'Failed' }).Count
        $SourceBytes    = ($Converted | Measure-Object -Property SourceBytes -Sum).Sum
        $OutputBytes    = ($Converted | Measure-Object -Property Bytes -Sum).Sum
        $Elapsed        = New-TimeSpan -Start $StartDate -End (Get-Date)

        Write-PixelVaultLog -Message "Converted [ $($Converted.Count) ] failed [ $Failed ] source [ $SourceBytes ] bytes output [ $OutputBytes ] bytes in [ $([Math]::Round($Elapsed.TotalSeconds, 1)) ] seconds"

        $Results

    }

}
