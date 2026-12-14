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

## 2026-12-12 – Links of the tree to the edition text

- **Request:** the tables become part of the digital edition (`miscellanea-decas-ii-liber-i-00-19`, pp. 11–13)
  together with the paragraphs describing them; ids must not collide with the edition and follow its scheme;
  the name of a box keeps its own `xml:id` and refers to the name in the text by `@corresp`.
- **What:**
  - relations files: new elements `edition` (`@div`) and `link` (`@corresp` = id of a `persName`, or
    `@paragraph`, or neither); the three files in `../local/family-tree/input/relations/` made from the hand
    pairing in `../local/family-tree/compare/`;
  - `vsdx-to-graph.xsl`: `ft:graph/@edition-div`, `ft:person/@corresp`/`@paragraph`, warnings for links not
    agreeing with the edition, error `ft:duplicate-link`;
  - library: port `edition` of `bft:vsdx-to-graph` (the div inserted as `ft:edition-text`), option `edition`
    of the directory steps and the entry pipelines (default: the TEI of the edition in `../local/edition/`),
    scripts `-Edition` / `-NoEdition` (`--edition` / `--no-edition`);
  - `graph-to-tei.xsl`: in a linked table ids `ft.per.div-03.00.p-02.01` (+ `corresp`), `ft.div-03.01.p-14`,
    `ft.div-03.02.v-151`, root `ft.div-03.00`; parameter `id-prefix`; unlinked tables keep `t1-p1`;
  - `tei.sch`: `person-corresp`, `person-corresp-unique`; XSpec tests for all of it.
- **Why / result:** the tree and the text can sit in one edition without duplicate ids, and each box points to
  its mention in the text. All 113 boxes linked (108 names, 4 paragraphs, Barbora of Tabule III missing in the
  edition); zero issues and failed checks, TEI valid against `tei_all`, Morgana = Calabash. Also fixed the
  examples `'Tabule II_'` of `vsdx-to-graph` (file names now use underscores).

## 2026-12-14 – Stage 3: TEI → SVG

- **Request:** start the conversion of the TEI into SVG (stage 3 of `docs/design.md`).
- **What:**
  - `src/xslt/tei-to-svg.xsl`: a standalone SVG per table, levels = generations, order within a level from the
    TEI; tidy-tree layout of units (a person with the spouses married into the family) with outlines per level;
    boxes sized from the estimated text width, lines wrapped; marriage lines, descents over a bus with arrows;
    stable ids (`xml:id` of the persons), `ft-` classes, `data-corresp`, tooltips, `viewBox`; parameters for the
    font, sizes and gaps, `children-under` (`parent` | `marriage`), `margin`, `arrows`;
  - library: steps `bft:tei-to-svg` (Schematron `tei.sch` + XSLT, SVRL on port `report`) and
    `bft:tei-directory-to-svg` (all TEI documents of a folder, `<name>.svg` stored, summary `ft:svg` per table);
  - entry pipeline `src/run/tei-to-svg.xpl` (layout options with defaults, merged into `parameters`), launchers
    `src/scripts/tei-to-svg.ps1` / `.sh`;
  - XSpec tests `src/tests/tei-to-svg.xspec` (helper `tei-to-svg-helper.xsl`) on `data/mini.tei.xml` and inline
    trees.
- **Why / result:** the SVG for the web edition is made from the TEI (possibly corrected by hand) with sizes the
  user can tune. All three tables drawn without failed checks; compared with the PDFs the connections and levels
  agree. Children are centred under the parent with parents by default: centring them under the marriage line
  made Tabule II drift sideways (1373 instead of 887 px wide), unlike the Visio drawings. Morgana 1.9 and Calabash
  3.1 give equal SVG (`deep-equal`).
