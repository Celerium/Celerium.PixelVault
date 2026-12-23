---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationRelease.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultApplicationRelease
---

# Get-PixelVaultApplicationRelease

## SYNOPSIS

Gets the latest portable release of an application for this platform

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultApplicationRelease [-Name] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultApplicationRelease function reads the download source
of an application from the PixelVaultPresets.psd1 data file and returns
the newest portable 64-bit Windows (x64) build

GitHub releases are read with the GitHub API.
When the GITHUB_TOKEN
environment variable is set it is sent to avoid API rate limits

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultApplicationRelease -Name OxiPNG
```

Returns the version & download URL of the newest OxiPNG build

## PARAMETERS

### -Name

The application to look up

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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationRelease.html)
