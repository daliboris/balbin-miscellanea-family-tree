# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Conversion of the family trees (genealogical tables, "Tabule I–III") of the digital edition of Bohuslav
Balbín, *Miscellanea historica Regni Bohemiae*, from Microsoft Visio (`.vsdx`) into:

1. **TEI**, one standalone document per table: persons by generation (`listPerson`) and their relations
   (`listRelation`); no `<tree>`;
2. **SVG** generated from that TEI, a standalone file displayed in the Jinks (TEI Publisher) app of the edition
   (`../balbin-miscellanea-web-app`, data in `../balbin-miscellanea-web-data`).

**The agreed design is in `docs/design.md`** (pipeline, how the VSDX is read, the `.relations.xml` files that
complete links Visio leaves unresolved, TEI encoding, SVG layout, stages, decisions with dates): read it before
implementing. Stages 1 (VSDX → graph), 2 (graph → TEI) and 3 (TEI → SVG) are done, the boxes are linked to the
edition text (section "Links to the edition text"); the Jinks integration (stage 4) is not started.

The tables are part of the digital edition together with the paragraphs describing them
(`miscellanea-decas-ii-liber-i-00-19`, pp. 11–13, `div.03.00`–`div.03.02`; user, 2026-12-12): a box keeps its
own `xml:id` built from the edition scheme (`ft.per.div-03.00.p-02.01`) and refers to the name in the text by
`@corresp`. The links are in the relations files.

Requirements for the SVG (from the user, 2026-12-12): it need **not** look identical (1:1) to the Visio drawing
or its PDF export. What must be kept: the connections between the items (who is linked to whom) and the
placement of items on the **same level**. A level is a generation computed from the relations (spouses on one
level, children one below); the Visio coordinates give only the order within a level. Layout, sizes and
styling are computed anew; font and sizes are options set by the user of the pipeline.

## Layout outside the repository

- `../local/family-tree/` (not versioned) – `input/vsdx/*.vsdx` (the Visio sources, e.g.
  `M2_1_Tabule_I_02.vsdx`; `input/original/` keeps the originals named with spaces),
  `input/relations/<name>.relations.xml` (links to the edition; no extra relations needed so far), `pdf/` (PDF
  renderings of the tables, `…_upr.pdf` = edited versions; visual reference for the SVG),
  `output/graph/` (results of stage 1), `output/tei/` (stage 2). Outputs go there, not into the repository.
- `../local/family-tree/compare/` – the hand pairing of boxes and paragraphs of the edition
  (`visio-edition.align.txt`, source of the links) and queries listing the differences of the texts (`README.md`).
- `../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` – the TEI of the edition the links are
  checked against (option `edition`, scripts `-Edition`, `-NoEdition`).
- Sibling repositories (separate projects with their own `CLAUDE.md`): `../balbin-miscellanea-edition` (DOCX →
  TEI pipelines, XProc/XSLT), `../balbin-miscellanea-print` (TEI → InDesign IDML, XProc/XSLT),
  `../balbin-miscellanea-web-app` and `-web-data` (the TEI Publisher/Jinks app,
  `https://balbin.nacr.cz/exist/apps/balbin`). `../balbin-miscellanea-edition.xpr` is the shared oXygen project.

## Running

Everything is **XProc 3.x** and the tools it runs (XSLT 3.0, XQuery 3.1, Schematron); no other languages or
converters (no Python, no Visio/LibreOffice export). MorganaXProc-IIIse 1.9 and XML Calabash 3.1.0 both work and
give equal results; check both after changes. Load the skills `xproc-conventions` and `xml-conventions` before
writing or running pipelines, `script-conventions` before writing launch scripts.

```powershell
src/scripts/vsdx-to-graph.ps1                                   # all tables, Morgana
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
src/scripts/vsdx-to-tei.ps1                                     # graphs and TEI of all tables
src/scripts/tei-to-svg.ps1                                      # SVG of all tables from the TEI
src/scripts/tei-to-svg.ps1 -FontSize 16 -CharWidth 0.5 -IncludeFilter 'Tabule_II_'
Morgana src/run/vsdx-to-graph.xpl "-option:parameters=?map{xs:QName('union-distance'):0.4}"
xmlcalabash src/run/vsdx-to-tei.xpl "include-filter=Tabule_II_"
```

