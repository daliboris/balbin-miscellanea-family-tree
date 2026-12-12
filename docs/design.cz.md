<!-- source-version: 2026-12-12T21:50:00 -->
# Návrh: rodokmeny z Visia → TEI → SVG

Stav: dohodnuto s uživatelem 2026-12-12. Etapy 1 a 2 implementovány 2026-12-12 (viz `changes.md`); oddíly níže
jsou doplněny o to, co zjistily.

## Pipeline

```
.vsdx ─p:unarchive─▶ bft:read-vsdx ─XSLT─▶ bft:vsdx-to-graph ─(+ .relations.xml)─▶ graf (ft:*)
                                                                    │ zpráva ze Schematronu
                                                                    ▼
                                                     bft:graph-to-tei ─XSLT─▶ TEI (jeden dokument na tabuli)
                                                                                    │
                                                     bft:tei-to-svg  ─XSLT─▶ SVG ◀──┘
```

- Zdrojem SVG je TEI (rozhodnutí uživatele, 2026-12-12): SVG tak lze znovu vygenerovat i z ručně opraveného TEI.
  Graf `ft:` je jen vnitřní mezivýsledek čtení Visia.
- Žádná strukturní vrstva TEI (`<tree>`, `<graph>`): stačí sémantická vrstva (`listPerson`, `listRelation`),
  protože se z ní generuje SVG.
- Vše v XProc 3.x s XSLT/XQuery/Schematronem (viz `CLAUDE.md`).

## Uspořádání

- `src/xproc/family-tree-xpc-lib.xpl` – knihovna, kroky `bft:*`;
- `src/run/vsdx-to-graph.xpl` (etapa 1), `src/run/vsdx-to-tei.xpl` (etapa 2: VSDX → graf → TEI v jednom běhu),
  `src/run/tei-to-svg.xpl` (plánováno) – vstupní pipeliny;
- `src/xslt/` – `vsdx-to-graph.xsl`, `graph-to-tei.xsl`, `tei-to-svg.xsl` (plánováno);
- `src/schematron/` – kontroly grafu (`graph.sch`) a TEI (`tei.sch`); chyby v souboru `.relations.xml` hlásí
  `vsdx-to-graph.xsl` (neznámé nebo nejednoznačné jméno, nesoulad tvaru a jména);
- `src/scripts/` – spouštěcí skripty `.ps1` + `.sh`;
- `src/tests/` – XSpec nad malou ručně vytvořenou kresbou (`data/mini.vsdx.xml`), grafem (`data/mini.graph.xml`)
  a TEI (`data/mini.tei.xml`).
- Výstupy: `../local/family-tree/output/{graph,tei,svg}`; tam i zprávy o nevyřešených vazbách. V `tei/`:
  `<název>.xml` (TEI) a `<název>.svrl.xml` (jeho zpráva ze Schematronu).

## Čtení VSDX (zjištěno v tabulích I–III, 2026-12-12)

- Jedna stránka (`visio/pages/page1.xml`); ji i předlohy hledat přes `_rels`, buňky označené `F="Inh"` se dědí
  z tvaru předlohy (např. `Height`).
- Osoby: tvary s textem, které nejsou spojnicemi (předloha `Process`); spojnice: jednorozměrné tvary (s `BeginX`,
  předloha `Dynamic connector`). Tvary bez textu, které nejsou spojnicemi, se vynechají a ohlásí jako informace
  (tabule II, tvar 159).
- Spojnice se třídí podle **hrany rámečku**, které se dotýká každý konec, spočítané ze souřadnic konce (ne podle
  názvu bodu připojení). Konec se dotýká rámečku, pokud je k němu připojený (`Connect`), nebo, když připojený
  není, leží do `snap-tolerance` (0,1 palce) od jeho hrany.
  - Spodek nebo bok na obou koncích, dva rámečky na jednom řádku (svislé rozsahy se překrývají, rezerva
    `row-tolerance` 0,2 palce) → **manželství**. V tabulích je manželská čára oblouk ze středu spodní hrany
    jednoho manžela do středu spodní hrany druhého.
  - Jeden konec na horní hraně rámečku (dítě; pokud jsou oba konce na horní hraně, ten připojený) a druhý konec
    nepřipojený → pár, jehož manželská spojnice má střed nejblíže tomuto konci, je-li do `union-distance`
    (0,6 palce); zjištěno 0,05–0,33 palce, několik dětí sdílí jeden bod.
  - Jinak oba konce dotýkající se rámečků, jeden na horní hraně → **potomek** jediného rodiče na druhém konci.
  - Cokoli jiného → problém `unresolved-connector`.
