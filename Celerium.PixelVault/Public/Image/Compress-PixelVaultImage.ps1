function Compress-PixelVaultImage {
<#
    .SYNOPSIS
        Compresses images, losslessly by default

    .DESCRIPTION
        The Compress-PixelVaultImage function makes PNG, GIF, and WebP images
        smaller. The result is written to a new file, the source is not changed

        Lossless (default), every pixel is kept:
            PNG  - OxiPNG
            GIF  - Gifsicle -O3, or ImageMagick when Gifsicle is not installed
            WebP - re-encoded as lossless WebP, -OptimizationLevel sets the
                   encoder method (6 is the smallest but can take a minute
                   for a large animation)

        Lossy (-Lossy), smaller files with some loss of detail. -Quality sets
        how much is kept:
            PNG  - the colors are reduced (Quality 100 = 256 colors, 50 = 32)
                   with ImageMagick, then OxiPNG compresses the result
            GIF  - Gifsicle --lossy (Quality 100 = 0, 80 = 40)
            WebP - lossy WebP at the given quality

        When a lossless result is not smaller than the source the source is
        kept as it is. Other formats are copied without changes

    .PARAMETER Path
        One or more images

    .PARAMETER OutputPath
        The folder to write to, if not defined a "converted" folder next to each
        source image is used

    .PARAMETER Lossy
        Uses lossy compression

    .PARAMETER Quality
        With -Lossy, how much detail to keep from 1 (smallest) to 100 (best)

    .PARAMETER OptimizationLevel
        How hard to compress from 0 (fastest) to 6 (smallest). It is the OxiPNG
        optimization level for PNG files & the encoder method for WebP files

    .PARAMETER StripMetadata
        Which metadata to remove from PNG files

        Acceptable values:
            'Safe', 'All', 'None'

        'Safe' removes metadata that does not change how the image looks &
        keeps color profiles

    .PARAMETER Force
        Allows the output file to replace the source file. Only use it on
        working copies, never on originals

    .EXAMPLE
        Compress-PixelVaultImage -Path 'C:\Images\converted'

        Losslessly compresses every image & writes the results to
        C:\Images\converted\converted

    .EXAMPLE
        Get-ChildItem 'C:\Images\Final' -File | Compress-PixelVaultImage -OutputPath 'C:\Images\Small' -Lossy -Quality 70

        Writes lossy, smaller copies of every image

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Image/Compress-PixelVaultImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Compress-PVImage')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$OutputPath,

        [Parameter(Mandatory = $false)]
        [switch]$Lossy,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int]$Quality = 80,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 6)]
        [int]$OptimizationLevel = 4,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Safe', 'All', 'None')]
        [string]$StripMetadata = 'Safe',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    begin {

        $HasGifsicle = $true
        try { Resolve-PixelVaultExecutable -Name Gifsicle -WarningAction SilentlyContinue | Out-Null }
        catch {
            $HasGifsicle = $false
            Write-PixelVaultLog -Message 'Gifsicle is not installed, GIF files are compressed with ImageMagick' -Level Debug
        }

        $Colors         = [int][Math]::Pow(2, 1 + [Math]::Round(7 * $Quality / 100))
        $GifLossiness   = [int](100 - $Quality) * 2

    }

    process {

        foreach ($Item in @(Get-PixelVaultAspectRatio -Path $Path)) {

            $Workspace = $null

            try {

                $Extension      = [System.IO.Path]::GetExtension($Item.FullName).ToLowerInvariant()
                $Destination    = Resolve-PixelVaultOutputFile -SourcePath $Item.FullName -OutputPath $OutputPath -Extension $Extension -Force:$Force
                $Mode           = if ($Lossy) { 'lossy' } else { 'lossless' }

                if (-not $PSCmdlet.ShouldProcess($Destination, "Compress [ $($Item.Name) ] [ $Mode ]")) { continue }

                Write-PixelVaultLog -Message "Compressing [ $($Item.Name) ] [ $($Item.Format) ] [ $Mode ]"

                $Workspace  = New-PixelVaultWorkspace -SourcePath $Item.FullName -Confirm:$false -WhatIf:$false
                $WorkOutput = Join-Path -Path $Workspace.Path -ChildPath ('output' + $Extension)
                $Status     = 'Compressed'
                $Tool       = $null

                switch ($Item.Format) {

                    'PNG' {

                        $PngInput = $Workspace.InputPath

                        if ($Lossy) {
                            $PngInput = Join-Path -Path $Workspace.Path -ChildPath 'quantized.png'
                            Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList @($Workspace.InputPath, '-dither', 'FloydSteinberg', '-colors', "$Colors", "PNG:$PngInput") | Out-Null
                        }

                        $OxiArguments = [System.Collections.Generic.List[string]]::new()
                        foreach ($Argument in @('-o', "$OptimizationLevel")) { $OxiArguments.Add($Argument) }
                        if ($StripMetadata -ne 'None') { $OxiArguments.Add('--strip'); $OxiArguments.Add($StripMetadata.ToLowerInvariant()) }
                        foreach ($Argument in @('--out', $WorkOutput, $PngInput)) { $OxiArguments.Add($Argument) }

                        Invoke-PixelVaultExecutable -Name OxiPNG -ArgumentList $OxiArguments.ToArray() | Out-Null
                        $Tool = 'OxiPNG'

                    }

                    'GIF' {

                        if ($HasGifsicle) {
                            $GifArguments = @('-O3', '--no-warnings')
                            if ($Lossy) { $GifArguments += "--lossy=$GifLossiness" }
                            $GifArguments += @($Workspace.InputPath, '-o', $WorkOutput)

                            Invoke-PixelVaultExecutable -Name Gifsicle -ArgumentList $GifArguments | Out-Null
                            $Tool = 'Gifsicle'
                        }
                        else {
                            $GifArguments = @($Workspace.InputPath, '-coalesce')
                            if ($Lossy) { $GifArguments += @('-colors', "$Colors") }
                            $GifArguments += @('-layers', 'Optimize', "GIF:$WorkOutput")

                            Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $GifArguments | Out-Null
                            $Tool = 'ImageMagick'
                        }

                    }

                    'WEBP' {

                        $WebpArguments = if ($Lossy) {
                            @($Workspace.InputPath, '-quality', "$Quality", '-define', "webp:method=$OptimizationLevel", "WEBP:$WorkOutput")
                        }
                        else {
                            @($Workspace.InputPath, '-define', 'webp:lossless=true', '-define', 'webp:exact=true', '-define', "webp:method=$OptimizationLevel", '-quality', '100', "WEBP:$WorkOutput")
                        }

                        Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $WebpArguments | Out-Null
                        $Tool = 'ImageMagick'

                    }

                    default {
                        $Status = 'Unsupported'
                        Write-PixelVaultLog -Message "[ $($Item.Format) ] images are not compressed, [ $($Item.Name) ] is copied as it is" -Indent
                        Copy-Item -LiteralPath $Workspace.InputPath -Destination $WorkOutput -Force
                    }

                }

                # A lossless result that is not smaller is replaced by the source
                if ($Status -eq 'Compressed' -and -not $Lossy -and (Get-Item -LiteralPath $WorkOutput).Length -ge $Item.Bytes) {
                    $Status = 'AlreadyOptimal'
                    Copy-Item -LiteralPath $Workspace.InputPath -Destination $WorkOutput -Force
                }

                New-Item -Path (Split-Path -Path $Destination -Parent) -ItemType Directory -Force | Out-Null
                Move-Item -LiteralPath $WorkOutput -Destination $Destination -Force

                $Bytes = (Get-Item -LiteralPath $Destination).Length

                Write-PixelVaultLog -Message "[ $($Item.Bytes) ] bytes to [ $Bytes ] bytes [ $Status ]" -Indent

                [PSCustomObject]@{
                    PSTypeName      = 'PixelVault.CompressResult'
                    Name            = Split-Path -Path $Destination -Leaf
                    Step            = 'Compress'
                    Status          = $Status
                    Lossy           = [bool]$Lossy
                    Tool            = $Tool
                    Format          = $Item.Format
                    SourceBytes     = $Item.Bytes
                    Bytes           = $Bytes
                    SavedPercent    = if ($Item.Bytes -gt 0) { [Math]::Round((1 - $Bytes / $Item.Bytes) * 100, 2) } else { 0 }
                    SourcePath      = $Item.FullName
                    FullName        = $Destination
                }

            }
            catch {
                Write-Error -Message "Compressing [ $($Item.FullName) ] failed [ $($_.Exception.Message) ]"
            }
            finally {
                if ($Workspace -and (Test-Path -LiteralPath $Workspace.Path)) {
                    Remove-Item -LiteralPath $Workspace.Path -Recurse -Force -ErrorAction SilentlyContinue
                }
            }

        }

    }

}
