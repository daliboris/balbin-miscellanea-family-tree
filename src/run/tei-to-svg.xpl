<?xml version="1.0" encoding="UTF-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:bft="https://www.daliboris.cz/ns/xproc/family-tree"
  version="3.0">

  <p:documentation>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Draws the TEI documents of the family trees of a folder
      (made by <code>vsdx-to-tei.xpl</code>, possibly corrected by hand) as standalone SVG files, one per table
      (<code>bft:tei-directory-to-svg</code>). The font, the sizes and the gaps (in SVG user units, px) are options
      with their defaults here, to be tuned by experience with the output in the app; the other XSLT parameters
      of <code>xslt/tei-to-svg.xsl</code> (<code>margin</code>, <code>arrows</code>) can be given in the map
      <code>parameters</code> (the options win). Relative paths are relative to this file. The result is a
      summary of the drawings and of the failed checks of the TEI.</p>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Nakreslí dokumenty TEI rodokmenů ve složce (z
      <code>vsdx-to-tei.xpl</code>, případně ručně opravené) jako samostatné soubory SVG, jeden pro každou tabuli
      (<code>bft:tei-directory-to-svg</code>). Písmo, rozměry a mezery (v jednotkách SVG, px) jsou volby s
      výchozími hodnotami zde, laděné podle zkušenosti s výstupem v aplikaci; ostatní parametry XSLT
      <code>xslt/tei-to-svg.xsl</code> (<code>margin</code>, <code>arrows</code>) lze zadat v mapě
      <code>parameters</code> (volby mají přednost). Relativní cesty jsou relativní k tomuto souboru. Výsledkem
      je přehled kreseb a neúspěšných kontrol TEI.</p>
  </p:documentation>

  <p:import href="../xproc/family-tree-xpc-lib.xpl" />

  <!-- encoding: the Calabash wrappers default to windows-1250 (-Dfile.encoding=COMPAT) -->
  <p:output port="result" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />

  <p:option name="tei-directory" as="xs:string" select="'../../../local/family-tree/output/tei'" />
  <p:option name="svg-directory" as="xs:string" select="'../../../local/family-tree/output/svg'" />
  <p:option name="include-filter" as="xs:string" select="'\.xml$'" />
  <p:option name="font-family" as="xs:string"
    select="'system-ui, ''Segoe UI'', Roboto, ''Helvetica Neue'', Arial, sans-serif'" />
  <p:option name="font-size" as="xs:double" select="14" />
  <p:option name="char-width" as="xs:double" select="0.52" />
  <p:option name="line-height" as="xs:double" select="1.25" />
  <p:option name="padding" as="xs:double" select="8" />
  <p:option name="box-min-width" as="xs:double" select="120" />
  <p:option name="box-max-width" as="xs:double" select="220" />
  <p:option name="box-gap" as="xs:double" select="24" />
  <p:option name="spouse-gap" as="xs:double" select="32" />
  <p:option name="level-gap" as="xs:double" select="44" />
  <p:option name="children-under" as="xs:string" select="'parent'" values="('parent', 'marriage')" />
  <p:option name="parameters" as="map(xs:QName, item()*)" select="map{}" />

  <bft:tei-directory-to-svg base-uri="{static-base-uri()}" tei-directory="{$tei-directory}"
    svg-directory="{$svg-directory}" include-filter="{$include-filter}">
    <p:with-option name="parameters" select="map:merge(($parameters, map{
        xs:QName('font-family') : $font-family,
        xs:QName('font-size') : $font-size,
        xs:QName('char-width') : $char-width,
        xs:QName('line-height') : $line-height,
        xs:QName('padding') : $padding,
        xs:QName('box-min-width') : $box-min-width,
        xs:QName('box-max-width') : $box-max-width,
        xs:QName('box-gap') : $box-gap,
        xs:QName('spouse-gap') : $spouse-gap,
        xs:QName('level-gap') : $level-gap,
        xs:QName('children-under') : $children-under}), map{'duplicates' : 'use-last'})" />
  </bft:tei-directory-to-svg>

</p:declare-step>
