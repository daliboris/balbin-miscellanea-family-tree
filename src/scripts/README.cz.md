<!-- source-version: 2026-12-14T13:38:11 -->
# Spouštěcí skripty

Skripty, které spouštějí XProc pipeliny ze `src/run/`. Každý skript existuje ve dvou verzích se stejným
chováním: `.ps1` (PowerShell 7, Windows) a `.sh` (Git Bash, Linux/CI). Úplná nápověda: `-Help` (nebo `-?`)
v PowerShellu, `--help` v Bashi. Pipeline a její etapy popisuje `docs/design.md`.

| Skript | Etapa | Pipeline | Výsledek |
| --- | --- | --- | --- |
| `vsdx-to-graph` | 1: Visio (VSDX) → graf | `src/run/vsdx-to-graph.xpl` | grafy |
| `vsdx-to-tei` | 1 + 2: VSDX → graf → TEI | `src/run/vsdx-to-tei.xpl` | grafy a TEI |
| `tei-to-svg` | 3: TEI → SVG | `src/run/tei-to-svg.xpl` | kresby SVG |

## Kdy který skript

- **`vsdx-to-graph`** – při ladění čtení kreseb z Visia: po změně souboru `.vsdx`, souboru `.relations.xml`
  nebo tolerancí, kdy chceme vidět problémy (`ft:issue`) a neprošlé kontroly grafu bez vytváření TEI.
- **`vsdx-to-tei`** – běžné spuštění: vytvoří najednou grafy i dokumenty TEI tabulí (grafy ukládá stejně jako
  `vsdx-to-graph`). Použijte ho, když jsou grafy bez problémů, nebo prostě vždy.

- **`tei-to-svg`** – po `vsdx-to-tei` nebo po ruční opravě dokumentu TEI: nakreslí tabule z TEI. Spusťte ho
  znovu s jinými rozměry nebo jiným písmem (parametry níže), když ladíte kresby pro aplikaci.

`vsdx-to-graph` a `vsdx-to-tei` vypisují souhrn (`ft:summary`, jeden `ft:table` na soubor; `vsdx-to-tei` přidává
`ft:tei` s neprošlými kontrolami TEI), `tei-to-svg` jeden `ft:svg` na tabuli (rozměry, rámečky, úrovně, neprošlé
kontroly TEI). Všechny tři tabule musí dát nula problémů a nula neprošlých kontrol.

## Vstupy a výstupy

Cesty relativně ke kořeni repozitáře; data jsou mimo repozitář, v `../local/` (neverzováno).

| Co | Obvyklé umístění | Parametr (PowerShell / Bash) |
| --- | --- | --- |
| Zdroje z Visia `<název>.vsdx` | `../local/family-tree/input/vsdx/` | `-InputDirectory` / `--input-directory` |
| Vztahy (odkazy do edice, doplněné vztahy) `<název>.relations.xml`, nepovinné | `../local/family-tree/input/relations/` | `-RelationsDirectory` / `--relations-directory` |
| TEI edice, proti němuž se kontrolují odkazy | `../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` | `-Edition` / `--edition`, `-NoEdition` / `--no-edition` |
| Graf `<název>.graph.xml` a jeho schematronový report `<název>.svrl.xml` | `../local/family-tree/output/graph/` | `vsdx-to-graph`: `-OutputDirectory` / `--output-directory`; `vsdx-to-tei`: `-GraphDirectory` / `--graph-directory` |
| TEI `<název>.xml` a jeho schematronový report `<název>.svrl.xml` (výstup `vsdx-to-tei`, vstup `tei-to-svg`) | `../local/family-tree/output/tei/` | `-TeiDirectory` / `--tei-directory` |
| SVG `<název>.svg` (jen `tei-to-svg`) | `../local/family-tree/output/svg/` | `-SvgDirectory` / `--svg-directory` |
| Části načtené z archivu `<název>.vsdx.xml` (ladění) | ve výchozím stavu žádné | `-DebugPath` / `--debug-path` |

**Relativní cesty zadané v parametrech se vyhodnocují vůči `src/run/`** (složce pipeliny), ne vůči aktuální
složce: výchozí hodnoty jsou proto zapsány jako `../../../local/family-tree/…`.

## Parametry

