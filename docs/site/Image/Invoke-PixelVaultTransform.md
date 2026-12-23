---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Invoke-PixelVaultTransform.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Invoke-PixelVaultTransform
---

# Invoke-PixelVaultTransform

## SYNOPSIS

Converts a folder of card images to a standard size in one step

## SYNTAX

### Preset (Default)

```
Invoke-PixelVaultTransform [-Path] <string[]> [[-OutputPath] <string>] [-Recurse] [-Size <string>]
 [-Display <string>] [-Orientation <string>] [-MarginPercent <double>] [-CardType <string>]
 [-StillFormat <string>] [-AnimationFormat <string>] [-BackgroundColor <string>] [-Fuzz <double>]
 [-CornerRadius <int>] [-ResizeFilter <string>] [-NoUpscale] [-NoTrim] [-SkipTransparent]
 [-SkipRoundedCorners] [-SkipCompress] [-Lossy] [-Quality <int>] [-ThrottleLimit <int>]
 [-RemoveOriginal] [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Custom

```
Invoke-PixelVaultTransform [-Path] <string[]> [[-OutputPath] <string>] -Width <int> -Height <int>
 [-Recurse] [-MarginPercent <double>] [-CardType <string>] [-StillFormat <string>]
 [-AnimationFormat <string>] [-BackgroundColor <string>] [-Fuzz <double>] [-CornerRadius <int>]
 [-ResizeFilter <string>] [-NoUpscale] [-NoTrim] [-SkipTransparent] [-SkipRoundedCorners]
 [-SkipCompress] [-Lossy] [-Quality <int>] [-ThrottleLimit <int>] [-RemoveOriginal] [-Force]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Invoke-PixelVaultTransform function runs the whole Celerium.PixelVault
workflow on every image in the given files & folders:

    1.
Analyze    - reads the size & aspect ratio of each image
    2.
Transparent - removes a solid background around the card
    3.
Corners    - rounds square card corners
    4.
Resize     - scales the card & centers it on a transparent canvas
    5.
Compress   - compresses the result, losslessly by default

The canvas comes from a size preset (Small, Medium, Large, ExtraLarge)
and a display profile (Nexus7-2013 by default), see
Get-PixelVaultSizePreset & Get-PixelVaultDisplayProfile.
The card is
always centered on the canvas

Originals are never changed.
Results are written to
"converted\<Display>-<Size>" next to the source images (or -OutputPath),
keeping the subfolder layout.
Stills are written as PNG & animations as
lossless WebP unless other formats are chosen

On PowerShell 7+ images are converted in parallel, on Windows
PowerShell 5.1 they are converted one at a time

The portable applications must be installed first, see
Install-PixelVaultApplication

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-PixelVaultTransform -Path 'C:\Images\Original'
```

Converts every image to the Medium size of the Nexus 7 (2013), a
600x960 canvas, & writes the results to
C:\Images\Original\converted\Nexus7-2013-Medium

### EXAMPLE 2

```powershell
Invoke-PixelVaultTransform -Path 'C:\Images\Original' -Recurse -Display Card -Size ExtraLarge
```

Converts every image in the folder & its subfolders to the 1512x2112
archival card canvas

### EXAMPLE 3

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Images\Original' | Where-Object IsAnimated | Invoke-PixelVaultTransform -AnimationFormat GIF -Size Small
```

Converts only the animated images to small GIF files

### EXAMPLE 4

```powershell
Invoke-PixelVaultTransform -Path 'C:\Images\Original' -RemoveOriginal -WhatIf
```

Shows which images would be converted & which originals would be deleted

## PARAMETERS

### -AnimationFormat

The output format for images with more than one frame.
WebP is lossless
with full transparency, GIF is limited to 256 colors & 1-bit
transparency

Acceptable values:
    'WebP', 'GIF'

```yaml
Type: System.String
DefaultValue: WebP
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -BackgroundColor

The background color to remove, such as 'white'.
With 'Auto' the color
is detected

```yaml
Type: System.String
DefaultValue: Auto
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -CardType

The card type used for rounded corners & the 'Card' display profile, if
not defined the default card type from the presets data file is used

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -CornerRadius

The corner radius in pixels, if not defined it is worked out from the
card type

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Display

The display profile, if not defined the default display from the
presets data file is used (Nexus7-2013)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Preset
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Force

With -RemoveOriginal, deletes the originals without asking

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Fuzz

How far, as a percentage, a color may be from the background color and
still be removed

```yaml
Type: System.Double
DefaultValue: 2
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Height

The height of a custom canvas in pixels, used with -Width instead of a
size preset

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Custom
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Lossy

Uses lossy compression

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -MarginPercent

The transparent margin kept on each side as a percentage of the canvas,
if not defined the margin of the display profile is used

```yaml
Type: System.Double
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoTrim

Does not trim transparent space before scaling

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoUpscale

Never scales an image up, smaller images are centered at their own size

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Orientation

The canvas orientation

Acceptable values:
    'Portrait', 'Landscape'

```yaml
Type: System.String
DefaultValue: Portrait
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Preset
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -OutputPath

The folder to write to, if not defined "converted\<Display>-<Size>" is
created next to the source images

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Path

One or more image files or folders

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- FullName
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Quality

With -Lossy, how much detail to keep from 1 (smallest) to 100 (best)

```yaml
Type: System.Int32
DefaultValue: 80
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Recurse

Also converts images in subfolders

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -RemoveOriginal

DATA LOSS WARNING: permanently deletes each original image after it was
converted successfully.
Deleted files are not sent to the recycle bin.
Only images whose output file exists & can be read are deleted.
Asks
for confirmation unless -Force is used, supports -WhatIf & -Confirm

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResizeFilter

The scaling filter, 'Auto' uses sharp whole number scaling for pixel art
& Lanczos for everything else

Acceptable values:
    'Auto', 'Point', 'Lanczos', 'Mitchell', 'Catrom'

```yaml
Type: System.String
DefaultValue: Auto
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Size

The size preset, if not defined the default size from the presets data
file is used (Medium)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Preset
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SkipCompress

Skips the compression step

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SkipRoundedCorners

Skips the rounded corners step

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SkipTransparent

Skips the transparent background step

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -StillFormat

The output format for images with one frame

Acceptable values:
    'PNG', 'WebP'

```yaml
Type: System.String
DefaultValue: PNG
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ThrottleLimit

The number of images converted at the same time on PowerShell 7+

```yaml
Type: System.Int32
DefaultValue: 4
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Width

The width of a custom canvas in pixels, used with -Height instead of a
size preset

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Custom
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String[]



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Invoke-PixelVaultTransform.html)
