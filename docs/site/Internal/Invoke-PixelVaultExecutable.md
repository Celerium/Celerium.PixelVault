---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Invoke-PixelVaultExecutable.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Invoke-PixelVaultExecutable
---

# Invoke-PixelVaultExecutable

## SYNOPSIS

Runs a portable application with arguments

## SYNTAX

### __AllParameterSets

```
Invoke-PixelVaultExecutable [-Name] <string> [-ArgumentList] <string[]> [-AllowExitCode <int[]>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Invoke-PixelVaultExecutable function runs the working executable of
an application, as found by Resolve-PixelVaultExecutable, and returns
its output as strings

It throws when the application returns an exit code that is not allowed

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-PixelVaultExecutable -Name ImageMagick -ArgumentList '-version'
```

Runs ImageMagick & returns its version output

### EXAMPLE 2

```powershell
Invoke-PixelVaultExecutable -Name OxiPNG -ArgumentList '-o', '4', 'C:\Images\card.png'
```

Optimizes a PNG file in place with OxiPNG

## PARAMETERS

### -AllowExitCode

Exit codes other than 0 that do not count as a failure

```yaml
Type: System.Int32[]
DefaultValue: '@()'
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

### -ArgumentList

The arguments to pass to the application

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Name

The application to run

Acceptable values:
    'ImageMagick', 'OxiPNG', 'Gifsicle'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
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

### System.String



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Invoke-PixelVaultExecutable.html)