Všechny parametry jsou nepovinné; bez nich platí výchozí hodnoty pipeliny. Všechny tři skripty mají:

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-IncludeFilter` | `--include-filter` | regulární výraz, kterému musí odpovídat názvy souborů, např. `Tabule_II_` | `\.vsdx$` (`tei-to-svg`: `\.xml$`) |
| `-Processor` | `--processor` | `morgana` (MorganaXProc-IIIse) nebo `calabash` (XML Calabash 3); stejné výsledky | `morgana` |

Společné pro `vsdx-to-graph` a `vsdx-to-tei`:

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-InputDirectory` | `--input-directory` | složka se soubory `.vsdx` | viz výše |
| `-RelationsDirectory` | `--relations-directory` | složka se soubory `.relations.xml`; nemusí existovat | viz výše |
| `-SnapTolerance` | `--snap-tolerance` | největší vzdálenost (palce) volného konce spojnice od hrany boxu, aby se počítal jako dotyk | `0.1` |
| `-RowTolerance` | `--row-tolerance` | rezerva (palce) při testu, zda jsou dva manželé v jedné řadě | `0.2` |
| `-UnionDistance` | `--union-distance` | největší vzdálenost (palce) konce spojnice dítěte od středu manželské linky rodičů | `0.6` |
| `-Edition` | `--edition` | TEI edice pro kontrolu odkazů | viz výše |
| `-NoEdition` | `--no-edition` | edici nečíst; odkazy se převezmou bez kontroly | – |
| `-DebugPath` | `--debug-path` | složka pro mezivýsledky | žádná |

Jen `vsdx-to-graph`:

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-OutputDirectory` | `--output-directory` | složka pro grafy a jejich reporty | viz výše |

Jen `vsdx-to-tei`:

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-GraphDirectory` | `--graph-directory` | složka pro grafy a jejich reporty | viz výše |
| `-TeiDirectory` | `--tei-directory` | složka pro dokumenty TEI a jejich reporty | viz výše |
| `-GroupPattern` | `--group-pattern` | regulární výraz (bez ohledu na velikost písmen) textu hromadné položky, kódované jako `personGrp` | `potomstvo` |

Jen `tei-to-svg` (rozměry v jednotkách SVG, px; kresba se škáluje podle `viewBox`):

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-TeiDirectory` | `--tei-directory` | složka s dokumenty TEI | viz výše |
| `-SvgDirectory` | `--svg-directory` | složka pro soubory SVG | viz výše |
| `-FontFamily` | `--font-family` | CSS `font-family` textů | `system-ui, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif` |
| `-FontSize` | `--font-size` | velikost písma | `14` |
| `-CharWidth` | `--char-width` | průměrná šířka malého písmene jako zlomek velikosti písma, základ šířky rámečků; zvyšte, když texty přetékají, snižte, když jsou rámečky moc široké | `0.52` |
| `-LineHeight` | `--line-height` | výška řádku jako násobek velikosti písma | `1.25` |
| `-Padding` | `--padding` | mezera mezi textem a okrajem rámečku | `8` |
| `-BoxMinWidth` | `--box-min-width` | nejmenší šířka rámečku (rovná největší: všechny stejně široké) | `120` |
| `-BoxMaxWidth` | `--box-max-width` | největší šířka rámečku; delší texty se zalomí | `220` |
| `-BoxGap` | `--box-gap` | nejmenší vodorovná mezera mezi rámečky, které nejsou manželé | `24` |
| `-SpouseGap` | `--spouse-gap` | vodorovná mezera mezi manželi (manželská čára) | `32` |
| `-LevelGap` | `--level-gap` | svislá mezera mezi generacemi | `44` |
| `-ChildrenUnder` | `--children-under` | `parent`: děti vystředěné pod rodičem, který má rodiče (rovná pokrevní linie jako ve Visiu); `marriage`: pod středem manželské čáry | `parent` |
| `-Margin` | `--margin` | prázdné místo kolem kresby | `16` |
| `-NoArrows` | `--no-arrows` | čáry potomstva bez šipek | – |

## Příklady

Spouštějte z kořene repozitáře:

```powershell
src/scripts/vsdx-to-tei.ps1                                              # grafy a TEI všech tabulí
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
src/scripts/vsdx-to-graph.ps1 -UnionDistance 0.4 -DebugPath ../../../local/family-tree/output/debug
src/scripts/vsdx-to-tei.ps1 -NoEdition
src/scripts/vsdx-to-tei.ps1 -TeiDirectory ../../../local/family-tree/output/tei-test -GroupPattern 'potomstvo|knížata'
src/scripts/tei-to-svg.ps1                                               # SVG všech tabulí
src/scripts/tei-to-svg.ps1 -FontFamily "Georgia, 'Times New Roman', serif" -FontSize 16 -CharWidth 0.5
```

Skripty potřebují `Morgana` nebo `xmlcalabash` na `PATH`. `Morgana` je dávkový soubor a cmd bere `|` jako
rouru: skripty kódují znaky zvláštní pro cmd jen v `-GroupPattern` a `-FontFamily`, takže s Morganou se `|`
v ostatních hodnotách (např. `-IncludeFilter`) vyhněte, nebo použijte `-Processor calabash` (viz
`docs/gotchas.md`).
