# Design: Visio family trees → TEI → SVG

Status: agreed with the user on 2026-12-12. Stages 1 and 2 implemented on 2026-12-12, stage 3 (SVG) on
2026-12-14 (see `changes.md`); the sections below are updated with what they found.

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

## Layout

- `src/xproc/family-tree-xpc-lib.xpl` – library, steps `bft:*`;
- `src/run/vsdx-to-graph.xpl` (stage 1), `src/run/vsdx-to-tei.xpl` (stage 2: VSDX → graph → TEI in one run),
  `src/run/tei-to-svg.xpl` (stage 3: TEI → SVG) – entry pipelines;
- `src/xslt/` – `vsdx-to-graph.xsl`, `graph-to-tei.xsl`, `tei-to-svg.xsl`;
- `src/schematron/` – checks of the graph (`graph.sch`) and of the TEI (`tei.sch`); errors in a
  `.relations.xml` file are raised by `vsdx-to-graph.xsl` (unknown or ambiguous name, shape and name not
  agreeing);
- `src/scripts/` – `.ps1` + `.sh` launchers;
- `src/tests/` – XSpec on a small hand-made drawing (`data/mini.vsdx.xml`), graph (`data/mini.graph.xml`) and
  TEI (`data/mini.tei.xml`, also the input of the SVG tests).
- Outputs: `../local/family-tree/output/{graph,tei,svg}`; reports of unresolved links there too. In `tei/`:
  `<name>.xml` (the TEI) and `<name>.svrl.xml` (its Schematron report); in `svg/`: `<name>.svg`.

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

One optional file per table, named after the `.vsdx` (`M2_1_Tabule_II_02.relations.xml`), in
`../local/family-tree/input/relations/`. Namespace `https://www.daliboris.cz/ns/family-tree`.

