function Get-PixelVaultPlatform {
<#
    .SYNOPSIS
        Gets the platform of this 64-bit (x64) Windows computer

    .DESCRIPTION
        The Get-PixelVaultPlatform function returns the platform of this
        computer. Celerium.PixelVault supports 64-bit (x64) Windows only, the
        function throws on 32-bit & Arm Windows & on any other operating system

        The Key property is always 'windows-x64', it selects the portable x64
        application builds listed in the PixelVaultPresets.psd1 data file

    .EXAMPLE
        Get-PixelVaultPlatform

        Returns the platform information of this computer

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPlatform.html
#>

    [CmdletBinding()]
    [Alias('Get-PVPlatform')]
    [OutputType([PSCustomObject])]
    param ()

    process {

        if ($PSVersionTable.PSEdition -ne 'Desktop' -and -not $IsWindows) {
            throw 'Celerium.PixelVault supports Windows only'
        }

        $Architecture = $null
        try { $Architecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() }
        catch { Write-PixelVaultLog -Message "RuntimeInformation is not available [ $($_.Exception.Message) ]" -Level Debug }

        if (-not $Architecture) {
            $Architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
        }

        $Architecture = switch -Regex ($Architecture) {
            '^(X64|AMD64)$' { 'x64' }
            '^(Arm64)$'     { 'arm64' }
            '^(X86)$'       { 'x86' }
            default         { "$_".ToLowerInvariant() }
        }

        if ($Architecture -ne 'x64') {
            throw "Celerium.PixelVault supports 64-bit (x64) Windows only, this computer is [ $Architecture ]"
        }

        [PSCustomObject]@{
            PSTypeName          = 'PixelVault.Platform'
            OperatingSystem     = 'windows'
            Architecture        = $Architecture
            Key                 = 'windows-x64'
            ExecutableExtension = '.exe'
            PowerShellEdition   = $PSVersionTable.PSEdition
            PowerShellVersion   = $PSVersionTable.PSVersion.ToString()
        }

    }

}
