# Changes

## 2026-12-12 – Stage 1: Visio drawings → family tree graph

- **Request:** start stage 1 of `docs/design.md`: read the VSDX files, build the graph, report unresolved links,
  support the `.relations.xml` files.
- **What:**
  - library `src/xproc/family-tree-xpc-lib.xpl` with the steps `bft:read-vsdx` (VSDX → `ft:vsdx` with the
    parts of pages and masters), `bft:vsdx-to-graph` (→ `ft:graph`, checked by `src/schematron/graph.sch`,
    SVRL on port `report`) and `bft:vsdx-directory-to-graph` (all files of a folder, relations looked up by
    name, graphs and reports stored, summary as result);
  - entry pipeline `src/run/vsdx-to-graph.xpl`, launchers `src/scripts/vsdx-to-graph.ps1` / `.sh` (tolerances
    as parameters, `-Processor morgana|calabash`);
  - `src/xslt/vsdx-to-graph.xsl`: persons, marriages, descents (glued, snapped, geometric, from relations),
    generations computed from the relations, components, issues;
  - XSpec tests `src/tests/vsdx-to-graph.xspec` on a minimal drawing `src/tests/data/mini.vsdx.xml`.
- **Why / result:** all three tables convert without issues and without a relations file: Tabule I 33
  persons in 24 generations, Tabule II 29 persons in 12 generations, Tabule III 51 persons in 12 generations;
  Morgana 1.9 and Calabash 3.1.0 give equal graphs (`deep-equal`). Cases that the design expected to need
  relations (Tabule II connectors 112, 130, Petr Lucemburský, Karel z Vendôme; Tabule I connector 194) are
  resolved by snapping ends to box edges and by connectors glued at neither end (see `gotchas.md`).
- **Design corrected:** marriage lines run between the bottom centres of the spouses; the row of spouses is
  tested by overlapping vertical spans.

## 2026-12-12 – Stage 2: family tree graph → TEI

- **Request:** continue with stage 2 of `docs/design.md`: TEI documents of the tables, with a Schematron check.
- **What:**
  - `src/xslt/graph-to-tei.xsl`: one standalone TEI document per table (persons by generation in nested
    `listPerson`, numbered from 1, ordered from left to right; `personGrp` for collective items; `listRelation`
    with `spouse` and `parent`; ids `t<n>-p<shape>`; lines of the text separated by `lb`);
  - `src/schematron/tei.sch`: consistency of the generations with the relations, pointers, ids, unrelated persons;
  - library: step `bft:graph-to-tei` (XSLT + Schematron, SVRL on port `report`), optional option
    `tei-directory` of `bft:vsdx-directory-to-graph` (stores `<name>.xml` and `<name>.svrl.xml`, adds `ft:tei`
    with the failed checks to the summary), step `bft:vsdx-directory-to-tei`;
  - entry pipeline `src/run/vsdx-to-tei.xpl`, launchers `src/scripts/vsdx-to-tei.ps1` / `.sh` (adds
    `-GraphDirectory`, `-TeiDirectory`, `-GroupPattern`);
  - XSpec tests `src/tests/graph-to-tei.xspec` (on `data/mini.graph.xml`) and `src/tests/tei.xspec` (Schematron,
    on `data/mini.tei.xml` and invalid variants).
- **Why / result:** the TEI is the source of the SVG (stage 3) and can be corrected by hand; the Schematron is
  written to check such corrections too. All three tables give TEI valid against `tei_all` and without failed
  checks; Morgana 1.9 and Calabash 3.1 give equal documents (`deep-equal`). `vsdx-to-graph.xpl` behaves as
  before (no TEI without `tei-directory`).
