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
