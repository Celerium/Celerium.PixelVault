---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationPath.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultApplicationPath
---

# Get-PixelVaultApplicationPath

## SYNOPSIS

Gets the per-user folder where the portable applications are stored

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultApplicationPath [[-Name] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultApplicationPath function returns the folder that holds
the downloaded portable applications.
The folder is in the user profile
so no admin rights are needed

    %LOCALAPPDATA%\Celerium.PixelVault\Applications

Set the PIXELVAULT_HOME environment variable to use another folder

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultApplicationPath
```

Returns the root Applications folder

### EXAMPLE 2

```powershell
Get-PixelVaultApplicationPath -Name ImageMagick
```

Returns the folder that holds the ImageMagick versions

## PARAMETERS

### -Name

The application to return the folder of, if not defined the root
Applications folder is returned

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

### System.String



## OUTPUTS

### System.String



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultApplicationPath.html)
