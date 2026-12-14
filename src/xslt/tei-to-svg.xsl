<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:array="http://www.w3.org/2005/xpath-functions/array"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  xmlns:ft="https://www.daliboris.cz/ns/family-tree"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns="http://www.w3.org/2000/svg"
  exclude-result-prefixes="#all"
  expand-text="yes">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>
      <xd:p>Draws the family tree of one table (a TEI document made by <xd:i>graph-to-tei.xsl</xd:i>, possibly
        corrected by hand) as a standalone SVG. The level of a box is its generation (<xd:i>listPerson
        type="generation"</xd:i>), the order of the boxes within a level is the order of the TEI; the layout,
        the sizes and the lines are computed anew (not taken from Visio).</xd:p>
      <xd:p>Layout: a <xd:i>unit</xd:i> is a person together with the spouses that have no parents in the table
        (they married into the family), in the order of the TEI. The units form a tree: the children of a unit
        are the units of the children of its unions. A unit is centred above its children (its head, or with
        <xd:i>$children-under</xd:i> = <xd:i>marriage</xd:i> the middle of the marriage line, above the middle
        between the first and the last child); the subtrees of siblings are placed from left to right as close as their outlines
        (left and right edge of each level) allow, at least <xd:i>$box-gap</xd:i> apart. Several roots are
        placed the same way.</xd:p>
      <xd:p>Boxes: the text of <xd:i>persName</xd:i>, its lines (<xd:i>lb</xd:i>) kept and wrapped to
        <xd:i>$box-max-width</xd:i>. There are no font metrics in XSLT: the width of a text is estimated from its
        characters (<xd:i>ft:text-width</xd:i>) using <xd:i>$char-width</xd:i>. All boxes of a level have the
        height of the highest one.</xd:p>
      <xd:p>Lines: a marriage is a horizontal line between the spouses (a bracket below them if another box
        stands between them); a descent drops from the middle of the marriage line (or from the bottom of a
        single parent) to a horizontal bus above the children and from it to each child, with an arrow.</xd:p>
      <xd:p>Output: <xd:i>svg</xd:i> with <xd:i>viewBox</xd:i>, the font as presentation attributes, the default
        style in <xd:i>style</xd:i>; classes with the prefix <xd:i>ft-</xd:i>. A box is <xd:i>g
        class="ft-person"</xd:i> (<xd:i>ft-group</xd:i> for a <xd:i>personGrp</xd:i>) with the
        <xd:i>xml:id</xd:i> of the person as <xd:i>id</xd:i>, <xd:i>data-corresp</xd:i> (the link to the edition
        text) and <xd:i>title</xd:i> (tooltip).</xd:p>
    </xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>
      <xd:p>Nakreslí rodokmen jedné tabule (dokument TEI z <xd:i>graph-to-tei.xsl</xd:i>, případně ručně
        opravený) jako samostatné SVG. Úroveň rámečku je jeho generace (<xd:i>listPerson
        type="generation"</xd:i>), pořadí rámečků v úrovni je pořadí v TEI; rozvržení, rozměry a čáry se
        počítají znovu (nepřebírají se z Visia).</xd:p>
      <xd:p>Rozvržení: <xd:i>jednotka</xd:i> je osoba spolu s manželi, kteří v tabuli nemají rodiče (přiženili
        se nebo přivdali), v pořadí TEI. Jednotky tvoří strom: dětmi jednotky jsou jednotky dětí jejích svazků.
        Jednotka se vystředí nad své děti (její hlava, nebo s <xd:i>$children-under</xd:i> =
        <xd:i>marriage</xd:i> střed manželské čáry, nad střed mezi prvním a posledním dítětem); podstromy sourozenců se kladou zleva doprava tak těsně, jak
        dovolí jejich obrysy (levý a pravý okraj každé úrovně), nejméně <xd:i>$box-gap</xd:i> od sebe. Více
        kořenů se klade stejně.</xd:p>
      <xd:p>Rámečky: text <xd:i>persName</xd:i>, jeho řádky (<xd:i>lb</xd:i>) zachované a zalomené na
        <xd:i>$box-max-width</xd:i>. XSLT nemá metriky písma: šířka textu se odhaduje z jeho znaků
        (<xd:i>ft:text-width</xd:i>) podle <xd:i>$char-width</xd:i>. Všechny rámečky úrovně mají výšku
        nejvyššího z nich.</xd:p>
      <xd:p>Čáry: manželství je vodorovná čára mezi manželi (závorka pod nimi, pokud mezi nimi stojí jiný
        rámeček); potomstvo vede ze středu manželské čáry (nebo ze spodku jediného rodiče) na vodorovnou sběrnici
        nad dětmi a z ní ke každému dítěti, se šipkou.</xd:p>
      <xd:p>Výstup: <xd:i>svg</xd:i> s <xd:i>viewBox</xd:i>, písmo jako prezentační atributy, výchozí styl ve
        <xd:i>style</xd:i>; třídy s předponou <xd:i>ft-</xd:i>. Rámeček je <xd:i>g class="ft-person"</xd:i>
        (<xd:i>ft-group</xd:i> pro <xd:i>personGrp</xd:i>) s <xd:i>xml:id</xd:i> osoby jako <xd:i>id</xd:i>,
        <xd:i>data-corresp</xd:i> (odkaz do textu edice) a <xd:i>title</xd:i> (bublina).</xd:p>
    </xd:desc>
  </xd:doc>

  <xsl:output method="xml" indent="yes" />

  <!-- ===================================================================================== parameters -->

  <xd:doc xml:lang="en">
    <xd:desc>Font family (CSS <xd:i>font-family</xd:i>) of the texts.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rodina písma (CSS <xd:i>font-family</xd:i>) textů.</xd:desc>
  </xd:doc>
  <xsl:param name="font-family" as="xs:string"
    select="'system-ui, ''Segoe UI'', Roboto, ''Helvetica Neue'', Arial, sans-serif'" />

  <xd:doc xml:lang="en">
    <xd:desc>Font size in SVG user units (px); all other sizes are in the same units.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Velikost písma v jednotkách SVG (px); ve stejných jednotkách jsou všechny ostatní rozměry.</xd:desc>
  </xd:doc>
  <xsl:param name="font-size" as="xs:double" select="14" />

  <xd:doc xml:lang="en">
    <xd:desc>Average width of a lowercase letter as a fraction of the font size, the basis of the estimate of
      the text widths (<xd:i>ft:text-width</xd:i>). Increase it if the texts overflow their boxes.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Průměrná šířka malého písmene jako zlomek velikosti písma, základ odhadu šířky textů
      (<xd:i>ft:text-width</xd:i>). Zvětšete ji, pokud texty přetékají z rámečků.</xd:desc>
  </xd:doc>
  <xsl:param name="char-width" as="xs:double" select="0.52" />

  <xd:doc xml:lang="en">
    <xd:desc>Line height as a multiple of the font size.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Výška řádku jako násobek velikosti písma.</xd:desc>
  </xd:doc>
  <xsl:param name="line-height" as="xs:double" select="1.25" />

  <xd:doc xml:lang="en">
    <xd:desc>Space between the text and the edge of its box.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Mezera mezi textem a okrajem jeho rámečku.</xd:desc>
  </xd:doc>
  <xsl:param name="padding" as="xs:double" select="8" />

  <xd:doc xml:lang="en">
    <xd:desc>Smallest width of a box. Equal to <xd:i>$box-max-width</xd:i>, all boxes have one width.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Nejmenší šířka rámečku. Rovná <xd:i>$box-max-width</xd:i> dá všem rámečkům stejnou
      šířku.</xd:desc>
  </xd:doc>
  <xsl:param name="box-min-width" as="xs:double" select="120" />

  <xd:doc xml:lang="en">
    <xd:desc>Largest width of a box; longer texts are wrapped (a single longer word makes the box wider).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Největší šířka rámečku; delší texty se zalomí (jediné delší slovo rámeček rozšíří).</xd:desc>
  </xd:doc>
  <xsl:param name="box-max-width" as="xs:double" select="220" />

  <xd:doc xml:lang="en">
    <xd:desc>Smallest horizontal gap between boxes that are not spouses (neighbouring units and
      subtrees).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Nejmenší vodorovná mezera mezi rámečky, které nejsou manželé (sousední jednotky a
      podstromy).</xd:desc>
  </xd:doc>
  <xsl:param name="box-gap" as="xs:double" select="24" />

  <xd:doc xml:lang="en">
    <xd:desc>Horizontal gap between spouses (the length of the marriage line).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Vodorovná mezera mezi manželi (délka manželské čáry).</xd:desc>
  </xd:doc>
  <xsl:param name="spouse-gap" as="xs:double" select="32" />

  <xd:doc xml:lang="en">
    <xd:desc>Vertical gap between levels (generations); the lines of descent run in it.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Svislá mezera mezi úrovněmi (generacemi); vedou v ní čáry potomstva.</xd:desc>
  </xd:doc>
  <xsl:param name="level-gap" as="xs:double" select="44" />

  <xd:doc xml:lang="en">
    <xd:desc>Empty space around the drawing.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Prázdné místo kolem kresby.</xd:desc>
  </xd:doc>
  <xsl:param name="margin" as="xs:double" select="16" />

  <xd:doc xml:lang="en">
    <xd:desc>Whether the lines of descent end with an arrow at the child.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zda čáry potomstva končí u dítěte šipkou.</xd:desc>
  </xd:doc>
  <xsl:param name="arrows" as="xs:boolean" select="true()" />

  <xd:doc xml:lang="en">
    <xd:desc>What the children are centred under: <xd:i>parent</xd:i> (default) under the head of the unit, the
      parent with parents in the table (the line of blood stays straight as in the Visio drawings);
      <xd:i>marriage</xd:i> under the middle of the marriage line of their parents (a vertical line of descent,
      but each married generation shifts the next one sideways).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Pod čím jsou děti vystředěné: <xd:i>parent</xd:i> (výchozí) pod hlavou jednotky, rodičem, který má
      v tabuli rodiče (pokrevní linie zůstává rovná jako v kresbách z Visia); <xd:i>marriage</xd:i> pod středem
      manželské čáry jejich rodičů (svislá čára potomstva, ale každá generace s manželem posune další do
      strany).</xd:desc>
  </xd:doc>
  <xsl:param name="children-under" as="xs:string" select="'parent'" />

  <!-- ===================================================================================== the TEI -->

  <xd:doc xml:lang="en">
    <xd:desc>The family tree of the table.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rodokmen tabule.</xd:desc>
  </xd:doc>
  <xsl:variable name="tree" as="element(tei:listPerson)?"
    select="/tei:TEI/tei:text/tei:body/tei:listPerson[@type = 'family-tree'][1]" />

  <xd:doc xml:lang="en">
    <xd:desc>The persons (and groups) with an identifier, by generation, from left to right.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Osoby (a skupiny) s identifikátorem, podle generací, zleva doprava.</xd:desc>
  </xd:doc>
  <xsl:variable name="items" as="element()*"
    select="$tree/tei:listPerson[@type = 'generation']/(tei:person | tei:personGrp)[@xml:id]" />

  <xd:doc xml:lang="en">
    <xd:desc>Identifiers of the persons in the order of <xd:i>$items</xd:i>.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátory osob v pořadí <xd:i>$items</xd:i>.</xd:desc>
  </xd:doc>
  <xsl:variable name="ids" as="xs:string*" select="$items/@xml:id ! string()" />

  <xd:doc xml:lang="en">
    <xd:desc>Position of each person in <xd:i>$items</xd:i>.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Pozice každé osoby v <xd:i>$items</xd:i>.</xd:desc>
  </xd:doc>
  <xsl:variable name="order" as="map(xs:string, xs:integer)"
    select="map:merge(for $i in 1 to count($ids) return map{$ids[$i] : $i}, map{'duplicates' : 'use-first'})" />

  <xd:doc xml:lang="en">
    <xd:desc>The marriages: one sequence of ids per <xd:i>relation name="spouse"</xd:i>, as arrays.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Manželství: jedna posloupnost id na <xd:i>relation name="spouse"</xd:i>, jako pole.</xd:desc>
  </xd:doc>
  <xsl:variable name="spouse-relations" as="element(tei:relation)*"
    select="$tree/tei:listRelation/tei:relation[@name = 'spouse'][count(ft:pointers(@mutual)) ge 2]" />

  <xd:doc xml:lang="en">
    <xd:desc>The descents: <xd:i>relation name="parent"</xd:i> with parents and a child of the table.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Potomstvo: <xd:i>relation name="parent"</xd:i> s rodiči a dítětem z tabule.</xd:desc>
  </xd:doc>
  <xsl:variable name="parent-relations" as="element(tei:relation)*"
    select="$tree/tei:listRelation/tei:relation[@name = 'parent'][exists(ft:pointers(@active))]
      [exists(ft:pointers(@passive))]" />

  <xd:doc xml:lang="en">
    <xd:desc>Identifier of the arrow marker, unique when several tables are on one page (the id of the
      table and <xd:i>-ft-arrow</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátor značky šipky, jedinečný i pro více tabulí na jedné stránce (id tabule a
      <xd:i>-ft-arrow</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:variable name="marker-id" as="xs:string"
    select="string-join((/tei:TEI/@xml:id, 'ft-arrow'), '-')" />

  <!-- ===================================================================================== boxes -->

  <xd:doc xml:lang="en">
    <xd:desc>The box of each person: a map with <xd:i>level</xd:i> (the generation), <xd:i>lines</xd:i> (the
      wrapped lines of the text, an array), <xd:i>text</xd:i> (the whole text) and <xd:i>width</xd:i>.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rámeček každé osoby: mapa s <xd:i>level</xd:i> (generace), <xd:i>lines</xd:i> (zalomené řádky
      textu, pole), <xd:i>text</xd:i> (celý text) a <xd:i>width</xd:i>.</xd:desc>
  </xd:doc>
  <xsl:variable name="boxes" as="map(xs:string, map(*))">
    <xsl:map>
      <xsl:for-each select="$items">
        <xsl:variable name="hard-lines" as="xs:string*" select="ft:hard-lines(.)" />
        <xsl:variable name="lines" as="xs:string*" select="$hard-lines ! ft:wrap(.)" />
        <xsl:map-entry key="string(@xml:id)" select="map{
            'level' : xs:integer(../@n),
            'lines' : array{$lines},
            'text' : string-join($hard-lines, ' '),
            'width' : max(($box-min-width, max(($lines ! ft:text-width(.), 0)) + 2 * $padding))
          }" />
      </xsl:for-each>
    </xsl:map>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>The levels (generation numbers) in ascending order.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Úrovně (čísla generací) vzestupně.</xd:desc>
  </xd:doc>
  <xsl:variable name="levels" as="xs:integer*"
    select="sort(distinct-values($ids ! $boxes(.)?level))" />

  <xd:doc xml:lang="en">
    <xd:desc>Height of the boxes of each level: the most lines of a box in the level.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Výška rámečků každé úrovně: podle rámečku s nejvíce řádky v úrovni.</xd:desc>
  </xd:doc>
  <xsl:variable name="level-heights" as="map(xs:integer, xs:double)"
    select="map:merge(
      for $level in $levels
      return map{$level : 2 * $padding + $font-size * $line-height
        * max($ids[$boxes(.)?level = $level] ! array:size($boxes(.)?lines))})" />

  <xd:doc xml:lang="en">
    <xd:desc>Top edge of each level.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Horní okraj každé úrovně.</xd:desc>
  </xd:doc>
  <xsl:variable name="level-tops" as="map(xs:integer, xs:double)" select="map:merge(
      for $i in 1 to count($levels)
      return map{$levels[$i] :
        $margin + sum(for $j in 1 to $i - 1 return $level-heights($levels[$j]) + $level-gap)})" />

  <!-- ===================================================================================== units -->

  <xd:doc xml:lang="en">
    <xd:desc>The unit (its head) of each person, see <xd:i>ft:head</xd:i>.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jednotka (její hlava) každé osoby, viz <xd:i>ft:head</xd:i>.</xd:desc>
  </xd:doc>
  <xsl:variable name="heads" as="map(xs:string, xs:string)"
    select="map:merge($ids ! map{. : ft:head(.)})" />

  <xd:doc xml:lang="en">
    <xd:desc>The members of each unit (by its head), in the order of the TEI.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Členové každé jednotky (podle její hlavy), v pořadí TEI.</xd:desc>
  </xd:doc>
  <xsl:variable name="units" as="map(xs:string, xs:string+)"
    select="map:merge($ids ! map{$heads(.) : .}, map{'duplicates' : 'combine'})" />

  <xd:doc xml:lang="en">
    <xd:desc>The descent that places each child in the tree of units: the first one with the child.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Vazba potomstva, která umísťuje každé dítě ve stromu jednotek: první, ve které dítě je.</xd:desc>
  </xd:doc>
  <xsl:variable name="child-relation" as="map(xs:string, element(tei:relation))" select="map:merge(
      for $r in $parent-relations, $child in ft:pointers($r/@passive)[map:contains($order, .)]
      return map{$child : $r}, map{'duplicates' : 'use-first'})" />

  <xd:doc xml:lang="en">
    <xd:desc>The unit that owns a descent: that of its first parent.</xd:desc>
    <xd:param name="relation">A descent.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jednotka, které patří vazba potomstva: jednotka jejího prvního rodiče.</xd:desc>
    <xd:param name="relation">Vazba potomstva.</xd:param>
  </xd:doc>
  <xsl:function name="ft:owner" as="xs:string?">
    <xsl:param name="relation" as="element(tei:relation)" />
    <xsl:sequence select="ft:sorted(ft:pointers($relation/@active)[map:contains($order, .)])[1] ! $heads(.)" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The child units of each unit, in the order of the TEI.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Dětské jednotky každé jednotky, v pořadí TEI.</xd:desc>
  </xd:doc>
  <xsl:variable name="unit-children" as="map(xs:string, xs:string*)" select="map:merge(
      for $child in ft:sorted(map:keys($child-relation)),
          $owner in ft:owner($child-relation($child))
      return map{$owner : $heads($child)}, map{'duplicates' : 'combine'})" />

  <xd:doc xml:lang="en">
    <xd:desc>The units without a parent unit (the roots of the tree), in the order of the TEI.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jednotky bez rodičovské jednotky (kořeny stromu), v pořadí TEI.</xd:desc>
  </xd:doc>
  <xsl:variable name="roots" as="xs:string*"
    select="ft:sorted(distinct-values($ids ! $heads(.)))[not(map:contains($child-relation, .))]" />

  <!-- ===================================================================================== layout -->

  <xd:doc xml:lang="en">
    <xd:desc>The layout of the whole table: the subtrees of the roots placed side by side, shifted so that the
      leftmost box starts at the margin. A map with <xd:i>l</xd:i> and <xd:i>r</xd:i> (left and right edge of
      each level) and <xd:i>x</xd:i> (left edge of each box).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rozvržení celé tabule: podstromy kořenů vedle sebe, posunuté tak, aby rámeček nejvíc vlevo začínal
      na okraji. Mapa s <xd:i>l</xd:i> a <xd:i>r</xd:i> (levý a pravý okraj každé úrovně) a <xd:i>x</xd:i>
      (levý okraj každého rámečku).</xd:desc>
  </xd:doc>
  <xsl:variable name="layout" as="map(*)">
    <xsl:variable name="placed" as="map(*)?" select="ft:place($roots ! ft:layout(.))" />
    <xsl:sequence select="if (empty($placed))
      then map{'l' : map{}, 'r' : map{}, 'x' : map{}}
      else ft:shift($placed, $margin - min(map:for-each($placed?l, function ($k, $v) {$v})))" />
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Lays out the subtree of a unit, relative to its own origin: its members side by side (spouses
      <xd:i>$spouse-gap</xd:i> apart), the subtrees of its children placed by <xd:i>ft:place</xd:i> below, the
      unit shifted so that the head (with <xd:i>$children-under</xd:i> = <xd:i>marriage</xd:i> the point
      its descents drop from) is above the middle between the first and the last child.</xd:desc>
    <xd:param name="head">The head of the unit.</xd:param>
    <xd:return>A map with <xd:i>l</xd:i>, <xd:i>r</xd:i> (the outline: left and right edge of each level) and
      <xd:i>x</xd:i> (left edge of each box of the subtree).</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rozvrhne podstrom jednotky, relativně k jeho vlastnímu počátku: její členy vedle sebe (manžele
      <xd:i>$spouse-gap</xd:i> od sebe), pod ně podstromy jejích dětí rozmístěné <xd:i>ft:place</xd:i>, jednotku
      posune tak, aby hlava (s <xd:i>$children-under</xd:i> = <xd:i>marriage</xd:i> bod, odkud vede její
      potomstvo) byla nad středem mezi prvním a posledním dítětem.</xd:desc>
    <xd:param name="head">Hlava jednotky.</xd:param>
    <xd:return>Mapa s <xd:i>l</xd:i>, <xd:i>r</xd:i> (obrys: levý a pravý okraj každé úrovně) a <xd:i>x</xd:i>
      (levý okraj každého rámečku podstromu).</xd:return>
  </xd:doc>
  <xsl:function name="ft:layout" as="map(*)">
    <xsl:param name="head" as="xs:string" />
    <xsl:variable name="members" as="xs:string+" select="$units($head)" />
    <xsl:variable name="level" as="xs:integer" select="$boxes($head)?level" />
    <!-- left edges of the members, from 0 -->
    <xsl:variable name="member-x" as="map(xs:string, xs:double)" select="map:merge(
        for $i in 1 to count($members)
        return map{$members[$i] : sum(for $j in 1 to $i - 1 return $boxes($members[$j])?width + $spouse-gap, 0e0)})" />
    <xsl:variable name="last" as="xs:string" select="$members[last()]" />
    <xsl:variable name="unit" as="map(*)" select="map{
        'l' : map{$level : 0e0},
        'r' : map{$level : $member-x($last) + $boxes($last)?width},
        'x' : $member-x}" />
    <xsl:variable name="children" as="xs:string*" select="$unit-children($head)" />
    <xsl:choose>
      <xsl:when test="empty($children)">
        <xsl:sequence select="$unit" />
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="below" as="map(*)" select="ft:place($children ! ft:layout(.))" />
        <xsl:variable name="centres" as="xs:double+"
          select="$children ! ($below?x(.) + $boxes(.)?width div 2)" />
        <!-- the point above the children: the centre of the head, or the middle of the marriage lines of the
             descents that place the children -->
        <xsl:variable name="descents" as="element(tei:relation)+"
          select="$children ! $child-relation(.)" />
        <xsl:variable name="drop" as="xs:double" select="
            if ($children-under = 'parent') then $member-x($head) + $boxes($head)?width div 2
            else avg(($descents ! ft:drop-x(ft:pointers(@active)[map:contains($member-x, .)], $member-x)))" />
        <xsl:sequence select="ft:merge($below,
          ft:shift($unit, (min($centres) + max($centres)) div 2 - $drop))" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Places subtrees from left to right: each is shifted right of those before it as little as possible
      so that on every level they share it starts at least <xd:i>$box-gap</xd:i> after them.</xd:desc>
    <xd:param name="layouts">The layouts of the subtrees (see <xd:i>ft:layout</xd:i>), in order.</xd:param>
    <xd:return>The merged layout, the first subtree not shifted; empty for no subtrees.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rozmístí podstromy zleva doprava: každý posune doprava za předchozí co nejméně, aby na každé
      společné úrovni začínal nejméně <xd:i>$box-gap</xd:i> za nimi.</xd:desc>
    <xd:param name="layouts">Rozvržení podstromů (viz <xd:i>ft:layout</xd:i>), v pořadí.</xd:param>
    <xd:return>Sloučené rozvržení, první podstrom neposunutý; prázdné pro žádný podstrom.</xd:return>
  </xd:doc>
  <xsl:function name="ft:place" as="map(*)?">
    <xsl:param name="layouts" as="map(*)*" />
    <xsl:sequence select="fold-left(tail($layouts), head($layouts), function ($placed, $next) {
        let $common := map:keys($next?l)[map:contains($placed?r, .)],
            $dx := if (exists($common))
              then max($common ! ($placed?r(.) + $box-gap - $next?l(.)))
              else max(map:for-each($placed?r, function ($k, $v) {$v})) + $box-gap
                - min(map:for-each($next?l, function ($k, $v) {$v}))
        return ft:merge($placed, ft:shift($next, $dx))
      })" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Shifts a layout horizontally.</xd:desc>
    <xd:param name="layout">The layout.</xd:param>
    <xd:param name="dx">The shift.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Posune rozvržení vodorovně.</xd:desc>
    <xd:param name="layout">Rozvržení.</xd:param>
    <xd:param name="dx">Posun.</xd:param>
  </xd:doc>
  <xsl:function name="ft:shift" as="map(*)">
    <xsl:param name="layout" as="map(*)" />
    <xsl:param name="dx" as="xs:double" />
    <xsl:sequence select="map:merge(
        for $key in ('l', 'r', 'x')
        return map{$key : map:merge(map:for-each($layout($key), function ($k, $v) {map{$k : $v + $dx}}))})" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Merges two layouts that do not overlap: the outline is the outer edges of both on each level, the
      boxes are those of both.</xd:desc>
    <xd:param name="a">A layout.</xd:param>
    <xd:param name="b">Another layout.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Sloučí dvě rozvržení, která se nepřekrývají: obrys tvoří vnější okraje obou na každé úrovni,
      rámečky jsou rámečky obou.</xd:desc>
    <xd:param name="a">Rozvržení.</xd:param>
    <xd:param name="b">Jiné rozvržení.</xd:param>
  </xd:doc>
  <xsl:function name="ft:merge" as="map(*)">
    <xsl:param name="a" as="map(*)" />
    <xsl:param name="b" as="map(*)" />
    <xsl:sequence select="map{
        'l' : map:merge(($a?l, $b?l), map{'duplicates' : 'combine'}) ! map:merge(
          map:for-each(., function ($k, $v) {map{$k : min($v)}})),
        'r' : map:merge(($a?r, $b?r), map{'duplicates' : 'combine'}) ! map:merge(
          map:for-each(., function ($k, $v) {map{$k : max($v)}})),
        'x' : map:merge(($a?x, $b?x))}" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The x coordinate from which the descent of parents drops: the bottom centre of a single parent,
      otherwise the middle between the right edge of the leftmost parent and the left edge of the rightmost
      one (the middle of the marriage line between neighbouring spouses).</xd:desc>
    <xd:param name="parents">Identifiers of the parents.</xd:param>
    <xd:param name="x">Left edges of the boxes.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Souřadnice x, ze které vede potomstvo rodičů: střed spodku jediného rodiče, jinak střed mezi pravým
      okrajem rodiče nejvíc vlevo a levým okrajem rodiče nejvíc vpravo (střed manželské čáry mezi sousedními
      manželi).</xd:desc>
    <xd:param name="parents">Identifikátory rodičů.</xd:param>
    <xd:param name="x">Levé okraje rámečků.</xd:param>
  </xd:doc>
  <xsl:function name="ft:drop-x" as="xs:double?">
    <xsl:param name="parents" as="xs:string*" />
    <xsl:param name="x" as="map(xs:string, xs:double)" />
    <xsl:variable name="sorted" as="xs:string*" select="sort($parents, (), function ($p) {$x($p)})" />
    <xsl:sequence select="
        if (count($sorted) = 1) then $x($sorted) + $boxes($sorted)?width div 2
        else if (count($sorted) gt 1)
        then ($x($sorted[1]) + $boxes($sorted[1])?width + $x($sorted[last()])) div 2
        else ()" />
  </xsl:function>

  <!-- ===================================================================================== helpers -->

  <xd:doc xml:lang="en">
    <xd:desc>The head of the unit of a person: the person itself if it has parents in the table; otherwise its
      first spouse (in the order of the TEI) that has parents; otherwise the head of its first spouse if that
      one comes before it; otherwise the person itself.</xd:desc>
    <xd:param name="id">Identifier of the person.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Hlava jednotky osoby: osoba sama, pokud má v tabuli rodiče; jinak její první manžel (v pořadí TEI),
      který rodiče má; jinak hlava jejího prvního manžela, pokud je před ní; jinak osoba sama.</xd:desc>
    <xd:param name="id">Identifikátor osoby.</xd:param>
  </xd:doc>
  <xsl:function name="ft:head" as="xs:string">
    <xsl:param name="id" as="xs:string" />
    <xsl:variable name="spouses" as="xs:string*" select="ft:sorted(distinct-values(
        $spouse-relations[ft:pointers(@mutual) = $id] ! ft:pointers(@mutual)[. ne $id][map:contains($order, .)]))" />
    <xsl:variable name="first" as="xs:string?" select="$spouses[1]" />
    <xsl:sequence select="
        if (ft:has-parents($id)) then $id
        else if (exists($spouses[ft:has-parents(.)])) then $spouses[ft:has-parents(.)][1]
        else if (exists($first) and $order($first) lt $order($id)) then ft:head($first)
        else $id" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Whether a person is the child in a descent.</xd:desc>
    <xd:param name="id">Identifier of the person.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zda je osoba dítětem v nějaké vazbě potomstva.</xd:desc>
    <xd:param name="id">Identifikátor osoby.</xd:param>
  </xd:doc>
  <xsl:function name="ft:has-parents" as="xs:boolean">
    <xsl:param name="id" as="xs:string" />
    <xsl:sequence select="exists($parent-relations[ft:pointers(@passive) = $id])" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The identifiers in a list of pointers (<xd:i>#id #id</xd:i>).</xd:desc>
    <xd:param name="pointers">The attribute with the pointers.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátory v seznamu ukazatelů (<xd:i>#id #id</xd:i>).</xd:desc>
    <xd:param name="pointers">Atribut s ukazateli.</xd:param>
  </xd:doc>
  <xsl:function name="ft:pointers" as="xs:string*">
    <xsl:param name="pointers" as="attribute()?" />
    <xsl:sequence select="tokenize($pointers) ! replace(., '^#', '')" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Identifiers sorted in the order of the TEI.</xd:desc>
    <xd:param name="ids">Identifiers of persons of the table.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátory seřazené v pořadí TEI.</xd:desc>
    <xd:param name="ids">Identifikátory osob tabule.</xd:param>
  </xd:doc>
  <xsl:function name="ft:sorted" as="xs:string*">
    <xsl:param name="ids" as="xs:string*" />
    <xsl:sequence select="sort($ids, (), function ($id) {$order($id)})" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The lines of the text of a person as written (separated by <xd:i>lb</xd:i>), whitespace
      normalized, empty lines left out.</xd:desc>
    <xd:param name="item">The person or group.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Řádky textu osoby, jak jsou zapsané (oddělené <xd:i>lb</xd:i>), s normalizovanými mezerami, bez
      prázdných řádků.</xd:desc>
    <xd:param name="item">Osoba nebo skupina.</xd:param>
  </xd:doc>
  <xsl:function name="ft:hard-lines" as="xs:string*">
    <xsl:param name="item" as="element()" />
    <xsl:variable name="name" as="element()" select="($item/tei:persName[1], $item)[1]" />
    <xsl:variable name="text" as="xs:string" select="string-join(
        $name/descendant::node()[self::text() or self::tei:lb] ! (if (self::tei:lb) then '&#10;' else string()))" />
    <xsl:sequence select="tokenize($text, '&#10;') ! normalize-space()[.]" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Wraps a line at spaces so that each part fits into a box of <xd:i>$box-max-width</xd:i>
      (greedily; a word longer than that stays alone on its line).</xd:desc>
    <xd:param name="line">The line.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zalomí řádek v mezerách tak, aby se každá část vešla do rámečku široké <xd:i>$box-max-width</xd:i>
      (hladově; slovo delší než to zůstane na řádku samo).</xd:desc>
    <xd:param name="line">Řádek.</xd:param>
  </xd:doc>
  <xsl:function name="ft:wrap" as="xs:string*">
    <xsl:param name="line" as="xs:string" />
    <xsl:variable name="limit" as="xs:double" select="$box-max-width - 2 * $padding" />
    <xsl:sequence select="fold-left(tokenize($line), (), function ($lines, $word) {
        let $candidate := string-join(($lines[last()], $word), ' ')
        return if (empty($lines) or ft:text-width($candidate) gt $limit)
          then ($lines, $word)
          else ($lines[position() lt last()], $candidate)
      })" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Estimated width of a text: <xd:i>$char-width</xd:i> × <xd:i>$font-size</xd:i> per character,
      weighted by its kind (narrow letters, punctuation and spaces 0.55, capitals 1.3, m and w 1.5, others
      1).</xd:desc>
    <xd:param name="text">The text.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Odhadnutá šířka textu: <xd:i>$char-width</xd:i> × <xd:i>$font-size</xd:i> na znak, vážená podle
      jeho druhu (úzká písmena, interpunkce a mezery 0,55, velká písmena 1,3, m a w 1,5, ostatní 1).</xd:desc>
    <xd:param name="text">Text.</xd:param>
  </xd:doc>
  <xsl:function name="ft:text-width" as="xs:double">
    <xsl:param name="text" as="xs:string" />
    <xsl:sequence select="$char-width * $font-size * sum((0,
        for $c in string-to-codepoints($text) ! codepoints-to-string(.)
        return if (matches($c, '^[\s.,;:''!|()\[\]ijlIíìĺľłtfr-]$')) then 0.55
          else if (matches($c, '^[mwMWŒ]$')) then 1.5
          else if (matches($c, '^\p{Lu}$')) then 1.3
          else 1))" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>A number for an SVG attribute, rounded to one decimal place.</xd:desc>
    <xd:param name="number">The number.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Číslo pro atribut SVG, zaokrouhlené na jedno desetinné místo.</xd:desc>
    <xd:param name="number">Číslo.</xd:param>
  </xd:doc>
  <xsl:function name="ft:n" as="xs:string">
    <xsl:param name="number" as="xs:double" />
    <xsl:sequence select="string(round($number, 1))" />
  </xsl:function>

  <!-- ===================================================================================== geometry -->

  <xd:doc xml:lang="en">
    <xd:desc>The geometry of a box in the final layout: a map with <xd:i>x</xd:i>, <xd:i>y</xd:i> (top),
      <xd:i>w</xd:i>, <xd:i>h</xd:i>, <xd:i>cx</xd:i>, <xd:i>cy</xd:i> (centre), <xd:i>right</xd:i>,
      <xd:i>bottom</xd:i>, <xd:i>level</xd:i>.</xd:desc>
    <xd:param name="id">Identifier of the person.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Geometrie rámečku ve výsledném rozvržení: mapa s <xd:i>x</xd:i>, <xd:i>y</xd:i> (horní okraj),
      <xd:i>w</xd:i>, <xd:i>h</xd:i>, <xd:i>cx</xd:i>, <xd:i>cy</xd:i> (střed), <xd:i>right</xd:i>,
      <xd:i>bottom</xd:i>, <xd:i>level</xd:i>.</xd:desc>
    <xd:param name="id">Identifikátor osoby.</xd:param>
  </xd:doc>
  <xsl:function name="ft:box" as="map(*)">
    <xsl:param name="id" as="xs:string" />
    <xsl:variable name="level" as="xs:integer" select="$boxes($id)?level" />
    <xsl:variable name="x" as="xs:double" select="$layout?x($id)" />
    <xsl:variable name="y" as="xs:double" select="$level-tops($level)" />
    <xsl:variable name="w" as="xs:double" select="$boxes($id)?width" />
    <xsl:variable name="h" as="xs:double" select="$level-heights($level)" />
    <xsl:sequence select="map{'x' : $x, 'y' : $y, 'w' : $w, 'h' : $h, 'cx' : $x + $w div 2, 'cy' : $y + $h div 2,
        'right' : $x + $w, 'bottom' : $y + $h, 'level' : $level}" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Whether no other box of the level stands between two boxes (then the marriage line is straight).</xd:desc>
    <xd:param name="a">The left box (<xd:i>ft:box</xd:i>).</xd:param>
    <xd:param name="b">The right box.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zda mezi dvěma rámečky nestojí jiný rámeček úrovně (manželská čára je pak rovná).</xd:desc>
    <xd:param name="a">Levý rámeček (<xd:i>ft:box</xd:i>).</xd:param>
    <xd:param name="b">Pravý rámeček.</xd:param>
  </xd:doc>
  <xsl:function name="ft:adjacent" as="xs:boolean">
    <xsl:param name="a" as="map(*)" />
    <xsl:param name="b" as="map(*)" />
    <xsl:sequence select="$a?level = $b?level and empty($ids[$boxes(.)?level = $a?level]
      [$layout?x(.) gt $a?x][$layout?x(.) lt $b?x])" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The point from which the descent of parents drops: the bottom centre of a single parent; the
      middle of the marriage line of neighbouring spouses; the middle of the bracket of spouses with a box
      between them.</xd:desc>
    <xd:param name="parents">Identifiers of the parents.</xd:param>
    <xd:return>A map with <xd:i>x</xd:i> and <xd:i>y</xd:i>.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Bod, ze kterého vede potomstvo rodičů: střed spodku jediného rodiče; střed manželské čáry
      sousedních manželů; střed závorky manželů, mezi kterými stojí jiný rámeček.</xd:desc>
    <xd:param name="parents">Identifikátory rodičů.</xd:param>
    <xd:return>Mapa s <xd:i>x</xd:i> a <xd:i>y</xd:i>.</xd:return>
  </xd:doc>
  <xsl:function name="ft:drop-point" as="map(*)">
    <xsl:param name="parents" as="xs:string+" />
    <xsl:variable name="sorted" as="map(*)+" select="sort($parents ! ft:box(.), (), function ($b) {$b?x})" />
    <xsl:variable name="a" as="map(*)" select="$sorted[1]" />
    <xsl:variable name="b" as="map(*)" select="$sorted[last()]" />
    <xsl:sequence select="
        if (count($sorted) = 1) then map{'x' : $a?cx, 'y' : $a?bottom}
        else if (ft:adjacent($a, $b)) then map{'x' : ($a?right + $b?x) div 2, 'y' : $a?cy}
        else map{'x' : ($a?cx + $b?cx) div 2, 'y' : max(($a?bottom, $b?bottom)) + $level-gap div 4}" />
  </xsl:function>

  <!-- ===================================================================================== drawing -->

  <xd:doc xml:lang="en">
    <xd:desc>Draws the table.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Nakreslí tabuli.</xd:desc>
  </xd:doc>
  <xsl:template match="/ | tei:TEI">
    <xsl:if test="not($children-under = ('parent', 'marriage'))">
      <xsl:message terminate="yes" error-code="ft:children-under">Parameter children-under is '{$children-under}';
        expected 'parent' or 'marriage'.</xsl:message>
    </xsl:if>
    <xsl:variable name="width" as="xs:double"
      select="max((0, map:for-each($layout?r, function ($k, $v) {$v}))) + $margin" />
    <xsl:variable name="height" as="xs:double" select="
        if (empty($levels)) then 2 * $margin
        else $level-tops($levels[last()]) + $level-heights($levels[last()]) + $margin" />
    <xsl:variable name="id" as="xs:string?" select="/tei:TEI/@xml:id" />
    <svg version="1.1" class="ft-tree" width="{ft:n($width)}" height="{ft:n($height)}"
      viewBox="0 0 {ft:n($width)} {ft:n($height)}" font-family="{$font-family}" font-size="{ft:n($font-size)}">
      <xsl:if test="exists($id)">
        <xsl:attribute name="id" select="$id" />
      </xsl:if>
      <title>{normalize-space(/tei:TEI/tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title[1])}</title>
      <style>
        .ft-box {{ fill: #ffffff; stroke: #4472c4; stroke-width: 1.5px; }}
        .ft-group .ft-box {{ fill: #eef2fa; }}
        .ft-text {{ fill: #000000; }}
        .ft-line {{ fill: none; stroke: #4472c4; stroke-width: 1.5px; }}
        .ft-arrow {{ fill: #4472c4; }}
      </style>
      <xsl:if test="$arrows">
        <defs>
          <marker id="{$marker-id}" class="ft-arrow" viewBox="0 0 10 10" refX="10" refY="5"
            markerWidth="8" markerHeight="8" markerUnits="userSpaceOnUse" orient="auto">
            <path d="M 0 0 L 10 5 L 0 10 z" />
          </marker>
        </defs>
      </xsl:if>
      <g class="ft-relations">
        <xsl:apply-templates select="$spouse-relations" />
        <xsl:for-each-group select="$parent-relations"
          group-by="string-join(ft:sorted(ft:pointers(@active)[map:contains($order, .)]), ' ')">
          <xsl:call-template name="ft:family">
            <xsl:with-param name="parents" select="tokenize(current-grouping-key())" />
            <xsl:with-param name="relations" select="current-group()" />
          </xsl:call-template>
        </xsl:for-each-group>
      </g>
      <g class="ft-persons">
        <xsl:apply-templates select="$items" />
      </g>
    </svg>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A marriage: a straight line between neighbouring spouses, otherwise a bracket below them, from the
      bottom centre of the first to that of the last.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Manželství: rovná čára mezi sousedními manželi, jinak závorka pod nimi, od středu spodku prvního ke
      středu spodku posledního.</xd:desc>
  </xd:doc>
  <xsl:template match="tei:relation[@name = 'spouse']">
    <xsl:variable name="boxes" as="map(*)*"
      select="sort(ft:pointers(@mutual)[map:contains($order, .)] ! ft:box(.), (), function ($b) {$b?x})" />
    <xsl:if test="count($boxes) ge 2">
      <xsl:variable name="a" as="map(*)" select="$boxes[1]" />
      <xsl:variable name="b" as="map(*)" select="$boxes[last()]" />
      <xsl:variable name="y" as="xs:double" select="max(($a?bottom, $b?bottom)) + $level-gap div 4" />
      <path class="ft-line ft-spouse" data-mutual="{@mutual}" d="{
          if (ft:adjacent($a, $b))
          then 'M ' || ft:n($a?right) || ' ' || ft:n($a?cy) || ' H ' || ft:n($b?x)
          else 'M ' || ft:n($a?cx) || ' ' || ft:n($a?bottom) || ' V ' || ft:n($y) || ' H ' || ft:n($b?cx)
            || ' V ' || ft:n($b?bottom)}" />
    </xsl:if>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>The descents of one set of parents: a trunk from the point the descent drops from down to a bus
      halfway between the levels, the bus over all the children, and a line from it down to each child.</xd:desc>
    <xd:param name="parents">Identifiers of the parents, in the order of the TEI.</xd:param>
    <xd:param name="relations">The descents with these parents.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Potomstvo jedné dvojice rodičů: kmen od bodu, odkud potomstvo vede, dolů na sběrnici v polovině mezi
      úrovněmi, sběrnice přes všechny děti a z ní čára dolů ke každému dítěti.</xd:desc>
    <xd:param name="parents">Identifikátory rodičů, v pořadí TEI.</xd:param>
    <xd:param name="relations">Vazby potomstva s těmito rodiči.</xd:param>
  </xd:doc>
  <xsl:template name="ft:family">
    <xsl:param name="parents" as="xs:string+" />
    <xsl:param name="relations" as="element(tei:relation)+" />
    <xsl:variable name="children" as="xs:string*"
      select="ft:sorted(distinct-values($relations ! ft:pointers(@passive)[map:contains($order, .)]))" />
    <xsl:if test="exists($children)">
      <xsl:variable name="from" as="map(*)" select="ft:drop-point($parents)" />
      <xsl:variable name="child-boxes" as="map(*)+" select="$children ! ft:box(.)" />
      <xsl:variable name="bus" as="xs:double" select="min($child-boxes ! ?y) - $level-gap div 2" />
      <xsl:variable name="xs" as="xs:double+" select="($from?x, $child-boxes ! ?cx)" />
      <g class="ft-family" data-active="{$parents ! ('#' || .)}">
        <path class="ft-line ft-descent-trunk" d="{'M ' || ft:n($from?x) || ' ' || ft:n($from?y)
          || ' V ' || ft:n($bus) || (if (max($xs) - min($xs) gt 0.05)
            then ' M ' || ft:n(min($xs)) || ' ' || ft:n($bus) || ' H ' || ft:n(max($xs)) else '')}" />
        <xsl:for-each select="$child-boxes">
          <xsl:variable name="position" as="xs:integer" select="position()" />
          <path class="ft-line ft-descent" data-passive="#{$children[$position]}"
            d="M {ft:n(?cx)} {ft:n($bus)} V {ft:n(?y)}">
            <xsl:if test="$arrows">
              <xsl:attribute name="marker-end"
                select="'url(#' || $marker-id || ')'" />
            </xsl:if>
          </path>
        </xsl:for-each>
      </g>
    </xsl:if>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A box: a group with the identifier of the person, the link to the edition text
      (<xd:i>data-corresp</xd:i>), the whole text as a tooltip, the rectangle and the lines of the text
      centred in it.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rámeček: skupina s identifikátorem osoby, odkazem do textu edice (<xd:i>data-corresp</xd:i>), celým
      textem jako bublinou, obdélníkem a řádky textu vystředěnými v něm.</xd:desc>
  </xd:doc>
  <xsl:template match="tei:person | tei:personGrp">
    <xsl:variable name="id" as="xs:string" select="@xml:id" />
    <xsl:variable name="box" as="map(*)" select="ft:box($id)" />
    <xsl:variable name="lines" as="xs:string*" select="$boxes($id)?lines?*" />
    <xsl:variable name="line" as="xs:double" select="$font-size * $line-height" />
    <xsl:variable name="first" as="xs:double"
      select="$box?y + ($box?h - count($lines) * $line) div 2 + $line div 2" />
    <g id="{$id}" class="{if (self::tei:personGrp) then 'ft-group' else 'ft-person'}"
      data-generation="{$box?level}">
      <xsl:if test="@corresp">
        <xsl:attribute name="data-corresp" select="@corresp" />
      </xsl:if>
      <title>{$boxes($id)?text}</title>
      <rect class="ft-box" x="{ft:n($box?x)}" y="{ft:n($box?y)}" width="{ft:n($box?w)}" height="{ft:n($box?h)}" />
      <text class="ft-text" text-anchor="middle">
        <xsl:for-each select="$lines">
          <tspan x="{ft:n($box?cx)}" y="{ft:n($first + (position() - 1) * $line)}"
            dominant-baseline="central">{.}</tspan>
        </xsl:for-each>
      </text>
    </g>
  </xsl:template>

</xsl:stylesheet>
