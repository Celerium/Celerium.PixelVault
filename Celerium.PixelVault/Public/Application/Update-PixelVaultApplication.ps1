function Update-PixelVaultApplication {
<#
    .SYNOPSIS
        Downloads the latest portable version of the applications

    .DESCRIPTION
        The Update-PixelVaultApplication function checks the download source of
        each application and installs the newest portable build for this
        computer when it is not installed yet

        Downloads are stored in a per-user folder that needs no admin rights
        (see Get-PixelVaultApplication). Each download is extracted, its version
        is checked by running it, and only then is it added. The latest and the
        previous version are kept, older versions are removed. The previous
        version is used automatically when the latest version stops working

        The portable 64-bit Windows (x64) builds are used

    .PARAMETER Name
        The applications to update, if not defined all applications are updated

        Acceptable values:
            'ImageMagick', 'OxiPNG', 'Gifsicle'

    .PARAMETER Force
        Downloads & installs the latest version again even when it is installed

    .EXAMPLE
        Update-PixelVaultApplication

        Installs the newest version of every application that is out of date

    .EXAMPLE
        Update-PixelVaultApplication -Name ImageMagick -Force -Verbose

        Downloads & installs the newest ImageMagick build again

    .EXAMPLE
        Update-PixelVaultApplication -WhatIf

        Shows which applications would be downloaded

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Application/Update-PixelVaultApplication.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Update-PVApplication')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, Position = 0)]
        [ValidateSet('ImageMagick', 'OxiPNG', 'Gifsicle')]
        [string[]]$Name = @('ImageMagick', 'OxiPNG', 'Gifsicle'),

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    begin {
        $Platform = Get-PixelVaultPlatform
    }

    process {

        foreach ($ApplicationName in $Name) {

            Write-PixelVaultLog -Message "Checking [ $ApplicationName ] for [ $($Platform.Key) ]"

            $Definition         = (Get-PixelVaultPreset -Section Applications)[$ApplicationName]
            $ApplicationDir     = Get-PixelVaultApplicationPath -Name $ApplicationName
            $TemporaryDirectory = $null
            $StagingDirectory   = $null

            $Result = [PSCustomObject]@{
                PSTypeName      = 'PixelVault.ApplicationUpdate'
                Name            = $ApplicationName
                Status          = $null
                Version         = $null
                PreviousVersion = $null
                Source          = $null
                Path            = $null
                Message         = $null
            }

            try {

                $State      = Get-PixelVaultApplicationState -Name $ApplicationName
                $Current    = $State.Versions | Select-Object -First 1
                $Release    = Get-PixelVaultApplicationRelease -Name $ApplicationName

                if ($Current) { $Result.PreviousVersion = $Current.VersionText }


                $Result.Version = $Release.VersionText
                $Result.Source  = $Release.Url

                $Installed = $State.Versions | Where-Object { $_.VersionText -eq $Release.VersionText } | Select-Object -First 1

                if ($Installed -and -not $Force) {
                    $Result.Status  = 'UpToDate'
                    $Result.Path    = $Installed.Executable
                    $Result
                    continue
                }

                if ($Current -and $Current.Version -gt $Release.Version -and -not $Force) {
                    $Result.Status  = 'LocalNewer'
                    $Result.Version = $Current.VersionText
                    $Result.Path    = $Current.Executable
                    $Result
                    continue
                }

                if (-not $PSCmdlet.ShouldProcess($ApplicationDir, "Download [ $ApplicationName ] [ $($Release.VersionText) ] from [ $($Release.Url) ]")) {
                    $Result.Status = 'Skipped'
                    $Result
                    continue
                }

                #Region     [ Download & verify ]

                New-Item -Path $ApplicationDir -ItemType Directory -Force | Out-Null

                $TemporaryDirectory = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ('PixelVault-' + [guid]::NewGuid().ToString('N'))
                $StagingDirectory   = Join-Path -Path $ApplicationDir -ChildPath ('.staging-' + [guid]::NewGuid().ToString('N'))
                $ArchivePath        = Join-Path -Path $TemporaryDirectory -ChildPath $Release.FileName

                New-Item -Path $TemporaryDirectory -ItemType Directory -Force | Out-Null

                Write-PixelVaultLog -Message "Downloading [ $($Release.Url) ]" -Indent

                $PreviousProgress   = $ProgressPreference
                $ProgressPreference = 'SilentlyContinue'
                try {
                    Invoke-WebRequest -Uri $Release.Url -OutFile $ArchivePath -UseBasicParsing -MaximumRedirection 20 -Headers @{ 'User-Agent' = 'Celerium.PixelVault' } -ErrorAction Stop
                }
                finally {
                    $ProgressPreference = $PreviousProgress
                }

                if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf) -or (Get-Item -LiteralPath $ArchivePath).Length -eq 0) {
                    throw "The [ $ApplicationName ] download [ $ArchivePath ] is missing or empty"
                }

                $ExtractedRoot = Expand-PixelVaultArchive -Path $ArchivePath -DestinationPath $StagingDirectory -Confirm:$false

                $ExecutableFile = "$($Definition.ExecutableName)$($Platform.ExecutableExtension)"
                $Executable     = Get-ChildItem -LiteralPath $ExtractedRoot -Filter $ExecutableFile -File -Recurse -ErrorAction SilentlyContinue |
                                    Sort-Object -Property { $_.FullName.Length } | Select-Object -First 1

                if (-not $Executable) {
                    throw "[ $ExecutableFile ] was not found in the [ $ApplicationName ] download"
                }

                $Detected = Get-PixelVaultExecutableVersion -Name $ApplicationName -Path $Executable.FullName

                if ($Detected.Version -ne $Release.Version) {
                    throw "The downloaded [ $ApplicationName ] reports version [ $($Detected.VersionText) ] instead of [ $($Release.VersionText) ]"
                }

                #EndRegion  [ Download & verify ]

                #Region     [ Install & retention ]

                $RelativeExecutable = $Executable.FullName.Substring($ExtractedRoot.Length).TrimStart('\', '/')

                [PSCustomObject]@{
                    Name        = $ApplicationName
                    VersionText = $Release.VersionText
                    Executable  = $RelativeExecutable
                    Source      = $Release.Url
                    PlatformKey = $Platform.Key
                    InstalledOn = (Get-Date).ToString('o')
                } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path -Path $ExtractedRoot -ChildPath 'PixelVaultVersion.json') -Encoding UTF8

                $TargetDirectory = Join-Path -Path $ApplicationDir -ChildPath $Release.VersionText
                if (Test-Path -LiteralPath $TargetDirectory) {
                    Remove-Item -LiteralPath $TargetDirectory -Recurse -Force
                }

                Move-Item -LiteralPath $ExtractedRoot -Destination $TargetDirectory

                # Keep the latest & previous versions only
                $Retained = (Get-PixelVaultApplicationState -Name $ApplicationName).Versions
                foreach ($OldVersion in @($Retained | Select-Object -Skip 2)) {
                    Write-PixelVaultLog -Message "Removing old [ $ApplicationName ] version [ $($OldVersion.VersionText) ]" -Indent
                    Remove-Item -LiteralPath $OldVersion.Directory -Recurse -Force
                }

                if ($script:PixelVaultExecutableCache) { $script:PixelVaultExecutableCache.Clear() }

                $Result.Status  = if ($Current) { 'Updated' } else { 'Installed' }
                $Result.Path    = Join-Path -Path $TargetDirectory -ChildPath $RelativeExecutable

                Write-PixelVaultLog -Message "[ $ApplicationName ] [ $($Release.VersionText) ] is installed at [ $TargetDirectory ]" -Indent

                #EndRegion  [ Install & retention ]

            }
            catch {
                $Result.Status  = 'Failed'
                $Result.Message = $_.Exception.Message
                Write-Error -Message "Updating [ $ApplicationName ] failed [ $($_.Exception.Message) ]"
            }
            finally {
                foreach ($Directory in @($TemporaryDirectory, $StagingDirectory)) {
                    if ($Directory -and (Test-Path -LiteralPath $Directory)) {
                        Remove-Item -LiteralPath $Directory -Recurse -Force -ErrorAction SilentlyContinue
                    }
                }
            }

            $Result

        }

    }

}
