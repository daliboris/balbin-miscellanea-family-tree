#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Converts the Visio family trees (VSDX) of a folder into family tree graphs and TEI documents.

Runs src/run/vsdx-to-tei.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same results.
For every <name>.vsdx it stores the graph <name>.graph.xml and its Schematron report <name>.svrl.xml in the
graph folder (as vsdx-to-graph.sh does), and the standalone TEI document <name>.xml with its Schematron report
<name>.svrl.xml in the TEI folder, using <name>.relations.xml from the relations folder if it exists (see
docs/design.md). Prints a summary of the issues and failed checks (ft:summary, ft:tei per table). Same
behaviour as vsdx-to-tei.ps1.

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

Usage: src/scripts/vsdx-to-tei.sh [options]

  --input-directory DIR      folder with the .vsdx files
                             (default of the pipeline: ../../../local/family-tree/input/vsdx)
  --relations-directory DIR  folder with the <name>.relations.xml files; may be missing
                             (default: ../../../local/family-tree/input/relations)
  --graph-directory DIR      folder for the graphs and their reports
                             (default: ../../../local/family-tree/output/graph)
  --tei-directory DIR        folder for the TEI documents and their reports
                             (default: ../../../local/family-tree/output/tei)
  --include-filter REGEX     regular expression the file names must match (default: \.vsdx$),
                             e.g. "Tabule_II_" for one table
  --snap-tolerance NUMBER    largest distance (inches) of a free connector end from a box edge to count as
                             touching the box (default 0.1)
  --row-tolerance NUMBER     slack (inches) when testing whether two spouses are on one row (default 0.2)
  --union-distance NUMBER    largest distance (inches) of a child's free connector end from the middle of its
                             parents' marriage line (default 0.6)
  --group-pattern REGEX      regular expression (case ignored) of the text of a collective item, encoded as
                             personGrp (default: potomstvo)
  --edition FILE             TEI of the edition, against which the links of the boxes to the edition
                             (link in the relations files) are checked (default of the pipeline:
                             ../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml)
  --no-edition               do not read the edition: the links are taken over without being checked
  --debug-path DIR           folder for intermediate results (the parts read from each .vsdx as
                             <name>.vsdx.xml); none by default
  --processor NAME           morgana (default) or calabash
  -h, --help, -?             show this help

Examples:
  src/scripts/vsdx-to-tei.sh
  src/scripts/vsdx-to-tei.sh --include-filter 'Tabule_II_' --processor calabash
  src/scripts/vsdx-to-tei.sh --no-edition
  src/scripts/vsdx-to-tei.sh --tei-directory ../../../local/family-tree/output/tei-test \
    --group-pattern 'potomstvo|knížata'
USAGE
}
names=()
values=()
parameters=()
processor=morgana
add() { names+=("$1"); values+=("$2"); }
number() {
  [[ "$2" =~ ^[0-9]+(\.[0-9]+)?$ ]] || { echo "not a number: $1 = $2" >&2; exit 2; }
  parameters+=("xs:QName('$1'):xs:double('$2')")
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
    --no-edition) add edition ''; shift; continue ;;
    --input-directory|--relations-directory|--graph-directory|--tei-directory|--include-filter|--debug-path|--edition|--snap-tolerance|--row-tolerance|--union-distance|--group-pattern|--processor)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      case "$1" in
        --snap-tolerance|--row-tolerance|--union-distance) number "${1#--}" "$2" ;;
        --group-pattern) parameters+=("xs:QName('group-pattern'):concat('','$(literal "$2")')") ;;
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
if [ "$processor" = morgana ]; then exec morgana "$src/run/vsdx-to-tei.xpl" "${options[@]}"
else exec xmlcalabash "$src/run/vsdx-to-tei.xpl" "${options[@]}"; fi
