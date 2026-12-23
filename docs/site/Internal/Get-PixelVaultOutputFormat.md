---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultOutputFormat.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultOutputFormat
---

# Get-PixelVaultOutputFormat

## SYNOPSIS

Gets the file format & ImageMagick encoder settings for an output image

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultOutputFormat [-IsAnimated] <bool> [[-StillFormat] <string>]
 [[-AnimationFormat] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultOutputFormat function picks the output format of an
image from whether it is animated, and returns the file extension, the
ImageMagick format prefix, and the encoder arguments

Every format is written losslessly

    PNG  - stills, lossless with full alpha
    WebP - stills or animations, written with webp:lossless & webp:exact
           so every pixel, including fully transparent ones, is kept
    GIF  - animations, limited to 256 colors & 1-bit transparency, it is
           only lossless for images that already fit those limits

APNG is not offered, ImageMagick needs the external ffmpeg delegate to
write it & the portable builds do not include it

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultOutputFormat -IsAnimated $true
```

Returns the lossless WebP settings for an animation

### EXAMPLE 2

```powershell
Get-PixelVaultOutputFormat -IsAnimated $false -StillFormat WebP
```

Returns the lossless WebP settings for a still image

## PARAMETERS

### -AnimationFormat

The format for images with more than one frame

Acceptable values:
    'WebP', 'GIF'

```yaml
Type: System.String
DefaultValue: WebP
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IsAnimated

Whether the image has more than one frame

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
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

### -StillFormat

The format for images with one frame

Acceptable values:
    'PNG', 'WebP'

```yaml
Type: System.String
DefaultValue: PNG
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Boolean



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultOutputFormat.html)
