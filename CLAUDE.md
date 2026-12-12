# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Conversion of the family trees (genealogical tables, "Tabule I–III") of the digital edition of Bohuslav
Balbín, *Miscellanea historica Regni Bohemiae*, from Microsoft Visio (`.vsdx`) into:

1. **SVG** that can be displayed in the Jinks (TEI Publisher) app of the edition
   (`../balbin-miscellanea-web-app`, data in `../balbin-miscellanea-web-data`);
2. **TEI** (in parallel, experimental), most likely with the element `<tree>`
   (https://tei-c.org/release/doc/tei-p5-doc/en/html/ref-tree.html) and its `<root>`, `<iNode>`, `<leaf>`
   (`@parent`, `@children`, `@value` for ordered trees), `<eTree>`/`<eLeaf>` being the embedded alternative.

The repository was created on 2026-12-12 and holds no code yet; this file states the intended setup taken over
from the sibling repositories. Update it once the first pipeline exists.

Requirements for the SVG (from the user, 2026-12-12): it need **not** look identical (1:1) to the Visio drawing
or its PDF export. What must be kept: the connections between the items (who is linked to whom) and the
placement of items on the **same level** (persons on one row/generation in Visio stay on one level in the SVG).
Layout, sizes and styling may therefore be computed anew rather than copied from the Visio geometry; the Visio
coordinates serve to derive the levels and the order within a level.

## Layout outside the repository

- `../local/family-tree/` (not versioned) – `input/vsdx/*.vsdx` (the Visio sources, e.g.
  `M2_1_Tabule I_02.vsdx`), `pdf/` (PDF renderings of the tables, `…_upr.pdf` = edited versions; useful as a
  visual reference for the SVG output). Outputs should go under `../local/family-tree/` too (e.g. `output/svg`,
  `output/tei`), not into the repository.
- Sibling repositories (separate projects with their own `CLAUDE.md`): `../balbin-miscellanea-edition` (DOCX →
  TEI pipelines, XProc/XSLT), `../balbin-miscellanea-print` (TEI → InDesign IDML, XProc/XSLT),
  `../balbin-miscellanea-web-app` and `-web-data` (the TEI Publisher/Jinks app,
  `https://balbin.nacr.cz/exist/apps/balbin`). `../balbin-miscellanea-edition.xpr` is the shared oXygen project.

## The VSDX input

A `.vsdx` is an OPC zip (like DOCX/IDML); the drawing is XML in the namespace
`http://schemas.microsoft.com/office/visio/2012/main`. Observed in the three input files:

- One page each: `visio/pages/page1.xml` (`PageContents/Shapes/Shape`, then `Connects/Connect`); masters in
  `visio/masters/masters.xml` + `master<n>.xml`, linked through `_rels/*.rels` (resolve via the rels, don't
  guess file names).
- Persons are shapes of the master `Process` with the text in `Shape/Text` (character/paragraph runs marked by
  empty `<cp IX="…"/>`/`<pp/>` elements that index rows of the `Character`/`Paragraph` sections), e.g.
  "Sv. Ludmila, dcera Slavibora a Lidoslavy". Lines are shapes of the master `Dynamic connector`; the
  relationships are in `Connect` (`FromSheet` = connector, `FromCell` `BeginX`/`EndX`, `ToSheet` = person
  shape), not in the connector geometry.
- Geometry is in `Cell[@N]/@V` (`PinX`, `PinY`, `Width`, `Height`, `LocPinX/Y`), in inches, with the y axis
  pointing **up** from the bottom of the page (SVG points down; page size is in the `PageSheet` of
  `pages.xml`). Cells with `F="Inh"` are inherited from the master: a missing cell must be looked up in the
  master shape.
- `Tabule II` has extra masters (`Currency`, `Vertical Gradient`, `None `); check what they are used for before
  assuming only persons and connectors.

## Running

The conversion is done with **XProc 3.x** and the tools it runs (XSLT 3.0, XQuery 3.1, Schematron, …), as in
the sibling repositories; no other languages or converters (no Python, no Visio/LibreOffice export). The
`.vsdx` is to be unzipped inside the pipeline (`p:archive-manifest`, `p:unarchive`). Run with MorganaXProc-IIIse
(Saxon 13 connectors) and/or XML Calabash 3. Load the skills `xproc-conventions` and `xml-conventions` before writing or running
pipelines, `script-conventions` before writing launch scripts. Launch scripts go to `src/scripts/` as a `.ps1`
and a `.sh` with the same behaviour and parameters, `-Help` / `--help`, passing the pipeline as an absolute
path. Document the commands here once they exist.

## Conventions (shared with the sibling repositories)

- Code in `src/`. Files named `local.*` and `CLAUDE.local*.md` are kept out of the public repository
  (`.gitignore`); whatever must not be public (local configurations, notes, tests on local data) goes there.
- `.gitattributes`: `*.sh text eol=lf`, `*.ps1`/`*.cmd`/`*.bat text eol=crlf`.
- `docs/changes.md` (request, what, why, date) and `docs/gotchas.md` (pitfalls not visible from the code), each
  with a Czech `.cz.md` counterpart carrying `<!-- source-version: … -->`; the same for this file
  (`CLAUDE.cz.md`).
- Commit messages: English, a label from the eXist-db list (`[feature]`, `[bugfix]`, `[doc]`, `[refactor]`,
  `[test]`, …), imperative summary, body explaining the motivation (as in `../balbin-miscellanea-print`).
- Tests: XProc test suite format (`t:test`, namespace `http://xproc.org/ns/testsuite/3.0`) or XSpec for XSLT,
  in `src/tests/`; tests on the real `.vsdx` files depend on `../local/family-tree/` and fail in a fresh clone.
