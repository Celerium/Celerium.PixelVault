---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultRoundedCorners.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Set-PixelVaultRoundedCorners
---

# Set-PixelVaultRoundedCorners

## SYNOPSIS

Rounds the square corners of a card to match a real trading card

## SYNTAX

### __AllParameterSets

```
Set-PixelVaultRoundedCorners [-Path] <string[]> [[-OutputPath] <string>] [-CardType <string>]
 [-CornerRadius <int>] [-Tolerance <double>] [-StillFormat <string>] [-AnimationFormat <string>]
 [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Set-PixelVaultRoundedCorners function makes the corners of a card
image transparent with a rounded mask, so square-cornered scans look like
a real card.
The result is written to a new file, the source is not
changed

The mask is drawn from the round_corner.mvg template in the module
Resources folder at the image's own resolution.
The radius is worked out
from the card type (CornerRadiusMm / WidthMm of the card width) unless
-CornerRadius is given

Transparent space around the card is trimmed before its corners are
checked, so a card on a transparent canvas is rounded too.
Images that
are not rounded keep their original size

Unless -Force is used, images are left as they are when:
    - Their corners are already transparent (already rounded)
    - Their aspect ratio is not within -Tolerance of the card type, such
      as sprites & artwork

## EXAMPLES

### EXAMPLE 1

```powershell
Set-PixelVaultRoundedCorners -Path 'C:\Images\Original'
```

Rounds the corners of every square-cornered card & writes the results
to C:\Images\Original\converted

### EXAMPLE 2

```powershell
Set-PixelVaultRoundedCorners -Path 'C:\Images\card.png' -CornerRadius 20 -OutputPath 'C:\Images\Rounded'
```

Rounds the corners with a 20 pixel radius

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

The card type used for the aspect ratio check & the corner radius, if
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
card type & the image width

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

### -Force

Rounds every image even when it is already rounded or not card shaped,
& allows the output file to replace the source file.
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

### -Tolerance

How far, as a percentage, the image aspect ratio may be from the card
type and still be rounded

```yaml
Type: System.Double
DefaultValue: 3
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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Set-PixelVaultRoundedCorners.html)
