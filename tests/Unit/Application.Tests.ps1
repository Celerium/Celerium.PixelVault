<#
.SYNOPSIS
    Unit tests for the portable application functions

.DESCRIPTION
    Tests platform detection, the per-user application folder, release lookup,
    version selection & fallback, installing, updating, & the latest + previous
    retention. Downloads & executables are mocked, no network access is needed

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Unit\Application.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the application tests against the source module

.LINK
    https://github.com/Celerium/Celerium.PixelVault
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget
)

BeforeAll {

    . (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $PreviousHome = $env:PIXELVAULT_HOME

    # Creates a fake installed version folder with a version manifest & an empty executable
    function Add-FakeVersion {
        param ([string]$Application, [string]$ExecutableName, [string]$VersionText)
        $Extension  = '.exe'
        $Directory  = Join-Path -Path (Get-PixelVaultApplicationPath -Name $Application) -ChildPath $VersionText
        New-Item -Path $Directory -ItemType Directory -Force | Out-Null
        New-Item -Path (Join-Path -Path $Directory -ChildPath "$ExecutableName$Extension") -ItemType File -Force | Out-Null
        [PSCustomObject]@{ Name = $Application; VersionText = $VersionText; Executable = "$ExecutableName$Extension"; Source = 'test'; InstalledOn = (Get-Date).ToString('o') } |
            ConvertTo-Json | Set-Content -LiteralPath (Join-Path -Path $Directory -ChildPath 'PixelVaultVersion.json')
        $Directory
    }

}

AfterAll {
    $env:PIXELVAULT_HOME = $PreviousHome
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] applications" {

    BeforeEach {
        $env:PIXELVAULT_HOME = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString('N'))
        InModuleScope -ModuleName $ModuleName { $script:PixelVaultExecutableCache = @{} }
    }

    Context 'Get-PixelVaultPlatform' {

        It 'Returns the Windows platform key & the executable extension' {
            $Platform = Get-PixelVaultPlatform
            $Platform.Key | Should -Be 'windows-x64'
            $Platform.ExecutableExtension | Should -Be '.exe'
        }

    }

    Context 'Get-PixelVaultApplicationPath' {

        It 'Uses PIXELVAULT_HOME' {
            Get-PixelVaultApplicationPath | Should -Be (Join-Path -Path $env:PIXELVAULT_HOME -ChildPath 'Applications')
            Get-PixelVaultApplicationPath -Name OxiPNG | Should -Be (Join-Path -Path (Join-Path -Path $env:PIXELVAULT_HOME -ChildPath 'Applications') -ChildPath 'OxiPNG')
        }

        It 'Uses the per-user LOCALAPPDATA folder by default' {
            $env:PIXELVAULT_HOME = $null
            Get-PixelVaultApplicationPath | Should -Be (Join-Path -Path (Join-Path -Path $env:LOCALAPPDATA -ChildPath 'Celerium.PixelVault') -ChildPath 'Applications')
        }

    }

    Context 'Get-PixelVaultApplicationRelease' {

        BeforeAll {
            $Assets = @(
                'ImageMagick-7.1.2-36-portable-Q16-HDRI-x64.7z', 'ImageMagick-7.1.2-36-portable-Q16-x64.7z', 'ImageMagick-7.1.2-36-portable-Q16-HDRI-x86.7z',
                'ImageMagick-7.1.2-36-portable-Q16-HDRI-arm64.7z', 'ImageMagick-7.1.2-36-portable-Q16-HDRI-linux-x64.tar.xz',
                'oxipng-10.2.1-x86_64-pc-windows-msvc.zip', 'oxipng-10.2.1-i686-pc-windows-msvc.zip', 'oxipng-10.2.1-x86_64-unknown-linux-musl.tar.gz'
            ) | ForEach-Object { [PSCustomObject]@{ name = $_; browser_download_url = "https://example.invalid/$_" } }
        }

        It 'Selects the <Application> build for <Key>' -ForEach @(
            @{ Application = 'ImageMagick'; Key = 'windows-x64';   Arch = 'x64';   Expected = 'ImageMagick-7.1.2-36-portable-Q16-HDRI-x64.7z';   VersionText = '7.1.2-36' }
            @{ Application = 'OxiPNG';      Key = 'windows-x64';   Arch = 'x64';   Expected = 'oxipng-10.2.1-x86_64-pc-windows-msvc.zip';        VersionText = '10.2.1' }
        ) {
            Mock -ModuleName $ModuleName Get-PixelVaultPlatform { [PSCustomObject]@{ OperatingSystem = 'windows'; Architecture = $Arch; Key = $Key; ExecutableExtension = '.exe' } }
            Mock -ModuleName $ModuleName Invoke-RestMethod { [PSCustomObject]@{ tag_name = 'test'; assets = $Assets } }

            $Release = Get-PixelVaultApplicationRelease -Name $Application
            $Release.FileName | Should -Be $Expected
            $Release.VersionText | Should -Be $VersionText
        }

        It 'Only lists 64-bit (x64) builds' {
            foreach ($Application in (Get-PixelVaultPreset -Section Applications).Values) {
                $Application.Assets.Keys | Should -Be 'windows-x64'
            }
        }

        It 'Throws for a platform without a portable build' {
            Mock -ModuleName $ModuleName Get-PixelVaultPlatform { [PSCustomObject]@{ OperatingSystem = 'windows'; Architecture = 'x86'; Key = 'windows-x86'; ExecutableExtension = '.exe' } }
            Mock -ModuleName $ModuleName Invoke-RestMethod { throw 'Should not be called' }

            { Get-PixelVaultApplicationRelease -Name ImageMagick } | Should -Throw '*windows-x86*'
        }

        It 'Picks the newest Gifsicle from the download page & skips bad links' {
            Mock -ModuleName $ModuleName Get-PixelVaultPlatform { [PSCustomObject]@{ OperatingSystem = 'windows'; Architecture = 'x64'; Key = 'windows-x64'; ExecutableExtension = '.exe' } }
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                [PSCustomObject]@{ Links = @('gifsicle-1.95-win64.zip', 'gifsicle-1.97-win64.zip', 'gifsicle-1.97-win32.zip', 'mailto:someone@example.invalid', 'http://[bad', '') | ForEach-Object { [PSCustomObject]@{ href = $_ } } }
            }

            $Release = Get-PixelVaultApplicationRelease -Name Gifsicle
            $Release.VersionText | Should -Be '1.97'
            $Release.Url | Should -Be 'https://eternallybored.org/misc/gifsicle/gifsicle-1.97-win64.zip'
        }

    }

    Context 'Resolve-PixelVaultExecutable & Set-PixelVaultApplicationVersion' {

        BeforeEach {
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '1.0.0' | Out-Null
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '2.0.0' | Out-Null
            Mock -ModuleName $ModuleName Get-PixelVaultExecutableVersion { [PSCustomObject]@{ VersionText = ($Path -replace '^.*[\\/](\d+\.\d+\.\d+)[\\/].*$', '$1'); Path = $Path } }
        }

        It 'Uses the latest version' {
            (Resolve-PixelVaultExecutable -Name OxiPNG).VersionText | Should -Be '2.0.0'
        }

        It 'Falls back to the previous version when the latest does not work' {
            Mock -ModuleName $ModuleName Get-PixelVaultExecutableVersion { if ($Path -like '*2.0.0*') { throw 'broken' }; [PSCustomObject]@{ VersionText = '1.0.0'; Path = $Path } }
            Mock -ModuleName $ModuleName Write-PixelVaultLog {}

            $Resolved = Resolve-PixelVaultExecutable -Name OxiPNG
            $Resolved.VersionText | Should -Be '1.0.0'
            $Resolved.Role | Should -Be 'Previous'
            Should -Invoke -ModuleName $ModuleName Write-PixelVaultLog -ParameterFilter { $Level -eq 'Warning' } -Times 1
        }

        It 'Uses the pinned previous version' {
            Set-PixelVaultApplicationVersion -Name OxiPNG -Version Previous | Out-Null
            (Resolve-PixelVaultExecutable -Name OxiPNG).VersionText | Should -Be '1.0.0'
            (Get-PixelVaultApplicationState -Name OxiPNG).Pin | Should -Be 'Previous'

            Set-PixelVaultApplicationVersion -Name OxiPNG -Version Auto | Out-Null
            (Resolve-PixelVaultExecutable -Name OxiPNG).VersionText | Should -Be '2.0.0'
        }

        It 'Does not save a pin to a version that is not installed' {
            Remove-Item -LiteralPath (Join-Path -Path (Get-PixelVaultApplicationPath -Name OxiPNG) -ChildPath '1.0.0') -Recurse -Force
            { Set-PixelVaultApplicationVersion -Name OxiPNG -Version Previous } | Should -Throw '*no `[ Previous `]*'
            (Get-PixelVaultApplicationState -Name OxiPNG).Pin | Should -Be 'Auto'
        }

        It 'Throws with the install command when nothing is installed' {
            { Resolve-PixelVaultExecutable -Name ImageMagick } | Should -Throw '*Install-PixelVaultApplication -Name ImageMagick*'
        }

    }

    Context 'Update-PixelVaultApplication' {

        BeforeEach {
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '1.0.0' | Out-Null
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '2.0.0' | Out-Null

            Mock -ModuleName $ModuleName Get-PixelVaultApplicationRelease {
                [PSCustomObject]@{ Name = 'OxiPNG'; PlatformKey = 'windows-x64'; VersionText = '3.0.0'; Version = [version]'3.0.0'; FileName = 'oxipng-3.0.0.zip'; Url = 'https://example.invalid/oxipng-3.0.0.zip' }
            }
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                $Content = Join-Path -Path (Split-Path -Path $OutFile -Parent) -ChildPath 'content'
                $Folder  = Join-Path -Path $Content -ChildPath 'oxipng-3.0.0'
                New-Item -Path $Folder -ItemType Directory -Force | Out-Null
                New-Item -Path (Join-Path -Path $Folder -ChildPath 'oxipng.exe') -ItemType File -Force | Out-Null
                Compress-Archive -Path $Folder -DestinationPath $OutFile -Force
            }
            Mock -ModuleName $ModuleName Get-PixelVaultExecutableVersion {
                $Text = ($Path -replace '^.*[\\/]oxipng-(\d+\.\d+\.\d+)[\\/].*$', '$1') -replace '^.*[\\/](\d+\.\d+\.\d+)[\\/].*$', '$1'
                [PSCustomObject]@{ VersionText = $Text; Version = [version]$Text; Path = $Path }
            }
        }

        It 'Installs the new version & keeps only the latest & previous versions' {
            $Result = Update-PixelVaultApplication -Name OxiPNG -Confirm:$false
            $Result.Status | Should -Be 'Updated'
            $Result.Version | Should -Be '3.0.0'
            $Result.PreviousVersion | Should -Be '2.0.0'

            (Get-PixelVaultApplicationState -Name OxiPNG).Versions.VersionText | Should -Be @('3.0.0', '2.0.0')
            Join-Path -Path (Get-PixelVaultApplicationPath -Name OxiPNG) -ChildPath '1.0.0' | Should -Not -Exist
        }

        It 'Does nothing when the latest version is installed' {
            Update-PixelVaultApplication -Name OxiPNG -Confirm:$false | Out-Null
            (Update-PixelVaultApplication -Name OxiPNG -Confirm:$false).Status | Should -Be 'UpToDate'
            Should -Invoke -ModuleName $ModuleName Invoke-WebRequest -Times 1 -Exactly
        }

        It 'Downloads nothing with -WhatIf' {
            (Update-PixelVaultApplication -Name OxiPNG -WhatIf).Status | Should -Be 'Skipped'
            Should -Invoke -ModuleName $ModuleName Invoke-WebRequest -Times 0 -Exactly
        }

    }

    Context 'Install-PixelVaultApplication & Get-PixelVaultApplication' {

        It 'Leaves an installed application alone' {
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '2.0.0' | Out-Null
            Mock -ModuleName $ModuleName Update-PixelVaultApplication {}

            (Install-PixelVaultApplication -Name OxiPNG).Status | Should -Be 'AlreadyInstalled'
            Should -Invoke -ModuleName $ModuleName Update-PixelVaultApplication -Times 0 -Exactly
        }

        It 'Installs a missing application' {
            Mock -ModuleName $ModuleName Update-PixelVaultApplication { [PSCustomObject]@{ Name = $Name[0]; Status = 'Installed' } }

            (Install-PixelVaultApplication -Name OxiPNG -Confirm:$false).Status | Should -Be 'Installed'
            Should -Invoke -ModuleName $ModuleName Update-PixelVaultApplication -Times 1 -Exactly
        }

        It 'Shows applications that are not installed' {
            $Row = Get-PixelVaultApplication -Name ImageMagick
            $Row.Status | Should -Be 'NotInstalled'
            $Row.Message | Should -BeLike '*Install-PixelVaultApplication*'
        }

        It 'Shows the latest & previous versions & which one is active' {
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '1.0.0' | Out-Null
            Add-FakeVersion -Application OxiPNG -ExecutableName oxipng -VersionText '2.0.0' | Out-Null
            Mock -ModuleName $ModuleName Get-PixelVaultExecutableVersion { [PSCustomObject]@{ VersionText = 'x'; Path = $Path } }

            $Rows = @(Get-PixelVaultApplication -Name OxiPNG)
            $Rows.Role | Should -Be @('Latest', 'Previous')
            ($Rows | Where-Object Active).Version | Should -Be '2.0.0'
        }

    }

    Context 'Expand-PixelVaultArchive' {

        It 'Returns the single top-level folder of an archive' {
            $Source = Join-Path -Path $TestDrive -ChildPath 'tool-1.0'
            New-Item -Path $Source -ItemType Directory -Force | Out-Null
            Set-Content -LiteralPath (Join-Path -Path $Source -ChildPath 'tool.txt') -Value 'x'
            Compress-Archive -Path $Source -DestinationPath (Join-Path -Path $TestDrive -ChildPath 'tool.zip') -Force

            $Root = Expand-PixelVaultArchive -Path (Join-Path -Path $TestDrive -ChildPath 'tool.zip') -DestinationPath (Join-Path -Path $TestDrive -ChildPath 'out') -Confirm:$false
            Split-Path -Path $Root -Leaf | Should -Be 'tool-1.0'
            Join-Path -Path $Root -ChildPath 'tool.txt' | Should -Exist
        }

        It 'Throws for an unsupported archive' {
            $File = Join-Path -Path $TestDrive -ChildPath 'tool.rar'
            Set-Content -LiteralPath $File -Value 'x'
            { Expand-PixelVaultArchive -Path $File -DestinationPath (Join-Path -Path $TestDrive -ChildPath 'rar') -Confirm:$false } | Should -Throw '*not supported*'
        }

    }

}