```xml
<relations xmlns="https://www.daliboris.cz/ns/family-tree" source="M2_1_Tabule_II_02.vsdx">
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

## Links to the edition text

The tables are part of the digital edition together with the paragraphs that describe them in
`miscellanea-decas-ii-liber-i-00-19.xml` (pp. 11–13: Tabule I–III = `div.03.00`–`div.03.02`). User's decision
(2026-12-12): a box of the tree keeps **its own `xml:id`** and refers to the name in the text by **`@corresp`**.

- The links are in the relations file, made once from the hand pairing
  `../local/family-tree/compare/visio-edition.align.txt` (all 113 boxes: 108 names, 4 paragraphs, 1 missing):

  ```xml
  <edition div="div.03.01"/>
  <link shape="1" name="Václav Otakar II." corresp="per.div-03.01.p-02.01"/>  <!-- the persName of the box -->
  <link shape="100" name="Královské potomstvo Francie" paragraph="14"/>     <!-- paragraph without a persName -->
  <link shape="151" name="Barbora"/>                                         <!-- not in the edition -->
  ```

  `shape`/`name` identify the box as elsewhere in the file. The persName of a box is the first name of the part
  of the paragraph it corresponds to (parts are separated by `ψ`, `–` and `;`); paragraphs are counted as the
  edition counts them (`head` = 1).
- The graph gets `ft:graph/@edition-div` and `ft:person/@corresp` or `@paragraph`; a box with two links is an
  error (`ft:duplicate-link`).
- The option `edition` (entry pipelines, scripts `-Edition`/`-NoEdition`) names the TEI of the edition; its div
  is inserted into `ft:vsdx` as `ft:edition-text` and the links are checked against it: warnings
  `unknown-edition-div`, `unknown-edition-id` (not a `persName` of the div), `unknown-edition-paragraph`,
  `duplicate-edition-id`, `unlinked-edition` (a box without a link in a linked table) and `missing-edition-div`
  (links without `edition`). Without the edition (empty option) the links are taken over unchecked.
- The edition ids are positional (`per.div-<div>.p-<paragraph>.<number>`, made by
  `../balbin-miscellanea-edition/src/xslt/conversion/tei-add-xml-id.xsl`): a change of the paragraphs or names
  of a div changes them, and the check then reports the links to be updated.

## TEI

- **One standalone TEI document per table** (user's decision, 2026-12-12), made from the graph by
  `graph-to-tei.xsl` (step `bft:graph-to-tei`). Valid against `tei_all` (checked 2026-12-12 with the schema of
  oXygen 29; the pipeline does not validate against it).

  ```xml
  <TEI xml:id="t2">
    <teiHeader>…title "Tabule II", the source .vsdx in sourceDesc…</teiHeader>
    <text xml:lang="cs"><body>
      <listPerson type="family-tree">
        <listPerson type="generation" n="1">
          <person xml:id="t2-p1"><persName>Václav Otakar II.<lb/>český král, z krve sv. Ludmily</persName></person>
          …
        </listPerson>
        …
        <listRelation>
          <relation name="spouse" mutual="#t2-p1 #t2-p2"/>
          <relation name="parent" active="#t2-p1 #t2-p2" passive="#t2-p57"/>
        </listRelation>
      </listPerson>
    </body></text>
  </TEI>
  ```

- The tree is in `text/body` (not `standOff`), so that the document has a body to display.
- Generations as nested `<listPerson type="generation" n="…">`, **numbered from 1** (the oldest; the graph
  counts from 0); the order of `<person>` is the order from left to right (Visio left edge).
- Collective items ("Královské potomstvo Francie", "císařské potomstvo", "Potomstvo rodu Condé…") are
  `<personGrp>`: the text matches the XSLT parameter `group-pattern` (default `potomstvo`, case ignored).
- `<listRelation>` inside the tree: `<relation name="spouse" mutual="…"/>` (partners from left to right),
  `<relation name="parent" active="…" passive="…"/>` (one per child; parents from left to right); spouses first,
  then descents, ordered by the persons.
- `xml:id` of a table linked to the edition (see above) comes from the edition, so that it is unique in it:
  the root `TEI` `ft.div-03.00`, a person `ft.` + the id of its persName with `corresp="#…"`
  (`<person xml:id="ft.per.div-03.00.p-02.01" corresp="#per.div-03.00.p-02.01">`), an item without a persName
  the paragraph (`ft.div-03.01.p-14`), a box missing in the edition the shape (`ft.div-03.02.v-151`). The whole
  edition id is kept after the prefix because the edition counts `per.` and `noble.` separately (the suffixes
  alone could repeat). The prefix is the XSLT parameter `id-prefix` (default `ft`).
- `xml:id` of a table not linked: the table and the shape id (e.g. `t3-p141`). The table id is `t` + the Roman
  number after `Tabule` in the file name (`M2_1_Tabule_III_02` → `t3`), or the XSLT parameter `table-id`; the
  root `TEI` has the table id. Without a number the file name is used. The title is `Tabule III` in both cases.
- The lines of the shape text are kept, separated by `<lb/>` (they often separate the name from the
  description: "Marie / dcera Františka, vévody z Nevers").
- `tei.sch` checks: one tree, generations numbered 1, 2, … in order and not empty, unique ids, names, pointers
  referring to persons of the table, spouses in one generation, parents in one generation and the child one
  below, no own parent, every person in a relation, only `spouse` and `parent`, `@corresp` one pointer used by
  one person only (whether it exists in the edition is checked in the graph). It is meant also for a TEI
  corrected by hand (the source of the SVG).
- A graph with more than one component (an unlinked part, reported as `unlinked-component`) has generations
  counted per component; its TEI would mix them. Such a table needs `.relations.xml` first.
- **Text of a shape: to be split** into the name and the description (`<persName>` + `<roleName>`/`<note>`;
  e.g. "Sv. Ludmila, dcera Slavibora a Lidoslavy", "Jan, český král"). The user insists it is not forgotten
  (2026-12-12). Splitting by the first comma is not reliable, the rules are to be worked out on the data; until
  then the whole text goes into `<persName>`.

## SVG

Implemented on 2026-12-14 by `tei-to-svg.xsl` (step `bft:tei-to-svg`, which first checks the TEI with `tei.sch`;
the SVG is made even if checks fail, the failed checks are in the summary).

- **Input: the TEI only.** Level of a box = its generation (`listPerson type="generation"`), order within a level
  = the order of the TEI; nothing is taken from the Visio coordinates.
- **Layout (tidy tree over units).** A *unit* is a person with the spouses that have no parents in the table
  (married into the family), in the order of the TEI; two parentless spouses form one unit headed by the first.
  The units form a tree: the children of a unit are the units of the children of its descents (a child with
  more descents is placed by the first). Each subtree is laid out relative to its own origin and keeps its
  *outline* (left and right edge on each level); sibling subtrees are placed from left to right, each shifted as
  little as possible so that on every level they share it starts `box-gap` after the previous ones. A unit is
  then centred above its children: by default its head (the parent with parents in the table) above the middle
  between the first and the last child, so the line of blood stays straight as in the Visio drawings
  (parameter `children-under` = `parent`); with `marriage` the middle of the marriage line is centred instead,
  which shifts every married generation sideways (tried on Tabule II: the tree became 1373 instead of 887 px
  wide and drifted to the right). Several roots (unlinked parts) are placed side by side in the same way.
- **Known limit:** spouses that both have parents in the table are in different units; their marriage is drawn
  as a bracket below the boxes (from bottom centre to bottom centre) when another box stands between them. Units
  are kept together, so couples listed interleaved in the TEI (A, X, B, Z with A+B and X+Z, both couples
  without parents) come out as A, B, X, Z. Neither occurs in Tabule I–III.
- **Boxes:** the text of `persName`, its `lb` kept as line breaks and the lines wrapped greedily at spaces to
  `box-max-width`; width = the longest line + padding, at least `box-min-width`. There are no font metrics in
  XSLT: the width of a text is estimated per character from `char-width` (average lowercase letter as a
  fraction of the font size; narrow letters, punctuation and spaces count 0.55, capitals 1.3, m/w 1.5). All boxes
  of a level have the height of the highest one (the most lines), the lines are centred vertically
  (`dominant-baseline="central"`).
- **Lines:** a marriage is a horizontal line at the middle of the boxes between neighbouring spouses. A descent
  of a couple drops from the middle of their marriage line, of a single parent from its bottom centre, to a
  horizontal bus halfway between the levels; from the bus a line goes down to the top of each child, with an
  arrow (parameter `arrows`). One bus per set of parents.
- **Sizes and font are set by the user of the pipeline** (user's decision, 2026-12-12): options of
  `tei-to-svg.xpl` with the defaults in the entry pipeline (`font-family`, `font-size`, `char-width`,
  `line-height`, `padding`, `box-min-width`, `box-max-width`, `box-gap`, `spouse-gap`, `level-gap`,
  `children-under`), merged into the map of XSLT parameters; other parameters (`margin`, `arrows`) through the
  option `parameters`, the explicit options win. The scripts `tei-to-svg.ps1`/`.sh` have them all. Sizes are SVG
  user units (px). The stylesheet has the same defaults for XSpec and direct runs. Default font: the system
  sans-serif stack of the Pico CSS used by the Jinks app (`system-ui, 'Segoe UI', Roboto, …`), 14 px.
- **Output:** `<svg>` with `id` = the id of the TEI root, `width`/`height` and `viewBox` (scalable), `font-family`
  and `font-size` as presentation attributes, `<title>` = the title of the table, default colours in `<style>`
  (blue `#4472c4` as in the PDFs; groups filled light). Classes have the prefix `ft-`: `ft-tree`, `ft-person` /
  `ft-group` (a `g` per box with `id` = the `xml:id` of the person, `data-generation`, `data-corresp` = the
  link to the edition text, `<title>` = the whole text as a tooltip, `rect.ft-box`, `text.ft-text` with one
  `tspan` per line), `ft-spouse` (`data-mutual`), `ft-family` (`data-active`) with `ft-descent-trunk` and
  `ft-descent` (`data-passive`). The arrow marker has the id `<table id>-ft-arrow`, unique if several tables are
  on one page. Coordinates are rounded to one decimal place.
- **Results (2026-12-14, defaults):** Tabule I 747 × 1918 px (33 boxes, 24 levels), Tabule II 887 × 1076 (29,
  12), Tabule III 1929 × 1111 (51, 12); compared visually with the PDFs: same connections and levels, the line of
  blood vertical as in Visio. Morgana 1.9 and Calabash 3.1 give equal SVG (`deep-equal`).
- In Jinks the SVG is a **standalone file** (user's decision, 2026-12-12), not inlined into the page; how it is
  referenced (e.g. from the TEI of the table) and displayed is worked out in stage 4 after examining
  `../balbin-miscellanea-web-app`. The ids and `data-corresp` are meant for linking the boxes to the text there.

## Stages

1. Reading the VSDX, the graph, the report of unresolved links, `.relations.xml` (done 2026-12-12).
2. TEI (incl. Schematron) (done 2026-12-12).
3. SVG from TEI, compared visually with the PDFs (done 2026-12-14).
4. Integration into Jinks.
5. Later: splitting of the shape text, links to the person register.

Links of the boxes to the edition text (`@corresp`, edition-based ids) were added on 2026-12-12.
