function New-PixelVaultWorkspace {
<#
    .SYNOPSIS
        Creates a temporary folder with a working copy of an image

    .DESCRIPTION
        The New-PixelVaultWorkspace function creates an empty temporary folder
        and copies the source image into it with a plain ASCII name

        Every image command works on this copy, so the original file is never
        opened for writing, and file names with spaces, brackets, or non-ASCII
        characters cannot be misread by the applications

        The caller removes the folder when it is done

    .PARAMETER SourcePath
        The image to copy

    .EXAMPLE
        $Workspace = New-PixelVaultWorkspace -SourcePath 'C:\Images\card.png'

        Creates a temporary folder that holds input.png

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/New-PixelVaultWorkspace.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('New-PVWorkspace')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [Alias('FullName')]
        [string]$SourcePath
    )

    process {

        $Source         = Get-Item -LiteralPath $SourcePath -ErrorAction Stop
        $WorkspacePath  = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ('PixelVault-' + [guid]::NewGuid().ToString('N'))
        $InputPath      = Join-Path -Path $WorkspacePath -ChildPath ('input' + $Source.Extension.ToLowerInvariant())

        if ($PSCmdlet.ShouldProcess($WorkspacePath, 'Create a temporary workspace')) {
            New-Item -Path $WorkspacePath -ItemType Directory -Force | Out-Null
            Copy-Item -LiteralPath $Source.FullName -Destination $InputPath -Force
        }

        [PSCustomObject]@{
            Path        = $WorkspacePath
            InputPath   = $InputPath
            Source      = $Source
        }

    }

}
