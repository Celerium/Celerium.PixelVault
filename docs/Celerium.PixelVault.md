---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c12452b8-dfdd-4f4e-9aea-794ba50d873b
Module Name: Celerium.PixelVault
ms.date: 12/05/2026
PlatyPS schema version: 2024-05-01
title: Celerium.PixelVault Module
parent: Home
nav_order: 4
---

# Celerium.PixelVault Module

## Description

Converts TCG card images & GIFs to standard sizes & aspect ratios with transparent backgrounds, rounded corners, & lossless compression for archival & display. Wraps the portable 64-bit Windows builds of Gifsicle, ImageMagick, & OxiPNG. Supports Windows PowerShell 5.1 & PowerShell 7+ on 64-bit (x64) Windows.

## Celerium.PixelVault

### [Get-PixelVaultApplication](site/Application/Get-PixelVaultApplication.md)

Shows the installed portable applications & which version is used

### [Install-PixelVaultApplication](site/Application/Install-PixelVaultApplication.md)

Downloads the portable applications that Celerium.PixelVault needs

### [Set-PixelVaultApplicationVersion](site/Application/Set-PixelVaultApplicationVersion.md)

Chooses which installed version of an application is used

### [Update-PixelVaultApplication](site/Application/Update-PixelVaultApplication.md)

Downloads the latest portable version of the applications

### [Compress-PixelVaultImage](site/Image/Compress-PixelVaultImage.md)

Compresses images, losslessly by default

### [Get-PixelVaultAspectRatio](site/Image/Get-PixelVaultAspectRatio.md)

Reports the dimensions & aspect ratio of images

### [Invoke-PixelVaultTransform](site/Image/Invoke-PixelVaultTransform.md)

Converts a folder of card images to a standard size in one step

### [Resize-PixelVaultImage](site/Image/Resize-PixelVaultImage.md)

Scales an image & centers it on a transparent canvas of a standard size

### [Set-PixelVaultRoundedCorners](site/Image/Set-PixelVaultRoundedCorners.md)

Rounds the square corners of a card to match a real trading card

### [Set-PixelVaultTransparent](site/Image/Set-PixelVaultTransparent.md)

Makes the background around a card transparent

### [Copy-PixelVaultImage](site/Internal/Copy-PixelVaultImage.md)

Copies an image to a new path, converting it to another format if needed

### [Expand-PixelVaultArchive](site/Internal/Expand-PixelVaultArchive.md)

Extracts a downloaded application archive

### [Get-PixelVaultApplicationPath](site/Internal/Get-PixelVaultApplicationPath.md)

Gets the per-user folder where the portable applications are stored

### [Get-PixelVaultApplicationRelease](site/Internal/Get-PixelVaultApplicationRelease.md)

Gets the latest portable release of an application for this platform

### [Get-PixelVaultApplicationState](site/Internal/Get-PixelVaultApplicationState.md)

Gets the installed versions & settings of a portable application

### [Get-PixelVaultContentBounds](site/Internal/Get-PixelVaultContentBounds.md)

Finds the box around the visible pixels of an image

### [Get-PixelVaultExecutableVersion](site/Internal/Get-PixelVaultExecutableVersion.md)

Runs an application executable & returns its version

### [Get-PixelVaultOutputFormat](site/Internal/Get-PixelVaultOutputFormat.md)

Gets the file format & ImageMagick encoder settings for an output image

### [Get-PixelVaultPlatform](site/Internal/Get-PixelVaultPlatform.md)

Gets the platform of this 64-bit (x64) Windows computer

### [Get-PixelVaultPreset](site/Internal/Get-PixelVaultPreset.md)

Gets the Celerium.PixelVault presets data file

### [Invoke-PixelVaultExecutable](site/Internal/Invoke-PixelVaultExecutable.md)

Runs a portable application with arguments

### [Invoke-PixelVaultTransformItem](site/Internal/Invoke-PixelVaultTransformItem.md)

Runs the whole conversion workflow on one image

### [New-PixelVaultWorkspace](site/Internal/New-PixelVaultWorkspace.md)

Creates a temporary folder with a working copy of an image

### [Resolve-PixelVaultExecutable](site/Internal/Resolve-PixelVaultExecutable.md)

Finds the working executable of a portable application

### [Resolve-PixelVaultOutputFile](site/Internal/Resolve-PixelVaultOutputFile.md)

Works out the path an image command writes its result to

### [Write-PixelVaultLog](site/Internal/Write-PixelVaultLog.md)

Writes a timestamped Celerium.PixelVault log message

### [Get-PixelVaultDisplayProfile](site/Preset/Get-PixelVaultDisplayProfile.md)

Lists the display device profiles that images can be converted for

### [Get-PixelVaultSizePreset](site/Preset/Get-PixelVaultSizePreset.md)

Shows the canvas & card sizes of each size preset for a display
