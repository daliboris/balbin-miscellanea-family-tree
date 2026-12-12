#!/usr/bin/env bash
usage() {
  cat <<'EOF'
Converts the Visio family trees (VSDX) of a folder into family tree graphs.

Runs src/run/vsdx-to-graph.xpl in MorganaXProc-IIIse (default) or XML Calabash 3; both give the same graphs.
For every <name>.vsdx it stores <name>.graph.xml and the Schematron report <name>.svrl.xml in the output folder,
using <name>.relations.xml from the relations folder if it exists (see docs/design.md). Prints a summary of the
issues found (ft:summary). Same behaviour as vsdx-to-graph.ps1.

Relative paths are relative to src/run/ (the folder of the pipeline), not to the current directory.

Usage: src/scripts/vsdx-to-graph.sh [options]

  --input-directory DIR      folder with the .vsdx files
                             (default of the pipeline: ../../../local/family-tree/input/vsdx)
  --relations-directory DIR  folder with the <name>.relations.xml files; may be missing
                             (default: ../../../local/family-tree/input/relations)
  --output-directory DIR     folder for the graphs and reports (default: ../../../local/family-tree/output/graph)
  --include-filter REGEX     regular expression the file names must match (default: \.vsdx$),
                             e.g. "Tabule_II_" for one table
  --snap-tolerance NUMBER    largest distance (inches) of a free connector end from a box edge to count as
                             touching the box (default 0.1)
  --row-tolerance NUMBER     slack (inches) when testing whether two spouses are on one row (default 0.2)
  --union-distance NUMBER    largest distance (inches) of a child's free connector end from the middle of its
                             parents' marriage line (default 0.6)
  --edition FILE             TEI of the edition, against which the links of the boxes to the edition
                             (link in the relations files) are checked (default of the pipeline:
                             ../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml)
  --no-edition               do not read the edition: the links are taken over without being checked
  --debug-path DIR           folder for intermediate results (the parts read from each .vsdx as
                             <name>.vsdx.xml); none by default
  --processor NAME           morgana (default) or calabash
  -h, --help, -?             show this help

Examples:
  src/scripts/vsdx-to-graph.sh
  src/scripts/vsdx-to-graph.sh --include-filter 'Tabule_II_' --union-distance 0.4 --processor calabash
  src/scripts/vsdx-to-graph.sh --edition ../../../local/edition/text/output/jinn-tap/miscellanea-decas-ii-liber-i-00-19.xml
  src/scripts/vsdx-to-graph.sh --output-directory ../../../local/family-tree/output/test \
    --debug-path ../../../local/family-tree/output/debug
EOF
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
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --no-edition) add edition ''; shift; continue ;;
    --input-directory|--relations-directory|--output-directory|--include-filter|--debug-path|--edition|--snap-tolerance|--row-tolerance|--union-distance|--processor)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      case "$1" in
        --snap-tolerance|--row-tolerance|--union-distance) number "${1#--}" "$2" ;;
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
if [ "$processor" = morgana ]; then exec morgana "$src/run/vsdx-to-graph.xpl" "${options[@]}"
else exec xmlcalabash "$src/run/vsdx-to-graph.xpl" "${options[@]}"; fi
