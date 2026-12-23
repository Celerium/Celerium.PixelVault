---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPreset.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultPreset
---

# Get-PixelVaultPreset

## SYNOPSIS

Gets the Celerium.PixelVault presets data file

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultPreset [[-Section] <string>] [-Force] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultPreset function loads the PixelVaultPresets.psd1 data
file from the module Resources folder and returns it, or one section of
it, as a hashtable

The file holds the size presets, display profiles, card types, and the
portable application sources.
It is cached for the session, use -Force
to read it again

Set the PIXELVAULT_PRESET_PATH environment variable to the path of your
own copy of the file to use it instead of the copy in the module

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultPreset -Section Displays
```

Returns the display profiles

### EXAMPLE 2

```powershell
Get-PixelVaultPreset -Force
```

Reads the data file again & returns all of it

## PARAMETERS

### -Force

Reads the data file again instead of using the cached copy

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

### -Section

The section of the data file to return, if not defined the whole file
is returned

Acceptable values:
    'All', 'CardTypes', 'SizePresets', 'Displays',
    'StandardRatios', 'Applications'

```yaml
Type: System.String
DefaultValue: All
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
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

## OUTPUTS

## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPreset.html)
