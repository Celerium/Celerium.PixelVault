function Update-HelpContent {
<#
.SYNOPSIS
    Regenerates the GitHub Pages documentation in the docs folder

.DESCRIPTION
    The Update-HelpContent function regenerates every generated file in the docs
    folder with Microsoft.PowerShell.PlatyPS:

        docs\site\{Category}\{Function}.md  - one page per function
        docs\site\{Category}\index.md       - one page per category
        docs\{ModuleName}.md                - the module page
        docs\en-US\{ModuleName}-Help.xml    - MAML external help
        docs\index.md                       - the home page, made from README.md
        docs\Contributing.md                - the contributing page, a copy of .github\CONTRIBUTING.md
        docs\TrackingCSV.md                 - the function list, made from the CSV

    The category of each function comes from the tracking CSV
    (docs\functions.csv). Every exported function must be listed in it

    The pages use the just-the-docs Jekyll theme metadata (parent,
    grand_parent, has_children)

.PARAMETER ModuleName
    The name of the module to document

.PARAMETER HelpDocsPath
    The docs folder, outside of the module folder

.PARAMETER CsvFilePath
    The tracking CSV that maps each function to its category

.PARAMETER GitHubPageUri
    The base URL of the GitHub Pages site

.PARAMETER ShowHelpDocs
    Opens the docs folder when finished

.EXAMPLE
    Update-HelpContent -ModuleName Celerium.PixelVault -HelpDocsPath .\docs -CsvFilePath .\docs\functions.csv -GitHubPageUri 'https://celerium.github.io/Celerium.PixelVault'

    Regenerates the documentation

.LINK
    https://github.com/Celerium/Celerium.PixelVault

.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-HelpContent.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2022-11-26
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-05
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$HelpDocsPath,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$CsvFilePath,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$GitHubPageUri,

        [Parameter(Mandatory = $false)]
        [switch]$ShowHelpDocs
    )

    $StartDate      = Get-Date
    $GitHubPageUri  = $GitHubPageUri.TrimEnd('/')
    $HelpDocsPath   = $HelpDocsPath.TrimEnd('\', '/')
    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $Utf8           = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false

    $SitePath       = Join-Path -Path $HelpDocsPath -ChildPath 'site'
    $TempPath       = Join-Path -Path $HelpDocsPath -ChildPath 'temp'
    $ExternalHelp   = Join-Path -Path $HelpDocsPath -ChildPath 'en-US'
    $ModulePage     = Join-Path -Path $HelpDocsPath -ChildPath "$ModuleName.md"

    $WriteFile = {
        param ($FilePath, $Content)
        [System.IO.File]::WriteAllText($FilePath, (($Content -replace "`r`n", "`n").TrimEnd() + "`n"), $Utf8)
    }

    #Region     [ Prerequisites ]

    Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Loading [ $ModuleName ]"

    Import-Module -Name Microsoft.PowerShell.PlatyPS -ErrorAction Stop -Verbose:$false

    $ModulePsd1 = Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
    if (-not (Test-Path -LiteralPath $ModulePsd1)) { throw "The [ $ModuleName ] module was not found at [ $ModulePsd1 ]" }

    Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop -Verbose:$false
    $Commands = @(Get-Command -Module $ModuleName -CommandType Function | Sort-Object -Property Name)

    if (-not (Test-Path -LiteralPath $CsvFilePath -PathType Leaf)) { throw "The tracking CSV was not found at [ $CsvFilePath ]" }
    $Csv = @(Import-Csv -LiteralPath $CsvFilePath)

    $Missing = @($Commands.Name | Where-Object { $_ -notin $Csv.Function })
    if ($Missing) { throw "These functions are not in [ $CsvFilePath ] [ $($Missing -join ', ') ]" }

    $Extra = @($Csv.Function | Where-Object { $_ -notin $Commands.Name })
    if ($Extra) { Write-Warning "These CSV entries are not exported functions [ $($Extra -join ', ') ]" }

    if (-not $PSCmdlet.ShouldProcess($HelpDocsPath, 'Regenerate the documentation')) { return }

    foreach ($Folder in @($SitePath, $TempPath, $ExternalHelp)) {
        if (Test-Path -LiteralPath $Folder) { Remove-Item -LiteralPath $Folder -Recurse -Force }
        New-Item -Path $Folder -ItemType Directory -Force | Out-Null
    }

    #EndRegion  [ Prerequisites ]

    #Region     [ Function pages ]

    Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating [ $($Commands.Count) ] function pages"

    $Categories = $Csv | Where-Object { $_.Function -in $Commands.Name } | Group-Object -Property Category | Sort-Object -Property Name
    $NavOrder   = 10

    foreach ($Category in $Categories) {

        $CategoryPath = Join-Path -Path $SitePath -ChildPath $Category.Name
        New-Item -Path $CategoryPath -ItemType Directory -Force | Out-Null

        $Rows = [System.Collections.Generic.List[string]]::new()

        foreach ($Entry in ($Category.Group | Sort-Object -Property Function)) {

            $Command = $Commands | Where-Object { $_.Name -eq $Entry.Function }
            $Help    = Get-Help -Name $Command.Name

            New-MarkdownCommandHelp -CommandInfo $Command -OutputFolder $TempPath -Metadata @{ parent = $Category.Name; grand_parent = 'Home' } -Force | Out-Null

            $Generated  = Join-Path -Path (Join-Path -Path $TempPath -ChildPath $ModuleName) -ChildPath "$($Command.Name).md"
            $Content    = Get-Content -LiteralPath $Generated -Raw

            # PlatyPS writes example code without a code fence
            $Content = [regex]::Replace($Content, '(?m)^(### EXAMPLE \d+)\r?\n\r?\n((?:.+\r?\n)+?)\r?\n', {
                param ($Match)
                "$($Match.Groups[1].Value)`n`n``````powershell`n$($Match.Groups[2].Value.TrimEnd())`n```````n`n"
            })
            $Content = $Content.Replace('{{ Fill in the Description }}', '')
            $Content = [regex]::Replace($Content, '(?m)^- \[\]\((http[^)]+)\)', '- [Online version]($1)')

            & $WriteFile (Join-Path -Path $CategoryPath -ChildPath "$($Command.Name).md") $Content

            $Alias = ($Command.ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.AliasAttribute] }).AliasNames -join ', '
            $Rows.Add("| [$($Command.Name)]($($Command.Name).html) | $Alias | $(("$($Help.Synopsis)" -replace '\s+', ' ').Trim()) |")

        }

        $Index = @"
