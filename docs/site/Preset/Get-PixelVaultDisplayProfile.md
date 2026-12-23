---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultDisplayProfile.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Preset
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultDisplayProfile
---

# Get-PixelVaultDisplayProfile

## SYNOPSIS

Lists the display device profiles that images can be converted for

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultDisplayProfile [[-Name] <string[]>] [-CardType <string>] [-Orientation <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultDisplayProfile function returns the display profiles
from the PixelVaultPresets.psd1 data file.
A display profile sets the
aspect ratio & native resolution of the canvas the card is centered on

The 'Card' profile is an archival canvas with the aspect ratio of the
card itself.
Add your own devices to the data file

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultDisplayProfile
```

Lists every display profile

### EXAMPLE 2

```powershell
Get-PixelVaultDisplayProfile -Name 'Nexus7*'
```

Returns the Asus Google Nexus 7 (2013) profile

## PARAMETERS

### -CardType

The card type used to work out the width of the 'Card' profile, if not
defined the default card type from the data file is used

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

### -Name

The profile names to return, wildcards are supported, if not defined
every profile is returned

```yaml
Type: System.String[]
DefaultValue: '*'
SupportsWildcards: false
Aliases:
- Display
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

### -Orientation

Returns the width & height for this orientation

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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Preset/Get-PixelVaultDisplayProfile.html)
