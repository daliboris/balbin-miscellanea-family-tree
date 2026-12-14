<?xml version="1.0" encoding="UTF-8"?>
<p:library xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:c="http://www.w3.org/ns/xproc-step"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
  xmlns:ft="https://www.daliboris.cz/ns/family-tree"
  xmlns:bft="https://www.daliboris.cz/ns/xproc/family-tree"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  version="3.0">

  <p:documentation>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Steps converting the Visio family trees of the
      Miscellanea (VSDX) into a family tree graph, into TEI and from TEI into SVG (see docs/design.md).</p>
    <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Kroky převádějící rodokmeny Miscellaneí z Visia (VSDX)
      na graf rodokmenu, do TEI a z TEI do SVG (viz docs/design.md).</p>
  </p:documentation>

  <p:declare-step type="bft:read-vsdx">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Reads the parts of a VSDX file needed for the
        conversion (pages, masters and their relationships) into one document: <code>ft:vsdx</code> with an
        <code>ft:part path="…"</code> per part.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Načte části souboru VSDX potřebné pro převod
        (stránky, předlohy a jejich vztahy) do jednoho dokumentu: <code>ft:vsdx</code> s
        <code>ft:part path="…"</code> pro každou část.</p>
    </p:documentation>
    <p:output port="result" />
    <p:option name="href" as="xs:string" required="true" />
    <p:option name="file-name" as="xs:string?" />
    <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

    <!-- p:urify or resolve-uri may decode %20 (Morgana 1.9); encode spaces again -->
    <p:variable name="uri" as="xs:anyURI" select="replace(p:urify($href, $base-uri), ' ', '%20')" />

    <p:load href="{$uri}" content-type="application/zip" />
    <p:unarchive include-filter="^visio/(pages|masters)/(_rels/)?[^/]+\.(xml|rels)$" relative-to="{$uri}/">
      <p:with-option name="override-content-types" select="[['\.rels$', 'application/xml']]" />
    </p:unarchive>
    <p:for-each>
      <p:variable name="path" as="xs:string" select="replace(string(base-uri(/)), '^.*\.vsdx/', '', 'i')" />
      <p:wrap match="/*" wrapper="ft:part" />
      <p:add-attribute match="/ft:part" attribute-name="path" attribute-value="{$path}" />
    </p:for-each>
    <p:wrap-sequence wrapper="ft:vsdx" />
    <p:add-attribute match="/ft:vsdx" attribute-name="href" attribute-value="{$uri}" />
    <p:add-attribute match="/ft:vsdx" attribute-name="name"
      attribute-value="{($file-name, tokenize($uri, '/')[last()])[1]}" />
  </p:declare-step>

  <p:declare-step type="bft:vsdx-to-graph" name="vsdx-to-graph">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Turns the parts of a drawing (from
        <code>bft:read-vsdx</code>) into a family tree graph (<code>ft:graph</code>, see
        <code>xslt/vsdx-to-graph.xsl</code>), completed by an optional relations file
        (<code>ft:relations</code>), and checks the graph with <code>schematron/graph.sch</code>. Port
        <code>report</code>: the SVRL report of the check. Port <code>edition</code>: the TEI of the edition
        (optional); the div named in <code>ft:edition/@div</code> of the relations is passed to the stylesheet to
        check the links of the boxes to the edition.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede části kresby (z <code>bft:read-vsdx</code>)
        na graf rodokmenu (<code>ft:graph</code>, viz <code>xslt/vsdx-to-graph.xsl</code>), doplněný nepovinným
        souborem vazeb (<code>ft:relations</code>), a graf zkontroluje pomocí
        <code>schematron/graph.sch</code>. Port <code>report</code>: zpráva SVRL z kontroly. Port
        <code>edition</code>: TEI edice (nepovinné); oddíl uvedený v <code>ft:edition/@div</code> ve vazbách se
        předá stylesheetu ke kontrole odkazů rámečků do edice.</p>
    </p:documentation>
    <p:input port="source" primary="true" />
    <p:input port="relations" sequence="true">
      <p:empty />
    </p:input>
    <p:input port="edition" sequence="true">
      <p:empty />
    </p:input>
    <p:output port="result" primary="true" pipe="result@validate" />
    <p:output port="report" pipe="report@validate" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />
    <p:option name="debug-path" as="xs:string?" select="()" />
    <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

    <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
    <p:variable name="debug-path-uri" as="xs:anyURI?"
      select="if ($debug) then p:urify($debug-path || '/', $base-uri) else ()" />
    <p:variable name="name" as="xs:string" select="replace(string(/ft:vsdx/@name), '\.vsdx$', '', 'i')" />

    <p:insert name="with-relations" match="/ft:vsdx" position="last-child">
      <p:with-input port="insertion" pipe="relations@vsdx-to-graph" />
    </p:insert>
    <!-- the div of the edition with this table, wrapped in ft:edition-text; only when the edition is given -->
    <!-- collection() in p:variable does not see the documents of a pipe (Morgana 1.9, Calabash 3.1): the div is
         read from ft:vsdx with the relations inserted, the presence of the edition by p:count -->
    <p:variable name="edition-div" as="xs:string" select="string((/ft:vsdx/ft:relations/ft:edition/@div)[1])" />
    <p:count name="edition-count">
      <p:with-input pipe="edition@vsdx-to-graph" />
    </p:count>
    <p:variable name="has-edition" as="xs:boolean" select="/c:result ne '0'" pipe="result@edition-count" />
    <!-- the branches read ft:vsdx explicitly: their default input would be the result of p:count -->
    <p:choose>
      <p:when test="$has-edition">
        <p:output port="result" />
        <p:insert match="/ft:vsdx" position="last-child">
          <p:with-input port="source" pipe="result@with-relations" />
          <p:with-input port="insertion">
            <p:inline exclude-inline-prefixes="#all"><ft:edition-text /></p:inline>
          </p:with-input>
        </p:insert>
        <p:insert match="/ft:vsdx/ft:edition-text" position="last-child">
          <p:with-input port="insertion" select="//tei:div[@xml:id = $edition-div]" pipe="edition@vsdx-to-graph" />
        </p:insert>
      </p:when>
      <p:otherwise>
        <p:output port="result" />
        <p:identity>
          <p:with-input pipe="result@with-relations" />
        </p:identity>
      </p:otherwise>
    </p:choose>
    <p:if test="$debug">
      <p:store href="{$debug-path-uri || encode-for-uri($name) || '.vsdx.xml'}"
        serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />
    </p:if>
    <p:xslt>
      <p:with-input port="stylesheet" href="../xslt/vsdx-to-graph.xsl" />
      <p:with-option name="parameters" select="($parameters, map{})[1]" />
    </p:xslt>
    <p:validate-with-schematron name="validate" assert-valid="false">
      <p:with-input port="schema" href="../schematron/graph.sch" />
    </p:validate-with-schematron>
  </p:declare-step>

  <p:declare-step type="bft:graph-to-tei" name="graph-to-tei">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Turns a family tree graph (<code>ft:graph</code>
        from <code>bft:vsdx-to-graph</code>) into a standalone TEI document of the table (see
        <code>xslt/graph-to-tei.xsl</code>) and checks it with <code>schematron/tei.sch</code>. Port
        <code>report</code>: the SVRL report of the check. The XSLT parameters <code>table-id</code> and
        <code>group-pattern</code> are taken from <code>parameters</code>.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede graf rodokmenu (<code>ft:graph</code> z
        <code>bft:vsdx-to-graph</code>) na samostatný dokument TEI tabule (viz <code>xslt/graph-to-tei.xsl</code>)
        a zkontroluje ho pomocí <code>schematron/tei.sch</code>. Port <code>report</code>: zpráva SVRL z kontroly.
        Parametry XSLT <code>table-id</code> a <code>group-pattern</code> se berou z
        <code>parameters</code>.</p>
    </p:documentation>
    <p:input port="source" primary="true" />
    <p:output port="result" primary="true" pipe="result@validate" />
    <p:output port="report" pipe="report@validate" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />

    <p:xslt>
      <p:with-input port="stylesheet" href="../xslt/graph-to-tei.xsl" />
      <p:with-option name="parameters" select="($parameters, map{})[1]" />
    </p:xslt>
    <p:validate-with-schematron name="validate" assert-valid="false">
      <p:with-input port="schema" href="../schematron/tei.sch" />
    </p:validate-with-schematron>
  </p:declare-step>

  <p:declare-step type="bft:vsdx-directory-to-graph">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Converts every VSDX file of a folder into a graph
        (<code>bft:read-vsdx</code>, <code>bft:vsdx-to-graph</code>). The relations of
        <code>&lt;name&gt;.vsdx</code> are read from <code>&lt;name&gt;.relations.xml</code> in
        <code>relations-directory</code> if it exists. Stores <code>&lt;name&gt;.graph.xml</code> and the
        SVRL report <code>&lt;name&gt;.svrl.xml</code> in <code>output-directory</code>. With
        <code>tei-directory</code> it also makes the TEI (<code>bft:graph-to-tei</code>) and stores
        <code>&lt;name&gt;.xml</code> and its SVRL report <code>&lt;name&gt;.svrl.xml</code> there. With
        <code>edition</code> (the TEI of the edition) the links of the boxes to the edition are checked. The
        result is a summary (<code>ft:summary</code>) with the issues and failed checks of each file.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede každý soubor VSDX ve složce na graf
        (<code>bft:read-vsdx</code>, <code>bft:vsdx-to-graph</code>). Vazby k <code>&lt;název&gt;.vsdx</code>
        načte ze souboru <code>&lt;název&gt;.relations.xml</code> ve složce <code>relations-directory</code>,
        pokud existuje. Do <code>output-directory</code> uloží <code>&lt;název&gt;.graph.xml</code> a zprávu SVRL
        <code>&lt;název&gt;.svrl.xml</code>. S <code>tei-directory</code> vytvoří i TEI
        (<code>bft:graph-to-tei</code>) a uloží tam <code>&lt;název&gt;.xml</code> a jeho zprávu SVRL
        <code>&lt;název&gt;.svrl.xml</code>. S <code>edition</code> (TEI edice) se kontrolují
        odkazy rámečků do edice. Výsledkem je přehled (<code>ft:summary</code>) s problémy a
        neúspěšnými kontrolami každého souboru.</p>
    </p:documentation>
    <p:output port="result" />
    <p:option name="input-directory" as="xs:string" required="true" />
    <p:option name="relations-directory" as="xs:string" required="true" />
    <p:option name="output-directory" as="xs:string" required="true" />
    <p:option name="tei-directory" as="xs:string?" />
    <p:option name="edition" as="xs:string?" />
    <p:option name="include-filter" as="xs:string" required="true" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />
    <p:option name="debug-path" as="xs:string?" select="()" />
    <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

    <!-- folder URIs end with a slash; file URIs are joined as strings, not by resolve-uri, which decodes %20 in
         Morgana 1.9 and then rejects the URI with a space (see docs/gotchas.md) -->
    <p:variable name="input-uri" as="xs:anyURI" select="p:urify($input-directory || '/', $base-uri)" />
    <p:variable name="relations-uri" as="xs:anyURI" select="p:urify($relations-directory || '/', $base-uri)" />
    <p:variable name="output-uri" as="xs:anyURI" select="p:urify($output-directory || '/', $base-uri)" />
    <p:variable name="tei" as="xs:boolean" select="$tei-directory || '' ne ''" />
    <p:variable name="tei-uri" as="xs:anyURI?"
      select="if ($tei) then p:urify($tei-directory || '/', $base-uri) else ()" />

    <!-- the edition TEI, read once for all tables -->
    <p:choose name="edition">
      <p:when test="$edition || '' ne ''">
        <p:output port="result" sequence="true" />
        <!-- spaces encoded again: p:urify decodes %20 in Morgana 1.9 (see docs/gotchas.md) -->
        <p:load href="{replace(p:urify($edition, $base-uri), ' ', '%20')}" />
      </p:when>
      <p:otherwise>
        <p:output port="result" sequence="true" />
        <p:identity>
          <p:with-input>
            <p:empty />
          </p:with-input>
        </p:identity>
      </p:otherwise>
    </p:choose>

    <!-- the folder of relations is optional -->
    <p:try name="relations-list">
      <p:output port="result" />
      <p:directory-list path="{$relations-uri}" include-filter="\.relations\.xml$" max-depth="1" />
      <p:catch>
        <p:output port="result" />
        <p:identity>
          <p:with-input>
            <p:inline><c:directory /></p:inline>
          </p:with-input>
        </p:identity>
      </p:catch>
    </p:try>

    <!-- the file names are filtered here, not by include-filter of p:directory-list: Morgana 1.9 matches that
         against the URI (a space is %20), Calabash 3.1.0 against the name -->
    <p:directory-list path="{$input-uri}" max-depth="1" />
    <p:for-each>
      <p:with-input select="//c:file[matches(@name, '\.vsdx$', 'i')][matches(@name, $include-filter)]" />
      <p:variable name="file-name" as="xs:string" select="string(/c:file/@name)" />
      <p:variable name="name" as="xs:string" select="replace($file-name, '\.vsdx$', '', 'i')" />
      <p:variable name="relations-name" as="xs:string" select="$name || '.relations.xml'" />
      <p:variable name="has-relations" as="xs:boolean"
        select="exists(//c:file[@name = $relations-name])" pipe="result@relations-list" />
      <p:variable name="graph-uri" as="xs:anyURI"
        select="$output-uri || encode-for-uri($name) || '.graph.xml'" />
      <p:variable name="svrl-uri" as="xs:anyURI"
        select="$output-uri || encode-for-uri($name) || '.svrl.xml'" />

      <p:choose name="relations">
        <p:when test="$has-relations">
          <p:output port="result" sequence="true" />
          <p:load href="{$relations-uri || encode-for-uri($relations-name)}" />
        </p:when>
        <p:otherwise>
          <p:output port="result" sequence="true" />
          <p:identity>
            <p:with-input>
              <p:empty />
            </p:with-input>
          </p:identity>
        </p:otherwise>
      </p:choose>

      <bft:read-vsdx href="{$input-uri || encode-for-uri($file-name)}" file-name="{$file-name}" />
      <bft:vsdx-to-graph name="graph" base-uri="{$base-uri}">
        <p:with-input port="relations" pipe="result@relations" />
        <p:with-input port="edition" pipe="result@edition" />
        <p:with-option name="parameters" select="$parameters" />
        <p:with-option name="debug-path" select="$debug-path" />
      </bft:vsdx-to-graph>
      <p:store href="{$graph-uri}" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />
      <p:store href="{$svrl-uri}" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}">
        <p:with-input pipe="report@graph" />
      </p:store>

      <!-- TEI: its summary (ft:tei with the failed checks) or nothing -->
      <p:choose name="tei">
        <p:when test="$tei">
          <p:output port="result" sequence="true" />
          <p:variable name="tei-file-uri" as="xs:anyURI" select="$tei-uri || encode-for-uri($name) || '.xml'" />
          <p:variable name="tei-svrl-uri" as="xs:anyURI"
            select="$tei-uri || encode-for-uri($name) || '.svrl.xml'" />
          <bft:graph-to-tei name="tei-document">
            <p:with-input pipe="result@graph" />
            <p:with-option name="parameters" select="$parameters" />
          </bft:graph-to-tei>
          <p:store href="{$tei-file-uri}" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}" />
          <p:store href="{$tei-svrl-uri}" serialization="map{'indent' : true(), 'encoding' : 'UTF-8'}">
            <p:with-input pipe="report@tei-document" />
          </p:store>
          <p:variable name="tei-svrl" select="." pipe="report@tei-document" />
          <p:identity>
            <p:with-input>
              <p:inline exclude-inline-prefixes="#all"><ft:tei href="{$tei-file-uri}"
                  failed-checks="{count($tei-svrl//svrl:failed-assert)}" /></p:inline>
            </p:with-input>
          </p:identity>
          <p:insert match="/ft:tei" position="last-child">
            <p:with-input port="insertion" select="//svrl:failed-assert" pipe="report@tei-document" />
          </p:insert>
        </p:when>
        <p:otherwise>
          <p:output port="result" sequence="true" />
          <p:identity>
            <p:with-input>
              <p:empty />
            </p:with-input>
          </p:identity>
        </p:otherwise>
      </p:choose>

      <!-- the issues are added by p:insert: Calabash 3.1.0 turns nodes from a text value template in p:inline
           into text -->
      <p:variable name="graph" select="." pipe="result@graph" />
      <p:variable name="svrl" select="." pipe="report@graph" />
      <p:identity>
        <p:with-input>
          <p:inline exclude-inline-prefixes="#all"><ft:table source="{$file-name}" graph="{$graph-uri}"
              relations="{if ($has-relations) then $relations-uri || encode-for-uri($relations-name) else ''}"
              persons="{count($graph//ft:person)}" unions="{count($graph//ft:union)}"
              descents="{count($graph//ft:descent)}" generations="{$graph/ft:graph/@generations}"
              components="{$graph/ft:graph/@components}"
              issues="{count($graph//ft:issue[@severity = 'warning'])}"
              failed-checks="{count($svrl//svrl:failed-assert)}" /></p:inline>
        </p:with-input>
      </p:identity>
      <p:insert match="/ft:table" position="last-child">
        <p:with-input port="insertion" select="//ft:issue[@severity = 'warning']" pipe="result@graph" />
      </p:insert>
      <p:insert match="/ft:table" position="last-child">
        <p:with-input port="insertion" select="//svrl:failed-assert" pipe="report@graph" />
      </p:insert>
      <p:insert match="/ft:table" position="last-child">
        <p:with-input port="insertion" pipe="result@tei" />
      </p:insert>
    </p:for-each>
    <p:wrap-sequence wrapper="ft:summary" />
  </p:declare-step>

  <p:declare-step type="bft:vsdx-directory-to-tei">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Converts every VSDX file of a folder into a graph
        and a TEI document (<code>bft:vsdx-directory-to-graph</code> with <code>tei-directory</code>): graphs
        and their reports go to <code>graph-directory</code>, TEI documents (<code>&lt;name&gt;.xml</code>) and
        their reports to <code>tei-directory</code>. The result is the summary.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Převede každý soubor VSDX ve složce na graf a
        dokument TEI (<code>bft:vsdx-directory-to-graph</code> s <code>tei-directory</code>): grafy a jejich
        zprávy jdou do <code>graph-directory</code>, dokumenty TEI (<code>&lt;název&gt;.xml</code>) a jejich
        zprávy do <code>tei-directory</code>. Výsledkem je přehled.</p>
    </p:documentation>
    <p:output port="result" />
    <p:option name="input-directory" as="xs:string" required="true" />
    <p:option name="relations-directory" as="xs:string" required="true" />
    <p:option name="graph-directory" as="xs:string" required="true" />
    <p:option name="tei-directory" as="xs:string" required="true" />
    <p:option name="include-filter" as="xs:string" required="true" />
    <p:option name="edition" as="xs:string?" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />
    <p:option name="debug-path" as="xs:string?" select="()" />
    <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

    <bft:vsdx-directory-to-graph base-uri="{$base-uri}" input-directory="{$input-directory}"
      relations-directory="{$relations-directory}" output-directory="{$graph-directory}"
      tei-directory="{$tei-directory}" include-filter="{$include-filter}">
      <p:with-option name="parameters" select="$parameters" />
      <p:with-option name="edition" select="$edition" />
      <p:with-option name="debug-path" select="$debug-path" />
    </bft:vsdx-directory-to-graph>
  </p:declare-step>

  <p:declare-step type="bft:tei-to-svg">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Checks the TEI document of a table (from
        <code>bft:graph-to-tei</code>, possibly corrected by hand) with <code>schematron/tei.sch</code> and draws
        it as a standalone SVG (see <code>xslt/tei-to-svg.xsl</code>). The SVG is made even if checks fail. Port
        <code>report</code>: the SVRL report of the check. The XSLT parameters (font, sizes, gaps) are taken from
        <code>parameters</code>.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Zkontroluje dokument TEI tabule (z
        <code>bft:graph-to-tei</code>, případně ručně opravený) pomocí <code>schematron/tei.sch</code> a nakreslí
        ho jako samostatné SVG (viz <code>xslt/tei-to-svg.xsl</code>). SVG vznikne i při neúspěšných kontrolách.
        Port <code>report</code>: zpráva SVRL z kontroly. Parametry XSLT (písmo, rozměry, mezery) se berou z
        <code>parameters</code>.</p>
    </p:documentation>
    <p:input port="source" primary="true" />
    <p:output port="result" primary="true" />
    <p:output port="report" pipe="report@validate" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />

    <p:validate-with-schematron name="validate" assert-valid="false">
      <p:with-input port="schema" href="../schematron/tei.sch" />
    </p:validate-with-schematron>
    <p:xslt>
      <p:with-input port="stylesheet" href="../xslt/tei-to-svg.xsl" />
      <p:with-option name="parameters" select="($parameters, map{})[1]" />
    </p:xslt>
  </p:declare-step>

  <p:declare-step type="bft:tei-directory-to-svg">
    <p:documentation>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="en">Draws every TEI document of a table in a folder
        (<code>&lt;name&gt;.xml</code>, the Schematron reports <code>&lt;name&gt;.svrl.xml</code> left out) as
        SVG (<code>bft:tei-to-svg</code>) and stores <code>&lt;name&gt;.svg</code> in
        <code>svg-directory</code>. The result is a summary (<code>ft:summary</code>) with one
        <code>ft:svg</code> per table: the size of the drawing, the number of boxes and levels and the failed
        checks of the TEI.</p>
      <p xmlns="http://www.w3.org/1999/xhtml" xml:lang="cs">Nakreslí každý dokument TEI tabule ve složce
        (<code>&lt;název&gt;.xml</code>, zprávy Schematronu <code>&lt;název&gt;.svrl.xml</code> vynechá) jako SVG
        (<code>bft:tei-to-svg</code>) a uloží <code>&lt;název&gt;.svg</code> do <code>svg-directory</code>.
        Výsledkem je přehled (<code>ft:summary</code>) s jedním <code>ft:svg</code> na tabuli: rozměry kresby,
        počet rámečků a úrovní a neúspěšné kontroly TEI.</p>
    </p:documentation>
    <p:output port="result" />
    <p:option name="tei-directory" as="xs:string" required="true" />
    <p:option name="svg-directory" as="xs:string" required="true" />
    <p:option name="include-filter" as="xs:string" required="true" />
    <p:option name="parameters" as="map(xs:QName, item()*)?" />
    <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

    <!-- file URIs joined as strings, not by resolve-uri (see bft:vsdx-directory-to-graph) -->
    <p:variable name="tei-uri" as="xs:anyURI" select="p:urify($tei-directory || '/', $base-uri)" />
    <p:variable name="svg-uri" as="xs:anyURI" select="p:urify($svg-directory || '/', $base-uri)" />

    <!-- the file names are filtered here, not by include-filter of p:directory-list (see
         bft:vsdx-directory-to-graph) -->
    <p:directory-list path="{$tei-uri}" max-depth="1" />
    <p:for-each>
      <p:with-input select="//c:file[matches(@name, '\.xml$', 'i')][not(matches(@name, '\.svrl\.xml$', 'i'))]
        [matches(@name, $include-filter)]" />
      <p:variable name="file-name" as="xs:string" select="string(/c:file/@name)" />
      <p:variable name="name" as="xs:string" select="replace($file-name, '\.xml$', '', 'i')" />
      <p:variable name="svg-file-uri" as="xs:anyURI" select="$svg-uri || encode-for-uri($name) || '.svg'" />

      <p:load href="{$tei-uri || encode-for-uri($file-name)}" />
      <bft:tei-to-svg name="svg">
        <p:with-option name="parameters" select="$parameters" />
      </bft:tei-to-svg>
      <!-- no indentation inside text: whitespace between the tspans would shift the centred lines -->
      <p:store href="{$svg-file-uri}" serialization="map{'indent' : true(), 'encoding' : 'UTF-8',
        'suppress-indentation' : QName('http://www.w3.org/2000/svg', 'text')}" />

      <p:variable name="svg" select="." pipe="result@svg" />
      <p:variable name="svrl" select="." pipe="report@svg" />
      <p:identity>
        <p:with-input>
          <p:inline exclude-inline-prefixes="#all"><ft:svg source="{$file-name}" svg="{$svg-file-uri}"
              width="{$svg/*/@width}" height="{$svg/*/@height}"
              boxes="{count($svg//*:g[@class = ('ft-person', 'ft-group')])}"
              levels="{count(distinct-values($svg//*:g/@data-generation))}"
              failed-checks="{count($svrl//svrl:failed-assert)}" /></p:inline>
        </p:with-input>
      </p:identity>
      <p:insert match="/ft:svg" position="last-child">
        <p:with-input port="insertion" select="//svrl:failed-assert" pipe="report@svg" />
      </p:insert>
    </p:for-each>
    <p:wrap-sequence wrapper="ft:summary" />
  </p:declare-step>

</p:library>
