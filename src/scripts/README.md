# Launch scripts

Scripts that run the XProc pipelines of `src/run/`. Each script exists in two versions with the same behaviour:
`.ps1` (PowerShell 7, Windows) and `.sh` (Git Bash, Linux/CI). Full help: `-Help` (or `-?`) in PowerShell,
`--help` in Bash. The pipeline and its stages are described in `docs/design.md`.

| Script | Stage | Pipeline | Result |
| --- | --- | --- | --- |
| `vsdx-to-graph` | 1: Visio (VSDX) → graph | `src/run/vsdx-to-graph.xpl` | graphs |
| `vsdx-to-tei` | 1 + 2: VSDX → graph → TEI | `src/run/vsdx-to-tei.xpl` | graphs and TEI |

Stage 3 (TEI → SVG) has no script yet.

## Which script when

- **`vsdx-to-graph`** – while tuning the reading of the Visio drawings: after a change of a `.vsdx` file, of a
  `.relations.xml` file or of the tolerances, to see the issues (`ft:issue`) and failed checks of the graph
  without producing TEI.
- **`vsdx-to-tei`** – the usual run: produces the graphs and the TEI documents of the tables at once (it stores
  the graphs the same way as `vsdx-to-graph`). Use it when the graphs are without issues, or simply always.

Both print a summary (`ft:summary`, one `ft:table` per file; `vsdx-to-tei` adds `ft:tei` with the failed
checks of the TEI). All three tables must give zero issues and zero failed checks.

## Inputs and outputs

Paths relative to the repository root; the data are outside the repository, in `../local/` (not versioned).

| What | Usual location | Parameter (PowerShell / Bash) |
| --- | --- | --- |
| Visio sources `<name>.vsdx` | `../local/family-tree/input/vsdx/` | `-InputDirectory` / `--input-directory` |
| Relations (links to the edition, extra relations) `<name>.relations.xml`, optional | `../local/family-tree/input/relations/` | `-RelationsDirectory` / `--relations-directory` |
| TEI of the edition the links are checked against | `../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` | `-Edition` / `--edition`, `-NoEdition` / `--no-edition` |
| Graph `<name>.graph.xml` and its Schematron report `<name>.svrl.xml` | `../local/family-tree/output/graph/` | `vsdx-to-graph`: `-OutputDirectory` / `--output-directory`; `vsdx-to-tei`: `-GraphDirectory` / `--graph-directory` |
| TEI `<name>.xml` and its Schematron report `<name>.svrl.xml` (`vsdx-to-tei` only) | `../local/family-tree/output/tei/` | `-TeiDirectory` / `--tei-directory` |
| Parts read from the archive `<name>.vsdx.xml` (debugging) | none by default | `-DebugPath` / `--debug-path` |

**Relative paths given in parameters are resolved against `src/run/`** (the folder of the pipeline), not
against the current directory: the defaults are therefore written as `../../../local/family-tree/…`.

## Parameters

Common to both scripts (all optional; without them the defaults of the pipeline apply):

| PowerShell | Bash | Meaning | Default |
| --- | --- | --- | --- |
| `-InputDirectory` | `--input-directory` | folder with the `.vsdx` files | see above |
| `-RelationsDirectory` | `--relations-directory` | folder with the `.relations.xml` files; may be missing | see above |
| `-IncludeFilter` | `--include-filter` | regular expression the file names must match, e.g. `Tabule_II_` | `\.vsdx$` |
| `-SnapTolerance` | `--snap-tolerance` | largest distance (inches) of a free connector end from a box edge to count as touching | `0.1` |
| `-RowTolerance` | `--row-tolerance` | slack (inches) when testing whether two spouses are on one row | `0.2` |
| `-UnionDistance` | `--union-distance` | largest distance (inches) of a child's connector end from the middle of the parents' marriage line | `0.6` |
| `-Edition` | `--edition` | TEI of the edition for checking the links | see above |
| `-NoEdition` | `--no-edition` | do not read the edition; the links are taken over unchecked | – |
| `-DebugPath` | `--debug-path` | folder for intermediate results | none |
| `-Processor` | `--processor` | `morgana` (MorganaXProc-IIIse) or `calabash` (XML Calabash 3); same results | `morgana` |

Only `vsdx-to-graph`:

| PowerShell | Bash | Meaning | Default |
| --- | --- | --- | --- |
| `-OutputDirectory` | `--output-directory` | folder for the graphs and their reports | see above |

Only `vsdx-to-tei`:

| PowerShell | Bash | Meaning | Default |
| --- | --- | --- | --- |
| `-GraphDirectory` | `--graph-directory` | folder for the graphs and their reports | see above |
| `-TeiDirectory` | `--tei-directory` | folder for the TEI documents and their reports | see above |
| `-GroupPattern` | `--group-pattern` | regular expression (case ignored) of the text of a collective item, encoded as `personGrp` | `potomstvo` |

## Examples

Run from the repository root:

```powershell
src/scripts/vsdx-to-tei.ps1                                              # graphs and TEI of all tables
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
src/scripts/vsdx-to-graph.ps1 -UnionDistance 0.4 -DebugPath ../../../local/family-tree/output/debug
src/scripts/vsdx-to-tei.ps1 -NoEdition
src/scripts/vsdx-to-tei.ps1 -TeiDirectory ../../../local/family-tree/output/tei-test -GroupPattern 'potomstvo|knížata'
```

The scripts need `Morgana` or `xmlcalabash` on the `PATH`. `Morgana` is a batch file and cmd takes `|` as a
pipe: the scripts encode the characters special to cmd only in `-GroupPattern`, so with Morgana avoid `|` in
the other values (e.g. `-IncludeFilter`) or use `-Processor calabash` (see `docs/gotchas.md`).
