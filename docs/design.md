# Design: Visio family trees → TEI → SVG

Status: agreed with the user on 2026-12-12, not implemented yet.

## Pipeline

```
.vsdx ─p:unarchive─▶ bft:read-vsdx ─XSLT─▶ bft:vsdx-to-graph ─(+ .relations.xml)─▶ graph (ft:*)
                                                                    │ Schematron report
                                                                    ▼
                                                     bft:graph-to-tei ─XSLT─▶ TEI (one document per table)
                                                                                    │
                                                     bft:tei-to-svg  ─XSLT─▶ SVG ◀──┘
```

- The TEI is the source of the SVG (user's decision, 2026-12-12): the SVG can thus be regenerated from a TEI
  corrected by hand. The graph `ft:` is only an internal intermediate result of the Visio reading.
- No structural TEI layer (`<tree>`, `<graph>`): the semantic layer (`listPerson`, `listRelation`) suffices
  because the SVG is generated from it.
- Everything in XProc 3.x with XSLT/XQuery/Schematron (see `CLAUDE.md`).

## Planned layout

- `src/xproc/family-tree-xpc-lib.xpl` – library, steps `bft:*`;
- `src/run/vsdx-to-tei.xpl`, `src/run/tei-to-svg.xpl` (and possibly one running both) – entry pipelines;
- `src/xslt/` – `vsdx-to-graph.xsl`, `graph-to-tei.xsl`, `tei-to-svg.xsl`;
- `src/schematron/` – checks of the graph, of the `.relations.xml` files and of the TEI;
- `src/scripts/` – `.ps1` + `.sh` launchers;
- `src/tests/` – XSpec on small hand-made fragments of `page1.xml`, XProc tests on the real tables.
- Outputs: `../local/family-tree/output/{graph,tei,svg}`; reports of unresolved links there too.

## Reading the VSDX (observed in Tabule I–III, 2026-12-12)

- One page (`visio/pages/page1.xml`); find it and the masters through `_rels`, cells marked `F="Inh"` are
  inherited from the master shape (e.g. `Height`).
- Persons: shapes of the master `Process`; connectors: master `Dynamic connector`. Ignore shapes without text
  that are neither (Tabule II, shape 159).
- Connector types follow from the connection point of the shape (`Connect/@ToCell`):
  - `Connections.X3` (side point) on both ends → **marriage**;
  - end on `Connections.X4` (top point) of a person → **descent** to that child; a begin glued to the side of a
    person → the only parent;
  - a begin not glued at all (most children of couples) → the couple whose marriage connector has its midpoint
    nearest to the free end (distances 0.06–0.44 in observed); several children share one free point.
- Cases geometry cannot resolve (2026-12-12): Tabule II connector 130 (Ludvík XIV → ?), 112 (marriage with a
  free end, "N., dcera Karla"), Tabule I connector 194 (Maxmilián II → ?); missing connectors in Tabule II:
  Petr Lucemburský (child of Jana + Ludvík Lucemburský), Karel, pán na Vendôme (child of Marie + František
  z Vendôme). They are resolved by the `.relations.xml` file.
- Coordinates are in inches, y up; `PinY` is the centre of a shape, compare rows by the **top edge**
  (`PinY + Height − LocPinY`).

## Levels in the SVG

- Requirement: the SVG need not look like the Visio/PDF (1:1); the connections and the placement on the same
  level must be kept.
- **Level = generation**, computed from the relations: a child is one level below its parents, spouses are on
  the same level. In Tabule I and III each generation matches one Visio row (top edges within 0.14 in); in
  Tabule II the rows are not aligned across branches, which is why the level is not taken from the y
  coordinate.
- The Visio x coordinate gives only the order within a level.
- A component without a link to the rest (a missing relation) is reported; it has to be connected in
  `.relations.xml`.

## Additional relations: `<name>.relations.xml`

One optional file per table, named after the `.vsdx` (`M2_1_Tabule II_02.relations.xml`), in
`../local/family-tree/input/relations/`. Namespace `https://www.daliboris.cz/ns/family-tree`.

```xml
<relations xmlns="https://www.daliboris.cz/ns/family-tree" source="M2_1_Tabule II_02.vsdx">
  <child name="Petr Lucemburský">
    <parent name="Ludvík Lucemburský"/>
    <parent name="Jana"/>
  </child>
  <child name="Karel, pán na Vendôme">
    <parent name="František, hrabě z Vendôme"/>
    <parent name="Marie" shape="73"/>
  </child>
  <child name="Královské potomstvo Francie">
    <parent name="Ludvík XIV, francouzský král"/>
  </child>
  <spouses>
    <person name="Jindřich z Condé" shape="110"/>
    <person name="N., dcera Karla, vévody z Maine (Meina)"/>
  </spouses>
  <remove connector="187"/>
  <ignore shape="159"/>
</relations>
```

- `@name` matches the text of a shape with whitespace normalized (line breaks and no-break spaces as spaces):
  the whole text or its first line. It must match exactly one person; otherwise `@shape` (the Visio shape id) is
  required, and the conversion fails with an error listing the candidates and their shape ids.
- Relations in the file take precedence over the derived ones; `remove` drops a derived link (by connector
  id), `ignore` leaves a shape out.
- The first stage writes a report of unresolved connectors and unlinked persons with texts and shape ids, from
  which the file can be filled in.
- Later (user's decision, 2026-12-12): links to the person register of the edition (`@ref`/`@key`), e.g.
  `<person name="…" ref="…"/>`.

## TEI

- **One standalone TEI document per table** (user's decision, 2026-12-12).
- Generations as nested `<listPerson type="generation" n="…">`; the order of `<person>` is the order from left
  to right. Collective items ("Královské potomstvo Francie", "císařské potomstvo") are `<personGrp>`.
- `<listRelation>`: `<relation name="spouse" mutual="…"/>`, `<relation name="parent" active="…" passive="…"/>`.
- `xml:id` from the table and the shape id (e.g. `t3-p141`).
- A Schematron checks the consistency of the generations with the relations (child = parent + 1, spouses on
  one level).
- **Text of a shape: to be split** into the name and the description (`<persName>` + `<roleName>`/`<note>`;
  e.g. "Sv. Ludmila, dcera Slavibora a Lidoslavy", "Jan, český král"). The user insists it is not forgotten
  (2026-12-12). Splitting by the first comma is not reliable, the rules are to be worked out on the data; until
  then the whole text goes into `<persName>`.

## SVG

- Layout computed anew: fixed row height per level, box width estimated from the text length (no font metrics
  in XSLT), marriage as a horizontal line between the spouses, descent from its midpoint to a horizontal bus
  above the children.
- **Size and font are set by the user of the pipeline** (user's decision, 2026-12-12), tuned by experience with
  the output in the app: options of `tei-to-svg.xpl` (and its scripts) with defaults in the entry pipeline, at
  least the font family, the font size and the average character width (as a fraction of the font size, the
  basis of the box width estimate), plus the spacing (padding, gaps between boxes and between levels). The font
  goes into the SVG as presentation attributes/CSS, the estimate of the box widths uses the same values.
- Stable `id`s and `class`es (styling in CSS, to match Jinks), `<title>` for tooltips, `viewBox` for scaling.
- In Jinks the SVG is a **standalone file** (user's decision, 2026-12-12), not inlined into the page; how it is
  referenced (e.g. from the TEI of the table) and displayed is worked out in stage 4 after examining
  `../balbin-miscellanea-web-app`.

## Stages

1. Reading the VSDX, the graph, the report of unresolved links, `.relations.xml`.
2. TEI (incl. Schematron).
3. SVG from TEI, compared visually with the PDFs.
4. Integration into Jinks.
5. Later: splitting of the shape text, links to the person register.
