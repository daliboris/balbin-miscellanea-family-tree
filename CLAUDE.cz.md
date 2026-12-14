<!-- source-version: 2026-12-14T13:38:11 -->
# CLAUDE.md

Tento soubor poskytuje pokyny pro Claude Code (claude.ai/code) při práci s kódem v tomto repozitáři.

## O co jde

Konverze rodokmenů (genealogických tabulí, „Tabule I–III“) digitální edice Bohuslava Balbína, *Miscellanea
historica Regni Bohemiae*, z Microsoft Visio (`.vsdx`) do:

1. **TEI**, jeden samostatný dokument pro každou tabuli: osoby po generacích (`listPerson`) a jejich vztahy
   (`listRelation`); žádný `<tree>`;
2. **SVG** generované z tohoto TEI, samostatný soubor zobrazovaný v aplikaci edice v Jinks (TEI Publisher)
   (`../balbin-miscellanea-web-app`, data v `../balbin-miscellanea-web-data`).

**Dohodnutý návrh je v `docs/design.md`** (pipeline, čtení VSDX, soubory `.relations.xml` doplňující vazby, které
Visio nechává nevyřešené, kódování TEI, rozvržení SVG, etapy, rozhodnutí s daty): před implementací si ho
přečtěte. Etapy 1 (VSDX → graf), 2 (graf → TEI) a 3 (TEI → SVG) jsou hotové, rámečky jsou propojené s textem
edice (oddíl „Odkazy do textu edice“); napojení na Jinks (etapa 4) ještě nezačalo.

Tabule jsou součástí digitální edice spolu s odstavci, které je popisují (`miscellanea-decas-ii-liber-i-00-19`,
s. 11–13, `div.03.00`–`div.03.02`; uživatel, 2026-12-12): rámeček má vlastní `xml:id` tvořené podle schématu
edice (`ft.per.div-03.00.p-02.01`) a na jméno v textu odkazuje pomocí `@corresp`. Odkazy jsou v souborech vazeb.

Požadavky na SVG (od uživatele, 2026-12-12): **nemusí** vypadat identicky (1:1) jako kresba ve Visiu nebo její
export do PDF. Zachováno musí být: propojení mezi položkami (kdo je s kým spojen) a umístění položek na **stejné
úrovni**. Úroveň je generace spočítaná z vazeb (manželé na jedné úrovni, děti o úroveň níž); souřadnice z Visia
dávají jen pořadí v rámci úrovně. Rozvržení, velikosti a styl se počítají znovu; písmo a velikosti jsou volby,
které nastavuje uživatel pipeline.

## Uspořádání mimo repozitář

- `../local/family-tree/` (neverzováno) – `input/vsdx/*.vsdx` (zdroje ve Visiu, např.
  `M2_1_Tabule_I_02.vsdx`; `input/original/` uchovává originály s mezerami v názvech),
  `input/relations/<název>.relations.xml` (odkazy do edice; další vazby zatím nejsou potřeba), `pdf/` (PDF
  podoby tabulí, `…_upr.pdf` = upravené verze; vizuální předloha pro SVG),
  `output/graph/` (výsledky etapy 1), `output/tei/` (etapa 2). Výstupy patří sem, ne do repozitáře.
- `../local/family-tree/compare/` – ruční párování rámečků s odstavci edice (`visio-edition.align.txt`, zdroj
  odkazů) a dotazy vypisující rozdíly textů (`README.md`).
- `../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` – TEI edice, proti kterému se odkazy
  kontrolují (volba `edition`, skripty `-Edition`, `-NoEdition`).
- Sesterské repozitáře (samostatné projekty s vlastním `CLAUDE.md`): `../balbin-miscellanea-edition` (pipeliny
  DOCX → TEI, XProc/XSLT), `../balbin-miscellanea-print` (TEI → InDesign IDML, XProc/XSLT),
  `../balbin-miscellanea-web-app` a `-web-data` (aplikace TEI Publisher/Jinks,
  `https://balbin.nacr.cz/exist/apps/balbin`). `../balbin-miscellanea-edition.xpr` je společný projekt oXygenu.

## Spouštění

Vše je **XProc 3.x** a nástroje, které spouští (XSLT 3.0, XQuery 3.1, Schematron); žádné jiné jazyky ani
převodníky (žádný Python, žádný export z Visia/LibreOffice). MorganaXProc-IIIse 1.9 i XML Calabash 3.1.0 fungují
a dávají shodné výsledky; po změnách ověřte oba. Před psaním nebo spouštěním pipeline načtěte skilly
`xproc-conventions` a `xml-conventions`, před psaním spouštěcích skriptů `script-conventions`.

