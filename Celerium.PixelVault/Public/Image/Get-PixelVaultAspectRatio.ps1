function Get-PixelVaultAspectRatio {
<#
    .SYNOPSIS
        Reports the dimensions & aspect ratio of images

    .DESCRIPTION
        The Get-PixelVaultAspectRatio function reads every image in the given
        files & folders with ImageMagick and returns one object per image with
        its dimensions, frame count, transparency, aspect ratio, and the nearest
        standard aspect ratio, card type, or display profile

        Use it to choose a target size before converting. The objects can be
        piped into the other Celerium.PixelVault commands

        Folders named "converted" are skipped so earlier output is not reported

    .PARAMETER Path
        One or more image files or folders

    .PARAMETER Recurse
        Also reads images in subfolders

    .PARAMETER Extension
        The file extensions to read in folders, if not defined the supported
        extensions from the presets data file are used

    .PARAMETER Summary
        Returns one object per aspect ratio with the number of images that use
        it, instead of one object per image

    .EXAMPLE
        Get-PixelVaultAspectRatio -Path 'C:\Images\Original' -Recurse

        Returns the dimensions & aspect ratio of every image in the folder & its
        subfolders

    .EXAMPLE
        Get-PixelVaultAspectRatio -Path 'C:\Images\Original' -Summary

        Returns how many images use each aspect ratio

    .EXAMPLE
        Get-PixelVaultAspectRatio -Path 'C:\Images\Original' | Where-Object NearestStandard -eq 'Card-Standard' | Invoke-PixelVaultTransform

        Converts only the images that are shaped like a standard card

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Get-PixelVaultAspectRatio.html
#>

    [CmdletBinding()]
    [Alias('Get-PVAspectRatio')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false)]
        [switch]$Recurse,

        [Parameter(Mandatory = $false)]
        [string[]]$Extension,

        [Parameter(Mandatory = $false)]
        [switch]$Summary
    )

    begin {

        $Presets = Get-PixelVaultPreset
        if (-not $Extension) { $Extension = $Presets.SupportedExtensions }
        $Extension = @($Extension | ForEach-Object { if ($_ -like '.*') { $_.ToLowerInvariant() } else { ".$_".ToLowerInvariant() } })

        $GetGcd = {
            param ([long]$A, [long]$B)
            while ($B -ne 0) { $Remainder = $A % $B; $A = $B; $B = $Remainder }
            $A
        }

        # Every standard ratio is stored as short side / long side
        $Standards = [System.Collections.Generic.List[object]]::new()
        foreach ($Ratio in $Presets.StandardRatios) {
            $Standards.Add([PSCustomObject]@{ Name = $Ratio.Name; Ratio = $Ratio.Short / $Ratio.Long; Text = "$($Ratio.Short):$($Ratio.Long)" })
        }
        foreach ($CardType in $Presets.CardTypes.GetEnumerator()) {
            $Standards.Add([PSCustomObject]@{ Name = "Card-$($CardType.Key)"; Ratio = $CardType.Value.WidthMm / $CardType.Value.HeightMm; Text = "$($CardType.Value.WidthMm):$($CardType.Value.HeightMm)" })
        }
        foreach ($Display in $Presets.Displays) {
            if ($Display.Width -and $Display.Height) {
                $Short  = [Math]::Min($Display.Width, $Display.Height)
                $Long   = [Math]::Max($Display.Width, $Display.Height)
                $Factor = & $GetGcd $Short $Long
                $Standards.Add([PSCustomObject]@{ Name = $Display.Name; Ratio = $Short / $Long; Text = "$($Short / $Factor):$($Long / $Factor)" })
            }
        }

        $Results = [System.Collections.Generic.List[object]]::new()

    }

    process {

        foreach ($Item in $Path) {

            $Files = [System.Collections.Generic.List[object]]::new()

            if (Test-Path -LiteralPath $Item -PathType Container) {

                $Root = (Get-Item -LiteralPath $Item).FullName
                Write-PixelVaultLog -Message "Searching for images in [ $Root ]"

                foreach ($File in @(Get-ChildItem -LiteralPath $Root -File -Recurse:$Recurse -ErrorAction Stop | Sort-Object -Property FullName)) {

                    if ($File.Extension.ToLowerInvariant() -notin $Extension) { continue }

                    $Segments = @($File.DirectoryName.Substring($Root.Length) -split '[\\/]' | Where-Object { $_ })
                    if (@($Segments | Where-Object { $_ -in $Presets.ExcludedFolderNames }).Count -gt 0) { continue }

                    $Files.Add($File)

                }

            }
            elseif (Test-Path -LiteralPath $Item -PathType Leaf) {
                $Files.Add((Get-Item -LiteralPath $Item))
            }
            else {
                Write-Error -Message "The path [ $Item ] was not found"
                continue
            }

            Write-PixelVaultLog -Message "Reading [ $($Files.Count) ] images" -Indent

            foreach ($File in $Files) {

                try {

                    $Lines  = @(Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @('identify', '-ping', '-format', '%w|%h|%W|%H|%n|%A|%m\n', $File.FullName))
                    $Fields = ($Lines | Where-Object { $_ -match '^\d+\|' } | Select-Object -First 1) -split '\|'

                    if ($Fields.Count -lt 7) { throw "ImageMagick returned [ $($Lines -join ' ') ]" }

                    $Frames = [int]$Fields[4]
                    $Width  = if ($Frames -gt 1) { [int]$Fields[2] } else { [int]$Fields[0] }
                    $Height = if ($Frames -gt 1) { [int]$Fields[3] } else { [int]$Fields[1] }

                    # -alpha set makes images without an alpha channel report fully opaque corners
                    $CornerOutput = Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @(
                        "$($File.FullName)[0]", '-alpha', 'set', '-format', '%[fx:(p{0,0}.a+p{w-1,0}.a+p{0,h-1}.a+p{w-1,h-1}.a)/4]', 'info:'
                    )
                    $CornerAlpha = [Math]::Round([double]::Parse((@($CornerOutput)[-1]).Trim(), [System.Globalization.CultureInfo]::InvariantCulture), 4)

                    $Factor = & $GetGcd $Width $Height
                    $Ratio  = [Math]::Min($Width, $Height) / [Math]::Max($Width, $Height)

                    $Nearest = $Standards | Sort-Object -Property { [Math]::Abs($Ratio - $_.Ratio) } | Select-Object -First 1

                    $Info = [PSCustomObject]@{
                        PSTypeName                  = 'PixelVault.ImageInfo'
                        Name                        = $File.Name
                        Width                       = $Width
                        Height                      = $Height
                        AspectRatio                 = [Math]::Round($Width / $Height, 4)
                        AspectRatioCommon           = "$($Width / $Factor):$($Height / $Factor)"
                        Orientation                 = if ($Width -gt $Height) { 'Landscape' } elseif ($Width -lt $Height) { 'Portrait' } else { 'Square' }
                        NearestStandard             = $Nearest.Name
                        NearestStandardRatio        = $Nearest.Text
                        NearestStandardDeviation    = [Math]::Round([Math]::Abs($Ratio - $Nearest.Ratio) / $Nearest.Ratio * 100, 2)
                        Frames                      = $Frames
                        IsAnimated                  = $Frames -gt 1
                        HasAlpha                    = $Fields[5] -notin @('Undefined', 'False', '')
                        CornerAlpha                 = $CornerAlpha
                        Format                      = $Fields[6]
                        Bytes                       = $File.Length
                        FullName                    = $File.FullName
                    }

                    if ($Summary) { $Results.Add($Info) } else { $Info }

                }
                catch {
                    Write-Error -Message "Could not read [ $($File.FullName) ] [ $($_.Exception.Message) ]"
                }

            }

        }

    }

    end {

        if (-not $Summary) { return }

        Write-PixelVaultLog -Message "Found [ $($Results.Count) ] images"

        $Results | Group-Object -Property AspectRatioCommon | Sort-Object -Property Count -Descending | ForEach-Object {
            $First = $_.Group[0]
            [PSCustomObject]@{
                PSTypeName                  = 'PixelVault.AspectRatioSummary'
                Count                       = $_.Count
                AspectRatioCommon           = $First.AspectRatioCommon
                AspectRatio                 = $First.AspectRatio
                Width                       = $First.Width
                Height                      = $First.Height
                Orientation                 = $First.Orientation
                NearestStandard             = $First.NearestStandard
                NearestStandardDeviation    = $First.NearestStandardDeviation
                Animated                    = @($_.Group | Where-Object { $_.IsAnimated }).Count
                Names                       = @($_.Group.Name)
            }
        }

    }

}
