function Copy-PixelVaultImage {
<#
    .SYNOPSIS
        Copies an image to a new path, converting it to another format if needed

    .DESCRIPTION
        The Copy-PixelVaultImage function is used when an image command has
        nothing to change, such as an image that is already transparent

        When the source already has the extension of the output format the file
        is copied as it is, otherwise ImageMagick converts it losslessly so the
        result can be passed to the next command

    .PARAMETER SourcePath
        The image to copy

    .PARAMETER DestinationPath
        The full path of the copy

    .PARAMETER OutputFormat
        The output format object from Get-PixelVaultOutputFormat

    .PARAMETER IsAnimated
        Whether the image has more than one frame

    .EXAMPLE
        Copy-PixelVaultImage -SourcePath $In -DestinationPath $Out -OutputFormat (Get-PixelVaultOutputFormat -IsAnimated $false)

        Copies or converts the image to PNG

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Copy-PixelVaultImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Copy-PVImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$SourcePath,

        [Parameter(Mandatory = $true, Position = 1)]
        [string]$DestinationPath,

        [Parameter(Mandatory = $true)]
        [PSCustomObject]$OutputFormat,

        [Parameter(Mandatory = $false)]
        [bool]$IsAnimated = $false
    )

    process {

        if (-not $PSCmdlet.ShouldProcess($DestinationPath, "Copy [ $SourcePath ]")) { return }

        $SourceExtension = [System.IO.Path]::GetExtension($SourcePath).ToLowerInvariant()

        if ($SourceExtension -eq $OutputFormat.Extension) {
            Copy-Item -LiteralPath $SourcePath -Destination $DestinationPath -Force
            return
        }

        $Arguments = [System.Collections.Generic.List[string]]::new()
        $Arguments.Add($SourcePath)
        if ($IsAnimated) { $Arguments.Add('-coalesce') }
        foreach ($Argument in $OutputFormat.EncoderArguments) { $Arguments.Add($Argument) }
        $Arguments.Add("$($OutputFormat.Prefix)$DestinationPath")

        Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $Arguments.ToArray() | Out-Null

    }

}