```powershell
src/scripts/vsdx-to-graph.ps1                                   # všechny tabule, Morgana
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
src/scripts/vsdx-to-tei.ps1                                     # grafy a TEI všech tabulí
src/scripts/tei-to-svg.ps1                                      # SVG všech tabulí z TEI
src/scripts/tei-to-svg.ps1 -FontSize 16 -CharWidth 0.5 -IncludeFilter 'Tabule_II_'
Morgana src/run/vsdx-to-graph.xpl "-option:parameters=?map{xs:QName('union-distance'):0.4}"
xmlcalabash src/run/vsdx-to-tei.xpl "include-filter=Tabule_II_"
```

- Relativní cesty ve volbách jsou relativní k `src/run/`; výchozí hodnoty míří do `../local/family-tree/`.
- Výsledek na standardním výstupu: `ft:summary` s jedním `ft:table` pro každý soubor (počty, varování `ft:issue`,
  neúspěšné kontroly Schematronu; z `vsdx-to-tei.xpl` také `ft:tei` s neúspěšnými kontrolami TEI). Ukládá se:
  `<název>.graph.xml`, `<název>.svrl.xml`; s `debug-path` také `<název>.vsdx.xml` (části načtené z archivu);
  `vsdx-to-tei.xpl` navíc `<název>.xml` (TEI) a `<název>.svrl.xml` do `tei-directory`. `tei-to-svg.xpl` čte
  TEI z `tei-directory` a ukládá `<název>.svg` do `svg-directory`; jeho přehled má jeden `ft:svg` na tabuli
  (rozměry, rámečky, úrovně, neúspěšné kontroly TEI).
- Parametry XSLT (tolerance v palcích) přes mapovou volbu `parameters`: `snap-tolerance` (0.1),
  `row-tolerance` (0.2), `union-distance` (0.6); pro TEI `group-pattern` (`potomstvo`, text `personGrp`),
  `table-id` (odvozené z názvu souboru) a `id-prefix` (`ft`, id propojené tabule); skripty je mají jako
  `-SnapTolerance`, `-GroupPattern` atd. Znak `|` v hodnotě rozbije `Morgana.bat` (viz `docs/gotchas.md`).
- Rozvržení SVG (`tei-to-svg.xsl`) určují volby `tei-to-svg.xpl` s výchozími hodnotami tamtéž (rozhodnutí
  uživatele): `font-family`, `font-size` (14), `char-width` (0.52), `line-height`, `padding`, `box-min-width`,
  `box-max-width`, `box-gap`, `spouse-gap`, `level-gap`, `children-under` (`parent` | `marriage`); `margin`
  a `arrows` jen přes `parameters`. Skripty: `-FontFamily`, `-FontSize`, …, `-NoArrows`.

## Testy

XSpec (spouštět ze `src/tests/`, zpráva jde do ignorované složky `src/tests/xspec/`):

```powershell
cd src/tests; xspec.bat -e vsdx-to-graph.xspec; xspec.bat -e graph-to-tei.xspec; xspec.bat -s -e tei.xspec
xspec.bat -e tei-to-svg.xspec
```

`vsdx-to-graph.xspec` spouští stylesheet nad ručně vytvořenou kresbou `src/tests/data/mini.vsdx.xml` (popsanou
v jejím komentáři) s `run-as="external"` (stylesheet čte vstup přes globální proměnné); vazby přidává pomocná
funkce `test:vsdx()` ve `vsdx-to-graph-helper.xsl`, předávané přes `x:variable`. Chyby se testují s
`catch="yes"`. `graph-to-tei.xspec` běží nad ručně vytvořeným grafem `data/mini.graph.xml`, `tei.xspec` testuje
Schematron `tei.sch` (`-s`, `run-as="external"` kvůli jeho globálním proměnným) nad `data/mini.tei.xml` a
vloženými neplatnými rodokmeny, podle id asercí. `tei-to-svg.xspec` kreslí `data/mini.tei.xml` a rodokmeny
zapsané přímo v testu a ověřuje vlastnosti rozvržení (úrovně, pořadí, mezery, centrování, čáry) přes pomocné
funkce `test:boxes()`, `test:box()` a `test:near()` v `tei-to-svg-helper.xsl`, ne přesné souřadnice. Skutečné
tabule se ověřují spuštěním pipeline: všechny tři musí mít nula problémů a nula neúspěšných kontrol; TEI bylo
ověřeno i proti `tei_all` (není součástí pipeline). SVG tabulí se kontroluje okem proti PDF (např. vykreslené
headless Edgem: `msedge --headless --screenshot=out.png --window-size=W,H file:///…/název.svg`).

## Architektura

Knihovna `src/xproc/family-tree-xpc-lib.xpl` (prefix `bft` = `https://www.daliboris.cz/ns/xproc/family-tree`),
vstupní pipeliny v `src/run/` jen volají krok:

