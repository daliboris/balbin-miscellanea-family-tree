<!-- source-version: 2026-12-12T17:19:44 -->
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
