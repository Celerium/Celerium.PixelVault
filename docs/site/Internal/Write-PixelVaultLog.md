---
document type: cmdlet
external help file: Celerium.PixelVault-Help.xml
grand_parent: Home
HelpUri: https://celerium.github.io/Celerium.PixelVault/site/Internal/Write-PixelVaultLog.html
Locale: en-US
Module Name: Celerium.PixelVault
ms.date: 12/23/2026
parent: Internal
PlatyPS schema version: 2024-05-01
title: Write-PixelVaultLog
---

# Write-PixelVaultLog

## SYNOPSIS

Writes a timestamped Celerium.PixelVault log message

## SYNTAX

### __AllParameterSets

```
Write-PixelVaultLog [-Message] <string> [-Level <string>] [-Indent] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  {{Insert list of aliases}}

## DESCRIPTION

The Write-PixelVaultLog function writes a consistently formatted log
message to the verbose, debug, information, or warning stream

Every Celerium.PixelVault function uses it so that messages share the
same layout.
Variables inside messages are wrapped as [ $Variable ]

The verbose and debug streams honor the -Verbose and -Debug switches of
the calling function

## EXAMPLES

### EXAMPLE 1

```powershell
Write-PixelVaultLog -Message "Processing [ $Path ]"
```

Writes a timestamped verbose message

### EXAMPLE 2

```powershell
Write-PixelVaultLog -Message "Skipped [ $Name ]" -Indent -Level Warning
```

Writes an indented warning message

## PARAMETERS

### -Indent

Indents the message to show that it belongs to the previous step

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

### -Level

The stream to write the message to

Acceptable values:
    'Verbose', 'Debug', 'Information', 'Warning'

```yaml
Type: System.String
DefaultValue: Verbose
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

### -Message

The message to write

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

## NOTES

## RELATED LINKS

- [Online version](https://celerium.github.io/Celerium.PixelVault/site/Internal/Write-PixelVaultLog.html)
