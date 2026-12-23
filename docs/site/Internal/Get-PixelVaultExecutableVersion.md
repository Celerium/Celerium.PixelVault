---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultExecutableVersion.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultExecutableVersion
---

# Get-PixelVaultExecutableVersion

## SYNOPSIS

Runs an application executable & returns its version

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultExecutableVersion [-Name] <string> [-Path] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultExecutableVersion function runs an application with
its version argument and reads the version from the output

It is also used as a health check, it throws when the executable does
not start, returns a non-zero exit code, or does not report a version

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultExecutableVersion -Name OxiPNG -Path 'C:\Tools\oxipng.exe'
```

Returns the version of the OxiPNG executable

## PARAMETERS

### -Name

The application the executable belongs to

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

### -Path

The full path of the executable

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- FullName
- Executable
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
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

### System.String



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultExecutableVersion.html)
