<!-- source-version: 2026-12-14T13:38:11 -->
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

## 2026-12-12 – Odkazy rodokmenu do textu edice

- **Požadavek:** tabule se stávají součástí digitální edice (`miscellanea-decas-ii-liber-i-00-19`, s. 11–13)
  spolu s odstavci, které je popisují; id nesmí kolidovat s edicí a mají vycházet z jejího schématu; jméno
  rámečku má vlastní `xml:id` a na jméno v textu odkazuje pomocí `@corresp`.
- **Co:**
  - soubory vazeb: nové elementy `edition` (`@div`) a `link` (`@corresp` = id `persName`, nebo `@paragraph`,
    nebo nic); tři soubory v `../local/family-tree/input/relations/` vytvořené z ručního párování
    v `../local/family-tree/compare/`;
  - `vsdx-to-graph.xsl`: `ft:graph/@edition-div`, `ft:person/@corresp`/`@paragraph`, varování u odkazů, které
    nesouhlasí s edicí, chyba `ft:duplicate-link`;
  - knihovna: port `edition` kroku `bft:vsdx-to-graph` (oddíl vložený jako `ft:edition-text`), volba `edition`
    kroků pro složky a vstupních pipelin (výchozí: TEI edice v `../local/edition/`), skripty `-Edition` /
    `-NoEdition` (`--edition` / `--no-edition`);
  - `graph-to-tei.xsl`: v propojené tabuli id `ft.per.div-03.00.p-02.01` (+ `corresp`), `ft.div-03.01.p-14`,
    `ft.div-03.02.v-151`, kořen `ft.div-03.00`; parametr `id-prefix`; nepropojené tabule si nechávají `t1-p1`;
  - `tei.sch`: `person-corresp`, `person-corresp-unique`; testy XSpec na všechno.
- **Proč / výsledek:** rodokmen a text mohou být v jedné edici bez duplicitních id a každý rámeček ukazuje na
  svou zmínku v textu. Propojeno všech 113 rámečků (108 jmen, 4 odstavce, Barbora z Tabule III v edici chybí);
  nula problémů a neúspěšných kontrol, TEI platné proti `tei_all`, Morgana = Calabash. Opraveny také příklady
  `'Tabule II_'` u `vsdx-to-graph` (názvy souborů teď mají podtržítka).

## 2026-12-14 – Etapa 3: TEI → SVG

- **Požadavek:** pustit se do převodu TEI do SVG (etapa 3 v `docs/design.md`).
- **Co:**
  - `src/xslt/tei-to-svg.xsl`: samostatné SVG pro každou tabuli, úrovně = generace, pořadí v úrovni z TEI;
    rozvržení uspořádaného stromu jednotek (osoba s manželi, kteří se do rodu přiženili nebo přivdali) s obrysy
    po úrovních; rámečky podle odhadnuté šířky textu, řádky zalomené; manželské čáry, potomstvo přes sběrnici se
    šipkami; stabilní id (`xml:id` osob), třídy `ft-`, `data-corresp`, bubliny, `viewBox`; parametry pro písmo,
    rozměry a mezery, `children-under` (`parent` | `marriage`), `margin`, `arrows`;
  - knihovna: kroky `bft:tei-to-svg` (Schematron `tei.sch` + XSLT, SVRL na portu `report`) a
    `bft:tei-directory-to-svg` (všechny dokumenty TEI ve složce, uloží `<název>.svg`, přehled `ft:svg` pro
    každou tabuli);
  - vstupní pipeline `src/run/tei-to-svg.xpl` (volby rozvržení s výchozími hodnotami, sloučené do
    `parameters`), spouštěcí skripty `src/scripts/tei-to-svg.ps1` / `.sh`;
  - testy XSpec `src/tests/tei-to-svg.xspec` (pomocný `tei-to-svg-helper.xsl`) nad `data/mini.tei.xml`
    a rodokmeny zapsanými přímo v testu.
- **Proč / výsledek:** SVG pro webovou edici vzniká z TEI (případně ručně opraveného) s rozměry, které může
  uživatel ladit. Všechny tři tabule nakresleny bez neúspěšných kontrol; ve srovnání s PDF souhlasí vazby
  i úrovně. Děti jsou ve výchozím stavu vystředěné pod rodičem, který má rodiče: vystředění pod manželskou čáru
  posouvalo Tabuli II do strany (šířka 1373 místo 887 px), na rozdíl od kreseb z Visia. Morgana 1.9 a Calabash
  3.1 dávají shodné SVG (`deep-equal`).
