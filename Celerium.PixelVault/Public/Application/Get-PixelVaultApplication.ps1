function Get-PixelVaultApplication {
<#
    .SYNOPSIS
        Shows the installed portable applications & which version is used

    .DESCRIPTION
        The Get-PixelVaultApplication function returns one object for each
        installed version of each application, whether it works, and whether it
        is the version Celerium.PixelVault uses

        Applications that are not installed are returned with the NotInstalled
        status & the command to install them

    .PARAMETER Name
        The applications to show, if not defined all applications are shown

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .EXAMPLE
        Get-PixelVaultApplication

        Shows every installed application version

    .EXAMPLE
        Get-PixelVaultApplication -Name ImageMagick | Where-Object Active

        Shows the ImageMagick version that is used

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Application/Get-PixelVaultApplication.html
#>

    [CmdletBinding()]
    [Alias('Get-PVApplication')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string[]]$Name = @('ImageMagick', 'OxiPNG', 'Gifsicle')
    )

    process {

        foreach ($ApplicationName in $Name) {

            $State  = Get-PixelVaultApplicationState -Name $ApplicationName
            $Active = $null
            try { $Active = Resolve-PixelVaultExecutable -Name $ApplicationName -NoCache -WarningAction SilentlyContinue }
            catch { Write-PixelVaultLog -Message "No working [ $ApplicationName ] [ $($_.Exception.Message) ]" -Level Debug }

            if ($State.Versions.Count -eq 0) {

                [PSCustomObject]@{
                    PSTypeName  = 'PixelVault.Application'
                    Name        = $ApplicationName
                    Version     = $null
                    Role        = $null
                    Active      = $false
                    Healthy     = $false
                    Pin         = $State.Pin
                    Status      = 'NotInstalled'
                    Path        = $null
                    Message     = "Run [ Install-PixelVaultApplication -Name $ApplicationName ]"
                }

                continue

            }

            for ($Index = 0; $Index -lt $State.Versions.Count; $Index++) {

                $Item       = $State.Versions[$Index]
                $Healthy    = $true
                $Message    = $null

                try { Get-PixelVaultExecutableVersion -Name $ApplicationName -Path $Item.Executable | Out-Null }
                catch {
                    $Healthy = $false
                    $Message = $_.Exception.Message
                }

                [PSCustomObject]@{
                    PSTypeName  = 'PixelVault.Application'
                    Name        = $ApplicationName
                    Version     = $Item.VersionText
                    Role        = switch ($Index) { 0 { 'Latest' } 1 { 'Previous' } default { 'Extra' } }
                    Active      = [bool]($Active -and $Active.Path -eq $Item.Executable)
                    Healthy     = $Healthy
                    Pin         = $State.Pin
                    Status      = if ($Healthy) { 'Installed' } else { 'Broken' }
                    Path        = $Item.Executable
                    Message     = $Message
                }

            }

        }

    }

}
