<?xml version="1.0" encoding="UTF-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:bft="https://www.daliboris.cz/ns/xproc/family-tree"
  version="3.0">

  <p:documentation>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Converts the Visio family trees (VSDX) of a folder into
      family tree graphs (<code>bft:vsdx-directory-to-graph</code>). Relative paths are relative to this file.
      The result is a summary of the issues found.</p>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede rodokmeny z Visia (VSDX) ve složce na grafy
      rodokmenu (<code>bft:vsdx-directory-to-graph</code>). Relativní cesty jsou relativní k tomuto souboru.
      Výsledkem je přehled nalezených problémů.</p>
  </p:documentation>

  <p:import href="../xproc/family-tree-xpc-lib.xpl" />

  <!-- encoding: the Calabash wrappers default to windows-1250 (-Dfile.encoding=COMPAT) -->
  <p:output port="result" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />

  <p:option name="input-directory" as="xs:string" select="'../../../local/family-tree/input/vsdx'" />
  <p:option name="relations-directory" as="xs:string" select="'../../../local/family-tree/input/relations'" />
  <p:option name="output-directory" as="xs:string" select="'../../../local/family-tree/output/graph'" />
  <p:option name="include-filter" as="xs:string" select="'\.vsdx$'" />
  <p:option name="parameters" as="map(xs:QName, item()*)" select="map{}" />
  <p:option name="debug-path" as="xs:string?" select="()" />

  <bft:vsdx-directory-to-graph base-uri="{static-base-uri()}" input-directory="{$input-directory}"
    relations-directory="{$relations-directory}" output-directory="{$output-directory}"
    include-filter="{$include-filter}">
    <p:with-option name="parameters" select="$parameters" />
    <p:with-option name="debug-path" select="$debug-path" />
  </bft:vsdx-directory-to-graph>

</p:declare-step>