- Výsledek etapy 1 (2026-12-12): všechny spojnice tří tabulí jsou vyřešené, soubor vazeb není potřeba. Případy,
  u kterých se čekala potřeba vazeb, se vyřešily: tabule II 130 a tabule I 194 (volný konec přichycený k horní
  hraně dítěte), 112 (manželství s koncem přichyceným ke spodní hraně Jindřicha z Condé), Petr Lucemburský a
  Karel, pán na Vendôme (spojnice 128 a 84, nepřipojené na žádném konci).
- Souřadnice jsou v palcích, osa y nahoru; `PinY` je střed tvaru (`PinY − LocPinY` spodní hrana). Výšky zděděné
  z předlohy (0,59 palce) se mohou od nakreslených lišit.

## Úrovně v SVG

- Požadavek: SVG nemusí vypadat jako Visio/PDF (1:1); zachovat se musí propojení a umístění na stejné úrovni.
- **Úroveň = generace**, spočítaná z vazeb: dítě je o úroveň níž než rodiče, manželé jsou na stejné úrovni.
  V tabulích I a III odpovídá každá generace jednomu řádku Visia (horní hrany do 0,14 palce); v tabuli II řádky
  mezi větvemi zarovnané nejsou, proto se úroveň nebere ze souřadnice y.
- Souřadnice x z Visia dává jen pořadí v rámci úrovně.
- Graf počítá generace (`ft:person/@generation`) průchodem do šířky po vazbách, zvlášť v každé komponentě
  (souvislé části); nejvyšší generace komponenty je 0. Komponenta bez vazby na zbytek (chybějící vztah) se ohlásí
  (`unlinked-component`) a je třeba ji připojit v `.relations.xml`; vazby, jejichž generace si odporují, se
  ohlásí jako `generation-conflict`.

## Doplňující vazby: `<název>.relations.xml`

Jeden nepovinný soubor na tabuli, pojmenovaný podle `.vsdx` (`M2_1_Tabule_II_02.relations.xml`), ve složce
`../local/family-tree/input/relations/`. Jmenný prostor `https://www.daliboris.cz/ns/family-tree`.

```xml
<relations xmlns="https://www.daliboris.cz/ns/family-tree" source="M2_1_Tabule_II_02.vsdx">
  <child name="Petr Lucemburský">
    <parent name="Ludvík Lucemburský"/>
    <parent name="Jana"/>
  </child>
  <child name="Karel, pán na Vendôme">
    <parent name="František, hrabě z Vendôme"/>
    <parent name="Marie" shape="73"/>
  </child>
  <child name="Královské potomstvo Francie">
    <parent name="Ludvík XIV, francouzský král"/>
  </child>
  <spouses>
    <person name="Jindřich z Condé" shape="110"/>
    <person name="N., dcera Karla, vévody z Maine (Meina)"/>
  </spouses>
  <remove connector="187"/>
  <ignore shape="159"/>
</relations>
```

- `@name` se porovnává s textem tvaru s normalizovanými mezerami (zalomení řádku a pevné mezery jako mezery):
  celý text, nebo jeho první řádek. Musí odpovídat právě jedné osobě; jinak je nutný `@shape` (číslo tvaru ve
  Visiu) a převod skončí chybou se seznamem kandidátů a jejich čísel tvarů.
- Vazby ze souboru se přidají k odvozeným; `remove` odstraní vše, co spojnice vytvořila (její vazbu nebo
  problém), `ignore` vynechá tvar (a nic se k němu nepřichytí).
- Přehled z `vsdx-to-graph.xpl` (a `ft:issues` v každém grafu) uvádí nevyřešené spojnice, nepropojené osoby a
  rozpory generací s texty a čísly tvarů, podle kterých se soubor vyplní.
- Později (rozhodnutí uživatele, 2026-12-12): odkazy na rejstřík osob edice (`@ref`/`@key`), např.
  `<person name="…" ref="…"/>`.

## Odkazy do textu edice

