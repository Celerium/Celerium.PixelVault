function Resolve-PixelVaultOutputFile {
<#
    .SYNOPSIS
        Works out the path an image command writes its result to

    .DESCRIPTION
        The Resolve-PixelVaultOutputFile function returns the full path of the
        output file of an image command. The file keeps the base name of the
        source & gets the extension of the output format

        When no output folder is given, a "converted" folder next to the source
        image is used

        It throws when the output path is the source file itself, so an
        original image is never overwritten. Use -Force only for working copies

    .PARAMETER SourcePath
        The source image

    .PARAMETER OutputPath
        The folder to write to, if not defined a "converted" folder next to the
        source image is used

    .PARAMETER Extension
        The extension of the output file, such as '.png'

    .PARAMETER Force
        Allows the output path to be the source file

    .EXAMPLE
        Resolve-PixelVaultOutputFile -SourcePath 'C:\Images\card.gif' -Extension '.webp'

        Returns C:\Images\converted\card.webp

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultOutputFile.html
#>

    [CmdletBinding()]
    [Alias('Resolve-PVOutputFile')]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string]$SourcePath,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$OutputPath,

        [Parameter(Mandatory = $true)]
        [ValidatePattern('^\.[A-Za-z0-9]+$')]
        [string]$Extension,

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    process {

        $Source = Get-Item -LiteralPath $SourcePath -ErrorAction Stop

        $Folder = if ($OutputPath) {
            $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
        }
        else {
            Join-Path -Path $Source.DirectoryName -ChildPath 'converted'
        }

        if (Test-Path -LiteralPath $Folder -PathType Leaf) {
            throw "The output path [ $Folder ] is a file, it must be a folder"
        }

        $Destination = [System.IO.Path]::GetFullPath((Join-Path -Path $Folder -ChildPath ($Source.BaseName + $Extension)))

        # Windows paths are not case sensitive
        if (-not $Force -and [string]::Equals($Destination, $Source.FullName, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Writing to [ $Destination ] would overwrite the source image, use a different -OutputPath (use -Force only for working copies)"
        }

        $Destination

    }

}
