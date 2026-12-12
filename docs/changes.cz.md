<!-- source-version: 2026-12-12T18:35:00 -->
# Změny

## 2026-12-12 – Etapa 1: kresby z Visia → graf rodokmenu

- **Požadavek:** začít etapu 1 podle `docs/design.md`: číst soubory VSDX, sestavit graf, hlásit nevyřešené
  vazby, podporovat soubory `.relations.xml`.
- **Co:**
  - knihovna `src/xproc/family-tree-xpc-lib.xpl` s kroky `bft:read-vsdx` (VSDX → `ft:vsdx` s částmi stránek a
    předloh), `bft:vsdx-to-graph` (→ `ft:graph`, kontrolovaný `src/schematron/graph.sch`, SVRL na portu
    `report`) a `bft:vsdx-directory-to-graph` (všechny soubory složky, vazby dohledané podle názvu, uložené grafy
    a zprávy, přehled jako výsledek);
  - vstupní pipeline `src/run/vsdx-to-graph.xpl`, spouštěcí skripty `src/scripts/vsdx-to-graph.ps1` / `.sh`
    (tolerance jako parametry, `-Processor morgana|calabash`);
  - `src/xslt/vsdx-to-graph.xsl`: osoby, manželství, potomci (glued, snapped, geometric, z vazeb), generace
    spočítané z vazeb, komponenty, problémy;
  - testy XSpec `src/tests/vsdx-to-graph.xspec` nad minimální kresbou `src/tests/data/mini.vsdx.xml`.
- **Proč / výsledek:** všechny tři tabule se převedou bez problémů a bez souboru vazeb: tabule I 33 osob ve 24
  generacích, tabule II 29 osob ve 12 generacích, tabule III 51 osob ve 12 generacích; Morgana 1.9 i Calabash
  3.1.0 dávají shodné grafy (`deep-equal`). Případy, u kterých návrh čekal potřebu vazeb (tabule II spojnice
  112, 130, Petr Lucemburský, Karel z Vendôme; tabule I spojnice 194), vyřešilo přichycení konců k hranám
  rámečků a zpracování spojnic nepřipojených na žádném konci (viz `gotchas.md`).
- **Oprava návrhu:** manželské čáry vedou mezi středy spodních hran manželů; řádek manželů se zkouší podle
  překryvu svislých rozsahů.

## 2026-12-12 – Etapa 2: graf rodokmenu → TEI

- **Požadavek:** pokračovat etapou 2 z `docs/design.md`: dokumenty TEI tabulí s kontrolou Schematronem.
- **Co:**
  - `src/xslt/graph-to-tei.xsl`: jeden samostatný dokument TEI pro každou tabuli (osoby podle generací ve
    vnořených `listPerson`, číslovaných od 1, seřazené zleva doprava; `personGrp` pro hromadné položky;
    `listRelation` se `spouse` a `parent`; id `t<n>-p<tvar>`; řádky textu oddělené `lb`);
  - `src/schematron/tei.sch`: soulad generací s vazbami, odkazy, id, osoby bez vazby;
  - knihovna: krok `bft:graph-to-tei` (XSLT + Schematron, SVRL na portu `report`), nepovinná volba
    `tei-directory` kroku `bft:vsdx-directory-to-graph` (uloží `<název>.xml` a `<název>.svrl.xml`, do přehledu
    přidá `ft:tei` s neúspěšnými kontrolami), krok `bft:vsdx-directory-to-tei`;
  - vstupní pipeline `src/run/vsdx-to-tei.xpl`, spouštěcí skripty `src/scripts/vsdx-to-tei.ps1` / `.sh` (navíc
    `-GraphDirectory`, `-TeiDirectory`, `-GroupPattern`);
  - testy XSpec `src/tests/graph-to-tei.xspec` (nad `data/mini.graph.xml`) a `src/tests/tei.xspec` (Schematron,
    nad `data/mini.tei.xml` a neplatnými variantami).
- **Proč / výsledek:** TEI je zdrojem SVG (etapa 3) a lze ho ručně opravovat; Schematron je napsán tak, aby
  kontroloval i takové opravy. Všechny tři tabule dávají TEI platné podle `tei_all` a bez neúspěšných kontrol;
  Morgana 1.9 a Calabash 3.1 dávají shodné dokumenty (`deep-equal`). `vsdx-to-graph.xpl` se chová jako dřív (bez
  `tei-directory` žádné TEI).
