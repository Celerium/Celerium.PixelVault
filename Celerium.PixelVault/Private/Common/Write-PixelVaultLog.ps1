function Write-PixelVaultLog {
<#
    .SYNOPSIS
        Writes a timestamped Celerium.PixelVault log message

    .DESCRIPTION
        The Write-PixelVaultLog function writes a consistently formatted log
        message to the verbose, debug, information, or warning stream

        Every Celerium.PixelVault function uses it so that messages share the
        same layout. Variables inside messages are wrapped as [ $Variable ]

        The verbose and debug streams honor the -Verbose and -Debug switches of
        the calling function

    .PARAMETER Message
        The message to write

    .PARAMETER Level
        The stream to write the message to

        Acceptable values:
            'Verbose', 'Debug', 'Information', 'Warning'

    .PARAMETER Indent
        Indents the message to show that it belongs to the previous step

    .EXAMPLE
        Write-PixelVaultLog -Message "Processing [ $Path ]"

        Writes a timestamped verbose message

    .EXAMPLE
        Write-PixelVaultLog -Message "Skipped [ $Name ]" -Indent -Level Warning

        Writes an indented warning message

    .LINK
        https://celerium.github.io/Celerium.PixelVault/site/Internal/Write-PixelVaultLog.html
#>

    [CmdletBinding()]
    [Alias('Write-PVLog')]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, Position = 0)]
        [AllowEmptyString()]
        [string]$Message,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Verbose', 'Debug', 'Information', 'Warning')]
        [string]$Level = 'Verbose',

        [Parameter(Mandatory = $false)]
        [switch]$Indent
    )

    process {

        $Prefix = if ($Indent) { ' -       - ' } else { ' - ' }
        $Line   = "$Prefix$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $Message"

        switch ($Level) {
            'Verbose'       { Write-Verbose -Message $Line }
            'Debug'         { Write-Debug -Message $Line }
            'Information'   { Write-Information -MessageData $Line }
            'Warning'       { Write-Warning -Message $Message }
        }

    }

}
