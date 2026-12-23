---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Resize-PixelVaultImage.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Resize-PixelVaultImage
---

# Resize-PixelVaultImage

## SYNOPSIS

Scales an image & centers it on a transparent canvas of a standard size

## SYNTAX

### Preset (Default)

```
Resize-PixelVaultImage [-Path] <string[]> [[-OutputPath] <string>] [-Size <string>]
 [-Display <string>] [-Orientation <string>] [-MarginPercent <double>] [-CardType <string>]
 [-ResizeFilter <string>] [-NoUpscale] [-NoTrim] [-StillFormat <string>] [-AnimationFormat <string>]
 [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Custom

```
Resize-PixelVaultImage [-Path] <string[]> [[-OutputPath] <string>] -Width <int> -Height <int>
 [-MarginPercent <double>] [-ResizeFilter <string>] [-NoUpscale] [-NoTrim] [-StillFormat <string>]
 [-AnimationFormat <string>] [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Resize-PixelVaultImage function scales an image to fit a canvas
from a size preset & display profile (see Get-PixelVaultSizePreset), or
a custom canvas, and centers it on a transparent background.
The result
is written to a new file, the source is not changed

Transparent space around the image is trimmed first, so the visible
card or sprite is what gets centered.
For animations one trim box that
covers every frame is used, so the animation does not move

With the default 'Auto' filter, small pixel art (256 pixels or less)
that is scaled up uses nearest neighbor scaling by a whole number, which
keeps every pixel sharp.
Everything else uses the Lanczos filter

## EXAMPLES

### EXAMPLE 1

```powershell
Resize-PixelVaultImage -Path 'C:\Images\Original' -Size Large
```

Centers every image on a 900x1440 transparent canvas (Nexus7-2013, Large)

### EXAMPLE 2

```powershell
Resize-PixelVaultImage -Path 'C:\Images\card.png' -Display Card -Size ExtraLarge -OutputPath 'C:\Images\Archive'
```

Scales the card to the 1512x2112 archival canvas

### EXAMPLE 3

```powershell
Resize-PixelVaultImage -Path 'C:\Images\Sprites' -Width 512 -Height 512 -NoUpscale
```

Centers every sprite on a 512x512 canvas without scaling it up

## PARAMETERS

### -AnimationFormat

The output format for images with more than one frame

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

### -CardType

The card type used by the 'Card' display profile, if not defined the
default card type from the presets data file is used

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

Allows the output file to replace the source file.
Only use it on
working copies, never on originals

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

### -MarginPercent

The transparent margin kept on each side as a percentage of the canvas,
if not defined the margin of the display profile is used (0 for a
custom canvas)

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

The folder to write to, if not defined a "converted" folder next to each
source image is used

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

One or more images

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

### -ResizeFilter

The scaling filter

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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Resize-PixelVaultImage.html)
