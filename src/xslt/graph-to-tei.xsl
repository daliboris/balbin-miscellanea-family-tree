<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:ft="https://www.daliboris.cz/ns/family-tree"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all"
  expand-text="yes">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>
      <xd:p>Turns a family tree graph (<xd:i>ft:graph</xd:i>, made by <xd:i>vsdx-to-graph.xsl</xd:i>) into a
        standalone TEI document of one table: the persons by generation (nested <xd:i>listPerson
        type="generation"</xd:i>, numbered from 1 = the oldest, persons ordered from left to right as in the
        drawing) and their relations (<xd:i>listRelation</xd:i>: <xd:i>relation name="spouse"</xd:i> with
        <xd:i>@mutual</xd:i>, <xd:i>relation name="parent"</xd:i> with the parents in <xd:i>@active</xd:i> and
        the child in <xd:i>@passive</xd:i>).</xd:p>
      <xd:p>The whole text of a box goes into <xd:i>persName</xd:i>, its lines separated by <xd:i>lb</xd:i>
        (splitting it into the name and the description is a later stage). A collective item (text matching
        <xd:i>$group-pattern</xd:i>) is a <xd:i>personGrp</xd:i>. Identifiers: <xd:i>{table}-p{shape}</xd:i>,
        e.g. <xd:i>t3-p141</xd:i> for the Visio shape 141 of Tabule III.</xd:p>
    </xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>
      <xd:p>Převede graf rodokmenu (<xd:i>ft:graph</xd:i> z <xd:i>vsdx-to-graph.xsl</xd:i>) na samostatný
        dokument TEI jedné tabule: osoby podle generací (vnořené <xd:i>listPerson type="generation"</xd:i>,
        číslované od 1 = nejstarší, osoby seřazené zleva doprava jako v kresbě) a jejich vazby
        (<xd:i>listRelation</xd:i>: <xd:i>relation name="spouse"</xd:i> s <xd:i>@mutual</xd:i>,
        <xd:i>relation name="parent"</xd:i> s rodiči v <xd:i>@active</xd:i> a dítětem v
        <xd:i>@passive</xd:i>).</xd:p>
      <xd:p>Celý text rámečku jde do <xd:i>persName</xd:i>, řádky oddělené <xd:i>lb</xd:i> (rozdělení na jméno
        a popis je pozdější etapa). Hromadná položka (text odpovídající <xd:i>$group-pattern</xd:i>) je
        <xd:i>personGrp</xd:i>. Identifikátory: <xd:i>{tabule}-p{tvar}</xd:i>, např. <xd:i>t3-p141</xd:i> pro
        tvar 141 z Visia v Tabuli III.</xd:p>
    </xd:desc>
  </xd:doc>

  <xsl:output method="xml" indent="yes" />

  <xd:doc xml:lang="en">
    <xd:desc>Identifier of the table, the prefix of all identifiers. Empty: <xd:i>t</xd:i> and the number of
      the table taken from the name of the source (<xd:i>Tabule II</xd:i> → <xd:i>t2</xd:i>), or the name itself
      if it has no number.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátor tabule, předpona všech identifikátorů. Prázdný: <xd:i>t</xd:i> a číslo tabule
      z názvu zdroje (<xd:i>Tabule II</xd:i> → <xd:i>t2</xd:i>), nebo sám název, pokud číslo nemá.</xd:desc>
  </xd:doc>
  <xsl:param name="table-id" as="xs:string?" select="()" />

  <xd:doc xml:lang="en">
    <xd:desc>Regular expression (case ignored) of the text of a collective item (<xd:i>personGrp</xd:i>), e.g.
      "Královské potomstvo Francie".</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Regulární výraz (bez ohledu na velikost písmen) textu hromadné položky (<xd:i>personGrp</xd:i>),
      např. „Královské potomstvo Francie“.</xd:desc>
  </xd:doc>
  <xsl:param name="group-pattern" as="xs:string" select="'potomstvo'" />

  <xd:doc xml:lang="en">
    <xd:desc>Prefix of the identifiers in a table linked to the edition (see <xd:i>ft:id</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Předpona identifikátorů v tabuli propojené s edicí (viz <xd:i>ft:id</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:param name="id-prefix" as="xs:string" select="'ft'" />

  <xd:doc xml:lang="en">
    <xd:desc>The graph.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Graf.</xd:desc>
  </xd:doc>
  <xsl:variable name="graph" as="element(ft:graph)" select="/ft:graph" />

  <xd:doc xml:lang="en">
    <xd:desc>Name of the source drawing without the extension (<xd:i>M2_1_Tabule_II_02</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Název zdrojové kresby bez přípony (<xd:i>M2_1_Tabule_II_02</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:variable name="name" as="xs:string" select="replace(string($graph/@source), '\.vsdx$', '', 'i')" />

  <xd:doc xml:lang="en">
    <xd:desc>The Roman number of the table in the name of the source (<xd:i>Tabule_II</xd:i> or <xd:i>Tabule
      II</xd:i>), if any.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Římské číslo tabule v názvu zdroje (<xd:i>Tabule_II</xd:i> nebo <xd:i>Tabule II</xd:i>), pokud
      tam je.</xd:desc>
  </xd:doc>
  <xsl:variable name="table-number" as="xs:string?"
    select="analyze-string($name, 'Tabule[ _]+([IVXLC]+)([^A-Za-z]|$)')/*:match[1]/*:group[@nr = 1]/string()" />

  <xd:doc xml:lang="en">
    <xd:desc>The prefix of the identifiers (see <xd:i>$table-id</xd:i>).</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Předpona identifikátorů (viz <xd:i>$table-id</xd:i>).</xd:desc>
  </xd:doc>
  <xsl:variable name="prefix" as="xs:string" select="
      ($table-id[normalize-space()],
      $table-number ! ('t' || ft:roman(.)),
      replace($name, '[^\p{L}\p{N}_.-]', '-') ! (if (matches(., '^[\p{L}_]')) then . else 't-' || .))[1]" />

  <xd:doc xml:lang="en">
    <xd:desc>The div of the edition text with this table in the form used by the ids of the edition
      (<xd:i>div.03.00</xd:i> → <xd:i>div-03.00</xd:i>); empty if the table is not linked to the edition.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Oddíl textu edice s touto tabulí v podobě, jakou používají id edice (<xd:i>div.03.00</xd:i> →
      <xd:i>div-03.00</xd:i>); prázdné, pokud tabule není propojena s edicí.</xd:desc>
  </xd:doc>
  <xsl:variable name="edition-div" as="xs:string?"
    select="$graph/@edition-div[normalize-space()] ! replace(., '^div\.', 'div-')" />

  <xd:doc xml:lang="en">
    <xd:desc>The persons in the order of the document: by generation, then from left to right.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Osoby v pořadí dokumentu: podle generace, pak zleva doprava.</xd:desc>
  </xd:doc>
  <xsl:variable name="persons" as="element(ft:person)*">
    <xsl:perform-sort select="$graph/ft:persons/ft:person">
      <xsl:sort select="xs:integer(@generation)" />
      <xsl:sort select="xs:double(@left)" />
    </xsl:perform-sort>
  </xsl:variable>

  <xd:doc xml:lang="en">
    <xd:desc>Position of each person (by its graph id) in <xd:i>$persons</xd:i>, for ordering the
      relations.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Pozice každé osoby (podle id v grafu) v <xd:i>$persons</xd:i>, pro řazení vazeb.</xd:desc>
  </xd:doc>
  <xsl:variable name="order" as="map(xs:string, xs:integer)"
    select="map:merge(for $i in 1 to count($persons) return map{string($persons[$i]/@id) : $i})" />

  <xd:doc xml:lang="en">
    <xd:desc>Builds the TEI document.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Sestaví dokument TEI.</xd:desc>
  </xd:doc>
  <xsl:template match="/ft:graph">
    <xsl:variable name="title" as="xs:string" select="($table-number ! ('Tabule ' || .), $name)[1]" />
    <TEI xml:id="{if (exists($edition-div)) then $id-prefix || '.' || $edition-div else $prefix}">
      <teiHeader>
        <fileDesc>
          <titleStmt>
            <title>{$title}</title>
          </titleStmt>
          <publicationStmt>
            <p>Part of the digital edition of Bohuslav Balbín, Miscellanea historica Regni Bohemiae.</p>
          </publicationStmt>
          <sourceDesc>
            <p>Converted from the Microsoft Visio drawing <ref target="{encode-for-uri($graph/@source)}"
              >{$graph/@source}</ref> (balbin-miscellanea-family-tree).</p>
          </sourceDesc>
        </fileDesc>
        <encodingDesc>
          <p>The persons are listed by generation (<gi>listPerson</gi> with <att>type</att>="generation",
            <att>n</att> = 1 for the oldest), from left to right as in the drawing. A child is one generation
            below its parents, spouses are in one generation.</p>
          <xsl:choose>
            <xsl:when test="exists($edition-div)">
              <p>The table is part of the edition text (<att>xml:id</att>="{$graph/@edition-div}"). A person
                refers by <att>corresp</att> to its name in the text and its identifier is that of the name with
                the prefix "{$id-prefix}."; an item without a name in the text has the identifier of the paragraph
                ("{$id-prefix}.{$edition-div}.p-NN"), an item missing in the text that of the Visio shape
                ("{$id-prefix}.{$edition-div}.v-N").</p>
            </xsl:when>
            <xsl:otherwise>
              <p>The identifiers contain the id of the Visio shape.</p>
            </xsl:otherwise>
          </xsl:choose>
        </encodingDesc>
      </teiHeader>
      <text xml:lang="cs">
        <body>
          <listPerson type="family-tree">
            <xsl:for-each-group select="$persons" group-adjacent="xs:integer(@generation)">
              <listPerson type="generation" n="{current-grouping-key() + 1}">
                <xsl:apply-templates select="current-group()" />
              </listPerson>
            </xsl:for-each-group>
            <xsl:if test="exists($graph/(ft:unions/ft:union, ft:descents/ft:descent))">
              <listRelation>
                <xsl:apply-templates select="$graph/ft:unions/ft:union">
                  <xsl:sort select="min(tokenize(@partners) ! $order(.))" />
                </xsl:apply-templates>
                <xsl:apply-templates select="$graph/ft:descents/ft:descent">
                  <xsl:sort select="$order(@child)" />
                </xsl:apply-templates>
              </listRelation>
            </xsl:if>
          </listPerson>
        </body>
      </text>
    </TEI>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A box of the drawing: a person, or a group of persons for a collective item.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rámeček kresby: osoba, nebo skupina osob u hromadné položky.</xd:desc>
  </xd:doc>
  <xsl:template match="ft:person">
    <xsl:element name="{if (matches(string-join(ft:line, ' '), $group-pattern, 'i')) then 'personGrp' else 'person'}">
      <xsl:attribute name="xml:id" select="ft:id(@id)" />
      <xsl:if test="@corresp">
        <xsl:attribute name="corresp" select="'#' || @corresp" />
      </xsl:if>
      <persName>
        <xsl:for-each select="ft:line">
          <xsl:if test="position() gt 1">
            <lb />
          </xsl:if>
          <xsl:value-of select="." />
        </xsl:for-each>
      </persName>
    </xsl:element>
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A marriage; the partners from left to right.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Manželství; partneři zleva doprava.</xd:desc>
  </xd:doc>
  <xsl:template match="ft:union">
    <relation name="spouse" mutual="{ft:pointers(@partners)}" />
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>A descent: the parents (from left to right) are active, the child passive.</xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Původ: rodiče (zleva doprava) jsou aktivní, dítě pasivní.</xd:desc>
  </xd:doc>
  <xsl:template match="ft:descent">
    <relation name="parent" active="{ft:pointers(@parents)}" passive="{ft:pointers(@child)}" />
  </xsl:template>

  <xd:doc xml:lang="en">
    <xd:desc>The TEI identifier of a person of the graph. In a table linked to the edition (graph with
      @edition-div) it is made from the edition, so that it is unique in the edition and close to the mention in
      the text: <xd:i>$id-prefix</xd:i> and the id of the persName (@corresp,
      <xd:i>ft.per.div-03.00.p-02.01</xd:i>), for an item without persName the paragraph
      (@paragraph, <xd:i>ft.div-03.00.p-29</xd:i>), for a box not in the edition the Visio shape
      (<xd:i>ft.div-03.02.v-151</xd:i>). Otherwise the table and the shape (<xd:i>t3-p141</xd:i>).</xd:desc>
    <xd:param name="id">The id in the graph (<xd:i>s141</xd:i>).</xd:param>
    <xd:return>The identifier.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Identifikátor osoby grafu v TEI. V tabuli propojené s edicí (graf s @edition-div) se tvoří z edice,
      aby byl v edici jedinečný a blízký zmínce v textu: <xd:i>$id-prefix</xd:i> a id elementu persName
      (@corresp, <xd:i>ft.per.div-03.00.p-02.01</xd:i>), u položky bez persName odstavec (@paragraph,
      <xd:i>ft.div-03.00.p-29</xd:i>), u rámečku, který v edici není, tvar z Visia
      (<xd:i>ft.div-03.02.v-151</xd:i>). Jinak tabule a tvar (<xd:i>t3-p141</xd:i>).</xd:desc>
    <xd:param name="id">Id v grafu (<xd:i>s141</xd:i>).</xd:param>
    <xd:return>Identifikátor.</xd:return>
  </xd:doc>
  <xsl:function name="ft:id" as="xs:string">
    <xsl:param name="id" as="xs:string" />
    <xsl:variable name="person" as="element(ft:person)?" select="$graph/ft:persons/ft:person[@id = $id]" />
    <xsl:variable name="shape" as="xs:string" select="string(($person/@shape, $id)[1])" />
    <xsl:sequence select="
        if (empty($edition-div)) then $prefix || '-p' || $shape
        else if ($person/@corresp) then $id-prefix || '.' || $person/@corresp
        else if ($person/@paragraph castable as xs:integer)
          then $id-prefix || '.' || $edition-div || '.p-' || format-integer(xs:integer($person/@paragraph), '00')
        else $id-prefix || '.' || $edition-div || '.v-' || $shape" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Pointers to persons of the graph, ordered as in the document.</xd:desc>
    <xd:param name="ids">The ids in the graph, separated by spaces.</xd:param>
    <xd:return>The pointers (<xd:i>#t3-p141 #t3-p142</xd:i>).</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Odkazy na osoby grafu v pořadí dokumentu.</xd:desc>
    <xd:param name="ids">Id v grafu oddělená mezerami.</xd:param>
    <xd:return>Odkazy (<xd:i>#t3-p141 #t3-p142</xd:i>).</xd:return>
  </xd:doc>
  <xsl:function name="ft:pointers" as="xs:string">
    <xsl:param name="ids" as="xs:string" />
    <xsl:sequence select="string-join(sort(tokenize($ids), (), function ($id) { $order($id) }) ! ('#' || ft:id(.)), ' ')" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The value of a Roman number.</xd:desc>
    <xd:param name="roman">The number (I, V, X, L, C), upper case.</xd:param>
    <xd:return>Its value.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Hodnota římského čísla.</xd:desc>
    <xd:param name="roman">Číslo (I, V, X, L, C), velkými písmeny.</xd:param>
    <xd:return>Jeho hodnota.</xd:return>
  </xd:doc>
  <xsl:function name="ft:roman" as="xs:integer">
    <xsl:param name="roman" as="xs:string" />
    <xsl:variable name="values" as="xs:integer*"
      select="string-to-codepoints($roman) ! map{73 : 1, 86 : 5, 88 : 10, 76 : 50, 67 : 100}(.)" />
    <!-- a digit smaller than the next one is subtracted (IV = 4) -->
    <xsl:sequence select="sum(for $i in 1 to count($values)
        return if ($values[$i] lt ($values[$i + 1], 0)[1]) then -$values[$i] else $values[$i])" />
  </xsl:function>

</xsl:stylesheet>
