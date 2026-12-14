<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:svg="http://www.w3.org/2000/svg"
  xmlns:test="https://www.daliboris.cz/ns/family-tree/test"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>Helpers of tei-to-svg.xspec: the boxes of a drawing as maps.</xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>Pomocné funkce pro tei-to-svg.xspec: rámečky kresby jako mapy.</xd:desc>
  </xd:doc>

  <xd:doc xml:lang="en">
    <xd:desc>The boxes of a drawing in document order (by generation, from left to right).</xd:desc>
    <xd:param name="svg">The drawing (a node of it).</xd:param>
    <xd:return>A map per box: <xd:i>id</xd:i>, <xd:i>level</xd:i>, <xd:i>x</xd:i>, <xd:i>y</xd:i>, <xd:i>w</xd:i>,
      <xd:i>h</xd:i>, <xd:i>right</xd:i>, <xd:i>bottom</xd:i>, <xd:i>cx</xd:i>, <xd:i>cy</xd:i>.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Rámečky kresby v pořadí dokumentu (podle generací, zleva doprava).</xd:desc>
    <xd:param name="svg">Kresba (některý její uzel).</xd:param>
    <xd:return>Mapa pro každý rámeček: <xd:i>id</xd:i>, <xd:i>level</xd:i>, <xd:i>x</xd:i>, <xd:i>y</xd:i>,
      <xd:i>w</xd:i>, <xd:i>h</xd:i>, <xd:i>right</xd:i>, <xd:i>bottom</xd:i>, <xd:i>cx</xd:i>,
      <xd:i>cy</xd:i>.</xd:return>
  </xd:doc>
  <xsl:function name="test:boxes" as="map(*)*">
    <xsl:param name="svg" as="node()" />
    <xsl:for-each select="root($svg)//svg:g[svg:rect]">
      <xsl:variable name="x" as="xs:double" select="xs:double(svg:rect/@x)" />
      <xsl:variable name="y" as="xs:double" select="xs:double(svg:rect/@y)" />
      <xsl:variable name="w" as="xs:double" select="xs:double(svg:rect/@width)" />
      <xsl:variable name="h" as="xs:double" select="xs:double(svg:rect/@height)" />
      <xsl:sequence select="map{'id' : string(@id), 'level' : xs:integer(@data-generation), 'x' : $x, 'y' : $y,
          'w' : $w, 'h' : $h, 'right' : round($x + $w, 1), 'bottom' : round($y + $h, 1),
          'cx' : round($x + $w div 2, 1), 'cy' : round($y + $h div 2, 1)}" />
    </xsl:for-each>
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>One box of a drawing (see <xd:i>test:boxes</xd:i>).</xd:desc>
    <xd:param name="svg">The drawing (a node of it).</xd:param>
    <xd:param name="id">The id of the box (of the person).</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Jeden rámeček kresby (viz <xd:i>test:boxes</xd:i>).</xd:desc>
    <xd:param name="svg">Kresba (některý její uzel).</xd:param>
    <xd:param name="id">Id rámečku (osoby).</xd:param>
  </xd:doc>
  <xsl:function name="test:box" as="map(*)?">
    <xsl:param name="svg" as="node()" />
    <xsl:param name="id" as="xs:string" />
    <xsl:sequence select="test:boxes($svg)[?id = $id]" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc>Whether two coordinates are equal up to the rounding of the SVG (one decimal place, also of the
      derived values).</xd:desc>
    <xd:param name="a">A coordinate.</xd:param>
    <xd:param name="b">Another coordinate.</xd:param>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>Zda jsou dvě souřadnice shodné až na zaokrouhlení v SVG (na jedno desetinné místo, i u
      odvozených hodnot).</xd:desc>
    <xd:param name="a">Souřadnice.</xd:param>
    <xd:param name="b">Jiná souřadnice.</xd:param>
  </xd:doc>
  <xsl:function name="test:near" as="xs:boolean">
    <xsl:param name="a" as="xs:double" />
    <xsl:param name="b" as="xs:double" />
    <xsl:sequence select="abs($a - $b) le 0.2" />
  </xsl:function>

</xsl:stylesheet>