---
title: $($Category.Name)
parent: Home
has_children: true
nav_order: $NavOrder
---

# $($Category.Name)

| Function | Alias | Synopsis |
|----------|-------|----------|
$($Rows -join "`n")
"@

        & $WriteFile (Join-Path -Path $CategoryPath -ChildPath 'index.md') $Index
        $NavOrder++

    }

    #EndRegion  [ Function pages ]

    #Region     [ Module page & external help ]

    Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating the module page & external help"

    $CommandHelp = Import-MarkdownCommandHelp -Path (Get-ChildItem -LiteralPath $SitePath -Filter '*.md' -Recurse | Where-Object { $_.Name -ne 'index.md' }).FullName

    New-MarkdownModuleFile -CommandHelp $CommandHelp -OutputFolder $TempPath -Force | Out-Null
    $Content = Get-Content -LiteralPath (Join-Path -Path (Join-Path -Path $TempPath -ChildPath $ModuleName) -ChildPath "$ModuleName.md") -Raw

    foreach ($Entry in $Csv) {
        $Content = $Content.Replace("]($($Entry.Function).md)", "](site/$($Entry.Category)/$($Entry.Function).md)")
    }
    $Content = $Content -replace '(?m)^title: (.+)$', "title: `$1`nparent: Home`nnav_order: 4"

    & $WriteFile $ModulePage $Content

    Export-MamlCommandHelp -CommandHelp $CommandHelp -OutputFolder $TempPath -Force | Out-Null
    Get-ChildItem -LiteralPath (Join-Path -Path $TempPath -ChildPath $ModuleName) -Filter '*.xml' | Move-Item -Destination $ExternalHelp -Force

    #EndRegion  [ Module page & external help ]

    #Region     [ Home & tracking pages ]

    Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating the home & tracking pages"

    $Readme = Get-Content -LiteralPath (Join-Path -Path $RootPath -ChildPath 'README.md') -Raw
    $HomePage = @"
---
title: Home
has_children: true
layout: default
nav_order: 1
---

$Readme
"@
    & $WriteFile (Join-Path -Path $HelpDocsPath -ChildPath 'index.md') $HomePage

    #Sync the GitHub pages contributing page with the contributing guide
    $ContributingPath = Join-Path -Path (Join-Path -Path $RootPath -ChildPath '.github') -ChildPath 'CONTRIBUTING.md'
    if (Test-Path -Path $ContributingPath -PathType Leaf) {

        $ContributingFrontMatter = @"
---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/$ModuleName/blob/main/.github/CONTRIBUTING.md)

---


"@
        & $WriteFile (Join-Path -Path $HelpDocsPath -ChildPath 'Contributing.md') ($ContributingFrontMatter + [System.IO.File]::ReadAllText($ContributingPath))

    }

    $CsvRows = foreach ($Entry in ($Csv | Sort-Object -Property Category, Function)) {
        "| $($Entry.Category) | [$($Entry.Function)]($GitHubPageUri/site/$($Entry.Category)/$($Entry.Function).html) | $($Entry.Alias) | $($Entry.Visibility) | $($Entry.Example) |"
    }

    $Tracking = @"
---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

The tracking CSV lists every function, its category, & its alias. The documentation site is organized by its categories, so new functions must be added to it before the documentation is regenerated.

[Tracking CSV](https://github.com/Celerium/Celerium.PixelVault/blob/main/docs/functions.csv)

| Category | Function | Alias | Visibility | Example |
|----------|----------|-------|------------|---------|
$($CsvRows -join "`n")
"@
    & $WriteFile (Join-Path -Path $HelpDocsPath -ChildPath 'TrackingCSV.md') $Tracking

    #EndRegion  [ Home & tracking pages ]

    Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Cleaning up"

    Remove-Item -LiteralPath $TempPath -Recurse -Force
    Remove-Module -Name $ModuleName -Force -ErrorAction SilentlyContinue

    if ($ShowHelpDocs) { Invoke-Item -Path $HelpDocsPath }

    $TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
    Write-Verbose "Time to complete [ $([Math]::Round($TimeToComplete.TotalSeconds, 1)) ] seconds"

}
