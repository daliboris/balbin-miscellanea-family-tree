<?xml version="1.0" encoding="UTF-8"?>
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt3">
  <sch:title>Consistency of the TEI of a family tree</sch:title>
  <!--
    EN: Checks a TEI document made by xslt/graph-to-tei.xsl (or corrected by hand): the generations
        (listPerson type="generation", numbered 1, 2, …) agree with the relations (spouses in one generation,
        a child one generation below its parents), the pointers of the relations refer to persons of the table,
        every person takes part in a relation, a link to the edition text (@corresp) is one pointer used by
        one person only. The structure itself is checked by tei_all.
    CS: Kontroluje dokument TEI z xslt/graph-to-tei.xsl (nebo ručně opravený): generace (listPerson
        type="generation", číslované 1, 2, …) odpovídají vazbám (manželé v jedné generaci, dítě o generaci níž než
        rodiče), odkazy vazeb míří na osoby tabule, každá osoba je v nějaké vazbě, odkaz do textu edice
        (@corresp) je jeden ukazatel použitý jen jednou osobou. Samotnou strukturu kontroluje tei_all.
  -->
  <sch:ns prefix="tei" uri="http://www.tei-c.org/ns/1.0" />
  <sch:ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema" />
  <sch:ns prefix="map" uri="http://www.w3.org/2005/xpath-functions/map" />

  <sch:let name="tree" value="/tei:TEI/tei:text/tei:body/tei:listPerson[@type = 'family-tree']" />
  <sch:let name="items" value="$tree/tei:listPerson[@type = 'generation']/(tei:person | tei:personGrp)" />
  <sch:let name="ids" value="$items/@xml:id ! string()" />
  <!-- id of a person → its generation -->
  <sch:let name="generations"
    value="map:merge($items[@xml:id][../@n castable as xs:integer] ! map{string(@xml:id) : xs:integer(../@n)},
      map{'duplicates' : 'use-first'})" />
  <sch:let name="related" value="$tree/tei:listRelation/tei:relation/(@mutual, @active, @passive) ! tokenize(.)" />

  <sch:pattern id="tree">
    <sch:rule context="/tei:TEI">
      <sch:assert id="one-tree" test="count($tree) = 1">The document has <sch:value-of select="count($tree)" /> family trees
        (listPerson type="family-tree" in the body); expected one.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:listPerson[@type = 'generation']">
      <sch:let name="position" value="count(preceding-sibling::tei:listPerson[@type = 'generation']) + 1" />
      <sch:assert id="generation-number" test="@n = string($position)">Generation <sch:value-of select="@n" /> is listed as number
        <sch:value-of select="$position" />; generations are numbered 1, 2, … in order.</sch:assert>
      <sch:assert id="generation-empty" test="tei:person or tei:personGrp">Generation <sch:value-of select="@n" /> is
        empty.</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="persons">
    <sch:rule context="tei:listPerson[@type = 'generation']/tei:person | tei:listPerson[@type = 'generation']/tei:personGrp">
      <sch:assert id="person-id" test="@xml:id">A <sch:value-of select="local-name()" /> in generation
        <sch:value-of select="../@n" /> has no xml:id.</sch:assert>
      <sch:assert id="person-id-unique" test="count($ids[. = current()/@xml:id]) le 1">Identifier <sch:value-of select="@xml:id" />
        is not unique.</sch:assert>
      <sch:assert id="person-name" test="normalize-space(tei:persName)">Person <sch:value-of select="@xml:id" /> has no
        name.</sch:assert>
      <sch:assert id="person-related" test="count($items) lt 2 or ('#' || @xml:id) = $related">Person <sch:value-of select="@xml:id" />
        (<sch:value-of select="normalize-space(tei:persName)" />) takes part in no relation.</sch:assert>
      <sch:assert id="person-corresp" test="empty(@corresp) or matches(@corresp, '^#[^\s#]+$')">Person
        <sch:value-of select="@xml:id" /> refers to the edition by @corresp="<sch:value-of select="@corresp" />";
        expected one pointer to a persName of the edition text (#per.…).</sch:assert>
      <sch:assert id="person-corresp-unique" test="empty(@corresp) or count($items[@corresp = current()/@corresp]) = 1"
        >Several persons refer to the same persName of the edition: <sch:value-of select="@corresp" />.</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="relations">
    <sch:rule context="tei:relation/@mutual | tei:relation/@active | tei:relation/@passive">
      <sch:let name="unknown" value="tokenize(.)[not(starts-with(., '#') and substring(., 2) = $ids)]" />
      <sch:assert id="pointer-known" test="empty($unknown)">Relation <sch:value-of select="../@name" />, attribute
        <sch:value-of select="name()" />: <sch:value-of select="$unknown" /> refers to no person of the
        table.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:relation[@name = 'spouse']">
      <sch:let name="partners" value="tokenize(@mutual) ! substring(., 2)" />
      <sch:let name="levels" value="distinct-values($partners ! $generations(.))" />
      <sch:assert id="spouse-form" test="count($partners) ge 2 and empty(@active | @passive)">A spouse relation has at least two
        persons in @mutual and no @active or @passive: <sch:value-of select="@mutual" />.</sch:assert>
      <sch:assert id="spouse-generation" test="count($levels) le 1">Spouses <sch:value-of select="@mutual" /> are in different
        generations: <sch:value-of select="$levels" />.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:relation[@name = 'parent']">
      <sch:let name="parents" value="tokenize(@active) ! substring(., 2)" />
      <sch:let name="children" value="tokenize(@passive) ! substring(., 2)" />
      <sch:let name="parent-levels" value="distinct-values($parents ! $generations(.))" />
      <sch:let name="child-level" value="$children ! $generations(.)" />
      <sch:assert id="parent-form" test="exists($parents) and count($children) = 1 and empty(@mutual)">A parent relation has one or
        more parents in @active, one child in @passive and no @mutual.</sch:assert>
      <sch:assert id="parent-self" test="not($children = $parents)">Person <sch:value-of select="@passive" /> is its own
        parent.</sch:assert>
      <sch:assert id="parents-generation" test="count($parent-levels) le 1">Parents <sch:value-of select="@active" /> are in different
        generations: <sch:value-of select="$parent-levels" />.</sch:assert>
      <sch:assert id="child-generation" test="count($parent-levels) ne 1 or count($child-level) ne 1 or $child-level = $parent-levels + 1"
        >Child <sch:value-of select="@passive" /> is in generation <sch:value-of select="$child-level" />, its
        parents <sch:value-of select="@active" /> in <sch:value-of select="$parent-levels" />; a child is one
        generation below its parents.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:relation">
      <sch:assert id="relation-name" test="false()">Unknown relation <sch:value-of select="@name" />; expected spouse or
        parent.</sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
