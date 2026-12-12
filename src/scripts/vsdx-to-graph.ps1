<#
.SYNOPSIS
Converts the Visio family trees (VSDX) of a folder into family tree graphs.

.DESCRIPTION
Runs src/run/vsdx-to-graph.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same graphs.
For every <name>.vsdx it stores <name>.graph.xml and the Schematron report <name>.svrl.xml in the output folder,
using <name>.relations.xml from the relations folder if it exists (see docs/design.md). Prints a summary of the
issues found (ft:summary). Same behaviour as vsdx-to-graph.sh.

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

.PARAMETER InputDirectory
Folder with the .vsdx files (default of the pipeline: ../../../local/family-tree/input/vsdx).

.PARAMETER RelationsDirectory
Folder with the <name>.relations.xml files; may be missing (default: ../../../local/family-tree/input/relations).

.PARAMETER OutputDirectory
Folder for the graphs and reports (default: ../../../local/family-tree/output/graph).

.PARAMETER IncludeFilter
Regular expression the file names must match (default: \.vsdx$), e.g. "Tabule_II_" for one table.

.PARAMETER SnapTolerance
Largest distance (inches) of a free connector end from a box edge to count as touching the box (default 0.1).

.PARAMETER RowTolerance
Slack (inches) when testing whether two spouses are on one row (default 0.2).

.PARAMETER UnionDistance
Largest distance (inches) of a child's free connector end from the middle of its parents' marriage line
(default 0.6).

.PARAMETER Edition
The TEI of the edition, against which the links of the boxes to the edition (ft:link in the relations files) are
checked (default of the pipeline: ../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml).

.PARAMETER NoEdition
Do not read the edition: the links are taken over from the relations files without being checked.

.PARAMETER DebugPath
Folder for intermediate results (the parts read from each .vsdx as <name>.vsdx.xml); none by default.

.PARAMETER Processor
morgana (default) or calabash.

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/vsdx-to-graph.ps1
Converts all tables with the defaults.

.EXAMPLE
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -UnionDistance 0.4 -Processor calabash
Converts only Tabule II with a stricter distance to the marriage line, in Calabash.

.EXAMPLE
src/scripts/vsdx-to-graph.ps1 -Edition ../../../local/edition/text/output/jinn-tap/miscellanea-decas-ii-liber-i-00-19.xml
Checks the links to the edition against another version of the edition text.

.EXAMPLE
src/scripts/vsdx-to-graph.ps1 -OutputDirectory ../../../local/family-tree/output/test -DebugPath ../../../local/family-tree/output/debug
#>
[CmdletBinding()]
param(
    [string]$InputDirectory = '',
    [string]$RelationsDirectory = '',
    [string]$OutputDirectory = '',
    [string]$IncludeFilter = '',
    [string]$SnapTolerance = '',
    [string]$RowTolerance = '',
    [string]$UnionDistance = '',
    [string]$Edition = '',
    [switch]$NoEdition,
    [string]$DebugPath = '',
    [ValidateSet('morgana', 'calabash')]
    [string]$Processor = 'morgana',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$pipeline = Join-Path (Split-Path $PSScriptRoot -Parent) 'run/vsdx-to-graph.xpl'

# option name -> value; the map of XSLT parameters is passed as an XPath expression (prefix ?)
$values = [ordered]@{}
if ($InputDirectory) { $values['input-directory'] = $InputDirectory }
if ($RelationsDirectory) { $values['relations-directory'] = $RelationsDirectory }
if ($OutputDirectory) { $values['output-directory'] = $OutputDirectory }
if ($IncludeFilter) { $values['include-filter'] = $IncludeFilter }
if ($DebugPath) { $values['debug-path'] = $DebugPath }
if ($NoEdition) { $values['edition'] = '' }
elseif ($Edition) { $values['edition'] = $Edition }
$parameters = @()
foreach ($p in @(@('snap-tolerance', $SnapTolerance), @('row-tolerance', $RowTolerance), @('union-distance', $UnionDistance))) {
    if ($p[1]) {
        if ($p[1] -notmatch '^[0-9]+(\.[0-9]+)?$') { Write-Error "Not a number: $($p[0]) = $($p[1])" }
        $parameters += "xs:QName('$($p[0])'):xs:double('$($p[1])')"
    }
}
if ($parameters) { $values['parameters'] = '?map{' + ($parameters -join ',') + '}' }

$options = @()
foreach ($name in $values.Keys) {
    if ($Processor -eq 'morgana') { $options += "-option:$name=$($values[$name])" }
    else { $options += "$name=$($values[$name])" }
}
if ($Processor -eq 'morgana') { Morgana $pipeline @options }
else { xmlcalabash $pipeline @options }
exit $LASTEXITCODE