- Relative paths in options are relative to `src/run/`; the defaults point to `../local/family-tree/`.
- Result on stdout: `ft:summary` with one `ft:table` per file (counts, `ft:issue` warnings, failed Schematron
  checks; from `vsdx-to-tei.xpl` also `ft:tei` with the failed checks of the TEI). Stored: `<name>.graph.xml`,
  `<name>.svrl.xml`; with `debug-path` also `<name>.vsdx.xml` (the parts read from the archive); by
  `vsdx-to-tei.xpl` also `<name>.xml` (TEI) and `<name>.svrl.xml` in `tei-directory`. `tei-to-svg.xpl` reads
  the TEI of `tei-directory` and stores `<name>.svg` in `svg-directory`; its summary has one `ft:svg` per table (size,
  boxes, levels, failed checks of the TEI).
- XSLT parameters (tolerances in inches) via the map option `parameters`: `snap-tolerance` (0.1),
  `row-tolerance` (0.2), `union-distance` (0.6); for the TEI `group-pattern` (`potomstvo`, the text of a
  `personGrp`), `table-id` (derived from the file name) and `id-prefix` (`ft`, ids of a linked table); the
  scripts have them as `-SnapTolerance`, `-GroupPattern` etc. A `|` in a value breaks `Morgana.bat` (see
  `docs/gotchas.md`).
- The SVG layout (`tei-to-svg.xsl`) is set by options of `tei-to-svg.xpl` with the defaults there (user's
  decision): `font-family`, `font-size` (14), `char-width` (0.52), `line-height`, `padding`, `box-min-width`,
  `box-max-width`, `box-gap`, `spouse-gap`, `level-gap`, `children-under` (`parent` | `marriage`); `margin` and
  `arrows` only via `parameters`. Scripts: `-FontFamily`, `-FontSize`, …, `-NoArrows`.

## Tests

XSpec (run from `src/tests/`, the report goes to the ignored `src/tests/xspec/`):

```powershell
cd src/tests; xspec.bat -e vsdx-to-graph.xspec; xspec.bat -e graph-to-tei.xspec; xspec.bat -s -e tei.xspec
xspec.bat -e tei-to-svg.xspec
```

`vsdx-to-graph.xspec` runs the stylesheet on the hand-made drawing `src/tests/data/mini.vsdx.xml` (described in
its comment) with `run-as="external"` (the stylesheet reads the input through global variables); relations are
added by the helper `test:vsdx()` in `vsdx-to-graph-helper.xsl`, passed through `x:variable`. Errors are tested
with `catch="yes"`. `graph-to-tei.xspec` runs on the hand-made graph `data/mini.graph.xml`, `tei.xspec` tests
the Schematron `tei.sch` (`-s`, `run-as="external"` because of its global variables) on `data/mini.tei.xml` and
inline invalid trees, by assertion ids. `tei-to-svg.xspec` draws `data/mini.tei.xml` and inline trees and
checks properties of the layout (levels, order, gaps, centring, lines) through the helpers `test:boxes()`,
`test:box()` and `test:near()` in `tei-to-svg-helper.xsl`, not exact coordinates. The real tables are checked by
running the pipeline: all three must give zero issues and zero failed checks; the TEI was also checked against
`tei_all` (not part of the pipeline). The SVG of the tables is checked by eye against the PDFs (e.g. rendered by
headless Edge: `msedge --headless --screenshot=out.png --window-size=W,H file:///…/name.svg`).

## Architecture

Library `src/xproc/family-tree-xpc-lib.xpl` (prefix `bft` = `https://www.daliboris.cz/ns/xproc/family-tree`),
entry pipelines in `src/run/` only call a step:

1. `bft:read-vsdx` – `p:unarchive` of `visio/pages/*` and `visio/masters/*` (`.rels` forced to XML) into
   `ft:vsdx` with one `ft:part path="…"` per part.
