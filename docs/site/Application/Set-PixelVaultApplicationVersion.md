---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Application/Set-PixelVaultApplicationVersion.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Application
PlatyPS schema version: 2024-05-01
title: Set-PixelVaultApplicationVersion
---

# Set-PixelVaultApplicationVersion

## SYNOPSIS

Chooses which installed version of an application is used

## SYNTAX

### __AllParameterSets

```
Set-PixelVaultApplicationVersion [-Name] <string> [-Version] <string> [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Set-PixelVaultApplicationVersion function pins an application to
its latest or its previous installed version

Use it to fall back to the previous version when the latest version has
an issue.
The default, 'Auto', uses the latest version & falls back to
the previous version automatically when the latest version does not
start

The chosen version is checked before it is saved

## EXAMPLES

### EXAMPLE 1

```powershell
Set-PixelVaultApplicationVersion -Name ImageMagick -Version Previous
```

Uses the previous ImageMagick version until it is set back to Auto

### EXAMPLE 2

```powershell
Set-PixelVaultApplicationVersion -Name ImageMagick -Version Auto
```

Uses the latest ImageMagick version again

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

### -Name

The application to pin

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
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Version

The version to use

Acceptable values:
    'Auto', 'Latest', 'Previous'

```yaml
Type: System.String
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

### System.String



## OUTPUTS

### System.Management.Automation.PSObject



## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Application/Set-PixelVaultApplicationVersion.html)
