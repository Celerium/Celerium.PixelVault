<#
.SYNOPSIS
    Integration tests that run the image commands with the portable applications

.DESCRIPTION
    Runs every image command against the example images in
    examples\Images\Original (copied to a temporary folder) and checks the
    results with ImageMagick. The originals are never changed

    The tests are tagged 'Integration' and are skipped when ImageMagick &
    OxiPNG are not installed (see Install-PixelVaultApplication)

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Integration\Image.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the integration tests against the source module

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

BeforeDiscovery {

    . (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $SkipIntegration = $false
    try {
        Resolve-PixelVaultExecutable -Name ImageMagick -NoCache | Out-Null
        Resolve-PixelVaultExecutable -Name OxiPNG -NoCache | Out-Null
    }
    catch { $SkipIntegration = $true }

}

BeforeAll {

    . (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $Card       = 'Squirtle-Base-Base-7-63-Common-1999-01-09.png'
    $Rounded    = 'Squirtle-Sun & Moon-Team Up-7-22-Common-2019-02-01.png'
    $Sprite     = '1.png'
    $Animation  = 'Squirtle-7-Showdown.gif'

    function Invoke-Magick {
        param ([string[]]$ArgumentList)
        $Output = @(Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList $ArgumentList -AllowExitCode 1)
        if ($Output.Count -gt 0) { "$($Output[-1])".Trim() }
    }

    function Get-Alpha {
        param ([string]$Path, [int]$X, [int]$Y)
        [double]::Parse((Invoke-Magick @("$Path[0]", '-alpha', 'set', '-format', "%[fx:p{$X,$Y}.a]", 'info:')), [System.Globalization.CultureInfo]::InvariantCulture)
    }

    function Get-FileHashTable {
        param ([string]$Path)
        $Table = @{}
        Get-ChildItem -LiteralPath $Path -File | ForEach-Object { $Table[$_.Name] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash }
        $Table
    }

    # Every test works on copies of the examples
    $Work = Join-Path -Path $TestDrive -ChildPath 'Original'
    New-Item -Path $Work -ItemType Directory -Force | Out-Null
    foreach ($Name in @($Card, $Rounded, $Sprite, $Animation)) {
        Copy-Item -LiteralPath (Join-Path -Path $ExamplePath -ChildPath $Name) -Destination $Work
    }

    # A full-bleed card on a white background
    $Padded = Join-Path -Path $TestDrive -ChildPath 'padded.png'
    Invoke-Magick @((Join-Path -Path $Work -ChildPath $Card), '-bordercolor', 'white', '-border', '30', $Padded) | Out-Null

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] image commands" -Tag 'Integration' -Skip:$SkipIntegration {

    Context 'Get-PixelVaultAspectRatio' {

        BeforeAll {
            $All = @(Get-PixelVaultAspectRatio -Path $ExamplePath)
        }

        It 'Reads every example image' {
            $Expected = @(Get-ChildItem -LiteralPath $ExamplePath -File | Where-Object { $_.Extension -in (Get-PixelVaultPreset).SupportedExtensions })
            $All.Count | Should -Be $Expected.Count
        }

        It 'Reports a square-cornered card' {
            $Item = $All | Where-Object Name -eq $Card
            $Item.Width | Should -Be 600
            $Item.Height | Should -Be 825
            $Item.CornerAlpha | Should -Be 1
            $Item.NearestStandard | Should -Be 'Card-Standard'
        }

        It 'Reports an animated GIF' {
            $Item = $All | Where-Object Name -eq $Animation
            $Item.IsAnimated | Should -BeTrue
            $Item.Frames | Should -Be 29
            $Item.Width | Should -Be 53
            $Item.Height | Should -Be 54
        }

        It 'Reports a transparent sprite' {
            $Item = $All | Where-Object Name -eq $Sprite
            $Item.HasAlpha | Should -BeTrue
            $Item.AspectRatioCommon | Should -Be '1:1'
        }

        It 'Groups the images by aspect ratio' {
            $Summary = @(Get-PixelVaultAspectRatio -Path $ExamplePath -Summary)
            ($Summary | Measure-Object -Property Count -Sum).Sum | Should -Be $All.Count
            ($Summary | Where-Object AspectRatioCommon -eq '1:1').Count | Should -Be 9
        }

        It 'Skips converted folders' {
            $Folder = Join-Path -Path $TestDrive -ChildPath 'skip'
            New-Item -Path (Join-Path -Path $Folder -ChildPath 'converted') -ItemType Directory -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path -Path $Work -ChildPath $Sprite) -Destination $Folder
            Copy-Item -LiteralPath (Join-Path -Path $Work -ChildPath $Sprite) -Destination (Join-Path -Path $Folder -ChildPath 'converted')
            @(Get-PixelVaultAspectRatio -Path $Folder -Recurse).Count | Should -Be 1
        }

    }

    Context 'Set-PixelVaultTransparent' {

        It 'Removes a background around the card' {
            $Result = Set-PixelVaultTransparent -Path $Padded -OutputPath (Join-Path -Path $TestDrive -ChildPath 'transparent')
            $Result.Status | Should -Be 'Transparent'
            Get-Alpha -Path $Result.FullName -X 0 -Y 0 | Should -Be 0
            Get-Alpha -Path $Result.FullName -X 330 -Y 440 | Should -Be 1
        }

        It 'Leaves a full-bleed card alone' {
            (Set-PixelVaultTransparent -Path (Join-Path -Path $Work -ChildPath $Card) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'transparent')).Status | Should -Be 'NoBackground'
        }

        It 'Leaves an image that is already transparent alone' {
            (Set-PixelVaultTransparent -Path (Join-Path -Path $Work -ChildPath $Sprite) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'transparent')).Status | Should -Be 'AlreadyTransparent'
        }

        It 'Removes a given background color' {
            $Result = Set-PixelVaultTransparent -Path $Padded -BackgroundColor white -OutputPath (Join-Path -Path $TestDrive -ChildPath 'transparent-white')
            $Result.BackgroundColor | Should -Be 'white'
            Get-Alpha -Path $Result.FullName -X 5 -Y 5 | Should -Be 0
        }

    }

    Context 'Set-PixelVaultRoundedCorners' {

        It 'Rounds the corners of a square-cornered card' {
            $Result = Set-PixelVaultRoundedCorners -Path (Join-Path -Path $Work -ChildPath $Card) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'rounded')
            $Result.Status | Should -Be 'Rounded'
            $Result.CornerRadius | Should -Be 29
            Get-Alpha -Path $Result.FullName -X 0 -Y 0 | Should -Be 0
            Get-Alpha -Path $Result.FullName -X 599 -Y 824 | Should -Be 0
            Get-Alpha -Path $Result.FullName -X 300 -Y 0 | Should -Be 1
            (Get-PixelVaultAspectRatio -Path $Result.FullName).Width | Should -Be 600
        }

        It 'Leaves a card that is already rounded alone' {
            (Set-PixelVaultRoundedCorners -Path (Join-Path -Path $Work -ChildPath $Rounded) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'rounded')).Status | Should -Be 'AlreadyRounded'
        }

        It 'Leaves an image that is not card shaped alone' {
            $Result = Set-PixelVaultRoundedCorners -Path $Padded -Tolerance 0.1 -OutputPath (Join-Path -Path $TestDrive -ChildPath 'rounded')
            $Result.Status | Should -Be 'NotCardShaped'
        }

        It 'Rounds a card on a transparent canvas' {
            $Transparent = Set-PixelVaultTransparent -Path $Padded -OutputPath (Join-Path -Path $TestDrive -ChildPath 'canvas')
            (Set-PixelVaultRoundedCorners -Path $Transparent.FullName -OutputPath (Join-Path -Path $TestDrive -ChildPath 'canvas-rounded')).Status | Should -Be 'Rounded'
        }

    }

    Context 'Resize-PixelVaultImage' {

        It 'Centers a card on the default 600x960 canvas' {
            $Result = Resize-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Rounded) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'resized')
            $Result.Width | Should -Be 600
            $Result.Height | Should -Be 960

            $Info = Get-PixelVaultAspectRatio -Path $Result.FullName
            $Bounds = Get-PixelVaultContentBounds -Path $Result.FullName -Width $Info.Width -Height $Info.Height
            [Math]::Abs($Bounds.X - (600 - $Bounds.X - $Bounds.Width)) | Should -BeLessOrEqual 1
            [Math]::Abs($Bounds.Y - (960 - $Bounds.Y - $Bounds.Height)) | Should -BeLessOrEqual 1
        }

        It 'Scales pixel art by a whole number with nearest neighbor' {
            $Result = Resize-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Sprite) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'resized')
            $Result.Filter | Should -Be 'Point'
            $Source = Get-PixelVaultAspectRatio -Path (Join-Path -Path $Work -ChildPath $Sprite)
            $Bounds = Get-PixelVaultContentBounds -Path (Join-Path -Path $Work -ChildPath $Sprite) -Width $Source.Width -Height $Source.Height
            ($Result.ContentWidth % $Bounds.Width) | Should -Be 0
        }

        It 'Keeps every frame of an animation as lossless WebP' {
            $Result = Resize-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Animation) -Size Small -OutputPath (Join-Path -Path $TestDrive -ChildPath 'resized')
            $Result.Format | Should -Be 'WEBP'
            (Get-PixelVaultAspectRatio -Path $Result.FullName).Frames | Should -Be 29
        }

        It 'Writes GIF animations when asked' {
            $Result = Resize-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Animation) -Size Small -AnimationFormat GIF -OutputPath (Join-Path -Path $TestDrive -ChildPath 'resized-gif')
            $Info = Get-PixelVaultAspectRatio -Path $Result.FullName
            $Info.Format | Should -Be 'GIF'
            $Info.Frames | Should -Be 29
            $Info.Width | Should -Be 300
        }

        It 'Uses a custom canvas' {
            $Result = Resize-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Card) -Width 512 -Height 512 -OutputPath (Join-Path -Path $TestDrive -ChildPath 'custom')
            $Result.Width | Should -Be 512
            $Result.Height | Should -Be 512
        }

    }

    Context 'Compress-PixelVaultImage' {

        It 'Compresses a PNG losslessly' {
            $Source = Join-Path -Path $Work -ChildPath $Rounded
            $Result = Compress-PixelVaultImage -Path $Source -OutputPath (Join-Path -Path $TestDrive -ChildPath 'compressed')
            $Result.Tool | Should -Be 'OxiPNG'
            $Result.Bytes | Should -BeLessOrEqual $Result.SourceBytes
            Invoke-Magick @('compare', '-metric', 'AE', $Source, $Result.FullName, 'null:') | Should -Match '^0(\s|$)'
        }

        It 'Compresses a PNG lossy when asked' {
            $Result = Compress-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Rounded) -Lossy -Quality 50 -OutputPath (Join-Path -Path $TestDrive -ChildPath 'lossy')
            $Result.Lossy | Should -BeTrue
            $Result.Bytes | Should -BeLessThan $Result.SourceBytes
        }

        It 'Compresses a GIF' {
            $Result = Compress-PixelVaultImage -Path (Join-Path -Path $Work -ChildPath $Animation) -OutputPath (Join-Path -Path $TestDrive -ChildPath 'compressed')
            $Result.Format | Should -Be 'GIF'
            $Result.Status | Should -BeIn @('Compressed', 'AlreadyOptimal')
        }

    }

    Context 'Invoke-PixelVaultTransform' {

        BeforeEach {
            $Run = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString('N'))
            New-Item -Path $Run -ItemType Directory -Force | Out-Null
            Copy-Item -Path (Join-Path -Path $Work -ChildPath '*') -Destination $Run
            $Before = Get-FileHashTable -Path $Run
        }

        It 'Converts every image, centers it, & never changes the originals' {
            $Results = @(Invoke-PixelVaultTransform -Path $Run)
            $Results.Count | Should -Be 4
            $Results.Status | Sort-Object -Unique | Should -Be 'Converted'

            $Output = Join-Path -Path (Join-Path -Path $Run -ChildPath 'converted') -ChildPath 'Nexus7-2013-Medium'
            Join-Path -Path $Output -ChildPath $Card | Should -Exist
            Join-Path -Path $Output -ChildPath 'Squirtle-7-Showdown.webp' | Should -Exist

            foreach ($Result in $Results) {
                $Result.Width | Should -Be 600
                $Result.Height | Should -Be 960
            }

            ($Results | Where-Object Name -eq $Card).RoundedCorners | Should -Be 'Rounded'

            $After = Get-FileHashTable -Path $Run
            foreach ($Name in $Before.Keys) { $After[$Name] | Should -Be $Before[$Name] }
        }

        It 'Gives two sources with the same output name different names' {
            Invoke-Magick @((Join-Path -Path $Run -ChildPath $Sprite), (Join-Path -Path $Run -ChildPath 'dup.jpg')) | Out-Null
            Copy-Item -LiteralPath (Join-Path -Path $Run -ChildPath $Sprite) -Destination (Join-Path -Path $Run -ChildPath 'dup.png')

            # dup.jpg sorts first & keeps the plain name, dup.png gets its extension added
            $Results = @(Invoke-PixelVaultTransform -Path $Run -Display Card -Size Small)
            $Results.Name | Should -Contain 'dup.png'
            $Results.Name | Should -Contain 'dup-png.png'
            @($Results.FullName | Sort-Object -Unique).Count | Should -Be $Results.Count
        }

        It 'Deletes nothing with -RemoveOriginal -WhatIf' {
            Invoke-PixelVaultTransform -Path $Run -RemoveOriginal -WhatIf | Out-Null
            (Get-FileHashTable -Path $Run).Count | Should -Be $Before.Count
            Join-Path -Path $Run -ChildPath 'converted' | Should -Not -Exist
        }

        It 'Deletes only the originals that converted with -RemoveOriginal -Force' {
            Set-Content -LiteralPath (Join-Path -Path $Run -ChildPath 'broken.png') -Value 'not an image'

            $Results = @(Invoke-PixelVaultTransform -Path $Run -RemoveOriginal -Force -ErrorAction SilentlyContinue -WarningAction SilentlyContinue)
            @($Results | Where-Object OriginalRemoved).Count | Should -Be 4
            foreach ($Name in $Before.Keys) { Join-Path -Path $Run -ChildPath $Name | Should -Not -Exist }
            Join-Path -Path $Run -ChildPath 'broken.png' | Should -Exist
            foreach ($Result in $Results) { $Result.FullName | Should -Exist }
        }

        It 'Writes to a custom canvas folder' {
            $Results = @(Invoke-PixelVaultTransform -Path (Join-Path -Path $Run -ChildPath $Card) -Width 256 -Height 256)
            $Results[0].FullName | Should -BeLike '*converted*Custom-256x256*'
            $Results[0].Width | Should -Be 256
        }

    }

}
