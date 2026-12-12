<!-- source-version: 2026-12-12T17:21:30 -->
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
přečtěte. Etapa 1 (VSDX → graf) je hotová; TEI, SVG a napojení na Jinks ještě nezačaly.

Požadavky na SVG (od uživatele, 2026-12-12): **nemusí** vypadat identicky (1:1) jako kresba ve Visiu nebo její
export do PDF. Zachováno musí být: propojení mezi položkami (kdo je s kým spojen) a umístění položek na **stejné
úrovni**. Úroveň je generace spočítaná z vazeb (manželé na jedné úrovni, děti o úroveň níž); souřadnice z Visia
dávají jen pořadí v rámci úrovně. Rozvržení, velikosti a styl se počítají znovu; písmo a velikosti jsou volby,
které nastavuje uživatel pipeline.

## Uspořádání mimo repozitář

- `../local/family-tree/` (neverzováno) – `input/vsdx/*.vsdx` (zdroje ve Visiu, např.
  `M2_1_Tabule I_02.vsdx`; pozor na mezery), `input/relations/<název>.relations.xml` (nepovinné, zatím žádné
  není potřeba), `pdf/` (PDF podoby tabulí, `…_upr.pdf` = upravené verze; vizuální předloha pro SVG),
  `output/graph/` (výsledky etapy 1). Výstupy patří sem, ne do repozitáře.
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
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule II_' -Processor calabash
Morgana src/run/vsdx-to-graph.xpl "-option:parameters=?map{xs:QName('union-distance'):0.4}"
xmlcalabash src/run/vsdx-to-graph.xpl "include-filter=Tabule II_"
```

- Relativní cesty ve volbách jsou relativní k `src/run/`; výchozí hodnoty míří do `../local/family-tree/`.
- Výsledek na standardním výstupu: `ft:summary` s jedním `ft:table` pro každý soubor (počty, varování `ft:issue`,
  neúspěšné kontroly Schematronu). Ukládá se: `<název>.graph.xml`, `<název>.svrl.xml`; s `debug-path` také
  `<název>.vsdx.xml` (části načtené z archivu).
- Parametry XSLT (tolerance v palcích) přes mapovou volbu `parameters`: `snap-tolerance` (0.1),
  `row-tolerance` (0.2), `union-distance` (0.6); skripty je mají jako `-SnapTolerance` atd.

## Testy

XSpec (spouštět ze `src/tests/`, zpráva jde do ignorované složky `src/tests/xspec/`):

```powershell
cd src/tests; xspec.bat -e vsdx-to-graph.xspec
```

`vsdx-to-graph.xspec` spouští stylesheet nad ručně vytvořenou kresbou `src/tests/data/mini.vsdx.xml` (popsanou
v jejím komentáři) s `run-as="external"` (stylesheet čte vstup přes globální proměnné); vazby přidává pomocná
funkce `test:vsdx()` ve `vsdx-to-graph-helper.xsl`, předávané přes `x:variable`. Chyby se testují s
`catch="yes"`. Skutečné tabule se ověřují spuštěním pipeline: všechny tři musí mít nula problémů.

## Architektura

Knihovna `src/xproc/family-tree-xpc-lib.xpl` (prefix `bft` = `https://www.daliboris.cz/ns/xproc/family-tree`),
vstupní pipeliny v `src/run/` jen volají krok:

1. `bft:read-vsdx` – `p:unarchive` souborů `visio/pages/*` a `visio/masters/*` (`.rels` vynuceně jako XML) do
   `ft:vsdx` s jedním `ft:part path="…"` pro každou část.
2. `bft:vsdx-to-graph` – vloží nepovinné `ft:relations` do `ft:vsdx`, spustí `src/xslt/vsdx-to-graph.xsl`,
   validuje pomocí `src/schematron/graph.sch` (invarianty: odkazy, generace; `assert-valid=false`, SVRL na portu
   `report`).
3. `bft:vsdx-directory-to-graph` – všechny `.vsdx` ve složce, vazby dohledané podle názvu, uloží výsledky, vrátí
   přehled.

`vsdx-to-graph.xsl` (`ft` = `https://www.daliboris.cz/ns/family-tree`) pracuje v globálních proměnných v tomto
pořadí: `$page`/`$masters` (rozlišené přes rels) → `$persons` (rámečky s textem, geometrie s buňkami zděděnými
z předlohy přes `ft:cell`) → `$connectors` (každý konec: glued/snapped/free, nejbližší hrana rámečku) →
`$connector-unions` → `$connector-links` (potomci a problémy, režim `ft:classify`) → `$unions`/`$descents`
(sloučené s vazbami, `ft:resolve` páruje jména) → `$level-edges` → `$assignment` (generace a komponenty
průchodem do šířky `ft:walk`). Pravidla pro třídění spojnic a jejich důvody jsou v `docs/design.md` a
`docs/gotchas.md`; slovník grafu je vidět v `src/tests/vsdx-to-graph.xspec`.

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
