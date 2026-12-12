<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ft="https://www.daliboris.cz/ns/family-tree"
  xmlns:test="https://www.daliboris.cz/ns/family-tree/test"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>Helpers of vsdx-to-graph.xspec.</xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>Pomocné funkce pro vsdx-to-graph.xspec.</xd:desc>
  </xd:doc>

  <xd:doc xml:lang="en">
    <xd:desc>The minimal drawing (data/mini.vsdx.xml) with relations added, as bft:vsdx-to-graph does.</xd:desc>
    <xd:param name="relations">Content of ft:relations (none: the drawing without relations).</xd:param>
    <xd:return>The document to transform.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Minimální kresba (data/mini.vsdx.xml) s přidanými vazbami, jako to dělá bft:vsdx-to-graph.</xd:desc>
    <xd:param name="relations">Obsah ft:relations (nic: kresba bez vazeb).</xd:param>
    <xd:return>Dokument k transformaci.</xd:return>
  </xd:doc>
  <xsl:function name="test:vsdx" as="document-node()">
    <xsl:param name="relations" as="element()*" />
    <xsl:variable name="base" as="element(ft:vsdx)" select="doc('data/mini.vsdx.xml')/ft:vsdx" />
    <xsl:document>
      <ft:vsdx>
        <xsl:sequence select="$base/@*, $base/*" />
        <xsl:if test="exists($relations)">
          <ft:relations source="mini.vsdx">
            <xsl:sequence select="$relations" />
          </ft:relations>
        </xsl:if>
      </ft:vsdx>
    </xsl:document>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>The minimal drawing with relations and the edition text, as bft:vsdx-to-graph makes it when it gets
      the edition: the given divs in ft:edition-text.</xd:desc>
    <xd:param name="relations">Content of ft:relations (none: no relations).</xd:param>
    <xd:param name="edition">The divs of the edition (none: no ft:edition-text, the edition was not given).</xd:param>
    <xd:return>The document to transform.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Minimální kresba s vazbami a textem edice, jak ji vytvoří bft:vsdx-to-graph, když dostane edici:
      dané oddíly ve ft:edition-text.</xd:desc>
    <xd:param name="relations">Obsah ft:relations (nic: bez vazeb).</xd:param>
    <xd:param name="edition">Oddíly edice (nic: bez ft:edition-text, edice nebyla zadána).</xd:param>
    <xd:return>Dokument k transformaci.</xd:return>
  </xd:doc>
  <xsl:function name="test:vsdx" as="document-node()">
    <xsl:param name="relations" as="element()*" />
    <xsl:param name="edition" as="element()*" />
    <xsl:document>
      <ft:vsdx>
        <xsl:sequence select="test:vsdx($relations)/ft:vsdx/(@*, *)" />
        <xsl:if test="exists($edition)">
          <ft:edition-text>
            <xsl:sequence select="$edition" />
          </ft:edition-text>
        </xsl:if>
      </ft:vsdx>
    </xsl:document>
  </xsl:function>

</xsl:stylesheet>
