<!-- source-version: 2026-12-13T01:03:32 -->
# Spouštěcí skripty

Skripty, které spouštějí XProc pipeliny ze `src/run/`. Každý skript existuje ve dvou verzích se stejným
chováním: `.ps1` (PowerShell 7, Windows) a `.sh` (Git Bash, Linux/CI). Úplná nápověda: `-Help` (nebo `-?`)
v PowerShellu, `--help` v Bashi. Pipeline a její etapy popisuje `docs/design.md`.

| Skript | Etapa | Pipeline | Výsledek |
| --- | --- | --- | --- |
| `vsdx-to-graph` | 1: Visio (VSDX) → graf | `src/run/vsdx-to-graph.xpl` | grafy |
| `vsdx-to-tei` | 1 + 2: VSDX → graf → TEI | `src/run/vsdx-to-tei.xpl` | grafy a TEI |

Etapa 3 (TEI → SVG) zatím skript nemá.

## Kdy který skript

- **`vsdx-to-graph`** – při ladění čtení kreseb z Visia: po změně souboru `.vsdx`, souboru `.relations.xml`
  nebo tolerancí, kdy chceme vidět problémy (`ft:issue`) a neprošlé kontroly grafu bez vytváření TEI.
- **`vsdx-to-tei`** – běžné spuštění: vytvoří najednou grafy i dokumenty TEI tabulí (grafy ukládá stejně jako
  `vsdx-to-graph`). Použijte ho, když jsou grafy bez problémů, nebo prostě vždy.

Oba vypisují souhrn (`ft:summary`, jeden `ft:table` na soubor; `vsdx-to-tei` přidává `ft:tei` s neprošlými
kontrolami TEI). Všechny tři tabule musí dát nula problémů a nula neprošlých kontrol.

## Vstupy a výstupy

Cesty relativně ke kořeni repozitáře; data jsou mimo repozitář, v `../local/` (neverzováno).

| Co | Obvyklé umístění | Parametr (PowerShell / Bash) |
| --- | --- | --- |
| Zdroje z Visia `<název>.vsdx` | `../local/family-tree/input/vsdx/` | `-InputDirectory` / `--input-directory` |
| Vztahy (odkazy do edice, doplněné vztahy) `<název>.relations.xml`, nepovinné | `../local/family-tree/input/relations/` | `-RelationsDirectory` / `--relations-directory` |
| TEI edice, proti němuž se kontrolují odkazy | `../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` | `-Edition` / `--edition`, `-NoEdition` / `--no-edition` |
| Graf `<název>.graph.xml` a jeho schematronový report `<název>.svrl.xml` | `../local/family-tree/output/graph/` | `vsdx-to-graph`: `-OutputDirectory` / `--output-directory`; `vsdx-to-tei`: `-GraphDirectory` / `--graph-directory` |
| TEI `<název>.xml` a jeho schematronový report `<název>.svrl.xml` (jen `vsdx-to-tei`) | `../local/family-tree/output/tei/` | `-TeiDirectory` / `--tei-directory` |
| Části načtené z archivu `<název>.vsdx.xml` (ladění) | ve výchozím stavu žádné | `-DebugPath` / `--debug-path` |

**Relativní cesty zadané v parametrech se vyhodnocují vůči `src/run/`** (složce pipeliny), ne vůči aktuální
složce: výchozí hodnoty jsou proto zapsány jako `../../../local/family-tree/…`.

## Parametry

Společné oběma skriptům (všechny nepovinné; bez nich platí výchozí hodnoty pipeliny):

| PowerShell | Bash | Význam | Výchozí |
| --- | --- | --- | --- |
| `-InputDirectory` | `--input-directory` | složka se soubory `.vsdx` | viz výše |
| `-RelationsDirectory` | `--relations-directory` | složka se soubory `.relations.xml`; nemusí existovat | viz výše |
| `-IncludeFilter` | `--include-filter` | regulární výraz, kterému musí odpovídat názvy souborů, např. `Tabule_II_` | `\.vsdx$` |
| `-SnapTolerance` | `--snap-tolerance` | největší vzdálenost (palce) volného konce spojnice od hrany boxu, aby se počítal jako dotyk | `0.1` |
| `-RowTolerance` | `--row-tolerance` | rezerva (palce) při testu, zda jsou dva manželé v jedné řadě | `0.2` |
| `-UnionDistance` | `--union-distance` | největší vzdálenost (palce) konce spojnice dítěte od středu manželské linky rodičů | `0.6` |
| `-Edition` | `--edition` | TEI edice pro kontrolu odkazů | viz výše |
| `-NoEdition` | `--no-edition` | edici nečíst; odkazy se převezmou bez kontroly | – |
| `-DebugPath` | `--debug-path` | složka pro mezivýsledky | žádná |
| `-Processor` | `--processor` | `morgana` (MorganaXProc-IIIse) nebo `calabash` (XML Calabash 3); stejné výsledky | `morgana` |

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

## Příklady

Spouštějte z kořene repozitáře:

```powershell
src/scripts/vsdx-to-tei.ps1                                              # grafy a TEI všech tabulí
src/scripts/vsdx-to-graph.ps1 -IncludeFilter 'Tabule_II_' -Processor calabash
src/scripts/vsdx-to-graph.ps1 -UnionDistance 0.4 -DebugPath ../../../local/family-tree/output/debug
src/scripts/vsdx-to-tei.ps1 -NoEdition
src/scripts/vsdx-to-tei.ps1 -TeiDirectory ../../../local/family-tree/output/tei-test -GroupPattern 'potomstvo|knížata'
```

Skripty potřebují `Morgana` nebo `xmlcalabash` na `PATH`. `Morgana` je dávkový soubor a cmd bere `|` jako
rouru: skripty kódují znaky zvláštní pro cmd jen v `-GroupPattern`, takže s Morganou se `|` v ostatních
hodnotách (např. `-IncludeFilter`) vyhněte, nebo použijte `-Processor calabash` (viz `docs/gotchas.md`).
