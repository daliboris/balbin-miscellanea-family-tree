# Gotchas

## Visio: what the connection points mean

Found in Tabule I–III (2026-12-12):

- **A marriage line runs from the bottom centre of one spouse to the bottom centre of the other** (an arc below the
  boxes, `Connections.X3`), not from side to side. The step tells marriages by the edge of the box an end touches
  (bottom or side on both ends, boxes on one row), not by the name of the connection point.
- A descent ends on the **top centre** of the child (`Connections.X4`), or is glued to the whole shape
  (`ToCell="PinX"`); the edge is again computed from the coordinates of the end.
- **Most children of a couple have a connector whose begin is not glued at all**: it stops a little below the
  middle of the marriage line (0.05–0.33 in). Some connectors (Tabule II: 84, 128) are glued at **neither** end.
  Only `Connect` elements record gluing; ends that are not glued must be matched geometrically.
- A free end may lie near the box of somebody else (Tabule II, connector 99: 0.09 in from the top of Anna
  Marie). For a connector touching a child's top, the marriage line is therefore tried before snapping the other
  end to a box.

## Visio: inherited cells

- Cells missing on a page shape come from its **master shape** (`Height` of many boxes: 0.59 in, while most boxes
  have their own 0.31 in). The inherited height need not be what Visio draws (it is recomputed from the text), so
  the row test of spouses uses overlapping vertical spans with a slack (`row-tolerance`), not equal top edges.
- **Master ids are not file names**: master `ID='2'` (Process) is in `master1.xml`. Resolve them through
  `visio/masters/_rels/masters.xml.rels`.

## Morgana 1.9: spaces in file names

The tables are named `M2_1_Tabule I_02.vsdx` etc. Verified 2026-12-12 with Morgana 1.9 and Calabash 3.1.0:

- `resolve-uri(encode-for-uri($name), $folder)` and `p:urify` in Morgana decode `%20` back to a space, and `p:load`
  / `p:store` then reject the URI (`err:XD0064`, "not a valid URI"). File URIs are therefore joined as strings
  (`$folder-uri || encode-for-uri($name)`, the folder URI ending with `/`), and `bft:read-vsdx` encodes spaces
  again after `p:urify`.
- `include-filter` of `p:directory-list` is matched in Morgana against the URI (space = `%20`), in Calabash against
  the name: `Tabule II_` found nothing in Morgana. The pipeline lists all files and filters `c:file/@name` itself.

## Calabash 3.1.0: nodes in a text value template of `p:inline`

`<p:inline><ft:table>{$graph//ft:issue}</ft:table></p:inline>` inserts the issues as elements in Morgana but only
their text in Calabash. The summary adds them with `p:insert` instead.

## Calabash 3.1.0: output encoding

The Calabash wrappers run Java with `-Dfile.encoding=COMPAT`, so serialized output defaults to windows-1250. The
result port and `p:store` set `'encoding' : 'UTF-8'` explicitly.

## XSpec: global variables need `run-as="external"`

`vsdx-to-graph.xsl` reads the drawing through global variables (`/ft:vsdx`). In the default mode XSpec applies
templates to the context without a global context item; `run-as="external"` runs a separate transformation with
the context as its source. Relations are passed to the helper `test:vsdx()` through `x:variable` (XPath has no
element constructors).

## Morgana.bat: characters special to cmd in option values

`Morgana` is a batch file, so its arguments pass through cmd, which takes `|` (and `||`) outside quotes as a
pipe. It matters only for `-GroupPattern` / `--group-pattern` of `vsdx-to-tei.ps1` / `.sh`: a regular expression
with alternatives (`potomstvo|knížata`) goes into the XPath map `parameters` and splits the command line
("'knížata'}' is not recognized as an internal or external command"); the default `potomstvo` is not affected.
Joining the parts with the XPath operator `||` fails the same way. The scripts therefore write the characters
special to cmd (`| & < > ^ % " !`) in the XPath literal as `codepoints-to-string(n)` joined by `concat()`
(verified 2026-12-12 in Morgana and Calabash).

## XSpec: inline context and Schematron with global variables

- An inline `x:context` (with `run-as="external"`) gives the stylesheet an element, so a template
  `match="/"` does not fire; `graph-to-tei.xsl` matches `/ft:graph` instead, `tei-to-svg.xsl` `/ | tei:TEI`
  (otherwise the built-in templates run and the result is the boxes without the `svg`).
- `x:expect/@select` has no context item (XPDY0002): an expected value computed from the result must use
  `$x:result`, not `.` (`@test` has the result as its context).
- `tei.sch` has global `sch:let`s reading the document (`/tei:TEI/…`); XSpec evaluates them without a context
  item (XPDY0002) unless the test runs with `run-as="external"`. Schematron tests run with `xspec.bat -s`.

## XProc: `collection()` in `p:variable` does not see a pipe

`<p:variable select="exists(collection())" pipe="edition@step"/>` gives `false` even when documents arrive
(Morgana 1.9 and Calabash 3.1, 2026-12-12). Count them with `p:count` and read `/c:result`. Also: after such a
`p:count` the steps inside a following `p:when`/`p:otherwise` read its result as their default input, and a
`p:choose` whose branches have no `p:output` has no result; name the document they should read by `pipe`.

## Edition: ids are positional; translator notes inside paragraphs

- The ids of the edition (`per.div-03.00.p-02.01`) are numbered by paragraph and by name: inserting a paragraph
  or a `persName` into `div.03.0x` shifts them, and the links in the relations files go stale (reported as
  `unknown-edition-id` only if the id disappears; a shifted id that still exists points to another name).
  Recheck the pairing after editing these divs.
- In the `tei/` version of the edition the translator's notes are inline `<note>` in the paragraph (in
  `jinn-tap/` only `<anchor>`); their text contains dashes ("1588–1646"), which split a paragraph into parts when
  dashes are used as separators. Leave notes out when splitting.

## SVG: whitespace between `tspan`s shifts centred lines

`tei-to-svg.xsl` writes the lines of a box as `tspan`s with their own `x` and `text-anchor="middle"`. Indented
serialization puts newlines and spaces between them; in SVG they collapse into a space that belongs to the
previous line and moves its centre half a space to the left. `p:store` of the SVG therefore indents with
`'suppress-indentation' : QName('http://www.w3.org/2000/svg', 'text')` (honoured by Morgana 1.9 and Calabash
3.1, 2026-12-14). Direct runs of Saxon with `indent="yes"` of the stylesheet still indent inside `text`.

## XSLT: `sum(())` is the integer 0

The left edges of the members of a unit start with `sum(())`, which is `xs:integer` 0, not a double; a map
declared `map(xs:string, xs:double)` then rejects it (XTTE0570, "Cannot convert {"…":0}"), because map values
are not converted. Write `sum(…, 0e0)`.

## SVG layout: the estimate of text widths

XSLT has no font metrics. The widths are estimated from `char-width` × font size per character (weighted by kind
of character, see `ft:text-width`); with the default 0.52 they err on the wide side for Segoe UI (headless Edge,
2026-12-14: no text overflows, some boxes have spare room). A different font needs its own `char-width`: check
the drawing in a browser after changing the font.
