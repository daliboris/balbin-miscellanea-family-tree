<#
.SYNOPSIS
Converts the Visio family trees (VSDX) of a folder into family tree graphs and TEI documents.

.DESCRIPTION
Runs src/run/vsdx-to-tei.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same results.
For every <name>.vsdx it stores the graph <name>.graph.xml and its Schematron report <name>.svrl.xml in the
graph folder (as vsdx-to-graph.ps1 does), and the standalone TEI document <name>.xml with its Schematron report
<name>.svrl.xml in the TEI folder, using <name>.relations.xml from the relations folder if it exists (see
docs/design.md). Prints a summary of the issues and failed checks (ft:summary, ft:tei per table). Same
behaviour as vsdx-to-tei.sh.

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

.PARAMETER InputDirectory
Folder with the .vsdx files (default of the pipeline: ../../../local/family-tree/input/vsdx).

.PARAMETER RelationsDirectory
Folder with the <name>.relations.xml files; may be missing (default: ../../../local/family-tree/input/relations).

.PARAMETER GraphDirectory
Folder for the graphs and their reports (default: ../../../local/family-tree/output/graph).

.PARAMETER TeiDirectory
Folder for the TEI documents and their reports (default: ../../../local/family-tree/output/tei).

.PARAMETER IncludeFilter
Regular expression the file names must match (default: \.vsdx$), e.g. "Tabule_II_" for one table.

.PARAMETER SnapTolerance
Largest distance (inches) of a free connector end from a box edge to count as touching the box (default 0.1).

.PARAMETER RowTolerance
Slack (inches) when testing whether two spouses are on one row (default 0.2).

.PARAMETER UnionDistance
Largest distance (inches) of a child's free connector end from the middle of its parents' marriage line
(default 0.6).

.PARAMETER GroupPattern
Regular expression (case ignored) of the text of a collective item, encoded as personGrp (default: potomstvo).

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
src/scripts/vsdx-to-tei.ps1
Converts all tables with the defaults.

.EXAMPLE
src/scripts/vsdx-to-tei.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
Converts only Tabule II, in Calabash.

.EXAMPLE
src/scripts/vsdx-to-tei.ps1 -NoEdition
Converts all tables without checking their links to the edition.

.EXAMPLE
src/scripts/vsdx-to-tei.ps1 -TeiDirectory ../../../local/family-tree/output/tei-test -GroupPattern 'potomstvo|knížata'
#>
[CmdletBinding()]
param(
    [string]$InputDirectory = '',
    [string]$RelationsDirectory = '',
    [string]$GraphDirectory = '',
    [string]$TeiDirectory = '',
    [string]$IncludeFilter = '',
    [string]$SnapTolerance = '',
    [string]$RowTolerance = '',
    [string]$UnionDistance = '',
    [string]$GroupPattern = '',
    [string]$Edition = '',
    [switch]$NoEdition,
    [string]$DebugPath = '',
    [ValidateSet('morgana', 'calabash')]
    [string]$Processor = 'morgana',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$pipeline = Join-Path (Split-Path $PSScriptRoot -Parent) 'run/vsdx-to-tei.xpl'

# option name -> value; the map of XSLT parameters is passed as an XPath expression (prefix ?)
$values = [ordered]@{}
if ($InputDirectory) { $values['input-directory'] = $InputDirectory }
if ($RelationsDirectory) { $values['relations-directory'] = $RelationsDirectory }
if ($GraphDirectory) { $values['graph-directory'] = $GraphDirectory }
if ($TeiDirectory) { $values['tei-directory'] = $TeiDirectory }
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
# a string literal in XPath: apostrophes doubled; characters special to cmd (Morgana.bat runs through it) as
# codepoints-to-string(n), otherwise e.g. | splits the command line
if ($GroupPattern) {
    $literal = ($GroupPattern.ToCharArray() | ForEach-Object {
            if ($_ -eq "'") { "''" }
            elseif ('|&<>^%"!'.Contains($_)) { "',codepoints-to-string($([int]$_)),'" }
            else { $_ }
        }) -join ''
    $parameters += "xs:QName('group-pattern'):concat('','$literal')"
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