2. `bft:vsdx-to-graph` – inserts the optional `ft:relations` and the div of the edition (port `edition`, as
   `ft:edition-text`) into `ft:vsdx`, runs `src/xslt/vsdx-to-graph.xsl`, validates with
   `src/schematron/graph.sch` (invariants: references, generations; `assert-valid=false`, SVRL on port
   `report`).
3. `bft:graph-to-tei` – runs `src/xslt/graph-to-tei.xsl` (graph → TEI of one table), validates with
   `src/schematron/tei.sch` (SVRL on port `report`).
4. `bft:vsdx-directory-to-graph` – all `.vsdx` of a folder, relations looked up by name, stores the results,
   with the optional `tei-directory` also the TEI, returns the summary. `bft:vsdx-directory-to-tei` calls it with
   `tei-directory`.
5. `bft:tei-to-svg` – validates the TEI with `src/schematron/tei.sch` (SVRL on port `report`) and runs
   `src/xslt/tei-to-svg.xsl`; `bft:tei-directory-to-svg` does it for all TEI documents of a folder, stores
   `<name>.svg` and returns the summary.

`vsdx-to-graph.xsl` (`ft` = `https://www.daliboris.cz/ns/family-tree`) works in global variables, in this order:
`$page`/`$masters` (resolved through the rels) → `$persons` (boxes with text, geometry with cells inherited from
the master via `ft:cell`) → `$connectors` (each end: glued/snapped/free, nearest box edge) → `$connector-unions`
→ `$connector-links` (descents and issues, mode `ft:classify`) → `$unions`/`$descents` (merged with the
relations, `ft:resolve` matches names) → `$level-edges` → `$assignment` (generations and components by
breadth-first walk `ft:walk`). The rules for classifying connectors and their reasons are in `docs/design.md`
and `docs/gotchas.md`; the graph vocabulary is visible in `src/tests/vsdx-to-graph.xspec`.
`graph-to-tei.xsl` sorts the persons by generation and left edge, groups them into `listPerson type="generation"`
and turns unions and descents into `relation`s; the TEI encoding is described in `docs/design.md` (section TEI).
`tei-to-svg.xsl` also works in global variables: `$items`/`$boxes` (text lines wrapped by the estimated width
`ft:text-width`, box widths) → `$levels`, `$level-heights`, `$level-tops` → `$heads`/`$units` (a person with the
spouses married into the family, `ft:head`) → `$child-relation`, `$unit-children`, `$roots` → `$layout`
(recursive `ft:layout` of each unit's subtree with its outline per level, siblings packed by `ft:place`); the
templates then draw the marriages, the families (trunk, bus, descents) and the boxes. The layout and its limits
are described in `docs/design.md` (section SVG).

## Conventions (shared with the sibling repositories)

- Code in `src/`. Files named `local.*` and `CLAUDE.local*.md` are kept out of the public repository
  (`.gitignore`); whatever must not be public (local configurations, notes, tests on local data) goes there.
- `.gitattributes`: `*.sh text eol=lf`, `*.ps1`/`*.cmd`/`*.bat text eol=crlf`.
- `docs/changes.md` (request, what, why, date) and `docs/gotchas.md` (pitfalls not visible from the code), each
  with a Czech `.cz.md` counterpart carrying `<!-- source-version: … -->`; the same for this file
  (`CLAUDE.cz.md`) and `docs/design.md`.
- Commit messages: English, a label from the eXist-db list (`[feature]`, `[bugfix]`, `[doc]`, `[refactor]`,
  `[test]`, …), imperative summary, body explaining the motivation (as in `../balbin-miscellanea-print`).
- Messages in the graph (`ft:issue`) are English; documentation of XSLT in `xd:doc` per language, of XProc in
  `p:documentation` with an English and a Czech paragraph.
- File URIs are built as `$folder-uri || encode-for-uri($name)`, never with `resolve-uri` (Morgana decodes `%20`;
  see `docs/gotchas.md`).
