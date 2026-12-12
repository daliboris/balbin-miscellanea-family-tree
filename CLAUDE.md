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
implementing. Stage 1 (VSDX → graph) is done; TEI, SVG and the Jinks integration are not started.

Requirements for the SVG (from the user, 2026-12-12): it need **not** look identical (1:1) to the Visio drawing
or its PDF export. What must be kept: the connections between the items (who is linked to whom) and the
placement of items on the **same level**. A level is a generation computed from the relations (spouses on one
level, children one below); the Visio coordinates give only the order within a level. Layout, sizes and
styling are computed anew; font and sizes are options set by the user of the pipeline.

## Layout outside the repository

- `../local/family-tree/` (not versioned) – `input/vsdx/*.vsdx` (the Visio sources, e.g.
  `M2_1_Tabule I_02.vsdx`; note the spaces), `input/relations/<name>.relations.xml` (optional, none needed so
  far), `pdf/` (PDF renderings of the tables, `…_upr.pdf` = edited versions; visual reference for the SVG),
  `output/graph/` (results of stage 1). Outputs go there, not into the repository.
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
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule II_' -Processor calabash
Morgana src/run/vsdx-to-graph.xpl "-option:parameters=?map{xs:QName('union-distance'):0.4}"
xmlcalabash src/run/vsdx-to-graph.xpl "include-filter=Tabule II_"
```

- Relative paths in options are relative to `src/run/`; the defaults point to `../local/family-tree/`.
- Result on stdout: `ft:summary` with one `ft:table` per file (counts, `ft:issue` warnings, failed Schematron
  checks). Stored: `<name>.graph.xml`, `<name>.svrl.xml`; with `debug-path` also `<name>.vsdx.xml` (the parts read
  from the archive).
- XSLT parameters (tolerances in inches) via the map option `parameters`: `snap-tolerance` (0.1),
  `row-tolerance` (0.2), `union-distance` (0.6); the scripts have them as `-SnapTolerance` etc.

## Tests

XSpec (run from `src/tests/`, the report goes to the ignored `src/tests/xspec/`):

```powershell
cd src/tests; xspec.bat -e vsdx-to-graph.xspec
```

`vsdx-to-graph.xspec` runs the stylesheet on the hand-made drawing `src/tests/data/mini.vsdx.xml` (described in
its comment) with `run-as="external"` (the stylesheet reads the input through global variables); relations are
added by the helper `test:vsdx()` in `vsdx-to-graph-helper.xsl`, passed through `x:variable`. Errors are tested
with `catch="yes"`. The real tables are checked by running the pipeline: all three must give zero issues.

## Architecture

Library `src/xproc/family-tree-xpc-lib.xpl` (prefix `bft` = `https://www.daliboris.cz/ns/xproc/family-tree`),
entry pipelines in `src/run/` only call a step:

1. `bft:read-vsdx` – `p:unarchive` of `visio/pages/*` and `visio/masters/*` (`.rels` forced to XML) into
   `ft:vsdx` with one `ft:part path="…"` per part.
2. `bft:vsdx-to-graph` – inserts the optional `ft:relations` into `ft:vsdx`, runs `src/xslt/vsdx-to-graph.xsl`,
   validates with `src/schematron/graph.sch` (invariants: references, generations; `assert-valid=false`,
   SVRL on port `report`).
3. `bft:vsdx-directory-to-graph` – all `.vsdx` of a folder, relations looked up by name, stores the results,
   returns the summary.

`vsdx-to-graph.xsl` (`ft` = `https://www.daliboris.cz/ns/family-tree`) works in global variables, in this order:
`$page`/`$masters` (resolved through the rels) → `$persons` (boxes with text, geometry with cells inherited from
the master via `ft:cell`) → `$connectors` (each end: glued/snapped/free, nearest box edge) → `$connector-unions`
→ `$connector-links` (descents and issues, mode `ft:classify`) → `$unions`/`$descents` (merged with the
relations, `ft:resolve` matches names) → `$level-edges` → `$assignment` (generations and components by
breadth-first walk `ft:walk`). The rules for classifying connectors and their reasons are in `docs/design.md`
and `docs/gotchas.md`; the graph vocabulary is visible in `src/tests/vsdx-to-graph.xspec`.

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
