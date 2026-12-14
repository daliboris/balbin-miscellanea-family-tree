<#
.SYNOPSIS
Draws the TEI documents of the family trees of a folder as standalone SVG files.

.DESCRIPTION
Runs src/run/tei-to-svg.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same results.
For every TEI document <name>.xml of the TEI folder (made by vsdx-to-tei.ps1, possibly corrected by hand; the
Schematron reports <name>.svrl.xml are left out) it checks the TEI with schematron/tei.sch and stores the drawing
<name>.svg in the SVG folder. The level of a box is its generation, the order within a level is that of the TEI;
the layout is computed anew (see docs/design.md). Prints a summary (ft:summary, ft:svg per table: size, boxes,
levels, failed checks of the TEI). Same behaviour as tei-to-svg.sh.

Sizes are in SVG user units (px). A parameter not given keeps the default of the pipeline (listed below).

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

.PARAMETER TeiDirectory
Folder with the TEI documents (default of the pipeline: ../../../local/family-tree/output/tei).

.PARAMETER SvgDirectory
Folder for the SVG files (default: ../../../local/family-tree/output/svg).

.PARAMETER IncludeFilter
Regular expression the file names must match (default: \.xml$), e.g. "Tabule_II_" for one table.

.PARAMETER FontFamily
CSS font-family of the texts (default: system-ui, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif).

.PARAMETER FontSize
Font size (default 14).

.PARAMETER CharWidth
Average width of a lowercase letter as a fraction of the font size, the basis of the estimate of the box widths
(default 0.52). Increase it if the texts overflow their boxes, decrease it if the boxes are too wide.

.PARAMETER LineHeight
Line height as a multiple of the font size (default 1.25).

.PARAMETER Padding
Space between the text and the edge of its box (default 8).

.PARAMETER BoxMinWidth
Smallest width of a box (default 120). Equal to BoxMaxWidth, all boxes have one width.

.PARAMETER BoxMaxWidth
Largest width of a box; longer texts are wrapped (default 220).

.PARAMETER BoxGap
Smallest horizontal gap between boxes that are not spouses (default 24).

.PARAMETER SpouseGap
Horizontal gap between spouses, the length of the marriage line (default 32).

.PARAMETER LevelGap
Vertical gap between levels (generations), where the lines of descent run (default 44).

.PARAMETER ChildrenUnder
What the children are centred under: parent (default; under the parent with parents in the table, the line of
blood stays straight as in the Visio drawings) or marriage (under the middle of the marriage line).

.PARAMETER Margin
Empty space around the drawing (default of the stylesheet: 16).

.PARAMETER NoArrows
Lines of descent without arrows.

.PARAMETER Processor
morgana (default) or calabash.

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/tei-to-svg.ps1
Draws all tables with the defaults.

.EXAMPLE
src/scripts/tei-to-svg.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
Draws only Tabule II, in Calabash.

.EXAMPLE
src/scripts/tei-to-svg.ps1 -FontFamily "Georgia, 'Times New Roman', serif" -FontSize 16 -CharWidth 0.5
Draws all tables in a larger serif font.

.EXAMPLE
src/scripts/tei-to-svg.ps1 -SvgDirectory ../../../local/family-tree/output/svg-test -ChildrenUnder marriage -NoArrows
#>
[CmdletBinding()]
param(
    [string]$TeiDirectory = '',
    [string]$SvgDirectory = '',
    [string]$IncludeFilter = '',
    [string]$FontFamily = '',
    [string]$FontSize = '',
    [string]$CharWidth = '',
    [string]$LineHeight = '',
    [string]$Padding = '',
    [string]$BoxMinWidth = '',
    [string]$BoxMaxWidth = '',
    [string]$BoxGap = '',
    [string]$SpouseGap = '',
    [string]$LevelGap = '',
    [ValidateSet('', 'parent', 'marriage')]
    [string]$ChildrenUnder = '',
    [string]$Margin = '',
    [switch]$NoArrows,
    [ValidateSet('morgana', 'calabash')]
    [string]$Processor = 'morgana',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$pipeline = Join-Path (Split-Path $PSScriptRoot -Parent) 'run/tei-to-svg.xpl'

# a string literal in XPath: apostrophes doubled; characters special to cmd (Morgana.bat runs through it) as
# codepoints-to-string(n), otherwise e.g. | splits the command line
function ConvertTo-XPathString([string]$Value) {
    $literal = ($Value.ToCharArray() | ForEach-Object {
            if ($_ -eq "'") { "''" }
            elseif ('|&<>^%"!'.Contains($_)) { "',codepoints-to-string($([int]$_)),'" }
            else { $_ }
        }) -join ''
    "concat('','$literal')"
}

# option name -> value; options of the XPath type (strings with special characters, the map) get the prefix ?
$values = [ordered]@{}
if ($TeiDirectory) { $values['tei-directory'] = $TeiDirectory }
if ($SvgDirectory) { $values['svg-directory'] = $SvgDirectory }
if ($IncludeFilter) { $values['include-filter'] = $IncludeFilter }
if ($FontFamily) { $values['font-family'] = '?' + (ConvertTo-XPathString $FontFamily) }
foreach ($p in @(@('font-size', $FontSize), @('char-width', $CharWidth), @('line-height', $LineHeight),
        @('padding', $Padding), @('box-min-width', $BoxMinWidth), @('box-max-width', $BoxMaxWidth),
        @('box-gap', $BoxGap), @('spouse-gap', $SpouseGap), @('level-gap', $LevelGap))) {
    if ($p[1]) {
        if ($p[1] -notmatch '^[0-9]+(\.[0-9]+)?$') { Write-Error "Not a number: $($p[0]) = $($p[1])" }
        $values[$p[0]] = $p[1]
    }
}
if ($ChildrenUnder) { $values['children-under'] = $ChildrenUnder }
$parameters = @()
if ($Margin) {
    if ($Margin -notmatch '^[0-9]+(\.[0-9]+)?$') { Write-Error "Not a number: margin = $Margin" }
    $parameters += "xs:QName('margin'):xs:double('$Margin')"
}
if ($NoArrows) { $parameters += "xs:QName('arrows'):false()" }
if ($parameters) { $values['parameters'] = '?map{' + ($parameters -join ',') + '}' }

$options = @()
foreach ($name in $values.Keys) {
    if ($Processor -eq 'morgana') { $options += "-option:$name=$($values[$name])" }
    else { $options += "$name=$($values[$name])" }
}
if ($Processor -eq 'morgana') { Morgana $pipeline @options }
else { xmlcalabash $pipeline @options }
exit $LASTEXITCODE
