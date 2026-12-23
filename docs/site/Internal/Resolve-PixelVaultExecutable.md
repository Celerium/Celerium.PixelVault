---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultExecutable.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Resolve-PixelVaultExecutable
---

# Resolve-PixelVaultExecutable

## SYNOPSIS

Finds the working executable of a portable application

## SYNTAX

### __AllParameterSets

```
Resolve-PixelVaultExecutable [-Name] <string> [-Version <string>] [-NoCache] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Resolve-PixelVaultExecutable function returns the executable that
Celerium.PixelVault uses for an application

With the default 'Auto' version the latest installed version is used.
When the latest version fails its health check the previous version is
used & a warning is written.
Set-PixelVaultApplicationVersion pins an
application to its latest or previous version

The result is cached for the session, use -NoCache to check again

## EXAMPLES

### EXAMPLE 1

```powershell
Resolve-PixelVaultExecutable -Name ImageMagick
```

Returns the ImageMagick executable that will be used

### EXAMPLE 2

```powershell
Resolve-PixelVaultExecutable -Name OxiPNG -Version Previous -NoCache
```

Returns the previous OxiPNG version if it works

## PARAMETERS

### -Name

The application to find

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
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoCache

Ignores the cached result & checks the executables again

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

### -Version

Which version to use, if not defined the pinned version is used

Acceptable values:
    'Auto', 'Latest', 'Previous'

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Resolve-PixelVaultExecutable.html)
