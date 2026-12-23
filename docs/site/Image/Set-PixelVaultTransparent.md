---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultTransparent.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Set-PixelVaultTransparent
---

# Set-PixelVaultTransparent

## SYNOPSIS

Makes the background around a card transparent

## SYNTAX

### __AllParameterSets

```
Set-PixelVaultTransparent [-Path] <string[]> [[-OutputPath] <string>] [-BackgroundColor <string>]
 [-Fuzz <double>] [-MinimumBorderPercent <double>] [-StillFormat <string>]
 [-AnimationFormat <string>] [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Set-PixelVaultTransparent function removes a solid background from
around a card so the card stays clean when it is scaled & placed on a
canvas.
The result is written to a new file, the source is not changed

The background is flood filled from the edges of the image, so pixels
inside the card that happen to match the background color are kept

With the default 'Auto' background color:
    - Images whose corners are already transparent are left as they are
    - The color of the top left pixel is used as the background, but only
      when ImageMagick finds a border of that color on all four sides
      of the image.
Full-bleed card scans, whose edge is part of the
      card, are left as they are (use Set-PixelVaultRoundedCorners for
      those).
For a background on only some sides, give the color with
      -BackgroundColor

Animated images are processed frame by frame

## EXAMPLES

### EXAMPLE 1

```powershell
Set-PixelVaultTransparent -Path 'C:\Images\Original'
```

Removes the background of every image & writes the results to
C:\Images\Original\converted

### EXAMPLE 2

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Images\Scans' | Set-PixelVaultTransparent -BackgroundColor white -Fuzz 5 -OutputPath 'C:\Images\Transparent'
```

Removes a white background from every scan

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

### -BackgroundColor

The background color to remove, such as 'white' or '#405F34'.
With
'Auto' the color is detected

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

### -MinimumBorderPercent

With 'Auto', the smallest background border on every side, as a
percentage of the shorter side, needed before a background is removed

```yaml
Type: System.Double
DefaultValue: 1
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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultTransparent.html)
