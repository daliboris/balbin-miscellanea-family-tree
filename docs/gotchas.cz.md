<!-- source-version: 2026-12-14T13:38:11 -->
# Úskalí

## Visio: co znamenají body připojení

Zjištěno v tabulích I–III (2026-12-12):

- **Manželská čára vede ze středu spodní hrany jednoho manžela do středu spodní hrany druhého** (oblouk pod
  rámečky, `Connections.X3`), ne z boku do boku. Krok pozná manželství podle hrany rámečku, které se konec dotýká
  (na obou koncích spodek nebo bok, rámečky na jednom řádku), ne podle názvu bodu připojení.
- Spojnice k potomkovi končí na **středu horní hrany** dítěte (`Connections.X4`), nebo je připojená k celému tvaru
  (`ToCell="PinX"`); hrana se opět počítá ze souřadnic konce.
- **Většina dětí páru má spojnici, jejíž začátek není připojený vůbec**: končí kousek pod středem manželské čáry
  (0,05–0,33 palce). Některé spojnice (tabule II: 84, 128) nejsou připojené na **žádném** konci. Připojení
  zaznamenávají jen elementy `Connect`; nepřipojené konce je třeba párovat geometricky.
- Volný konec může ležet blízko rámečku někoho jiného (tabule II, spojnice 99: 0,09 palce od horní hrany Anny
  Marie). U spojnice dotýkající se horní hrany dítěte se proto nejdřív zkouší manželská čára a teprve potom
  přichycení druhého konce k rámečku.

## Visio: zděděné buňky

- Buňky, které tvaru na stránce chybějí, pocházejí z **tvaru předlohy** (`Height` mnoha rámečků: 0,59 palce,
  zatímco většina rámečků má vlastních 0,31 palce). Zděděná výška nemusí odpovídat tomu, co Visio nakreslí
  (přepočítává ji podle textu), proto zkouška řádku manželů používá překrývající se svislé rozsahy s rezervou
  (`row-tolerance`), ne shodné horní hrany.
- **Id předloh nejsou názvy souborů**: předloha `ID='2'` (Process) je v `master1.xml`. Rozlišují se přes
  `visio/masters/_rels/masters.xml.rels`.

## Morgana 1.9: mezery v názvech souborů

Tabule se jmenují `M2_1_Tabule I_02.vsdx` atd. Ověřeno 2026-12-12 v Morganě 1.9 a Calabashi 3.1.0:

- `resolve-uri(encode-for-uri($name), $folder)` a `p:urify` v Morganě dekódují `%20` zpět na mezeru a `p:load`
  / `p:store` pak URI odmítnou (`err:XD0064`, „not a valid URI“). URI souborů se proto skládají jako řetězce
  (`$folder-uri || encode-for-uri($name)`, URI složky končí `/`) a `bft:read-vsdx` po `p:urify` mezery znovu
  zakóduje.
- `include-filter` kroku `p:directory-list` porovnává Morgana s URI (mezera = `%20`), Calabash s názvem:
  `Tabule II_` v Morganě nenašel nic. Pipeline vypíše všechny soubory a `c:file/@name` filtruje sama.

## Calabash 3.1.0: uzly v šabloně textové hodnoty v `p:inline`

`<p:inline><ft:table>{$graph//ft:issue}</ft:table></p:inline>` vloží problémy v Morganě jako elementy, v Calabashi
jen jejich text. Přehled je proto přidává krokem `p:insert`.

## Calabash 3.1.0: kódování výstupu

Wrappery Calabashe spouštějí Javu s `-Dfile.encoding=COMPAT`, takže serializovaný výstup má výchozí kódování
windows-1250. Výstupní port i `p:store` nastavují `'encoding' : 'UTF-8'` výslovně.

## XSpec: globální proměnné potřebují `run-as="external"`

`vsdx-to-graph.xsl` čte kresbu přes globální proměnné (`/ft:vsdx`). Ve výchozím režimu XSpec aplikuje šablony na
kontext bez globální kontextové položky; `run-as="external"` spustí samostatnou transformaci s kontextem jako
zdrojem. Vazby se pomocné funkci `test:vsdx()` předávají přes `x:variable` (XPath nemá konstruktory elementů).

## Morgana.bat: znaky zvláštní pro cmd v hodnotách voleb

