---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultOutputFile.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Resolve-PixelVaultOutputFile
---

# Resolve-PixelVaultOutputFile

## SYNOPSIS

Works out the path an image command writes its result to

## SYNTAX

### __AllParameterSets

```
Resolve-PixelVaultOutputFile [-SourcePath] <string> [[-OutputPath] <string>] -Extension <string>
 [-Force] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Resolve-PixelVaultOutputFile function returns the full path of the
output file of an image command.
The file keeps the base name of the
source & gets the extension of the output format

When no output folder is given, a "converted" folder next to the source
image is used

It throws when the output path is the source file itself, so an
original image is never overwritten.
Use -Force only for working copies

## EXAMPLES

### EXAMPLE 1

```powershell
Resolve-PixelVaultOutputFile -SourcePath 'C:\Images\card.gif' -Extension '.webp'
```

Returns C:\Images\converted\card.webp

## PARAMETERS

### -Extension

The extension of the output file, such as '.png'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Force

Allows the output path to be the source file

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

The folder to write to, if not defined a "converted" folder next to the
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

### -SourcePath

The source image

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String



## OUTPUTS

### System.String



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultOutputFile.html)
