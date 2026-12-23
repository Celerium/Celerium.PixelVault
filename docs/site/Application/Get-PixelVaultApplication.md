---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Application/Get-PixelVaultApplication.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Application
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultApplication
---

# Get-PixelVaultApplication

## SYNOPSIS

Shows the installed portable applications & which version is used

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultApplication [[-Name] <string[]>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultApplication function returns one object for each
installed version of each application, whether it works, and whether it
is the version Celerium.PixelVault uses

Applications that are not installed are returned with the NotInstalled
status & the command to install them

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultApplication
```

Shows every installed application version

### EXAMPLE 2

```powershell
Get-PixelVaultApplication -Name ImageMagick | Where-Object Active
```

Shows the ImageMagick version that is used

## PARAMETERS

### -Name

The applications to show, if not defined all applications are shown

Acceptable values:
    'ImageMagick', 'OxiPNG', 'Gifsicle'

```yaml
Type: System.String[]
DefaultValue: "@('ImageMagick', 'OxiPNG', 'Gifsicle')"
SupportsWildcards: false
Aliases: []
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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Application/Get-PixelVaultApplication.html)