`Morgana` je dávkový soubor, jeho argumenty tedy procházejí přes cmd, který `|` (i `||`) mimo uvozovky bere jako
rouru. Týká se to jen `-GroupPattern` / `--group-pattern` skriptů `vsdx-to-tei.ps1` / `.sh`: regulární výraz
s alternativami (`potomstvo|knížata`) jde do mapy XPath `parameters` a rozdělí příkazový řádek („'knížata'}' is not
recognized as an internal or external command“); výchozího `potomstvo` se to netýká. Spojení částí operátorem
XPath `||` selže stejně. Skripty proto znaky zvláštní pro cmd (`| & < > ^ % " !`) zapisují v literálu XPath jako
`codepoints-to-string(n)` spojené funkcí `concat()` (ověřeno 2026-12-12 v Morganě i Calabashi).

## XSpec: vložený kontext a Schematron s globálními proměnnými

- Vložený `x:context` (s `run-as="external"`) předá stylesheetu element, takže šablona `match="/"` se nespustí;
  `graph-to-tei.xsl` proto páruje `/ft:graph`, `tei-to-svg.xsl` `/ | tei:TEI` (jinak běží vestavěné šablony
  a výsledkem jsou rámečky bez `svg`).
- `x:expect/@select` nemá kontextovou položku (XPDY0002): očekávaná hodnota počítaná z výsledku musí použít
  `$x:result`, ne `.` (`@test` má výsledek jako kontext).
- `tei.sch` má globální `sch:let` čtoucí dokument (`/tei:TEI/…`); XSpec je vyhodnotí bez kontextové položky
  (XPDY0002), pokud test neběží s `run-as="external"`. Testy Schematronu se spouštějí `xspec.bat -s`.

## XProc: `collection()` v `p:variable` nevidí pipe

`<p:variable select="exists(collection())" pipe="edition@step"/>` dá `false`, i když dokumenty přicházejí
(Morgana 1.9 i Calabash 3.1, 2026-12-12). Spočítejte je pomocí `p:count` a čtěte `/c:result`. Navíc: po takovém
`p:count` čtou kroky uvnitř následujícího `p:when`/`p:otherwise` jako výchozí vstup jeho výsledek, a `p:choose`,
jehož větve nemají `p:output`, nemá výsledek; dokument, který mají číst, určete pomocí `pipe`.

## Edice: id jsou poziční; poznámky překladatele uvnitř odstavců

- Id edice (`per.div-03.00.p-02.01`) se číslují podle odstavce a jména: vložení odstavce nebo `persName` do
  `div.03.0x` je posune a odkazy v souborech vazeb zastarají (jako `unknown-edition-id` se ohlásí, jen když id
  zmizí; posunuté id, které dál existuje, ukazuje na jiné jméno). Po úpravě těchto oddílů párování znovu
  zkontrolujte.
- Ve verzi `tei/` edice jsou poznámky překladatele uvnitř odstavce jako `<note>` (v `jinn-tap/` jen `<anchor>`);
  jejich text obsahuje pomlčky („1588–1646“), které by odstavec rozdělily na části, když pomlčky slouží jako
  oddělovače. Při dělení poznámky vynechte.

## SVG: mezery mezi `tspan` posouvají vystředěné řádky

`tei-to-svg.xsl` zapisuje řádky rámečku jako `tspan` s vlastním `x` a `text-anchor="middle"`. Odsazená
serializace mezi ně vloží konce řádků a mezery; v SVG se slijí do mezery, která patří předchozímu řádku a posune
jeho střed o půl mezery doleva. `p:store` SVG proto odsazuje s
`'suppress-indentation' : QName('http://www.w3.org/2000/svg', 'text')` (respektují Morgana 1.9 i Calabash 3.1,
2026-12-14). Přímé spuštění Saxonu s `indent="yes"` stylesheetu uvnitř `text` dál odsazuje.

## XSLT: `sum(())` je celé číslo 0

Levé okraje členů jednotky začínají `sum(())`, což je `xs:integer` 0, ne double; mapa deklarovaná jako
`map(xs:string, xs:double)` ho pak odmítne (XTTE0570, „Cannot convert {"…":0}“), protože hodnoty map se
nepřevádějí. Pište `sum(…, 0e0)`.

## Rozvržení SVG: odhad šířky textů

XSLT nemá metriky písma. Šířky se odhadují z `char-width` × velikost písma na znak (váženo podle druhu znaku,
viz `ft:text-width`); s výchozí hodnotou 0,52 vycházejí pro Segoe UI spíš širší (headless Edge, 2026-12-14:
žádný text nepřetéká, některé rámečky mají volné místo). Jiné písmo potřebuje vlastní `char-width`: po změně
písma kresbu zkontrolujte v prohlížeči.
