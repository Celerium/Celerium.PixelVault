---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPlatform.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-PixelVaultPlatform
---

# Get-PixelVaultPlatform

## SYNOPSIS

Gets the platform of this 64-bit (x64) Windows computer

## SYNTAX

### __AllParameterSets

```
Get-PixelVaultPlatform [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Get-PixelVaultPlatform function returns the platform of this
computer.
Celerium.PixelVault supports 64-bit (x64) Windows only, the
function throws on 32-bit & Arm Windows & on any other operating system

The Key property is always 'windows-x64', it selects the portable x64
application builds listed in the PixelVaultPresets.psd1 data file

## EXAMPLES

### EXAMPLE 1

```powershell
Get-PixelVaultPlatform
```

Returns the platform information of this computer

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Get-PixelVaultPlatform.html)
