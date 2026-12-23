---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Image/Compress-PixelVaultImage.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Image
PlatyPS schema version: 2024-05-01
title: Compress-PixelVaultImage
---

# Compress-PixelVaultImage

## SYNOPSIS

Compresses images, losslessly by default

## SYNTAX

### __AllParameterSets

```
Compress-PixelVaultImage [-Path] <string[]> [[-OutputPath] <string>] [-Lossy] [-Quality <int>]
 [-OptimizationLevel <int>] [-StripMetadata <string>] [-Force] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Compress-PixelVaultImage function makes PNG, GIF, and WebP images
smaller.
The result is written to a new file, the source is not changed

Lossless (default), every pixel is kept:
    PNG  - OxiPNG
    GIF  - Gifsicle -O3, or ImageMagick when Gifsicle is not installed
    WebP - re-encoded as lossless WebP, -OptimizationLevel sets the
           encoder method (6 is the smallest but can take a minute
           for a large animation)

Lossy (-Lossy), smaller files with some loss of detail.
-Quality sets
how much is kept:
    PNG  - the colors are reduced (Quality 100 = 256 colors, 50 = 32)
           with ImageMagick, then OxiPNG compresses the result
    GIF  - Gifsicle --lossy (Quality 100 = 0, 80 = 40)
    WebP - lossy WebP at the given quality

When a lossless result is not smaller than the source the source is
kept as it is.
Other formats are copied without changes

## EXAMPLES

### EXAMPLE 1

```powershell
Compress-PixelVaultImage -Path 'C:\Images\converted'
```

Losslessly compresses every image & writes the results to
C:\Images\converted\converted

### EXAMPLE 2

```powershell
Get-ChildItem 'C:\Images\Final' -File | Compress-PixelVaultImage -OutputPath 'C:\Images\Small' -Lossy -Quality 70
```

Writes lossy, smaller copies of every image

## PARAMETERS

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

### -OptimizationLevel

How hard to compress from 0 (fastest) to 6 (smallest).
It is the OxiPNG
optimization level for PNG files & the encoder method for WebP files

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

### -StripMetadata

Which metadata to remove from PNG files

Acceptable values:
    'Safe', 'All', 'None'

'Safe' removes metadata that does not change how the image looks &
keeps color profiles

```yaml
Type: System.String
DefaultValue: Safe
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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Image/Compress-PixelVaultImage.html)
