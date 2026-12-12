<!-- source-version: 2026-12-12T17:20:48 -->
# Návrh: rodokmeny z Visia → TEI → SVG

Stav: dohodnuto s uživatelem 2026-12-12. Etapa 1 implementována 2026-12-12 (viz `changes.md`); oddíly níže jsou
doplněny o to, co zjistila.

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

## Plánované uspořádání

- `src/xproc/family-tree-xpc-lib.xpl` – knihovna, kroky `bft:*`;
- `src/run/vsdx-to-graph.xpl` (etapa 1), `src/run/vsdx-to-tei.xpl`, `src/run/tei-to-svg.xpl` (případně jedna
  spouštějící vše) – vstupní pipeliny;
- `src/xslt/` – `vsdx-to-graph.xsl`, `graph-to-tei.xsl`, `tei-to-svg.xsl`;
- `src/schematron/` – kontroly grafu (`graph.sch`) a TEI; chyby v souboru `.relations.xml` hlásí
  `vsdx-to-graph.xsl` (neznámé nebo nejednoznačné jméno, nesoulad tvaru a jména);
- `src/scripts/` – spouštěcí skripty `.ps1` + `.sh`;
- `src/tests/` – XSpec nad malou ručně vytvořenou kresbou (`data/mini.vsdx.xml`).
- Výstupy: `../local/family-tree/output/{graph,tei,svg}`; tam i zprávy o nevyřešených vazbách.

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

Jeden nepovinný soubor na tabuli, pojmenovaný podle `.vsdx` (`M2_1_Tabule II_02.relations.xml`), ve složce
`../local/family-tree/input/relations/`. Jmenný prostor `https://www.daliboris.cz/ns/family-tree`.

```xml
<relations xmlns="https://www.daliboris.cz/ns/family-tree" source="M2_1_Tabule II_02.vsdx">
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

## TEI

- **Jeden samostatný dokument TEI pro každou tabuli** (rozhodnutí uživatele, 2026-12-12).
- Generace jako vnořené `<listPerson type="generation" n="…">`; pořadí `<person>` je pořadí zleva doprava.
  Hromadné položky („Královské potomstvo Francie“, „císařské potomstvo“) jsou `<personGrp>`.
- `<listRelation>`: `<relation name="spouse" mutual="…"/>`, `<relation name="parent" active="…" passive="…"/>`.
- `xml:id` z tabule a čísla tvaru (např. `t3-p141`).
- Schematron kontroluje soulad generací s vazbami (dítě = rodič + 1, manželé na jedné úrovni).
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
2. TEI (vč. Schematronu).
3. SVG z TEI, vizuální porovnání s PDF.
4. Napojení na Jinks.
5. Později: dělení textu tvaru, odkazy na rejstřík osob.
