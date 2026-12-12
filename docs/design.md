# Design: Visio family trees → TEI → SVG

Status: agreed with the user on 2026-12-12. Stage 1 implemented on 2026-12-12 (see `changes.md`); the sections
below are updated with what it found.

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
- `src/run/vsdx-to-graph.xpl` (stage 1), `src/run/vsdx-to-tei.xpl`, `src/run/tei-to-svg.xpl` (and possibly one
  running all) – entry pipelines;
- `src/xslt/` – `vsdx-to-graph.xsl`, `graph-to-tei.xsl`, `tei-to-svg.xsl`;
- `src/schematron/` – checks of the graph (`graph.sch`) and of the TEI; errors in a `.relations.xml` file are
  raised by `vsdx-to-graph.xsl` (unknown or ambiguous name, shape and name not agreeing);
- `src/scripts/` – `.ps1` + `.sh` launchers;
- `src/tests/` – XSpec on a small hand-made drawing (`data/mini.vsdx.xml`).
- Outputs: `../local/family-tree/output/{graph,tei,svg}`; reports of unresolved links there too.

## Reading the VSDX (observed in Tabule I–III, 2026-12-12)

- One page (`visio/pages/page1.xml`); find it and the masters through `_rels`, cells marked `F="Inh"` are
  inherited from the master shape (e.g. `Height`).
- Persons: shapes with text that are not connectors (master `Process`); connectors: one-dimensional shapes
  (with `BeginX`, master `Dynamic connector`). Shapes without text that are not connectors are left out and
  reported as info (Tabule II, shape 159).
- A connector is classified by the **edge of the box** each end touches, computed from the coordinates of the
  end (not from the name of the connection point). An end touches a box if it is glued to it (`Connect`) or,
  when not glued, lies within `snap-tolerance` (0.1 in) of its edge.
  - Bottom or side on both ends, two boxes on one row (vertical spans overlapping, slack `row-tolerance`
    0.2 in) → **marriage**. In the tables the marriage line is an arc from the bottom centre of one spouse to the
    bottom centre of the other.
  - One end on the top of a box (the child; if both ends are on a top edge, the glued one) and the other end not
    glued → the couple whose marriage connector has its midpoint nearest to that end, if within
    `union-distance` (0.6 in); observed 0.05–0.33 in, several children share one point.
  - Otherwise both ends touching boxes, one on the top → **descent** from the only parent at the other end.
  - Anything else → an issue `unresolved-connector`.
- Result of stage 1 (2026-12-12): every connector of the three tables is resolved, no relations file is needed.
  The cases expected to need one were resolved: Tabule II 130 and Tabule I 194 (free end snapped to the top of
  the child), 112 (marriage with an end snapped to the bottom of Jindřich z Condé), Petr Lucemburský and Karel,
  pán na Vendôme (connectors 128 and 84, glued at neither end).
- Coordinates are in inches, y up; `PinY` is the centre of a shape (`PinY − LocPinY` the bottom edge). Heights
  inherited from the master (0.59 in) may differ from the drawn ones.

## Levels in the SVG

- Requirement: the SVG need not look like the Visio/PDF (1:1); the connections and the placement on the same
  level must be kept.
- **Level = generation**, computed from the relations: a child is one level below its parents, spouses are on
  the same level. In Tabule I and III each generation matches one Visio row (top edges within 0.14 in); in
  Tabule II the rows are not aligned across branches, which is why the level is not taken from the y
  coordinate.
- The Visio x coordinate gives only the order within a level.
- The graph computes the generations (`ft:person/@generation`) by a breadth-first walk over the relations,
  separately in each component (connected part), the topmost generation of a component being 0. A component
  without a link to the rest (a missing relation) is reported (`unlinked-component`) and has to be connected in
  `.relations.xml`; relations whose generations contradict each other are reported as `generation-conflict`.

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
- Relations in the file are added to the derived ones; `remove` drops whatever a connector produced (its link or
  its issue), `ignore` leaves a shape out (and it is not snapped to).
- The summary of `vsdx-to-graph.xpl` (and `ft:issues` in each graph) lists unresolved connectors, unlinked
  persons and generation conflicts with texts and shape ids, from which the file can be filled in.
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

1. Reading the VSDX, the graph, the report of unresolved links, `.relations.xml` (done 2026-12-12).
2. TEI (incl. Schematron).
3. SVG from TEI, compared visually with the PDFs.
4. Integration into Jinks.
5. Later: splitting of the shape text, links to the person register.
