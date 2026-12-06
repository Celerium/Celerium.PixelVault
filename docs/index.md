---
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://github.com/Celerium/Celerium.PixelVault"><img src="https://raw.githubusercontent.com/Celerium/Celerium.PixelVault/refs/heads/main/.github/images/PoSHGallery_Celerium.PixelVault.png" alt="Celerium.PixelVault" width="200"></a>
  <br>
  Celerium.PixelVault
  <br>
</h1>

[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]
[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<div align="center">
  <a href="https://github.com/Celerium/Celerium.PixelVault">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.PixelVault/refs/heads/main/.github/images/PoSHGitHub_Celerium.PixelVault.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.PixelVault" target="_blank">PowerShell Gallery</a>
    Â·
    <a href="https://github.com/Celerium/Celerium.PixelVault/issues/new/choose" target="_blank">Report Bug</a>
    Â·
    <a href="https://github.com/Celerium/Celerium.PixelVault/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## About The Project

**Celerium.PixelVault** converts a folder of trading card images & animated GIFs into a consistent, lossless set of images for archival & display. In one command it:

1. **Analyzes** each image's size & aspect ratio
2. **Removes** a solid background around the card
3. **Rounds** square card corners to match a real card
4. **Scales & centers** the card on a transparent canvas of a standard size
5. **Compresses** the result, losslessly by default

Originals are never changed, results are written to a `converted` folder. The module wraps the portable command-line builds of [ImageMagick](https://imagemagick.org), [OxiPNG](https://github.com/oxipng/oxipng), & [Gifsicle](https://www.lcdf.org/gifsicle/).

- :book: Project documentation can be found on [GitHub Pages](https://celerium.github.io/Celerium.PixelVault/)
- :information_source: 64-bit (x64) Windows only, with Windows PowerShell 5.1 or PowerShell 7+. 32-bit Windows & Windows on Arm are not supported

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

```powershell
Install-Module -Name Celerium.PixelVault
```

For offline systems download the zip from the [GitHub releases](https://github.com/Celerium/Celerium.PixelVault/releases) and extract it to a `Celerium.PixelVault\<version>` folder in one of your `$env:PSModulePath` folders.

### Download the applications

The module does not include the image applications. Download them once after installing the module:

```powershell
Install-PixelVaultApplication
```

The applications are stored per user in `%LOCALAPPDATA%\Celerium.PixelVault\Applications`, no admin rights are needed. Set the `PIXELVAULT_HOME` environment variable to use another folder. The portable 64-bit (x64) builds are downloaded. Gifsicle is optional, it is only used for GIF output.

The latest & the previous version of each application are kept. The previous version is used automatically when the latest version does not start, or on request:

```powershell
Update-PixelVaultApplication                                        # install newer versions
Get-PixelVaultApplication                                           # show what is installed & used
Set-PixelVaultApplicationVersion -Name ImageMagick -Version Previous    # fall back
Set-PixelVaultApplicationVersion -Name ImageMagick -Version Auto        # back to the latest
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

```powershell
# 1. See what you have
Get-PixelVaultAspectRatio -Path 'C:\Cards\Original' -Summary

# 2. Pick a size
Get-PixelVaultSizePreset                    # Nexus 7 (2013), the default display
Get-PixelVaultSizePreset -Display Card      # archival canvas with the card's own aspect ratio

# 3. Convert everything
Invoke-PixelVaultTransform -Path 'C:\Cards\Original' -Size Large
```

Results are written to `C:\Cards\Original\converted\Nexus7-2013-Large`. Each step is also its own command, so they can be piped together:

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Cards\Original' |
    Set-PixelVaultTransparent -OutputPath 'C:\Cards\Step1' |
    Set-PixelVaultRoundedCorners -OutputPath 'C:\Cards\Step2' |
    Resize-PixelVaultImage -Display Card -Size Medium -OutputPath 'C:\Cards\Step3' |
    Compress-PixelVaultImage -OutputPath 'C:\Cards\Final'
```

### Sizes

Every size is a scale of the display's native resolution. The card is fitted inside the canvas, less a margin, and centered.

| Size | Scale | Nexus7-2013 canvas | Card on it | Card canvas (archival) | ~DPI at 63 x 88 mm |
|------|-------|--------------------|------------|------------------------|--------------------|
| Small      | 25%  | 300 x 480   | 276 x 385   | 378 x 528   | 152 |
| Medium     | 50%  | 600 x 960   | 552 x 771   | 756 x 1056  | 305 |
| Large      | 75%  | 900 x 1440  | 828 x 1156  | 1134 x 1584 | 457 |
| ExtraLarge | 100% | 1200 x 1920 | 1104 x 1542 | 1512 x 2112 | 610 |

Display profiles: `Nexus7-2013` (default, 1200 x 1920, 323 ppi), `Card`, `iPad-11-A16`, `GalaxyTabS9`, `FHD`, `QHD`, `UHD`. Use `-Orientation Landscape`, or `-Width` & `-Height` for a custom canvas.

Sizes, displays, card types, & application download sources are kept in [`Resources/PixelVaultPresets.psd1`](https://github.com/Celerium/Celerium.PixelVault/blob/main/Celerium.PixelVault/Resources/PixelVaultPresets.psd1). Add your own devices there, or point the `PIXELVAULT_PRESET_PATH` environment variable at your own copy.

### Output formats

| Source | Default output | Why |
|--------|----------------|-----|
| Still images | PNG | Lossless with full transparency, opens everywhere |
| Animations | WebP (lossless) | Lossless with full transparency & far smaller than GIF |

Use `-StillFormat WebP` or `-AnimationFormat GIF` to change them. GIF is limited to 256 colors & on/off transparency. APNG is not offered because ImageMagick needs the external ffmpeg program to write it.

### Removing the originals

`-RemoveOriginal` permanently deletes each original after it was converted & its output was checked. It asks before deleting unless `-Force` is used. Try it with `-WhatIf` first:

```powershell
Invoke-PixelVaultTransform -Path 'C:\Cards\Original' -RemoveOriginal -WhatIf
```

### Commands

| Command | Alias | Purpose |
|---------|-------|---------|
| `Invoke-PixelVaultTransform`      | `Invoke-PVTransform`      | Runs the whole workflow |
| `Get-PixelVaultAspectRatio`       | `Get-PVAspectRatio`       | Reports sizes & aspect ratios |
| `Set-PixelVaultTransparent`       | `Set-PVTransparent`       | Removes the background |
| `Set-PixelVaultRoundedCorners`    | `Set-PVRoundedCorners`    | Rounds square corners |
| `Resize-PixelVaultImage`          | `Resize-PVImage`          | Scales & centers on a canvas |
| `Compress-PixelVaultImage`        | `Compress-PVImage`        | Lossless (or lossy) compression |
| `Get-PixelVaultSizePreset`        | `Get-PVSizePreset`        | Lists the output sizes |
| `Get-PixelVaultDisplayProfile`    | `Get-PVDisplayProfile`    | Lists the display profiles |
| `Install-PixelVaultApplication`   | `Install-PVApplication`   | Downloads the applications |
| `Update-PixelVaultApplication`    | `Update-PVApplication`    | Updates the applications |
| `Get-PixelVaultApplication`       | `Get-PVApplication`       | Shows the installed applications |
| `Set-PixelVaultApplicationVersion`| `Set-PVApplicationVersion`| Falls back to the previous version |

Run `Get-Command -Module Celerium.PixelVault` for every command & `Get-Help <command> -Full` for details. Example scripts are in the [examples](https://github.com/Celerium/Celerium.PixelVault/tree/main/examples) folder.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.PixelVault/blob/master/.github/CONTRIBUTING.md) guide & [AGENTS.md](https://github.com/Celerium/Celerium.PixelVault/blob/main/AGENTS.md) for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.PixelVault/blob/master/LICENSE) for more information.

The applications this module downloads have their own licenses: [ImageMagick](https://imagemagick.org/script/license.php), [OxiPNG](https://github.com/oxipng/oxipng/blob/master/LICENSE), [Gifsicle](https://github.com/kohler/gifsicle/blob/master/COPYING).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.PixelVault/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.PixelVault/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.PixelVault?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.PixelVault/blob/master/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.PixelVault?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.PixelVault

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.PixelVault?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.PixelVault

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.PixelVault?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.PixelVault
