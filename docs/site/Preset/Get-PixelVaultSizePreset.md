---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultSizePreset.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Preset
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultSizePreset
---

# Get-PixelVaultSizePreset

## SYNOPSIS

Shows the canvas & card sizes of each size preset for a display

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultSizePreset [[-Size] <string[]>] [-Display <string>] [-Orientation <string>]
 [-CardType <string>] [-MarginPercent <double>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultSizePreset function returns the output sizes that the
Small, Medium, Large, and ExtraLarge presets give for a display profile

Each size is a scale of the display's native resolution.
The card is
fitted inside the canvas, less the margin of the profile, and centered.
ApproximateDpi is the card width in pixels divided by the physical card
width in inches

The presets are read from the PixelVaultPresets.psd1 data file

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultSizePreset
```

Shows every size preset for the default display (Nexus7-2013)

### EXAMPLE 2

```powershell
Get-PixelVaultSizePreset -Display Card -Size Medium
```

Shows the archival card canvas size of the Medium preset

## PARAMETERS

### -CardType

The card type used for the card aspect ratio, if not defined the
default card type from the data file is used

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

### -Display

The display profile, if not defined the default display from the data
file is used (Nexus7-2013)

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
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -MarginPercent

The transparent margin kept on each side of the card as a percentage of
the canvas, if not defined the margin of the display profile is used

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

The size presets to return, if not defined every preset is returned

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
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



### System.String



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultSizePreset.html)
