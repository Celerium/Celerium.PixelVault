function Expand-PixelVaultArchive {
<#
    .SYNOPSIS
        Extracts a downloaded application archive

    .DESCRIPTION
        The Expand-PixelVaultArchive function extracts zip and 7z archives into
        a folder and returns the folder that holds the extracted files. When the
        archive has a single top-level folder, that folder is returned

        Zip files are extracted with Expand-Archive. 7z files are extracted with
        the bsdtar (tar.exe) built into Windows 10 1803 & later

    .PARAMETER Path
        The archive to extract

    .PARAMETER DestinationPath
        The folder to extract the archive into, it is created when it does not
        exist

    .EXAMPLE
        Expand-PixelVaultArchive -Path 'C:\Temp\oxipng.zip' -DestinationPath 'C:\Temp\oxipng'

        Extracts the archive & returns the extracted folder

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Expand-PixelVaultArchive.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Expand-PVArchive')]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string]$Path,

        [Parameter(Mandatory = $true, Position = 1)]
        [string]$DestinationPath
    )

    process {

        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            throw "The archive [ $Path ] was not found"
        }

        if ($Path -notmatch '\.(zip|7z)$') {
            throw "The archive type of [ $Path ] is not supported"
        }

        if (-not $PSCmdlet.ShouldProcess($DestinationPath, "Extract [ $Path ]")) { return }

        New-Item -Path $DestinationPath -ItemType Directory -Force | Out-Null

        if ($Path -match '\.zip$') {
            Expand-Archive -LiteralPath $Path -DestinationPath $DestinationPath -Force
        }
        else {

            $Tar = Join-Path -Path $env:SystemRoot -ChildPath 'System32\tar.exe'
            if (-not (Test-Path -LiteralPath $Tar -PathType Leaf)) {
                throw "The Windows tar.exe is required to extract [ $Path ] but was not found at [ $Tar ]"
            }

            Write-PixelVaultLog -Message "Extracting [ $Path ] with [ $Tar ]" -Indent

            $PreviousPreference     = $ErrorActionPreference
            $ErrorActionPreference  = 'Continue'
            try {
                $Output     = @(& $Tar -xf $Path -C $DestinationPath 2>&1 | ForEach-Object { "$_" })
                $ExitCode   = $LASTEXITCODE
            }
            finally {
                $ErrorActionPreference = $PreviousPreference
            }

            if ($ExitCode -ne 0) {
                throw "Extracting [ $Path ] failed with exit code [ $ExitCode ] [ $($Output -join ' ') ]"
            }

        }

        $Items = @(Get-ChildItem -LiteralPath $DestinationPath -Force)
        if ($Items.Count -eq 1 -and $Items[0].PSIsContainer) {
            return $Items[0].FullName
        }

        return (Get-Item -LiteralPath $DestinationPath).FullName

    }

}
