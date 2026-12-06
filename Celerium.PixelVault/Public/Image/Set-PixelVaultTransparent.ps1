function Set-PixelVaultTransparent {
<#
    .SYNOPSIS
        Makes the background around a card transparent

    .DESCRIPTION
        The Set-PixelVaultTransparent function removes a solid background from
        around a card so the card stays clean when it is scaled & placed on a
        canvas. The result is written to a new file, the source is not changed

        The background is flood filled from the edges of the image, so pixels
        inside the card that happen to match the background color are kept

        With the default 'Auto' background color:
            - Images whose corners are already transparent are left as they are
            - The color of the top left pixel is used as the background, but only
              when ImageMagick finds a border of that color on all four sides
              of the image. Full-bleed card scans, whose edge is part of the
              card, are left as they are (use Set-PixelVaultRoundedCorners for
              those). For a background on only some sides, give the color with
              -BackgroundColor

        Animated images are processed frame by frame

    .PARAMETER Path
        One or more images

    .PARAMETER OutputPath
        The folder to write to, if not defined a "converted" folder next to each
        source image is used

    .PARAMETER BackgroundColor
        The background color to remove, such as 'white' or '#405F34'. With
        'Auto' the color is detected

    .PARAMETER Fuzz
        How far, as a percentage, a color may be from the background color and
        still be removed

    .PARAMETER MinimumBorderPercent
        With 'Auto', the smallest background border on every side, as a
        percentage of the shorter side, needed before a background is removed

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
        Set-PixelVaultTransparent -Path 'C:\Images\Original'

        Removes the background of every image & writes the results to
        C:\Images\Original\converted

    .EXAMPLE
        Get-PixelVaultAspectRatio -Path 'C:\Images\Scans' | Set-PixelVaultTransparent -BackgroundColor white -Fuzz 5 -OutputPath 'C:\Images\Transparent'

        Removes a white background from every scan

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultTransparent.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Set-PVTransparent')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$OutputPath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BackgroundColor = 'Auto',

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [double]$Fuzz = 2,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 50)]
        [double]$MinimumBorderPercent = 1,

        [Parameter(Mandatory = $false)]
        [ValidateSet('PNG', 'WebP')]
        [string]$StillFormat = 'PNG',

        [Parameter(Mandatory = $false)]
        [ValidateSet('WebP', 'GIF')]
        [string]$AnimationFormat = 'WebP',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    process {

        foreach ($Item in @(Get-PixelVaultAspectRatio -Path $Path)) {

            $Workspace = $null

            try {

                $OutputFormat   = Get-PixelVaultOutputFormat -IsAnimated $Item.IsAnimated -StillFormat $StillFormat -AnimationFormat $AnimationFormat
                $Destination    = Resolve-PixelVaultOutputFile -SourcePath $Item.FullName -OutputPath $OutputPath -Extension $OutputFormat.Extension -Force:$Force

                if (-not $PSCmdlet.ShouldProcess($Destination, "Make the background of [ $($Item.Name) ] transparent")) { continue }

                Write-PixelVaultLog -Message "Making the background of [ $($Item.Name) ] transparent"

                $Workspace  = New-PixelVaultWorkspace -SourcePath $Item.FullName -Confirm:$false -WhatIf:$false
                $WorkOutput = Join-Path -Path $Workspace.Path -ChildPath ('output' + $OutputFormat.Extension)
                $FrameZero  = "$($Workspace.InputPath)[0]"
                $Color      = $null
                $Status     = $null

                #Region     [ Detect the background ]

                if ($BackgroundColor -ne 'Auto') {
                    $Color = $BackgroundColor
                }
                elseif ($Item.CornerAlpha -lt 1) {
                    $Status = 'AlreadyTransparent'
                }
                else {

                    $Trim = (@(Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @($FrameZero, '-fuzz', "$Fuzz%", '-format', '%@', 'info:'))[-1]).Trim()

                    if ($Trim -match '^(?<W>\d+)x(?<H>\d+)\+(?<X>\d+)\+(?<Y>\d+)$') {

                        $Left       = [int]$Matches.X
                        $Top        = [int]$Matches.Y
                        $Right      = $Item.Width - ([int]$Matches.X + [int]$Matches.W)
                        $Bottom     = $Item.Height - ([int]$Matches.Y + [int]$Matches.H)
                        # The border must be on every side, a strip on one edge is usually part of a full-bleed card
                        $Border     = [Math]::Min([Math]::Min($Left, $Right), [Math]::Min($Top, $Bottom))
                        $Required   = [Math]::Max(1, [Math]::Ceiling([Math]::Min($Item.Width, $Item.Height) * $MinimumBorderPercent / 100))

                        if ([int]$Matches.W -gt 0 -and $Border -ge $Required) {
                            $Color = (@(Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @($FrameZero, '-format', '%[pixel:p{0,0}]', 'info:'))[-1]).Trim()
                            Write-PixelVaultLog -Message "Found a [ $Color ] border of [ $Border ] pixels" -Indent
                        }
                        else {
                            $Status = 'NoBackground'
                        }

                    }
                    else { $Status = 'NoBackground' }

                }

                #EndRegion  [ Detect the background ]

                if ($Color) {

                    $Arguments = [System.Collections.Generic.List[string]]::new()
                    $Arguments.Add($Workspace.InputPath)
                    if ($Item.IsAnimated) { $Arguments.Add('-coalesce') }
                    # A 1 pixel border of the background color lets one flood fill reach every edge
                    foreach ($Argument in @('-alpha', 'set', '-compose', 'Copy', '-bordercolor', $Color, '-border', '1', '+compose', '-fill', 'none', '-fuzz', "$Fuzz%", '-draw', 'color 0,0 floodfill', '-shave', '1x1', '+repage')) {
                        $Arguments.Add($Argument)
                    }
                    foreach ($Argument in $OutputFormat.EncoderArguments) { $Arguments.Add($Argument) }
                    $Arguments.Add("$($OutputFormat.Prefix)$WorkOutput")

                    Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $Arguments.ToArray() | Out-Null
                    $Status = 'Transparent'

                }
                else {
                    Write-PixelVaultLog -Message "[ $($Item.Name) ] was not changed [ $Status ]" -Indent
                    Copy-PixelVaultImage -SourcePath $Workspace.InputPath -DestinationPath $WorkOutput -OutputFormat $OutputFormat -IsAnimated $Item.IsAnimated -Confirm:$false -WhatIf:$false
                }

                New-Item -Path (Split-Path -Path $Destination -Parent) -ItemType Directory -Force | Out-Null
                Move-Item -LiteralPath $WorkOutput -Destination $Destination -Force

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.ImageResult'
                    Name            = Split-Path -Path $Destination -Leaf
                    Step            = 'Transparent'
                    Status          = $Status
                    BackgroundColor = $Color
                    Format          = $OutputFormat.Format
                    Bytes           = (Get-Item -LiteralPath $Destination).Length
                    SourcePath      = $Item.FullName
                    FullName        = $Destination
                }

            }
            catch {
                Write-Error -Message "Making [ $($Item.FullName) ] transparent failed [ $($_.Exception.Message) ]"
            }
            finally {
                if ($Workspace -and (Test-Path -LiteralPath $Workspace.Path)) {
                    Remove-Item -LiteralPath $Workspace.Path -Recurse -Force -ErrorAction SilentlyContinue
                }
            }

        }

    }

}
