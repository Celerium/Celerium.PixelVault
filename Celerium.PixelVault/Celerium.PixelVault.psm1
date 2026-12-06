# Celerium.PixelVault - development loader
#
# Dot-sources every function in the Private & Public folders. The built module
# (build/Celerium.PixelVault/{Version}) combines these files into one psm1, the
# platform check below is added to the top of it by build/Invoke-ModuleBuild.ps1

#Region     [ Platform check ]

if ($PSVersionTable.PSEdition -ne 'Desktop' -and -not $IsWindows) {
    throw 'Celerium.PixelVault supports Windows only'
}

# Reads the architecture of Windows itself, so a 32-bit PowerShell on x64 Windows is allowed
$OSArchitecture = try { [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() }
                  catch { if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE } }

if ($OSArchitecture -notin @('X64', 'AMD64')) {
    throw "Celerium.PixelVault supports 64-bit (x64) Windows only, this computer is [ $OSArchitecture ]"
}

Remove-Variable -Name OSArchitecture -ErrorAction SilentlyContinue

#EndRegion  [ Platform check ]

$ModuleScripts = @(
    Get-ChildItem -Path (Join-Path -Path $PSScriptRoot -ChildPath 'Private'), (Join-Path -Path $PSScriptRoot -ChildPath 'Public') -Filter '*.ps1' -File -Recurse |
        Sort-Object -Property FullName
)

foreach ($ModuleScript in $ModuleScripts) {
    . $ModuleScript.FullName
}

Remove-Variable -Name ModuleScripts, ModuleScript -ErrorAction SilentlyContinue