Tabule jsou součástí digitální edice spolu s odstavci, které je popisují v `miscellanea-decas-ii-liber-i-00-19.xml`
(s. 11–13: Tabule I–III = `div.03.00`–`div.03.02`). Rozhodnutí uživatele (2026-12-12): rámeček rodokmenu má
**vlastní `xml:id`** a na jméno v textu odkazuje pomocí **`@corresp`**.

- Odkazy jsou v souboru vazeb, vytvořené jednou z ručního párování
  `../local/family-tree/compare/visio-edition.align.txt` (všech 113 rámečků: 108 jmen, 4 odstavce, 1 chybí):

  ```xml
  <edition div="div.03.01"/>
  <link shape="1" name="Václav Otakar II." corresp="per.div-03.01.p-02.01"/>  <!-- persName rámečku -->
  <link shape="100" name="Královské potomstvo Francie" paragraph="14"/>     <!-- odstavec bez persName -->
  <link shape="151" name="Barbora"/>                                         <!-- v edici není -->
  ```

  `shape`/`name` určují rámeček jako jinde v souboru. persName rámečku je první jméno části odstavce, které
  odpovídá (části oddělují `ψ`, `–` a `;`); odstavce se počítají jako v edici (`head` = 1).
- Graf dostane `ft:graph/@edition-div` a `ft:person/@corresp` nebo `@paragraph`; rámeček se dvěma odkazy je
  chyba (`ft:duplicate-link`).
- Volba `edition` (vstupní pipeliny, skripty `-Edition`/`-NoEdition`) určuje TEI edice; její oddíl se vloží do
  `ft:vsdx` jako `ft:edition-text` a odkazy se proti němu kontrolují: varování `unknown-edition-div`,
  `unknown-edition-id` (není `persName` oddílu), `unknown-edition-paragraph`, `duplicate-edition-id`,
  `unlinked-edition` (rámeček bez odkazu v propojené tabuli) a `missing-edition-div` (odkazy bez `edition`). Bez
  edice (prázdná volba) se odkazy převezmou bez kontroly.
- Id edice jsou poziční (`per.div-<oddíl>.p-<odstavec>.<číslo>`, tvoří je
  `../balbin-miscellanea-edition/src/xslt/conversion/tei-add-xml-id.xsl`): změna odstavců nebo jmen oddílu je
  změní a kontrola pak ohlásí odkazy, které je třeba opravit.

## TEI

- **Jeden samostatný dokument TEI pro každou tabuli** (rozhodnutí uživatele, 2026-12-12), vytvořený z grafu
  stylesheetem `graph-to-tei.xsl` (krok `bft:graph-to-tei`). Platný podle `tei_all` (ověřeno 2026-12-12 schématem
  z oXygenu 29; pipeline proti němu nevaliduje).

  ```xml
  <TEI xml:id="t2">
    <teiHeader>…titul „Tabule II“, zdrojový .vsdx v sourceDesc…</teiHeader>
    <text xml:lang="cs"><body>
      <listPerson type="family-tree">
        <listPerson type="generation" n="1">
          <person xml:id="t2-p1"><persName>Václav Otakar II.<lb/>český král, z krve sv. Ludmily</persName></person>
          …
        </listPerson>
        …
        <listRelation>
          <relation name="spouse" mutual="#t2-p1 #t2-p2"/>
          <relation name="parent" active="#t2-p1 #t2-p2" passive="#t2-p57"/>
        </listRelation>
      </listPerson>
    </body></text>
  </TEI>
  ```

- Rodokmen je v `text/body` (ne ve `standOff`), aby dokument měl tělo k zobrazení.
- Generace jako vnořené `<listPerson type="generation" n="…">`, **číslované od 1** (nejstarší; graf počítá od 0);
  pořadí `<person>` je pořadí zleva doprava (levá hrana ve Visiu).
- Hromadné položky („Královské potomstvo Francie“, „císařské potomstvo“, „Potomstvo rodu Condé…“) jsou
  `<personGrp>`: text odpovídá parametru XSLT `group-pattern` (výchozí `potomstvo`, bez ohledu na velikost
  písmen).
- `<listRelation>` uvnitř rodokmenu: `<relation name="spouse" mutual="…"/>` (partneři zleva doprava),
  `<relation name="parent" active="…" passive="…"/>` (jeden pro každé dítě; rodiče zleva doprava); nejdřív
  manželství, pak původ, seřazené podle osob.