1. `bft:read-vsdx` – `p:unarchive` souborů `visio/pages/*` a `visio/masters/*` (`.rels` vynuceně jako XML) do
   `ft:vsdx` s jedním `ft:part path="…"` pro každou část.
2. `bft:vsdx-to-graph` – vloží nepovinné `ft:relations` a oddíl edice (port `edition`, jako `ft:edition-text`)
   do `ft:vsdx`, spustí `src/xslt/vsdx-to-graph.xsl`, validuje pomocí `src/schematron/graph.sch` (invarianty:
   odkazy, generace; `assert-valid=false`, SVRL na portu `report`).
3. `bft:graph-to-tei` – spustí `src/xslt/graph-to-tei.xsl` (graf → TEI jedné tabule), validuje pomocí
   `src/schematron/tei.sch` (SVRL na portu `report`).
4. `bft:vsdx-directory-to-graph` – všechny `.vsdx` ve složce, vazby dohledané podle názvu, uloží výsledky,
   s nepovinnou `tei-directory` i TEI, vrátí přehled. `bft:vsdx-directory-to-tei` ho volá s `tei-directory`.
5. `bft:tei-to-svg` – validuje TEI pomocí `src/schematron/tei.sch` (SVRL na portu `report`) a spustí
   `src/xslt/tei-to-svg.xsl`; `bft:tei-directory-to-svg` to udělá pro všechny dokumenty TEI ve složce, uloží
   `<název>.svg` a vrátí přehled.

`vsdx-to-graph.xsl` (`ft` = `https://www.daliboris.cz/ns/family-tree`) pracuje v globálních proměnných v tomto
pořadí: `$page`/`$masters` (rozlišené přes rels) → `$persons` (rámečky s textem, geometrie s buňkami zděděnými
z předlohy přes `ft:cell`) → `$connectors` (každý konec: glued/snapped/free, nejbližší hrana rámečku) →
`$connector-unions` → `$connector-links` (potomci a problémy, režim `ft:classify`) → `$unions`/`$descents`
(sloučené s vazbami, `ft:resolve` páruje jména) → `$level-edges` → `$assignment` (generace a komponenty
průchodem do šířky `ft:walk`). Pravidla pro třídění spojnic a jejich důvody jsou v `docs/design.md` a
`docs/gotchas.md`; slovník grafu je vidět v `src/tests/vsdx-to-graph.xspec`.
`graph-to-tei.xsl` řadí osoby podle generace a levé hrany, seskupí je do `listPerson type="generation"` a
manželství a původ převede na `relation`; kódování TEI popisuje `docs/design.md` (oddíl TEI).
`tei-to-svg.xsl` také pracuje v globálních proměnných: `$items`/`$boxes` (řádky textu zalomené podle odhadnuté
šířky `ft:text-width`, šířky rámečků) → `$levels`, `$level-heights`, `$level-tops` → `$heads`/`$units` (osoba
s manželi, kteří se do rodu přiženili nebo přivdali, `ft:head`) → `$child-relation`, `$unit-children`,
`$roots` → `$layout` (rekurzivní `ft:layout` podstromu každé jednotky s jeho obrysem po úrovních, sourozence
skládá `ft:place`); šablony pak nakreslí manželství, rodiny (kmen, sběrnici, potomstvo) a rámečky. Rozvržení
a jeho omezení popisuje `docs/design.md` (oddíl SVG).

## Konvence (společné se sesterskými repozitáři)

- Kód v `src/`. Soubory `local.*` a `CLAUDE.local*.md` se nedostanou do veřejného repozitáře (`.gitignore`);
  co nemá být veřejné (lokální konfigurace, poznámky, testy na lokálních datech), patří tam.
- `.gitattributes`: `*.sh text eol=lf`, `*.ps1`/`*.cmd`/`*.bat text eol=crlf`.
- `docs/changes.md` (požadavek, co, proč, datum) a `docs/gotchas.md` (úskalí, která nejsou vidět z kódu), každý
  s českým protějškem `.cz.md` s `<!-- source-version: … -->`; totéž pro tento soubor (`CLAUDE.cz.md`) a
  `docs/design.md`.
- Zprávy commitů: anglicky, štítek ze seznamu eXist-db (`[feature]`, `[bugfix]`, `[doc]`, `[refactor]`,
  `[test]`, …), souhrn v rozkazovacím způsobu, tělo vysvětlující motivaci (jako v
  `../balbin-miscellanea-print`).
- Hlášení v grafu (`ft:issue`) jsou anglicky; dokumentace XSLT v `xd:doc` pro každý jazyk, XProc v
  `p:documentation` s anglickým a českým odstavcem.
- URI souborů se skládají jako `$folder-uri || encode-for-uri($name)`, nikdy přes `resolve-uri` (Morgana dekóduje
  `%20`; viz `docs/gotchas.md`).
