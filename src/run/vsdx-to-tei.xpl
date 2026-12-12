<?xml version="1.0" encoding="UTF-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:bft="https://www.daliboris.cz/ns/xproc/family-tree"
  version="3.0">

  <p:documentation>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Converts the Visio family trees (VSDX) of a folder into
      family tree graphs and standalone TEI documents, one per table (<code>bft:vsdx-directory-to-tei</code>).
      The links of the boxes to the edition in the relations files are checked against the TEI of the edition
      (option <code>edition</code>; an empty value skips the check). Relative paths are relative to this file. The result is
      a summary of the issues found and of the failed checks of the graphs and of the TEI.</p>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede rodokmeny z Visia (VSDX) ve složce na grafy
      rodokmenu a samostatné dokumenty TEI, jeden pro každou tabuli (<code>bft:vsdx-directory-to-tei</code>).
      Odkazy rámečků do edice v souborech vazeb se kontrolují proti TEI edice (volba <code>edition</code>;
      prázdná hodnota kontrolu vynechá). Relativní cesty jsou relativní k tomuto souboru. Výsledkem je přehled
      nalezených problémů a neúspěšných kontrol grafů a TEI.</p>
  </p:documentation>

  <p:import href="../xproc/family-tree-xpc-lib.xpl" />

  <!-- encoding: the Calabash wrappers default to windows-1250 (-Dfile.encoding=COMPAT) -->
  <p:output port="result" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />

  <p:option name="input-directory" as="xs:string" select="'../../../local/family-tree/input/vsdx'" />
  <p:option name="relations-directory" as="xs:string" select="'../../../local/family-tree/input/relations'" />
  <p:option name="graph-directory" as="xs:string" select="'../../../local/family-tree/output/graph'" />
  <p:option name="tei-directory" as="xs:string" select="'../../../local/family-tree/output/tei'" />
  <p:option name="edition" as="xs:string?"
    select="'../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml'" />
  <p:option name="include-filter" as="xs:string" select="'\.vsdx$'" />
  <p:option name="parameters" as="map(xs:QName, item()*)" select="map{}" />
  <p:option name="debug-path" as="xs:string?" select="()" />

  <bft:vsdx-directory-to-tei base-uri="{static-base-uri()}" input-directory="{$input-directory}"
    relations-directory="{$relations-directory}" graph-directory="{$graph-directory}"
    tei-directory="{$tei-directory}" include-filter="{$include-filter}">
    <p:with-option name="parameters" select="$parameters" />
    <p:with-option name="edition" select="$edition" />
    <p:with-option name="debug-path" select="$debug-path" />
  </bft:vsdx-directory-to-tei>

</p:declare-step>
