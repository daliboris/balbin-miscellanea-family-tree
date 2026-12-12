<!-- source-version: 2026-12-12T16:28:18 -->
# CLAUDE.md

Tento soubor poskytuje pokyny pro Claude Code (claude.ai/code) při práci s kódem v tomto repozitáři.

## O co jde

Konverze rodokmenů (genealogických tabulí, „Tabule I–III“) digitální edice Bohuslava Balbína, *Miscellanea
historica Regni Bohemiae*, z Microsoft Visio (`.vsdx`) do:

1. **TEI**, jeden samostatný dokument pro každou tabuli: osoby po generacích (`listPerson`) a jejich vztahy
   (`listRelation`); žádný `<tree>`;
2. **SVG** generované z tohoto TEI, samostatný soubor zobrazovaný v aplikaci edice v Jinks (TEI Publisher)
   (`../balbin-miscellanea-web-app`, data v `../balbin-miscellanea-web-data`).

Repozitář vznikl 2026-12-12 a zatím neobsahuje žádný kód. **Dohodnutý návrh je v `docs/design.md`** (pipeline,
čtení VSDX, soubory `.relations.xml` doplňující vazby, které Visio nechává nevyřešené, kódování TEI, rozvržení
SVG, etapy, rozhodnutí s daty): před implementací si ho přečtěte. Aktualizujte tento soubor, jakmile vznikne
první pipeline.

Požadavky na SVG (od uživatele, 2026-12-12): **nemusí** vypadat identicky (1:1) jako kresba ve Visiu nebo její
export do PDF. Zachováno musí být: propojení mezi položkami (kdo je s kým spojen) a umístění položek na **stejné
úrovni**. Úroveň je generace spočítaná z vazeb (manželé na jedné úrovni, děti o úroveň níž); souřadnice z Visia
dávají jen pořadí v rámci úrovně. Rozvržení, velikosti a styl se počítají znovu.

## Uspořádání mimo repozitář

- `../local/family-tree/` (neverzováno) – `input/vsdx/*.vsdx` (zdroje ve Visiu, např.
  `M2_1_Tabule I_02.vsdx`), `pdf/` (PDF podoby tabulí, `…_upr.pdf` = upravené verze; hodí se jako vizuální
  předloha pro výstup SVG). Výstupy by měly jít také pod `../local/family-tree/` (např. `output/svg`,
  `output/tei`), ne do repozitáře.
- Sesterské repozitáře (samostatné projekty s vlastním `CLAUDE.md`): `../balbin-miscellanea-edition` (pipeliny
  DOCX → TEI, XProc/XSLT), `../balbin-miscellanea-print` (TEI → InDesign IDML, XProc/XSLT),
  `../balbin-miscellanea-web-app` a `-web-data` (aplikace TEI Publisher/Jinks,
  `https://balbin.nacr.cz/exist/apps/balbin`). `../balbin-miscellanea-edition.xpr` je společný projekt oXygenu.

## Vstup VSDX

Soubor `.vsdx` je zip OPC (jako DOCX/IDML); kresba je XML ve jmenném prostoru
`http://schemas.microsoft.com/office/visio/2012/main`. Zjištěno ve třech vstupních souborech:

- Vždy jedna stránka: `visio/pages/page1.xml` (`PageContents/Shapes/Shape`, potom `Connects/Connect`); předlohy
  v `visio/masters/masters.xml` + `master<n>.xml`, propojené přes `_rels/*.rels` (rozlišujte přes rels,
  nehádejte názvy souborů).
- Osoby jsou tvary předlohy `Process` s textem v `Shape/Text` (běhy znaků/odstavců jsou označeny prázdnými
  elementy `<cp IX="…"/>`/`<pp/>`, které odkazují na řádky sekcí `Character`/`Paragraph`), např.
  „Sv. Ludmila, dcera Slavibora a Lidoslavy“. Čáry jsou tvary předlohy `Dynamic connector`; vztahy jsou
  v `Connect` (`FromSheet` = spojnice, `FromCell` `BeginX`/`EndX`, `ToSheet` = tvar osoby), ne v geometrii
  spojnice.
- Geometrie je v `Cell[@N]/@V` (`PinX`, `PinY`, `Width`, `Height`, `LocPinX/Y`), v palcích, s osou y
  směřující **nahoru** od spodního okraje stránky (v SVG dolů; velikost stránky je v `PageSheet` souboru
  `pages.xml`). Buňky s `F="Inh"` se dědí z předlohy: chybějící buňku je třeba hledat v tvaru předlohy.
- `Tabule II` má další předlohy (`Currency`, `Vertical Gradient`, `None `); než budete předpokládat jen osoby
  a spojnice, ověřte, k čemu slouží.

## Spouštění

Konverze probíhá pomocí **XProc 3.x** a nástrojů, které spouští (XSLT 3.0, XQuery 3.1, Schematron, …), jako
v sesterských repozitářích; žádné jiné jazyky ani převodníky (žádný Python, žádný export z Visia/LibreOffice).
Soubor `.vsdx` se má rozbalit přímo v pipeline (`p:archive-manifest`, `p:unarchive`). Spouštěno
v MorganaXProc-IIIse (konektory Saxon 13) a/nebo XML Calabash 3. Před psaním nebo spouštěním pipeline načtěte skilly `xproc-conventions` a
`xml-conventions`, před psaním spouštěcích skriptů `script-conventions`. Spouštěcí skripty patří do
`src/scripts/` jako `.ps1` a `.sh` se stejným chováním a parametry, `-Help` / `--help`, a pipeline předávají
absolutní cestou. Jakmile příkazy vzniknou, popište je zde.

## Konvence (společné se sesterskými repozitáři)

- Kód v `src/`. Soubory `local.*` a `CLAUDE.local*.md` se nedostanou do veřejného repozitáře (`.gitignore`);
  co nemá být veřejné (lokální konfigurace, poznámky, testy na lokálních datech), patří tam.
- `.gitattributes`: `*.sh text eol=lf`, `*.ps1`/`*.cmd`/`*.bat text eol=crlf`.
- `docs/changes.md` (požadavek, co, proč, datum) a `docs/gotchas.md` (úskalí, která nejsou vidět z kódu), každý
  s českým protějškem `.cz.md` s `<!-- source-version: … -->`; totéž pro tento soubor (`CLAUDE.cz.md`).
- Zprávy commitů: anglicky, štítek ze seznamu eXist-db (`[feature]`, `[bugfix]`, `[doc]`, `[refactor]`,
  `[test]`, …), souhrn v rozkazovacím způsobu, tělo vysvětlující motivaci (jako v
  `../balbin-miscellanea-print`).
- Testy: formát XProc test suite (`t:test`, jmenný prostor `http://xproc.org/ns/testsuite/3.0`) nebo XSpec pro
  XSLT, v `src/tests/`; testy na skutečných souborech `.vsdx` závisí na `../local/family-tree/` a v čerstvém
  klonu selžou.
