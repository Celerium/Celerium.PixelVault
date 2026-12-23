---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultContentBounds.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultContentBounds
---

# Get-PixelVaultContentBounds

## SYNOPSIS

Finds the box around the visible pixels of an image

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultContentBounds [-Path] <string> -Width <int> -Height <int> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultContentBounds function returns the smallest box that
holds every pixel that is not fully transparent.
For animations the
alpha channels of every frame are combined, so one box covers the whole
animation

Nothing is returned when the image has no transparent border

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultContentBounds -Path 'C:\Temp\sprite.png' -Width 96 -Height 96
```

Returns the box around the visible part of the sprite, such as 35x33+30+40

## PARAMETERS

### -Height

The height of the image (the canvas height for animations)

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Path

The image to read

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- FullName
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Width

The width of the image (the canvas width for animations)

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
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

### System.String



### System.Int32



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultContentBounds.html)
