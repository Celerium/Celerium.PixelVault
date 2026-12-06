<#
.SYNOPSIS
    Pester tests for the comment-based help of every function

.DESCRIPTION
    Checks that every exported function has comment-based help directly below
    its declaration with the sections required by AGENTS.md, in order:
    SYNOPSIS, DESCRIPTION, PARAMETER (one per parameter), EXAMPLE, LINK

    The LINK must be the GitHub Pages page of the function in the category
    listed in docs\functions.csv. Tests tagged 'Online' check that the links
    respond & are excluded by default

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\HelpComment.Tests.ps1 -Data @{ Version = '1.0.0'; BuildTarget = 'notBuilt' })

    Runs the help tests against the source module

.LINK
    https://github.com/Celerium/Celerium.PixelVault
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.PixelVault',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-PixelVaultTest.ps1') -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $Categories     = @{}
    foreach ($Row in (Import-Csv -LiteralPath (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'functions.csv'))) {
        $Categories[$Row.Function] = $Row.Category
    }

    $CommonParameters = @([System.Management.Automation.PSCmdlet]::CommonParameters) + @([System.Management.Automation.PSCmdlet]::OptionalCommonParameters)

    $FunctionCases = foreach ($Command in (Get-Command -Module $ModuleName -CommandType Function | Sort-Object -Property Name)) {
        @{
            Name        = $Command.Name
            Category    = $Categories[$Command.Name]
            Parameters  = @($Command.Parameters.Keys | Where-Object { $_ -notin $CommonParameters })
        }
    }

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] help" {

    Context '[ <Name> ]' -ForEach $FunctionCases {

        BeforeAll {
            $Help       = Get-Help -Name $Name -Full
            $Definition = (Get-Command -Name $Name).Definition
        }

        It 'Is listed in docs\functions.csv' {
            $Category | Should -Not -BeNullOrEmpty
        }

        It 'Has comment-based help directly below the declaration' {
            $Definition.TrimStart() | Should -BeLike '<#*'
        }

        It 'Has the help sections in the AGENTS.md order' {
            $Positions = foreach ($Section in @('.SYNOPSIS', '.DESCRIPTION', '.EXAMPLE', '.LINK')) {
                $Definition.IndexOf($Section, [System.StringComparison]::Ordinal)
            }
            $Positions | Should -Not -Contain -1
            ($Positions -join ',') | Should -Be (($Positions | Sort-Object) -join ',')

            $FirstParameter = $Definition.IndexOf('.PARAMETER', [System.StringComparison]::Ordinal)
            if ($FirstParameter -ge 0) {
                $FirstParameter | Should -BeGreaterThan $Positions[1]
                $FirstParameter | Should -BeLessThan $Positions[2]
            }
        }

        It 'Has a synopsis & a description' {
            $Help.Synopsis | Should -Not -BeNullOrEmpty
            $Help.Description | Should -Not -BeNullOrEmpty
        }

        It 'Has at least one example with code & a description' {
            @($Help.Examples.Example).Count | Should -BeGreaterOrEqual 1
            foreach ($Example in $Help.Examples.Example) {
                $Example.Code | Should -Not -BeNullOrEmpty
                ($Example.Remarks | Out-String).Trim() | Should -Not -BeNullOrEmpty
            }
        }

        It 'Documents every parameter' {
            foreach ($Parameter in $Parameters) {
                $ParameterHelp = $Help.Parameters.Parameter | Where-Object { $_.Name -eq $Parameter }
                ($ParameterHelp.Description | Out-String).Trim() | Should -Not -BeNullOrEmpty -Because "[ $Parameter ] needs a description"
            }
        }

        It 'Links to its GitHub Pages page' {
            $Help.RelatedLinks.NavigationLink.Uri | Should -Contain "https://celerium.github.io/Celerium.PixelVault/site/$Category/$Name.html"
        }

        It 'The link responds' -Tag 'Online' {
            foreach ($Uri in $Help.RelatedLinks.NavigationLink.Uri) {
                (Invoke-WebRequest -Uri $Uri -UseBasicParsing -ErrorAction Stop).StatusCode | Should -Be 200
            }
        }

    }

}
