<#
    Checks some templates rather than all of them: each template named is rendered for the models whose directive lists it
    (the models of that database and temporalization, handwritten ones included) and compared with its golden file
    (run-all.ps1 -Name). Most of the time of a run of all models goes to the bindings of every model, so a template of one
    database and temporalization takes a minute or two rather than the half hour of run-all.ps1.

    Usage:
      check-template.ps1 -Template SQL/Snowflake/uni/CreateAnchors.sisula[,...] [-CSharp] [-Anchor <checkout>]
      check-template.ps1 -Since master [-CSharp] [-Anchor <checkout>]

    -Template  templates in the Anchor checkout, as the directives list them (/ or \ both do)
    -Since     every template that differs from that commit of the Anchor checkout, committed or not, and the new ones
    -CSharp    also renders them with the C# renderer of sisula-mssql (csharp-check.ps1 -Name), the one in SQL Server

    A template listed by several directives (uni/AddDescriptions.sisula of Snowflake is also in bi and crt) is checked for
    each of them. A change to a script that prepares the schema (Helpers.js, a NamingConvention.js, a derive.js) reaches
    every template of a database, and is checked with run-all.ps1. Exits 1 if anything differs.
#>
[CmdletBinding()]
param(
    [string[]] $Template,
    [string] $Since,
    [switch] $CSharp,
    [string] $Anchor
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'directive.ps1')
if (-not $Anchor) { $Anchor = Join-Path $PSScriptRoot '..\..\..\..\anchor' }
$Anchor = (Resolve-Path $Anchor).Path

# powershell -File passes "a,b" as one string
$Template = @($Template | ForEach-Object { $_ -split ',' } | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_.Trim().Replace('\', '/') })
if ($Since) {
    $changed = @(git -C $Anchor diff --name-only $Since -- 'SQL/*.sisula')
    if ($LASTEXITCODE -ne 0) { throw "git diff $Since failed in $Anchor" }
    $Template += $changed
    $Template += @(git -C $Anchor ls-files --others --exclude-standard -- 'SQL/*.sisula')
}
$Template = @($Template | Where-Object { $_ } | Sort-Object -Unique)
if ($Template.Count -eq 0) { Write-Host 'No templates to check.'; exit 0 }
foreach ($t in $Template) { if (-not (Test-Path (Join-Path $Anchor $t))) { throw "No template $t in $Anchor" } }

# the directives that list them, and the models of each
$models = @(Get-ChildItem (Join-Path $root 'models') -Filter *.xml | Sort-Object Name | ForEach-Object {
    [pscustomobject]@{ Name = $_.BaseName; Database = Get-ModelDatabase $_.FullName; Temporalization = Get-ModelTemporalization $_.FullName }
})
$groups = @()
$listed = @{}
foreach ($d in Get-ChildItem $Anchor -Filter '*.directive' | Sort-Object Name) {
    $m = [regex]::Match($d.BaseName, '^(\w+)_(uni|bi|crt)$')
    if (-not $m.Success) { continue }
    $entries = @(Read-DirectiveEntries $d.FullName | ForEach-Object { $_.Replace('\', '/') })
    $mine = @($Template | Where-Object { $entries -contains $_ })
    if ($mine.Count -eq 0) { continue }
    foreach ($t in $mine) { $listed[$t] = $true }
    $variants = @($models | Where-Object { $_.Database -eq $m.Groups[1].Value -and $_.Temporalization -eq $m.Groups[2].Value } | ForEach-Object { $_.Name })
    $groups += [pscustomobject]@{
        Directive = $d.Name; Variants = $variants
        Names = @($mine | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) })
    }
}
foreach ($t in $Template) { if (-not $listed[$t]) { Write-Host "SKIP  $t`: no directive lists it" } }

$summary = @()
$failed = 0
foreach ($g in $groups) {
    if ($g.Variants.Count -eq 0) { $summary += "$($g.Directive): no model to check it with"; continue }
    Write-Host ''
    Write-Host "== $($g.Directive): $($g.Names -join ', ') on $($g.Variants.Count) models"
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot 'run-all.ps1'),
        '-Variant', ($g.Variants -join ','), '-Name', ($g.Names -join ','), '-Anchor', $Anchor)
    & powershell @arguments
    $js = $LASTEXITCODE
    $line = "$($g.Directive): $($g.Names.Count) templates on $($g.Variants.Count) models, JavaScript " + $(if ($js -eq 0) { 'identical' } else { 'DIFFERS' })
    if ($js -ne 0) { $failed++ }
    if ($CSharp) {
        $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot 'csharp-check.ps1'),
            '-Variant', ($g.Variants -join ','), '-Name', ($g.Names -join ','), '-Anchor', $Anchor)
        & powershell @arguments
        $line += ', C# ' + $(if ($LASTEXITCODE -eq 0) { 'identical' } else { 'DIFFERS' })
        if ($LASTEXITCODE -ne 0) { $failed++ }
    }
    $summary += $line
}
Write-Host ''
$summary | ForEach-Object { Write-Host $_ }
if ($failed -gt 0) { exit 1 }
