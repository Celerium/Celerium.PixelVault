---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Get-PixelVaultAspectRatio.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultAspectRatio
---

# Get-PixelVaultAspectRatio

## SYNOPSIS

Reports the dimensions & aspect ratio of images

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultAspectRatio [-Path] <string[]> [-Recurse] [-Extension <string[]>] [-Summary]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultAspectRatio function reads every image in the given
files & folders with ImageMagick and returns one object per image with
its dimensions, frame count, transparency, aspect ratio, and the nearest
standard aspect ratio, card type, or display profile

Use it to choose a target size before converting.
The objects can be
piped into the other Celerium.PixelVault commands

Folders named "converted" are skipped so earlier output is not reported

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Images\Original' -Recurse
```

Returns the dimensions & aspect ratio of every image in the folder & its
subfolders

### EXAMPLE 2

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Images\Original' -Summary
```

Returns how many images use each aspect ratio

### EXAMPLE 3

```powershell
Get-PixelVaultAspectRatio -Path 'C:\Images\Original' | Where-Object NearestStandard -eq 'Card-Standard' | Invoke-PixelVaultTransform
```

Converts only the images that are shaped like a standard card

## PARAMETERS

### -Extension

The file extensions to read in folders, if not defined the supported
extensions from the presets data file are used

```yaml
Type: System.String[]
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

### -Recurse

Also reads images in subfolders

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

### -Summary

Returns one object per aspect ratio with the number of images that use
it, instead of one object per image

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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Get-PixelVaultAspectRatio.html)
