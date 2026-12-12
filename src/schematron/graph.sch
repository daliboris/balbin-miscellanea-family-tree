<?xml version="1.0" encoding="UTF-8"?>
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt3">
  <sch:title>Consistency of the family tree graph (ft:graph)</sch:title>
  <!--
    EN: Invariants of the graph made by xslt/vsdx-to-graph.xsl. Problems of the drawing itself (unresolved
        connectors, unlinked persons, generation conflicts) are reported by the stylesheet as ft:issue; a failed
        assertion here means an error of the stylesheet or contradictory relations.
    CS: Invarianty grafu z xslt/vsdx-to-graph.xsl. Problémy samotné kresby (nevyřešené spojnice, nepropojené
        osoby, rozpory generací) hlásí stylesheet jako ft:issue; neúspěšná kontrola zde znamená chybu stylesheetu
        nebo protichůdné vazby.
  -->
  <sch:ns prefix="ft" uri="https://www.daliboris.cz/ns/family-tree" />
  <sch:ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema" />
  <sch:let name="ids" value="//ft:person/@id" />

  <sch:pattern id="persons">
    <sch:rule context="ft:person">
      <sch:assert test="count($ids[. = current()/@id]) = 1">Person id <sch:value-of select="@id" /> is not
        unique.</sch:assert>
      <sch:assert test="@generation castable as xs:integer">Person <sch:value-of select="@id" /> has no
        generation.</sch:assert>
      <sch:assert test="ft:line">Person <sch:value-of select="@id" /> has no text.</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="references">
    <sch:rule context="ft:union">
      <sch:let name="partners" value="tokenize(@partners)" />
      <sch:assert test="count($partners) ge 2">Union <sch:value-of select="@id" /> has fewer than two
        partners.</sch:assert>
      <sch:assert test="every $p in $partners satisfies $p = $ids">Union <sch:value-of select="@id" /> refers to
        an unknown person: <sch:value-of select="$partners[not(. = $ids)]" />.</sch:assert>
    </sch:rule>
    <sch:rule context="ft:descent">
      <sch:let name="parents" value="tokenize(@parents)" />
      <sch:assert test="@child = $ids">Descent refers to an unknown child <sch:value-of select="@child" />.</sch:assert>
      <sch:assert test="exists($parents) and (every $p in $parents satisfies $p = $ids)">Descent of
        <sch:value-of select="@child" /> refers to no or an unknown parent: <sch:value-of select="@parents" />.</sch:assert>
      <sch:assert test="not(@child = $parents)">Person <sch:value-of select="@child" /> is its own
        parent.</sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
