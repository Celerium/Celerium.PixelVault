---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Application/Update-PixelVaultApplication.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Application
PlatyPS schema version: 2024-05-01
title: Update-PixelVaultApplication
---

# Update-PixelVaultApplication

## SYNOPSIS

Downloads the latest portable version of the applications

## SYNTAX

### __AllParameterSets

```
Update-PixelVaultApplication [[-Name] <string[]>] [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Update-PixelVaultApplication function checks the download source of
each application and installs the newest portable build for this
computer when it is not installed yet

Downloads are stored in a per-user folder that needs no admin rights
(see Get-PixelVaultApplication).
Each download is extracted, its version
is checked by running it, and only then is it added.
The latest and the
previous version are kept, older versions are removed.
The previous
version is used automatically when the latest version stops working

The portable 64-bit Windows (x64) builds are used

## EXAMPLES

### EXAMPLE 1

```powershell
Update-PixelVaultApplication
```

Installs the newest version of every application that is out of date

### EXAMPLE 2

```powershell
Update-PixelVaultApplication -Name ImageMagick -Force -Verbose
```

Downloads & installs the newest ImageMagick build again

### EXAMPLE 3

```powershell
Update-PixelVaultApplication -WhatIf
```

Shows which applications would be downloaded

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

Downloads & installs the latest version again even when it is installed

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

### -Name

The applications to update, if not defined all applications are updated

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

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Application/Update-PixelVaultApplication.html)
