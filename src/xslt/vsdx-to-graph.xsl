<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math"
  xmlns:v="http://schemas.microsoft.com/office/visio/2012/main"
  xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
  xmlns:pr="http://schemas.openxmlformats.org/package/2006/relationships"
  xmlns:ft="https://www.daliboris.cz/ns/family-tree"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all"
  expand-text="yes">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>
      <xd:p>Turns the parts of a Visio drawing (<xd:i>ft:vsdx</xd:i>, made by the step <xd:i>bft:read-vsdx</xd:i>)
        into a family tree graph (<xd:i>ft:graph</xd:i>): persons, marriages (<xd:i>ft:union</xd:i>), descents
        (<xd:i>ft:descent</xd:i>), generations and the issues found (<xd:i>ft:issue</xd:i>).</xd:p>
      <xd:p>Connectors are classified by the edge of the box their ends touch: bottom/side + bottom/side on one row = marriage,
        an end on the top edge = the child of the person at the other end. A connector whose begin is not glued
        (a child of a couple) gets the couple whose marriage connector has its midpoint nearest to the free end.
        An optional <xd:i>ft:relations</xd:i> element inside <xd:i>ft:vsdx</xd:i> completes or corrects the
        links (see docs/design.md).</xd:p>
      <xd:p>The generation (level) of a person is computed from the relations: spouses share it, a child is one
        below its parents. Coordinates are Visio inches, y pointing up.</xd:p>
    </xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>
      <xd:p>Převede části kresby z Visia (<xd:i>ft:vsdx</xd:i>, z kroku <xd:i>bft:read-vsdx</xd:i>) na graf
        rodokmenu (<xd:i>ft:graph</xd:i>): osoby, manželství (<xd:i>ft:union</xd:i>), potomky
        (<xd:i>ft:descent</xd:i>), generace a nalezené problémy (<xd:i>ft:issue</xd:i>).</xd:p>
      <xd:p>Spojnice se třídí podle hrany rámečku, které se dotýkají jejich konce: spodek/bok + spodek/bok na jednom řádku =
        manželství, konec na horní hraně = dítě osoby na druhém konci. Spojnice s nepřipojeným začátkem (dítě
        páru) dostane pár, jehož manželská spojnice má střed nejblíže volnému konci. Nepovinný element
        <xd:i>ft:relations</xd:i> uvnitř <xd:i>ft:vsdx</xd:i> vazby doplňuje nebo opravuje (viz
        docs/design.md).</xd:p>
      <xd:p>Generace (úroveň) osoby se počítá z vazeb: manželé ji sdílejí, dítě je o jednu níž než rodiče.
        Souřadnice jsou palce Visia, osa y míří nahoru.</xd:p>
    </xd:desc>
  </xd:doc>

  <xsl:output method="xml" indent="yes" />

  <xd:doc xml:lang="en">
    <xd:desc>Largest distance (inches) between a free connector end and the edge of a box for the end to count as
      touching that box.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Největší vzdálenost (v palcích) volného konce spojnice od hrany rámečku, při které se konec počítá
      jako dotýkající se rámečku.</xd:desc>
  </xd:doc>
  <xsl:param name="snap-tolerance" as="xs:double" select="0.1" />

  <xd:doc xml:lang="en">
    <xd:desc>Slack (inches) when testing whether the vertical spans of two boxes joined by a marriage connector
      overlap (i.e. whether they are on one row).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rezerva (v palcích) při zkoušce, zda se svislé rozsahy dvou rámečků spojených manželskou spojnicí
      překrývají (tj. zda jsou na jednom řádku).</xd:desc>
  </xd:doc>
  <xsl:param name="row-tolerance" as="xs:double" select="0.2" />

  <xd:doc xml:lang="en">
    <xd:desc>Largest distance (inches) between the free begin of a child's connector and the midpoint of the
      marriage connector of its parents.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Největší vzdálenost (v palcích) volného začátku spojnice dítěte od středu manželské spojnice jeho
      rodičů.</xd:desc>
  </xd:doc>
  <xsl:param name="union-distance" as="xs:double" select="0.6" />

  <xd:doc xml:lang="en">
    <xd:desc>The wrapper with the parts of the drawing.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Obal s částmi kresby.</xd:desc>
  </xd:doc>
  <xsl:variable name="vsdx" as="element(ft:vsdx)" select="/ft:vsdx" />

  <xd:doc xml:lang="en">
    <xd:desc>The relations completing the drawing (may be absent).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Vazby doplňující kresbu (mohou chybět).</xd:desc>
  </xd:doc>
  <xsl:variable name="relations" as="element(ft:relations)?" select="$vsdx/ft:relations" />

  <xd:doc xml:lang="en">
    <xd:desc>The id of the div of the edition text with this table (<xd:i>ft:edition/@div</xd:i> of the
      relations, e.g. <xd:i>div.03.00</xd:i>); empty if the table is not linked to the edition.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Id oddílu (div) textu edice s touto tabulí (<xd:i>ft:edition/@div</xd:i> ve vazbách, např.
      <xd:i>div.03.00</xd:i>); prázdné, pokud tabule není propojena s edicí.</xd:desc>
  </xd:doc>
  <xsl:variable name="edition-div" as="xs:string?" select="$relations/ft:edition/@div ! string()" />

  <xd:doc xml:lang="en">
    <xd:desc>The edition text, if the pipeline got it: <xd:i>ft:edition-text</xd:i> with the div
      <xd:i>$edition-div</xd:i> (empty if the edition has no such div). Without it the links are not
      checked.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Text edice, pokud ho pipeline dostala: <xd:i>ft:edition-text</xd:i> s oddílem
      <xd:i>$edition-div</xd:i> (prázdné, pokud edice takový oddíl nemá). Bez něj se odkazy nekontrolují.</xd:desc>
  </xd:doc>
  <xsl:variable name="edition-text" as="element(ft:edition-text)?" select="$vsdx/ft:edition-text" />

  <xd:doc xml:lang="en">
    <xd:desc>The first page of the drawing in visio/pages/pages.xml.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>První stránka kresby ve visio/pages/pages.xml.</xd:desc>
  </xd:doc>
  <xsl:variable name="page-entry" as="element(v:Page)?" select="ft:part('visio/pages/pages.xml')/v:Page[1]" />

  <xd:doc xml:lang="en">
    <xd:desc>The contents of the first page, found through the relationships of pages.xml.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Obsah první stránky, nalezený přes vztahy (relationships) souboru pages.xml.</xd:desc>
  </xd:doc>
  <xsl:variable name="page" as="element(v:PageContents)">
    <xsl:variable name="path" as="xs:string?"
      select="ft:rel-target('visio/pages/', $page-entry/v:Rel/@r:id)" />
    <xsl:variable name="contents" as="element()?" select="ft:part($path)/self::v:PageContents" />
    <xsl:sequence select="if ($contents) then $contents
      else error(xs:QName('ft:no-page'), 'The drawing has no page (visio/pages/pages.xml or its relationships are missing).')" />
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>The master shape of each master, by master id; page shapes inherit missing cells from it.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Tvar každé předlohy podle id předlohy; tvary na stránce z něj dědí chybějící buňky.</xd:desc>
  </xd:doc>
  <xsl:variable name="masters" as="map(xs:string, element(v:Shape))"
    select="map:merge(
      for $m in ft:part('visio/masters/masters.xml')/v:Master,
          $shape in ft:part(ft:rel-target('visio/masters/', $m/v:Rel/@r:id))/v:Shapes/v:Shape[1]
      return map:entry(string($m/@ID), $shape))" />

  <xd:doc xml:lang="en">
    <xd:desc>Shape ids left out by the relations (<xd:i>ft:ignore</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Čísla tvarů vynechaných podle vazeb (<xd:i>ft:ignore</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:variable name="ignored" as="xs:string*" select="$relations/ft:ignore/@shape ! string()" />

  <xd:doc xml:lang="en">
    <xd:desc>Connector ids whose derived link the relations drop (<xd:i>ft:remove</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Čísla spojnic, jejichž odvozenou vazbu vazby ruší (<xd:i>ft:remove</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:variable name="removed" as="xs:string*" select="$relations/ft:remove/@connector ! string()" />

  <xd:doc xml:lang="en">
    <xd:desc>Top-level shapes of the page except the ignored ones.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Tvary nejvyšší úrovně na stránce kromě vynechaných.</xd:desc>
  </xd:doc>
  <xsl:variable name="shapes" as="element(v:Shape)*" select="$page/v:Shapes/v:Shape[not(@ID = $ignored)]" />

  <xd:doc xml:lang="en">
    <xd:desc>Connectors: one-dimensional shapes, i.e. those with a begin point (own or inherited).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Spojnice: jednorozměrné tvary, tj. ty s počátečním bodem (vlastním nebo zděděným).</xd:desc>
  </xd:doc>
  <xsl:variable name="connector-shapes" as="element(v:Shape)*" select="$shapes[exists(ft:cell(., 'BeginX'))]" />

  <xd:doc xml:lang="en">
    <xd:desc>Persons: shapes with text that are not connectors, with their box and text lines.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Osoby: tvary s textem, které nejsou spojnicemi, s rámečkem a řádky textu.</xd:desc>
  </xd:doc>
  <xsl:variable name="persons" as="element(ft:person)*">
    <xsl:for-each select="($shapes except $connector-shapes)[exists(ft:lines(.))]">
      <xsl:variable name="width" as="xs:double" select="(ft:cell(., 'Width'), 0)[1]" />
      <xsl:variable name="height" as="xs:double" select="(ft:cell(., 'Height'), 0)[1]" />
      <xsl:variable name="left" as="xs:double"
        select="(ft:cell(., 'PinX'), 0)[1] - (ft:cell(., 'LocPinX'), $width div 2)[1]" />
      <xsl:variable name="bottom" as="xs:double"
        select="(ft:cell(., 'PinY'), 0)[1] - (ft:cell(., 'LocPinY'), $height div 2)[1]" />
      <ft:person id="s{@ID}" shape="{@ID}" left="{ft:round($left)}" right="{ft:round($left + $width)}"
        bottom="{ft:round($bottom)}" top="{ft:round($bottom + $height)}">
        <xsl:for-each select="ft:lines(.)">
          <ft:line>{.}</ft:line>
        </xsl:for-each>
      </ft:person>
    </xsl:for-each>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Connectors with their two ends: the person each end touches (glued in Visio, or snapped to a box
      within <xd:i>$snap-tolerance</xd:i>), the edge of the box, and the coordinates.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Spojnice s oběma konci: osoba, které se konec dotýká (připojený ve Visiu, nebo přichycený k rámečku
      do <xd:i>$snap-tolerance</xd:i>), hrana rámečku a souřadnice.</xd:desc>
  </xd:doc>
  <xsl:variable name="connectors" as="element(ft:connector)*">
    <xsl:for-each select="$connector-shapes[not(@ID = $removed)]">
      <ft:connector id="{@ID}">
        <xsl:sequence select="ft:end(., 'Begin'), ft:end(., 'End')" />
      </ft:connector>
    </xsl:for-each>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Marriages derived from connectors: both ends on the bottom or a side of two different boxes on one row.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Manželství odvozená ze spojnic: oba konce na spodku nebo boku dvou různých rámečků na jednom řádku.</xd:desc>
  </xd:doc>
  <xsl:variable name="connector-unions" as="element(ft:union)*">
    <xsl:for-each select="$connectors[ft:is-union(.)]">
      <ft:union connector="{@id}" method="{ft:method(ft:end)}" partners="{ft:end/@person}"
        x="{ft:round(avg(ft:end/@x))}" y="{ft:round(avg(ft:end/@y))}" />
    </xsl:for-each>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Descents and issues derived from the connectors that are not marriages.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Potomci a problémy odvozené ze spojnic, které nejsou manželstvím.</xd:desc>
  </xd:doc>
  <xsl:variable name="connector-links" as="element()*">
    <xsl:apply-templates select="$connectors[not(ft:is-union(.))]" mode="ft:classify" />
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Marriages from the connectors and from the relations, one per pair of partners.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Manželství ze spojnic a z vazeb, jedno pro každou dvojici partnerů.</xd:desc>
  </xd:doc>
  <xsl:variable name="unions" as="element(ft:union)*">
    <xsl:variable name="all" as="element(ft:union)*">
      <xsl:sequence select="$connector-unions" />
      <xsl:for-each select="$relations/ft:spouses">
        <ft:union method="relations" partners="{ft:person ! ft:resolve(.)}" />
      </xsl:for-each>
    </xsl:variable>
    <xsl:for-each-group select="$all" group-by="string-join(sort(tokenize(@partners)), ' ')">
      <ft:union id="u{position()}" partners="{current-grouping-key()}"
        method="{distinct-values(current-group()/@method)}">
        <xsl:if test="current-group()/@connector">
          <xsl:attribute name="connector" select="current-group()/@connector" />
        </xsl:if>
      </ft:union>
    </xsl:for-each-group>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Links of the boxes to the edition text (<xd:i>ft:link</xd:i> of the relations), by the id of the
      person: <xd:i>@corresp</xd:i> is the xml:id of the persName in the edition, <xd:i>@paragraph</xd:i> the
      number of the paragraph (p or head, counted from 1 as in the edition ids) for an item without persName;
      neither means a box not present in the edition. A box with two links is an error.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Odkazy rámečků do textu edice (<xd:i>ft:link</xd:i> ve vazbách) podle id osoby:
      <xd:i>@corresp</xd:i> je xml:id elementu persName v edici, <xd:i>@paragraph</xd:i> číslo odstavce (p nebo
      head, počítáno od 1 jako v id edice) u položky bez persName; ani jedno znamená rámeček, který v edici není.
      Rámeček se dvěma odkazy je chyba.</xd:desc>
  </xd:doc>
  <xsl:variable name="edition-links" as="map(xs:string, element(ft:link))">
    <xsl:variable name="pairs" as="map(xs:string, element(ft:link))*"
      select="$relations/ft:link ! map{ft:resolve(.) : .}" />
    <xsl:variable name="ids" as="xs:string*" select="$pairs ! map:keys(.)" />
    <xsl:for-each select="$ids[index-of($ids, .)[2]][1]">
      <xsl:sequence select="error(xs:QName('ft:duplicate-link'),
        'Relations: ' || ft:describe(.) || ' has more than one link to the edition.')" />
    </xsl:for-each>
    <xsl:sequence select="map:merge($pairs)" />
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Descents from the connectors and from the relations, one per child and set of parents.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Potomci ze spojnic a z vazeb, jeden pro každé dítě a množinu rodičů.</xd:desc>
  </xd:doc>
  <xsl:variable name="descents" as="element(ft:descent)*">
    <xsl:variable name="all" as="element(ft:descent)*">
      <xsl:sequence select="$connector-links/self::ft:descent" />
      <xsl:for-each select="$relations/ft:child">
        <ft:descent method="relations" child="{ft:resolve(.)}" parents="{ft:parent ! ft:resolve(.)}" />
      </xsl:for-each>
    </xsl:variable>
    <xsl:for-each-group select="$all" group-by="@child || '|' || string-join(sort(tokenize(@parents)), ' ')">
      <ft:descent child="{current-group()[1]/@child}" parents="{sort(tokenize(current-group()[1]/@parents))}"
        method="{distinct-values(current-group()/@method)}">
        <xsl:if test="current-group()/@connector">
          <xsl:attribute name="connector" select="current-group()/@connector" />
        </xsl:if>
        <xsl:if test="current-group()/@distance">
          <xsl:attribute name="distance" select="max(current-group()/@distance)" />
        </xsl:if>
      </ft:descent>
    </xsl:for-each-group>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Level constraints in both directions: <xd:i>to</xd:i> is <xd:i>delta</xd:i> generations below
      <xd:i>from</xd:i>.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Omezení úrovní v obou směrech: <xd:i>to</xd:i> je o <xd:i>delta</xd:i> generací níž než
      <xd:i>from</xd:i>.</xd:desc>
  </xd:doc>
  <xsl:variable name="level-edges" as="element(ft:edge)*">
    <xsl:for-each select="$unions">
      <xsl:variable name="partners" as="xs:string*" select="tokenize(@partners)" />
      <xsl:for-each select="$partners">
        <xsl:variable name="a" as="xs:string" select="." />
        <xsl:for-each select="$partners[. ne $a]">
          <ft:edge from="{$a}" to="{.}" delta="0" />
        </xsl:for-each>
      </xsl:for-each>
    </xsl:for-each>
    <xsl:for-each select="$descents">
      <xsl:variable name="child" as="xs:string" select="@child" />
      <xsl:for-each select="tokenize(@parents)">
        <ft:edge from="{.}" to="{$child}" delta="1" />
        <ft:edge from="{$child}" to="{.}" delta="-1" />
      </xsl:for-each>
    </xsl:for-each>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Generation and component of each person: a breadth-first walk from the topmost person not yet
      reached, levels shifted so that the topmost generation of each component is 0.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Generace a komponenta každé osoby: průchod do šířky od nejvýše položené dosud nedosažené osoby,
      úrovně posunuté tak, aby nejvyšší generace každé komponenty byla 0.</xd:desc>
  </xd:doc>
  <xsl:variable name="assignment" as="map(xs:string, map(xs:string, xs:integer))">
    <xsl:iterate select="sort($persons, (), function($p) { - xs:double($p/@top) })">
      <xsl:param name="levels" as="map(xs:string, xs:integer)" select="map{}" />
      <xsl:param name="components" as="map(xs:string, xs:integer)" select="map{}" />
      <xsl:on-completion>
        <xsl:sequence select="map{ 'levels' : $levels, 'components' : $components }" />
      </xsl:on-completion>
      <xsl:if test="not(map:contains($levels, @id))">
        <xsl:variable name="reached" as="map(xs:string, xs:integer)"
          select="ft:walk(string(@id), map{ string(@id) : 0 })" />
        <xsl:variable name="min" as="xs:integer" select="min(map:keys($reached) ! $reached(.))" />
        <xsl:variable name="number" as="xs:integer" select="count(distinct-values($components?*)) + 1" />
        <xsl:next-iteration>
          <xsl:with-param name="levels"
            select="map:merge(($levels, map:keys($reached) ! map:entry(., $reached(.) - $min)))" />
          <xsl:with-param name="components"
            select="map:merge(($components, map:keys($reached) ! map:entry(., $number)))" />
        </xsl:next-iteration>
      </xsl:if>
    </xsl:iterate>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Builds the graph.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Sestaví graf.</xd:desc>
  </xd:doc>
  <xsl:template match="/">
    <xsl:variable name="levels" as="map(xs:string, xs:integer)" select="$assignment?levels" />
    <xsl:variable name="components" as="map(xs:string, xs:integer)" select="$assignment?components" />
    <ft:graph source="{($vsdx/@name, tokenize($vsdx/@href, '/')[last()])[1]}"
      page-width="{ft:round(xs:double($page-entry/v:PageSheet/v:Cell[@N = 'PageWidth']/@V))}"
      page-height="{ft:round(xs:double($page-entry/v:PageSheet/v:Cell[@N = 'PageHeight']/@V))}"
      generations="{max(($levels?* ! (. + 1), 0))}"
      components="{max(($components?*, 0))}">
      <xsl:if test="exists($edition-div)">
        <xsl:attribute name="edition-div" select="$edition-div" />
      </xsl:if>
      <ft:persons>
        <xsl:for-each select="$persons">
          <xsl:sort select="$levels(@id)" />
          <xsl:sort select="xs:double(@left)" />
          <xsl:copy>
            <xsl:copy-of select="@id, @shape" />
            <xsl:attribute name="generation" select="$levels(@id)" />
            <xsl:attribute name="component" select="$components(@id)" />
            <xsl:copy-of select="$edition-links(@id)/(@corresp, @paragraph)" />
            <xsl:copy-of select="@* except (@id, @shape), node()" />
          </xsl:copy>
        </xsl:for-each>
      </ft:persons>
      <ft:unions>
        <xsl:sequence select="$unions" />
      </ft:unions>
      <ft:descents>
        <xsl:sequence select="$descents" />
      </ft:descents>
      <ft:issues>
        <xsl:variable name="issues" as="element(ft:issue)*">
          <xsl:sequence select="$connector-links/self::ft:issue" />
          <xsl:sequence select="ft:conflict-issues($levels)" />
          <xsl:sequence select="ft:component-issues($components)" />
          <xsl:sequence select="ft:edition-issues()" />
          <xsl:for-each select="($page/v:Shapes/v:Shape except $connector-shapes)[not(@ID = $ignored)][empty(ft:lines(.))]">
            <ft:issue type="empty-shape" severity="info" shape="{@ID}">Shape {@ID} has no text and is not a
              connector; it is left out.</ft:issue>
          </xsl:for-each>
          <xsl:if test="count(ft:part('visio/pages/pages.xml')/v:Page) gt 1">
            <ft:issue type="more-pages" severity="warning">The drawing has
              {count(ft:part('visio/pages/pages.xml')/v:Page)} pages; only the first one is converted.</ft:issue>
          </xsl:if>
        </xsl:variable>
        <xsl:apply-templates select="$issues" mode="ft:normalize" />
      </ft:issues>
    </ft:graph>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>An issue with its message on one line (the messages are wrapped in the source).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Problém s hlášením na jednom řádku (hlášení jsou ve zdrojovém kódu zalomená).</xd:desc>
  </xd:doc>
  <xsl:template match="ft:issue" mode="ft:normalize">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:value-of select="normalize-space()" />
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A connector that is not a marriage: a descent from a couple (touching the child's top edge, the other
      end not glued and within <xd:i>$union-distance</xd:i> of the midpoint of a marriage connector above the
      child), a descent from one parent (both ends touch boxes, one on the top edge), or an issue.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Spojnice, která není manželstvím: potomek páru (dotýká se horní hrany dítěte, druhý konec
      nepřipojený a do <xd:i>$union-distance</xd:i> od středu manželské spojnice nad dítětem), potomek jednoho
      rodiče (oba konce se dotýkají rámečků, jeden horní hrany), nebo problém.</xd:desc>
  </xd:doc>
  <xsl:template match="ft:connector" mode="ft:classify">
    <xsl:variable name="attached" as="element(ft:end)*" select="ft:end[@person]" />
    <xsl:variable name="tops" as="element(ft:end)*" select="$attached[@edge = 'top']" />
    <!-- a child's connector: one end on the top of the child (the glued one if both touch a top edge), the other
         end not glued; try the couple first, as a free end may lie close to the box of someone else -->
    <xsl:variable name="child-end" as="element(ft:end)?"
      select="if (count($tops) = 1 and not(($tops/../ft:end except $tops)/@method = 'glued')) then $tops
        else if (count(ft:end[@method = 'glued']) = 1) then $tops[@method = 'glued']
        else ()" />
    <xsl:variable name="child" as="element(ft:person)?" select="$persons[@id = $child-end/@person]" />
    <xsl:variable name="other" as="element(ft:end)?" select="$child-end ! (../ft:end except .)" />
    <xsl:variable name="nearest" as="element(ft:union)?"
      select="$child ! sort($connector-unions[xs:double(@y) gt xs:double($child/@top)][not(tokenize(@partners) = $child/@id)],
        (), function($u) { ft:distance($u/@x, $u/@y, $other/@x, $other/@y) })[1]" />
    <xsl:variable name="distance" as="xs:double?" select="$nearest ! ft:distance(@x, @y, $other/@x, $other/@y)" />
    <xsl:choose>
      <xsl:when test="count($attached) = 2 and $attached[1]/@person = $attached[2]/@person">
        <ft:issue type="unresolved-connector" severity="warning" connector="{@id}">Connector {@id} starts and
          ends at {ft:describe($attached[1]/@person)}.</ft:issue>
      </xsl:when>
      <xsl:when test="exists($nearest) and $distance le $union-distance">
        <ft:descent connector="{@id}" method="geometric" child="{$child/@id}" parents="{$nearest/@partners}"
          distance="{ft:round($distance)}" />
      </xsl:when>
      <xsl:when test="count($attached) = 2 and count($tops) = 1">
        <ft:descent connector="{@id}" method="{ft:method(ft:end)}" child="{$tops/@person}"
          parents="{($attached except $tops)/@person}" />
      </xsl:when>
      <xsl:when test="exists($child)">
        <ft:issue type="unresolved-connector" severity="warning" connector="{@id}">Connector {@id} leads to
          the top of {ft:describe($child/@id)}, but its other end ({$other/@x}, {$other/@y}) is near no box and
          no marriage line{$nearest ! (' (nearest: marriage of ' || ft:describe-all(@partners) || ', ' || ft:round($distance) || ' in)')}.</ft:issue>
      </xsl:when>
      <xsl:when test="empty($attached)">
        <ft:issue type="unresolved-connector" severity="warning" connector="{@id}">Connector {@id} touches no
          box.</ft:issue>
      </xsl:when>
      <xsl:otherwise>
        <ft:issue type="unresolved-connector" severity="warning" connector="{@id}">Connector {@id} cannot be
          classified: {string-join(ft:end ! ft:describe-end(.), '; ')}.</ft:issue>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>The content of a part of the drawing.</xd:desc>
    <xd:param name="path">Path of the part inside the archive, e.g. visio/pages/page1.xml.</xd:param>
    <xd:return>The root element of the part, or nothing.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Obsah části kresby.</xd:desc>
    <xd:param name="path">Cesta k části v archivu, např. visio/pages/page1.xml.</xd:param>
    <xd:return>Kořenový element části, nebo nic.</xd:return>
  </xd:doc>
  <xsl:function name="ft:part" as="element()?">
    <xsl:param name="path" as="xs:string?" />
    <xsl:sequence select="$vsdx/ft:part[@path = $path]/*" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The target of a relationship of a part in the given folder (the relationships are in
      <xd:i>_rels/&lt;file&gt;.rels</xd:i> of that folder; pages.xml and masters.xml are the only parts used).</xd:desc>
    <xd:param name="folder">Folder of the part, with a trailing slash: visio/pages/ or visio/masters/.</xd:param>
    <xd:param name="id">Relationship id (<xd:i>r:id</xd:i>).</xd:param>
    <xd:return>Path of the target part, or nothing.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Cíl vztahu části v dané složce (vztahy jsou v <xd:i>_rels/&lt;soubor&gt;.rels</xd:i> té složky;
      používají se jen části pages.xml a masters.xml).</xd:desc>
    <xd:param name="folder">Složka části se závěrečným lomítkem: visio/pages/ nebo visio/masters/.</xd:param>
    <xd:param name="id">Id vztahu (<xd:i>r:id</xd:i>).</xd:param>
    <xd:return>Cesta k cílové části, nebo nic.</xd:return>
  </xd:doc>
  <xsl:function name="ft:rel-target" as="xs:string?">
    <xsl:param name="folder" as="xs:string" />
    <xsl:param name="id" as="xs:string?" />
    <xsl:variable name="file" as="xs:string" select="tokenize($folder, '/')[.][last()] || '.xml'" />
    <xsl:variable name="target" as="xs:string?"
      select="ft:part($folder || '_rels/' || $file || '.rels')/pr:Relationship[@Id = $id]/@Target" />
    <xsl:sequence select="$target ! (if (starts-with(., '/')) then substring(., 2) else $folder || .)" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The numeric value of a cell of a shape, inherited from its master shape when the shape lacks it.</xd:desc>
    <xd:param name="shape">The shape.</xd:param>
    <xd:param name="name">Name of the cell (<xd:i>@N</xd:i>), e.g. PinX.</xd:param>
    <xd:return>The value, or nothing when neither the shape nor its master has a numeric value.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Číselná hodnota buňky tvaru, zděděná z tvaru předlohy, když ji tvar nemá.</xd:desc>
    <xd:param name="shape">Tvar.</xd:param>
    <xd:param name="name">Název buňky (<xd:i>@N</xd:i>), např. PinX.</xd:param>
    <xd:return>Hodnota, nebo nic, když číselnou hodnotu nemá tvar ani jeho předloha.</xd:return>
  </xd:doc>
  <xsl:function name="ft:cell" as="xs:double?">
    <xsl:param name="shape" as="element(v:Shape)" />
    <xsl:param name="name" as="xs:string" />
    <xsl:variable name="values" as="attribute()*"
      select="$shape/v:Cell[@N = $name]/@V, $shape/@Master ! $masters(string(.))/v:Cell[@N = $name]/@V" />
    <xsl:sequence select="$values[. castable as xs:double][1] ! xs:double(.)" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The lines of the text of a shape, whitespace normalized, empty lines dropped.</xd:desc>
    <xd:param name="shape">The shape.</xd:param>
    <xd:return>The lines.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Řádky textu tvaru s normalizovanými mezerami, bez prázdných řádků.</xd:desc>
    <xd:param name="shape">Tvar.</xd:param>
    <xd:return>Řádky.</xd:return>
  </xd:doc>
  <xsl:function name="ft:lines" as="xs:string*">
    <xsl:param name="shape" as="element(v:Shape)" />
    <xsl:sequence select="tokenize(string($shape/v:Text), '[&#xA;&#xD;&#x2028;&#x2029;]') ! normalize-space()[.]" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>One end of a connector: its coordinates and the person it touches, if any. An end glued in Visio
      touches the box it is glued to; a free end touches the nearest box within
      <xd:i>$snap-tolerance</xd:i>.</xd:desc>
    <xd:param name="connector">The connector shape.</xd:param>
    <xd:param name="which">Begin or End.</xd:param>
    <xd:return><xd:i>ft:end</xd:i> with @which, @x, @y, @method (glued, snapped, free) and, when it touches a box,
      @person and @edge (top, bottom, left, right).</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jeden konec spojnice: jeho souřadnice a osoba, které se dotýká, pokud nějaká. Konec připojený ve
      Visiu se dotýká rámečku, ke kterému je připojený; volný konec nejbližšího rámečku do
      <xd:i>$snap-tolerance</xd:i>.</xd:desc>
    <xd:param name="connector">Tvar spojnice.</xd:param>
    <xd:param name="which">Begin nebo End.</xd:param>
    <xd:return><xd:i>ft:end</xd:i> s @which, @x, @y, @method (glued, snapped, free) a, když se dotýká rámečku,
      s @person a @edge (top, bottom, left, right).</xd:return>
  </xd:doc>
  <xsl:function name="ft:end" as="element(ft:end)">
    <xsl:param name="connector" as="element(v:Shape)" />
    <xsl:param name="which" as="xs:string" />
    <xsl:variable name="x" as="xs:double" select="(ft:cell($connector, $which || 'X'), 0)[1]" />
    <xsl:variable name="y" as="xs:double" select="(ft:cell($connector, $which || 'Y'), 0)[1]" />
    <xsl:variable name="glued" as="element(ft:person)?"
      select="$persons[@shape = $page/v:Connects/v:Connect[@FromSheet = $connector/@ID][@FromCell = $which || 'X']/@ToSheet][1]" />
    <xsl:variable name="nearest" as="element(ft:person)?"
      select="if ($glued) then () else sort($persons, (), function($p) { ft:nearest-edge($p, $x, $y)?distance })[1]" />
    <xsl:variable name="snapped" as="element(ft:person)?"
      select="$nearest[ft:nearest-edge(., $x, $y)?distance le $snap-tolerance]" />
    <xsl:variable name="person" as="element(ft:person)?" select="($glued, $snapped)[1]" />
    <ft:end which="{$which}" x="{ft:round($x)}" y="{ft:round($y)}"
      method="{if ($glued) then 'glued' else if ($snapped) then 'snapped' else 'free'}">
      <xsl:if test="$person">
        <xsl:attribute name="person" select="$person/@id" />
        <xsl:attribute name="edge" select="ft:nearest-edge($person, $x, $y)?edge" />
      </xsl:if>
    </ft:end>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The edge of a box nearest to a point.</xd:desc>
    <xd:param name="person">The person with its box (@left, @right, @top, @bottom).</xd:param>
    <xd:param name="x">x of the point.</xd:param>
    <xd:param name="y">y of the point.</xd:param>
    <xd:return>A map with <xd:i>edge</xd:i> (top, bottom, left, right) and <xd:i>distance</xd:i>.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Hrana rámečku nejbližší bodu.</xd:desc>
    <xd:param name="person">Osoba s rámečkem (@left, @right, @top, @bottom).</xd:param>
    <xd:param name="x">x bodu.</xd:param>
    <xd:param name="y">y bodu.</xd:param>
    <xd:return>Mapa s <xd:i>edge</xd:i> (top, bottom, left, right) a <xd:i>distance</xd:i>.</xd:return>
  </xd:doc>
  <xsl:function name="ft:nearest-edge" as="map(xs:string, item())">
    <xsl:param name="person" as="element(ft:person)" />
    <xsl:param name="x" as="xs:double" />
    <xsl:param name="y" as="xs:double" />
    <xsl:variable name="left" as="xs:double" select="xs:double($person/@left)" />
    <xsl:variable name="right" as="xs:double" select="xs:double($person/@right)" />
    <xsl:variable name="top" as="xs:double" select="xs:double($person/@top)" />
    <xsl:variable name="bottom" as="xs:double" select="xs:double($person/@bottom)" />
    <!-- distance outside the box along each axis (0 inside its span) -->
    <xsl:variable name="dx" as="xs:double" select="max(($left - $x, 0, $x - $right))" />
    <xsl:variable name="dy" as="xs:double" select="max(($bottom - $y, 0, $y - $top))" />
    <xsl:variable name="edges" as="map(xs:string, item())*" select="
      map{ 'edge' : 'top', 'distance' : math:sqrt($dx * $dx + ($y - $top) * ($y - $top)) },
      map{ 'edge' : 'bottom', 'distance' : math:sqrt($dx * $dx + ($y - $bottom) * ($y - $bottom)) },
      map{ 'edge' : 'left', 'distance' : math:sqrt(($x - $left) * ($x - $left) + $dy * $dy) },
      map{ 'edge' : 'right', 'distance' : math:sqrt(($x - $right) * ($x - $right) + $dy * $dy) }" />
    <xsl:sequence select="sort($edges, (), function($e) { $e?distance })[1]" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Whether a connector is a marriage: both ends on the bottom edge or a side of two different boxes
      whose vertical spans overlap (each widened by <xd:i>$row-tolerance</xd:i>; heights inherited from the master
      may differ from the drawn ones) (in the tables the marriage line is an arc
      from the bottom centre of one spouse to the bottom centre of the other).</xd:desc>
    <xd:param name="connector">The connector with its ends.</xd:param>
    <xd:return>true for a marriage.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zda je spojnice manželstvím: oba konce na spodní hraně nebo boku dvou různých rámečků, jejichž
      svislé rozsahy se překrývají (každý rozšířený o <xd:i>$row-tolerance</xd:i>; výšky zděděné z předlohy se
      mohou od nakreslených lišit) (v tabulích je manželská čára oblouk ze středu
      spodní hrany jednoho manžela do středu spodní hrany druhého).</xd:desc>
    <xd:param name="connector">Spojnice s konci.</xd:param>
    <xd:return>true pro manželství.</xd:return>
  </xd:doc>
  <xsl:function name="ft:is-union" as="xs:boolean">
    <xsl:param name="connector" as="element(ft:connector)" />
    <xsl:variable name="ends" as="element(ft:end)*" select="$connector/ft:end[@edge = ('bottom', 'left', 'right')]" />
    <xsl:variable name="boxes" as="element(ft:person)*" select="for $e in $ends return $persons[@id = $e/@person]" />
    <xsl:sequence select="count($ends) = 2 and count($boxes) = 2 and $boxes[1]/@id ne $boxes[2]/@id
      and xs:double($boxes[1]/@bottom) - $row-tolerance le xs:double($boxes[2]/@top)
      and xs:double($boxes[2]/@bottom) - $row-tolerance le xs:double($boxes[1]/@top)" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>How the ends of a connector were attached: glued if both are glued in Visio, otherwise snapped.</xd:desc>
    <xd:param name="ends">The attached ends.</xd:param>
    <xd:return>glued or snapped.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jak byly konce spojnice připojeny: glued, když jsou oba připojené ve Visiu, jinak snapped.</xd:desc>
    <xd:param name="ends">Připojené konce.</xd:param>
    <xd:return>glued nebo snapped.</xd:return>
  </xd:doc>
  <xsl:function name="ft:method" as="xs:string">
    <xsl:param name="ends" as="element(ft:end)*" />
    <xsl:sequence select="if ($ends[@person][@method = 'snapped']) then 'snapped' else 'glued'" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The person meant by an element of the relations file: by @shape (the Visio shape id) if given,
      otherwise by @name, which must match the whole text of exactly one box or its first line (whitespace and
      no-break spaces normalized).</xd:desc>
    <xd:param name="ref">ft:child, ft:parent or ft:person with @name and/or @shape.</xd:param>
    <xd:return>The id of the person.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Osoba, kterou míní element souboru vazeb: podle @shape (čísla tvaru ve Visiu), je-li uvedeno, jinak
      podle @name, které musí odpovídat celému textu právě jednoho rámečku nebo jeho prvnímu řádku (mezery a pevné
      mezery normalizované).</xd:desc>
    <xd:param name="ref">ft:child, ft:parent nebo ft:person s @name a/nebo @shape.</xd:param>
    <xd:return>Id osoby.</xd:return>
  </xd:doc>
  <xsl:function name="ft:resolve" as="xs:string">
    <xsl:param name="ref" as="element()" />
    <xsl:variable name="name" as="xs:string" select="ft:normalize($ref/@name)" />
    <xsl:variable name="candidates" as="element(ft:person)*"
      select="$persons[$name = (ft:normalize(string-join(ft:line, ' ')), ft:normalize(ft:line[1]))]" />
    <xsl:variable name="by-shape" as="element(ft:person)?" select="$persons[@shape = $ref/@shape]" />
    <xsl:choose>
      <xsl:when test="$ref/@shape and empty($by-shape)">
        <xsl:sequence select="error(xs:QName('ft:unknown-shape'),
          'Relations: no box with shape id ' || $ref/@shape || ' (' || ($ref/@name, '')[1] || ').')" />
      </xsl:when>
      <xsl:when test="$ref/@shape and $ref/@name and not($by-shape intersect $candidates)">
        <xsl:sequence select="error(xs:QName('ft:shape-name-mismatch'),
          'Relations: shape ' || $ref/@shape || ' is ' || ft:describe($by-shape/@id) || ', not &quot;' || $ref/@name || '&quot;.')" />
      </xsl:when>
      <xsl:when test="$by-shape">
        <xsl:sequence select="string($by-shape/@id)" />
      </xsl:when>
      <xsl:when test="not($ref/@name)">
        <xsl:sequence select="error(xs:QName('ft:missing-name'), 'Relations: ' || name($ref) || ' needs @name or @shape.')" />
      </xsl:when>
      <xsl:when test="empty($candidates)">
        <xsl:sequence select="error(xs:QName('ft:unknown-person'), 'Relations: no box with the text &quot;' || $ref/@name || '&quot;.')" />
      </xsl:when>
      <xsl:when test="count($candidates) gt 1">
        <xsl:sequence select="error(xs:QName('ft:ambiguous-person'),
          'Relations: &quot;' || $ref/@name || '&quot; matches several boxes, add @shape: ' || ft:describe-all($candidates/@id) || '.')" />
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="string($candidates/@id)" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>A text normalized for comparison: no-break spaces as spaces, whitespace collapsed.</xd:desc>
    <xd:param name="text">The text.</xd:param>
    <xd:return>The normalized text.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Text normalizovaný pro porovnání: pevné mezery jako mezery, sloučené bílé znaky.</xd:desc>
    <xd:param name="text">Text.</xd:param>
    <xd:return>Normalizovaný text.</xd:return>
  </xd:doc>
  <xsl:function name="ft:normalize" as="xs:string">
    <xsl:param name="text" as="xs:string?" />
    <xsl:sequence select="normalize-space(translate(string($text), '&#xA0;', ' '))" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Breadth-first walk over <xd:i>$level-edges</xd:i>.</xd:desc>
    <xd:param name="queue">Ids of the persons still to visit.</xd:param>
    <xd:param name="levels">Levels assigned so far (relative to the start).</xd:param>
    <xd:return>Levels of all persons reached.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Průchod do šířky po <xd:i>$level-edges</xd:i>.</xd:desc>
    <xd:param name="queue">Id osob, které je ještě třeba navštívit.</xd:param>
    <xd:param name="levels">Dosud přidělené úrovně (relativně k začátku).</xd:param>
    <xd:return>Úrovně všech dosažených osob.</xd:return>
  </xd:doc>
  <xsl:function name="ft:walk" as="map(xs:string, xs:integer)">
    <xsl:param name="queue" as="xs:string*" />
    <xsl:param name="levels" as="map(xs:string, xs:integer)" />
    <xsl:choose>
      <xsl:when test="empty($queue)">
        <xsl:sequence select="$levels" />
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="from" as="xs:string" select="head($queue)" />
        <xsl:variable name="new" as="map(xs:string, xs:integer)" select="map:merge(
          for $e in $level-edges[@from = $from][not(map:contains($levels, string(@to)))]
          return map:entry(string($e/@to), $levels($from) + xs:integer($e/@delta)),
          map{ 'duplicates' : 'use-first' })" />
        <xsl:sequence select="ft:walk((tail($queue), sort(map:keys($new))), map:merge(($levels, $new)))" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Issues for relations whose levels contradict each other (e.g. a person who would have to be on two
      generations).</xd:desc>
    <xd:param name="levels">The levels of the persons.</xd:param>
    <xd:return>ft:issue elements.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Problémy pro vazby, jejichž úrovně si odporují (např. osoba, která by musela být ve dvou
      generacích).</xd:desc>
    <xd:param name="levels">Úrovně osob.</xd:param>
    <xd:return>Elementy ft:issue.</xd:return>
  </xd:doc>
  <xsl:function name="ft:conflict-issues" as="element(ft:issue)*">
    <xsl:param name="levels" as="map(xs:string, xs:integer)" />
    <xsl:for-each select="$level-edges[xs:integer(@delta) gt 0 or (@delta = '0' and string(@from) lt string(@to))]
      [$levels(string(@to)) ne $levels(string(@from)) + xs:integer(@delta)]">
      <ft:issue type="generation-conflict" severity="warning" persons="{@from} {@to}">{ft:describe(@from)} (generation
        {$levels(string(@from))}) and {ft:describe(@to)} (generation {$levels(string(@to))}) should be
        {if (@delta = '0') then 'on one generation (spouses)' else 'one generation apart (parent and child)'}.</ft:issue>
    </xsl:for-each>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Issues for persons not linked to the rest of the tree: one per component except the largest one.</xd:desc>
    <xd:param name="components">The component number of each person.</xd:param>
    <xd:return>ft:issue elements.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Problémy pro osoby nepropojené se zbytkem stromu: jeden pro každou komponentu kromě největší.</xd:desc>
    <xd:param name="components">Číslo komponenty každé osoby.</xd:param>
    <xd:return>Elementy ft:issue.</xd:return>
  </xd:doc>
  <xsl:function name="ft:component-issues" as="element(ft:issue)*">
    <xsl:param name="components" as="map(xs:string, xs:integer)" />
    <xsl:variable name="groups" as="element(ft:group)*">
      <xsl:for-each-group select="$persons" group-by="$components(@id)">
        <xsl:sort select="count(current-group())" order="descending" />
        <xsl:sort select="current-grouping-key()" />
        <ft:group component="{current-grouping-key()}" persons="{current-group()/@id}" />
      </xsl:for-each-group>
    </xsl:variable>
    <xsl:for-each select="tail($groups)">
      <xsl:variable name="ids" as="xs:string*" select="tokenize(@persons)" />
      <ft:issue type="unlinked-component" severity="warning" component="{@component}" persons="{@persons}">
        {if (count($ids) = 1) then 'A person is' else count($ids) || ' persons are'} not linked to the rest of the
        tree: {ft:describe-all($ids)}.</ft:issue>
    </xsl:for-each>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Issues of the links to the edition: links without the div of the edition, boxes without a link in a
      linked table, two boxes linked to one persName, and, when the edition text is given, links to ids or
      paragraphs not present in the div (the ids of the edition are positional and change with its text).</xd:desc>
    <xd:return>ft:issue elements.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Problémy odkazů do edice: odkazy bez oddílu edice, rámečky bez odkazu v propojené tabuli, dva rámečky
      s odkazem na jeden persName a, je-li dán text edice, odkazy na id nebo odstavce, které v oddílu nejsou (id
      edice jsou poziční a mění se s jejím textem).</xd:desc>
    <xd:return>Elementy ft:issue.</xd:return>
  </xd:doc>
  <xsl:function name="ft:edition-issues" as="element(ft:issue)*">
    <xsl:variable name="links" as="element(ft:link)*" select="$relations/ft:link" />
    <xsl:variable name="div" as="element(tei:div)?" select="$edition-text/tei:div[@xml:id = $edition-div][1]" />
    <xsl:variable name="paragraphs" as="xs:integer" select="count($div/(tei:p | tei:head))" />
    <xsl:if test="exists($links) and empty($edition-div)">
      <ft:issue type="missing-edition-div" severity="warning">The relations link boxes to the edition but give no
        div (ft:edition/@div).</ft:issue>
    </xsl:if>
    <xsl:if test="exists($edition-div)">
      <xsl:variable name="unlinked" as="xs:string*" select="$persons/@id[not(map:contains($edition-links, .))]" />
      <xsl:if test="exists($unlinked)">
        <ft:issue type="unlinked-edition" severity="warning" persons="{$unlinked}">Not linked to the edition
          ({$edition-div}): {ft:describe-all($unlinked)}.</ft:issue>
      </xsl:if>
      <xsl:for-each-group select="$links[@corresp]" group-by="string(@corresp)">
        <xsl:if test="count(current-group()) gt 1">
          <ft:issue type="duplicate-edition-id" severity="warning" corresp="{current-grouping-key()}">Several boxes
            are linked to {current-grouping-key()}: {ft:describe-all(current-group() ! ft:resolve(.))}.</ft:issue>
        </xsl:if>
      </xsl:for-each-group>
    </xsl:if>
    <xsl:if test="exists($edition-div) and exists($edition-text)">
      <xsl:choose>
        <xsl:when test="empty($div)">
          <ft:issue type="unknown-edition-div" severity="warning">The edition has no div {$edition-div}; the links
            are not checked.</ft:issue>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$links[@corresp][not(@corresp = $div//tei:persName/@xml:id)]">
            <ft:issue type="unknown-edition-id" severity="warning" corresp="{@corresp}">{ft:describe(ft:resolve(.))}
              is linked to {@corresp}, which is not a persName of {$edition-div} in the edition.</ft:issue>
          </xsl:for-each>
          <xsl:for-each select="$links[@paragraph][not(@paragraph castable as xs:integer
              and xs:integer(@paragraph) = 1 to $paragraphs)]">
            <ft:issue type="unknown-edition-paragraph" severity="warning" paragraph="{@paragraph}">
              {ft:describe(ft:resolve(.))} is linked to paragraph {@paragraph}, but {$edition-div} has
              {$paragraphs}.</ft:issue>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>A person for messages: shape id and first line of the text.</xd:desc>
    <xd:param name="id">Id of the person.</xd:param>
    <xd:return>E.g. shape 141 "Ferdinand III."</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Osoba pro hlášení: číslo tvaru a první řádek textu.</xd:desc>
    <xd:param name="id">Id osoby.</xd:param>
    <xd:return>Např. shape 141 "Ferdinand III."</xd:return>
  </xd:doc>
  <xsl:function name="ft:describe" as="xs:string">
    <xsl:param name="id" as="xs:string?" />
    <xsl:variable name="person" as="element(ft:person)?" select="$persons[@id = $id]" />
    <xsl:sequence select="if ($person) then 'shape ' || $person/@shape || ' &quot;' || $person/ft:line[1] || '&quot;'
      else 'unknown person ' || $id" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Several persons for messages, joined by commas.</xd:desc>
    <xd:param name="ids">Ids of the persons (also as one space-separated string).</xd:param>
    <xd:return>The descriptions joined.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Několik osob pro hlášení, spojených čárkami.</xd:desc>
    <xd:param name="ids">Id osob (i jako jeden řetězec oddělený mezerami).</xd:param>
    <xd:return>Spojené popisy.</xd:return>
  </xd:doc>
  <xsl:function name="ft:describe-all" as="xs:string">
    <xsl:param name="ids" as="xs:string*" />
    <xsl:sequence select="string-join($ids ! tokenize(.) ! ft:describe(.), ', ')" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>An end of a connector for messages.</xd:desc>
    <xd:param name="end">The end.</xd:param>
    <xd:return>E.g. begin glued to the right edge of shape 1 "…".</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Konec spojnice pro hlášení.</xd:desc>
    <xd:param name="end">Konec.</xd:param>
    <xd:return>Např. begin glued to the right edge of shape 1 "…".</xd:return>
  </xd:doc>
  <xsl:function name="ft:describe-end" as="xs:string">
    <xsl:param name="end" as="element(ft:end)" />
    <xsl:sequence select="lower-case($end/@which) || ' '
      || (if ($end/@person) then $end/@method || ' to the ' || $end/@edge || ' edge of ' || ft:describe($end/@person)
          else 'free at (' || $end/@x || ', ' || $end/@y || ')')" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Distance of two points.</xd:desc>
    <xd:param name="x1">x of the first point.</xd:param>
    <xd:param name="y1">y of the first point.</xd:param>
    <xd:param name="x2">x of the second point.</xd:param>
    <xd:param name="y2">y of the second point.</xd:param>
    <xd:return>The distance.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Vzdálenost dvou bodů.</xd:desc>
    <xd:param name="x1">x prvního bodu.</xd:param>
    <xd:param name="y1">y prvního bodu.</xd:param>
    <xd:param name="x2">x druhého bodu.</xd:param>
    <xd:param name="y2">y druhého bodu.</xd:param>
    <xd:return>Vzdálenost.</xd:return>
  </xd:doc>
  <xsl:function name="ft:distance" as="xs:double">
    <xsl:param name="x1" as="xs:double" />
    <xsl:param name="y1" as="xs:double" />
    <xsl:param name="x2" as="xs:double" />
    <xsl:param name="y2" as="xs:double" />
    <xsl:sequence select="math:sqrt(($x1 - $x2) * ($x1 - $x2) + ($y1 - $y2) * ($y1 - $y2))" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>A coordinate rounded to 4 decimal places for output.</xd:desc>
    <xd:param name="value">The value.</xd:param>
    <xd:return>The rounded value.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Souřadnice zaokrouhlená na 4 desetinná místa pro výstup.</xd:desc>
    <xd:param name="value">Hodnota.</xd:param>
    <xd:return>Zaokrouhlená hodnota.</xd:return>
  </xd:doc>
  <xsl:function name="ft:round" as="xs:decimal?">
    <xsl:param name="value" as="xs:double?" />
    <xsl:sequence select="$value ! round-half-to-even(xs:decimal(.), 4)" />
  </xsl:function>

</xsl:stylesheet>