- `xml:id` tabule propojené s edicí (viz výše) vychází z edice, aby v ní bylo jedinečné: kořen `TEI`
  `ft.div-03.00`, osoba `ft.` + id jejího persName s `corresp="#…"`
  (`<person xml:id="ft.per.div-03.00.p-02.01" corresp="#per.div-03.00.p-02.01">`), položka bez persName odstavec
  (`ft.div-03.01.p-14`), rámeček, který v edici chybí, tvar (`ft.div-03.02.v-151`). Za předponou zůstává celé id
  edice, protože edice čísluje `per.` a `noble.` zvlášť (samotné přípony by se mohly opakovat). Předponu určuje
  parametr XSLT `id-prefix` (výchozí `ft`).
- `xml:id` nepropojené tabule: tabule a číslo tvaru (např. `t3-p141`). Id tabule je `t` + římské číslo za
  `Tabule` v názvu souboru (`M2_1_Tabule_III_02` → `t3`), nebo parametr XSLT `table-id`; kořen `TEI` nese id
  tabule. Bez čísla se použije název souboru. Titul je v obou případech `Tabule III`.
- Řádky textu tvaru se zachovávají, oddělené `<lb/>` (často oddělují jméno od popisu: „Marie / dcera Františka,
  vévody z Nevers“).
- `tei.sch` kontroluje: jeden rodokmen, generace číslované 1, 2, … popořadě a neprázdné, jedinečná id, jména,
  odkazy na osoby tabule, manžele v jedné generaci, rodiče v jedné generaci a dítě o jednu níž, nikdo není svým
  rodičem, každá osoba je v nějaké vazbě, jen `spouse` a `parent`, `@corresp` je jeden ukazatel použitý jen jednou
  osobou (zda v edici existuje, se kontroluje v grafu). Je určen i pro ručně opravené TEI (zdroj SVG).
- Graf s více komponentami (nepropojená část, hlášená jako `unlinked-component`) má generace počítané po
  komponentách; jeho TEI by je smíchalo. Taková tabule nejdřív potřebuje `.relations.xml`.
- **Text tvaru: rozdělit** na jméno a popis (`<persName>` + `<roleName>`/`<note>`; např. „Sv. Ludmila, dcera
  Slavibora a Lidoslavy“, „Jan, český král“). Uživatel trvá na tom, aby se na to nezapomnělo (2026-12-12).
  Dělení podle první čárky není spolehlivé, pravidla se vypracují na datech; do té doby jde celý text do
  `<persName>`.

## SVG

- Rozvržení počítané znovu: pevná výška řádku na úroveň, šířka rámečku odhadnutá z délky textu (v XSLT nejsou
  metriky písma), manželství jako vodorovná čára mezi partnery, potomci z jejího středu na vodorovnou sběrnici
  nad dětmi.
- **Velikost a font nastavuje uživatel pipeline** (rozhodnutí uživatele, 2026-12-12) podle zkušeností
  s výstupem v aplikaci: volby `tei-to-svg.xpl` (a jejích skriptů) s výchozími hodnotami ve vstupní pipeline,
  přinejmenším rodina písma, velikost písma a průměrná šířka znaku (jako podíl velikosti písma, základ odhadu
  šířky rámečku), dále rozestupy (vnitřní okraj, mezery mezi rámečky a mezi úrovněmi). Písmo jde do SVG jako
  prezentační atributy/CSS, odhad šířky rámečků používá tytéž hodnoty.
- Stabilní `id` a `class` (vzhled v CSS, sladění s Jinks), `<title>` pro bublinovou nápovědu, `viewBox` pro
  škálování.
- V Jinks je SVG **samostatný soubor** (rozhodnutí uživatele, 2026-12-12), ne vložený do stránky; jak se na něj
  odkazuje (např. z TEI tabule) a jak se zobrazí, se vyřeší v etapě 4 po prozkoumání
  `../balbin-miscellanea-web-app`.

## Etapy

1. Čtení VSDX, graf, zpráva o nevyřešených vazbách, `.relations.xml` (hotovo 2026-12-12).
2. TEI (vč. Schematronu) (hotovo 2026-12-12).
3. SVG z TEI, vizuální porovnání s PDF.
4. Napojení na Jinks.
5. Později: dělení textu tvaru, odkazy na rejstřík osob.

Odkazy rámečků do textu edice (`@corresp`, id podle edice) byly doplněny 2026-12-12.
