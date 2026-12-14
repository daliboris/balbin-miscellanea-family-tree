#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Draws the TEI documents of the family trees of a folder as standalone SVG files.

Runs src/run/tei-to-svg.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same results.
For every TEI document <name>.xml of the TEI folder (made by vsdx-to-tei.sh, possibly corrected by hand; the
Schematron reports <name>.svrl.xml are left out) it checks the TEI with schematron/tei.sch and stores the drawing
<name>.svg in the SVG folder. The level of a box is its generation, the order within a level is that of the TEI;
the layout is computed anew (see docs/design.md). Prints a summary (ft:summary, ft:svg per table: size, boxes,
levels, failed checks of the TEI). Same behaviour as tei-to-svg.ps1.

Sizes are in SVG user units (px). An option not given keeps the default of the pipeline (listed below).

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

Usage: src/scripts/tei-to-svg.sh [options]

  --tei-directory DIR      folder with the TEI documents
                           (default of the pipeline: ../../../local/family-tree/output/tei)
  --svg-directory DIR      folder for the SVG files (default: ../../../local/family-tree/output/svg)
  --include-filter REGEX   regular expression the file names must match (default: \.xml$),
                           e.g. "Tabule_II_" for one table
  --font-family FAMILY     CSS font-family of the texts
                           (default: system-ui, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif)
  --font-size NUMBER       font size (default 14)
  --char-width NUMBER      average width of a lowercase letter as a fraction of the font size, the basis of
                           the estimate of the box widths (default 0.52); increase it if the texts overflow
                           their boxes, decrease it if the boxes are too wide
  --line-height NUMBER     line height as a multiple of the font size (default 1.25)
  --padding NUMBER         space between the text and the edge of its box (default 8)
  --box-min-width NUMBER   smallest width of a box (default 120); equal to --box-max-width, all boxes have
                           one width
  --box-max-width NUMBER   largest width of a box; longer texts are wrapped (default 220)
  --box-gap NUMBER         smallest horizontal gap between boxes that are not spouses (default 24)
  --spouse-gap NUMBER      horizontal gap between spouses, the length of the marriage line (default 32)
  --level-gap NUMBER       vertical gap between levels (generations), where the lines of descent run
                           (default 44)
  --children-under WHAT    what the children are centred under: parent (default; under the parent with
                           parents in the table, the line of blood stays straight as in the Visio drawings) or
                           marriage (under the middle of the marriage line)
  --margin NUMBER          empty space around the drawing (default of the stylesheet: 16)
  --no-arrows              lines of descent without arrows
  --processor NAME         morgana (default) or calabash
  -h, --help, -?           show this help

Examples:
  src/scripts/tei-to-svg.sh
  src/scripts/tei-to-svg.sh --include-filter 'Tabule_II_' --processor calabash
  src/scripts/tei-to-svg.sh --font-family "Georgia, 'Times New Roman', serif" --font-size 16 --char-width 0.5
  src/scripts/tei-to-svg.sh --svg-directory ../../../local/family-tree/output/svg-test \
    --children-under marriage --no-arrows
USAGE
}
names=()
values=()
parameters=()
processor=morgana
add() { names+=("$1"); values+=("$2"); }
is_number() {
  [[ "$2" =~ ^[0-9]+(\.[0-9]+)?$ ]] || { echo "not a number: $1 = $2" >&2; exit 2; }
}
# the content of a string literal in XPath: apostrophes doubled; characters special to cmd (Morgana.bat runs
# through it) as codepoints-to-string(n), otherwise e.g. | splits the command line
literal() {
  local s="$1" out="" c i
  for ((i = 0; i < ${#s}; i++)); do
    c="${s:i:1}"
    case "$c" in
      "'") out+="''" ;;
      '|'|'&'|'<'|'>'|'^'|'%'|'"'|'!') out+="',codepoints-to-string($(printf '%d' "'$c")),'" ;;
      *) out+="$c" ;;
    esac
  done
  printf '%s' "$out"
}
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --no-arrows) parameters+=("xs:QName('arrows'):false()"); shift; continue ;;
    --tei-directory|--svg-directory|--include-filter|--font-family|--font-size|--char-width|--line-height|--padding|--box-min-width|--box-max-width|--box-gap|--spouse-gap|--level-gap|--children-under|--margin|--processor)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      case "$1" in
        --font-family) add font-family "?concat('','$(literal "$2")')" ;;
        --font-size|--char-width|--line-height|--padding|--box-min-width|--box-max-width|--box-gap|--spouse-gap|--level-gap)
          is_number "${1#--}" "$2"; add "${1#--}" "$2" ;;
        --children-under)
          case "$2" in parent|marriage) add children-under "$2" ;; *) echo "unknown value of --children-under: $2" >&2; usage >&2; exit 2 ;; esac ;;
        --margin) is_number margin "$2"; parameters+=("xs:QName('margin'):xs:double('$2')") ;;
        --processor)
          case "$2" in morgana|calabash) processor="$2" ;; *) echo "unknown processor: $2" >&2; usage >&2; exit 2 ;; esac ;;
        *) add "${1#--}" "$2" ;;
      esac
      shift 2 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
if [ ${#parameters[@]} -gt 0 ]; then
  joined="$(IFS=,; echo "${parameters[*]}")"
  add parameters "?map{$joined}"
fi
options=()
for i in "${!names[@]}"; do
  if [ "$processor" = morgana ]; then options+=("-option:${names[$i]}=${values[$i]}")
  else options+=("${names[$i]}=${values[$i]}"); fi
done
src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then src="$(cygpath -m "$src")"; fi
if [ "$processor" = morgana ]; then exec morgana "$src/run/tei-to-svg.xpl" "${options[@]}"
else exec xmlcalabash "$src/run/tei-to-svg.xpl" "${options[@]}"; fi
