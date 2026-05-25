# AT-Mechanic — Aliens Technology

> Script job meccanico per FiveM — ESX & QBCore
> Versione 1.0.0 | Sviluppato da Aliens Technology

---

## Requisiti

- [`ox_lib`](https://github.com/overextended/ox_lib) — versione minima testata: **3.x**
- [`ox_target`](https://github.com/overextended/ox_target) — versione minima testata: **3.x**
- [`ox_inventory`](https://github.com/overextended/ox_inventory) — versione minima testata: **2.x**
- [`oxmysql`](https://github.com/overextended/oxmysql) — versione minima testata: **2.x**
- **MySQL 5.7+** oppure **MariaDB 10.3+**
- Framework: **ESX** (qualsiasi versione moderna) oppure **QBCore**

---

## Installazione

1. Scarica e copia la cartella `at-mechanic` nella directory `resources/` del tuo server FiveM.
2. Aggiungi `ensure at-mechanic` nel file `server.cfg`, **dopo** le righe di avvio delle dipendenze:

```cfg
ensure oxmysql
ensure ox_lib
ensure ox_target
ensure ox_inventory
ensure at-mechanic
```

3. Avvia il server — le tabelle `mechanic_employees` e `mechanic_society` vengono create automaticamente nel database al primo avvio, senza necessità di importare SQL manualmente.
4. Apri `config/config.lua` e configura lo script secondo le istruzioni nella sezione **Configurazione** qui sotto.

---

## Configurazione

Tutte le opzioni si trovano in `config/config.lua`.

| Variabile | Default | Descrizione |
|---|---|---|
| `Config.Framework` | `'esx'` | Framework utilizzato. Valori accettati: `'esx'` oppure `'qb'` |
| `Config.Locale` | `'it'` | Lingua dell'interfaccia. Valori accettati: `'it'` (italiano) oppure `'en'` (inglese) |
| `Config.Debug` | `false` | Se `true` stampa messaggi di debug in console tramite `lib.print.debug` |
| `Config.JobName` | `'mechanic'` | Nome del job nel database del framework (deve corrispondere esattamente) |
| `Config.SocietyName` | `'mechanic'` | Nome della riga nella tabella `mechanic_society` per la cassa officina |
| `Config.DutyCommand` | `'mduty'` | Comando chat per timbrare entrata/uscita (usabile in alternativa al marker) |
| `Config.BossGrade` | `3` | Grado minimo (incluso) che dà accesso al menu gestione boss |
| `Config.StashName` | `'mechanic_stash'` | Identificatore dello stash ox_inventory del magazzino ricambi |
| `Config.StashSlots` | `50` | Numero di slot del magazzino ricambi |
| `Config.StashWeight` | `100000` | Peso massimo (in grammi) del magazzino ricambi |
| `Config.RepairItems.full.item` | `'toolbox'` | Item richiesto nello stash per eseguire la riparazione completa |
| `Config.RepairItems.full.count` | `1` | Quantità dell'item richiesta per la riparazione completa |
| `Config.RepairItems.wheel.item` | `'tyre_kit'` | Item richiesto nello stash per riparare le ruote |
| `Config.RepairItems.wheel.count` | `1` | Quantità dell'item richiesta per le ruote |
| `Config.RepairItems.wash.item` | `nil` | Item richiesto per il lavaggio (nil = nessun item necessario) |
| `Config.RepairPrices.full` | `500` | Prezzo addebitato al cliente per la riparazione completa (€) |
| `Config.RepairPrices.wheel` | `150` | Prezzo addebitato al cliente per la riparazione delle ruote (€) |
| `Config.RepairPrices.wash` | `50` | Prezzo addebitato al cliente per il lavaggio (€) |
| `Config.TuningPrices.color` | `500` | Costo del cambio colore primario nel menu tuning (€) |
| `Config.TuningPrices.color2` | `300` | Costo del cambio colore secondario nel menu tuning (€) |
| `Config.TuningPrices.wheels` | `1500` | Costo della modifica cerchi nel menu tuning (€) |
| `Config.TuningPrices.pearlescent` | `800` | Costo del colore perlato nel menu tuning (€) |
| `Config.TuningPrices.neon` | `600` | Costo dell'attivazione/modifica neon underglow (€) |
| `Config.TuningPrices.turbo` | `3500` | Costo dell'installazione turbo (€) |
| `Config.TuningPrices.xenon` | `800` | Costo dei fari xenon (€) |
| `Config.TuningPrices.tint` | `300` | Costo della tinta finestrini (€) |
| `Config.TuningPrices.plate_style` | `200` | Costo del cambio stile targa (€) |
| `Config.TuningPrices.plate_text` | `100` | Costo del cambio testo targa (€) |
| `Config.TuningPrices.mod_base` | `400` | Base di costo per ogni modifica slot (moltiplicata per l'indice del mod) |

### Coordinate marker

Le coordinate in `Config.Markers` (duty, boss, stash) e in `Config.Blip` sono impostate sui default dell'officina stock di GTA V. **Devi cambiarle** con le coordinate dell'MLO officina installato sul tuo server. Ogni voce accetta un `vector3(x, y, z)` e un campo `size` per le dimensioni della zona interattiva.

---

## Gradi e stipendi

I gradi si configurano nella tabella `Config.Grades` in `config/config.lua`. Ogni voce è indicizzata con il numero di grado (partendo da `0`).

| Grado | Label | Stipendio orario |
|---|---|---|
| 0 | Apprendista | € 150 |
| 1 | Junior | € 250 |
| 2 | Senior | € 400 |
| 3 | Capo | € 600 |

- Il grado boss è definito da `Config.BossGrade` (default: `3`). Tutti i gradi **uguali o superiori** a questo valore hanno accesso al menu gestione.
- Lo stipendio viene erogato tramite il sistema salary nativo del framework scelto (ESX o QBCore), non è gestito internamente da questo script.
- Puoi aggiungere o rimuovere gradi modificando la tabella `Config.Grades`. Assicurati che `Config.BossGrade` punti sempre a un grado esistente.

---

## Comandi

| Comando | Descrizione | Chi può usarlo |
|---|---|---|
| `/<DutyCommand>` (default: `/mduty`) | Timbra entrata o uscita dal servizio. Equivalente all'interazione sul marker duty | Solo giocatori con job `mechanic` |

### Interazioni ox_target

Le seguenti non sono comandi chat ma **interazioni contestuali** attivabili avvicinandosi alle zone o ai veicoli:

| Interazione | Dove | Descrizione | Chi la vede |
|---|---|---|---|
| Timbra entrata/uscita | Marker duty (zona verde) | Imposta lo stato di servizio del giocatore | Job `mechanic` |
| Menu gestione | Marker boss (zona arancione) | Apre il pannello per assumere, licenziare, promuovere dipendenti e gestire la cassa | Grado ≥ `Config.BossGrade` |
| Magazzino ricambi | Marker stash (zona blu) | Apre l'inventario stash ox_inventory per gestire i ricambi | Job `mechanic` + in servizio |
| Ripara veicolo | Qualsiasi veicolo (globale) | Riparazione completa — richiede item `toolbox` nello stash | Job `mechanic` + in servizio |
| Ripara ruote | Qualsiasi veicolo (globale) | Ripara tutte le ruote — richiede item `tyre_kit` nello stash | Job `mechanic` + in servizio |
| Lava veicolo | Qualsiasi veicolo (globale) | Rimuove sporcizia e decalcomanie | Job `mechanic` + in servizio |
| Tuning veicolo | Qualsiasi veicolo (globale) | Apre il pannello NUI per personalizzare colori, cerchi, neon, mod e targa | Job `mechanic` + in servizio |

---

## Permessi ox_target

Tutte le interazioni usano `ox_target` e sono rese visibili automaticamente solo ai giocatori con il job e il grado corretti tramite la funzione `canInteract`. **Non è necessaria alcuna configurazione aggiuntiva** nei file di ox_target.

Le tre zone statiche usano `ox_target:addBoxZone` con le seguenti coordinate di default:

| Zona | Coordinate default | Come modificarle |
|---|---|---|
| Duty (timbra turno) | `362.0, -2078.0, 21.0` | Cambia `Config.Markers.duty.coords` in `config.lua` |
| Boss (gestione) | `364.0, -2075.0, 21.0` | Cambia `Config.Markers.boss.coords` in `config.lua` |
| Stash (magazzino) | `366.0, -2072.0, 21.0` | Cambia `Config.Markers.stash.coords` in `config.lua` |

Le interazioni sui veicoli usano `ox_target:addGlobalVehicle` e non richiedono coordinate — sono attive su tutti i veicoli nel raggio di interazione standard di ox_target.

---

## Struttura file

```
at-mechanic/
├── fxmanifest.lua          — Manifest della risorsa FiveM (versione, dipendenze, file)
├── config/
│   ├── config.lua          — Configurazione principale (framework, prezzi, marker, gradi)
│   └── locales/
│       ├── it.lua          — Stringhe in italiano
│       └── en.lua          — Stringhe in inglese
├── bridge/
│   ├── cl_bridge.lua       — Bridge client ESX/QBCore (job, grade, notify)
│   └── sv_bridge.lua       — Bridge server ESX/QBCore (player, money, identifier)
├── client/
│   ├── cl_main.lua         — Blip, zone ox_target, comando duty, evento dutyUpdate
│   ├── cl_job.lua          — Toggle duty, boss menu, lista dipendenti, cassa
│   ├── cl_repair.lua       — Riparazione veicoli con animazioni e lib.progressBar
│   └── cl_tuning.lua       — Menu tuning NUI: build dati, NUI callbacks, revert
├── server/
│   ├── sv_main.lua         — Creazione tabelle DB, reset duty all'avvio
│   ├── sv_job.lua          — Events: duty, employees, hire, fire, grade, society, repair
│   └── sv_tuning.lua       — Callback payTuning con verifica fondi e accredito cassa
└── nui/
    ├── index.html          — Struttura HTML del pannello tuning
    ├── style.css           — Design dark neon Aliens Technology (vanilla CSS)
    └── app.js              — Logica NUI: categorie, preview live, 160 colori GTA, costo
```

---

## Domande frequenti

**Lo script funziona con QBCore e ox_inventory insieme?**
Sì. Imposta `Config.Framework = 'qb'` in `config.lua`. ox_inventory è sempre richiesto come dipendenza indipendentemente dal framework, poiché gestisce sia lo stash ricambi che la verifica degli item per le riparazioni.

**Le tabelle del database non vengono create al primo avvio.**
Verifica che `oxmysql` sia avviato *prima* di `at-mechanic` nel tuo `server.cfg`. L'ordine corretto è: `oxmysql` → `ox_lib` → `ox_target` → `ox_inventory` → `at-mechanic`. Se il problema persiste, controlla i log del server per errori SQL.

**Il menu tuning mostra alcune categorie vuote o slot senza opzioni.**
È il comportamento atteso. Il menu si costruisce dinamicamente leggendo i mod slot disponibili per il veicolo target. I veicoli vanilla di GTA V possono avere pochi slot abilitati; i veicoli modded ne hanno di più. Gli slot senza opzioni non vengono mostrati.

**Posso cambiare i prezzi del tuning e delle riparazioni?**
Sì. Tutti i prezzi si trovano in `Config.TuningPrices` e `Config.RepairPrices` in `config/config.lua`. Le modifiche hanno effetto immediato al prossimo avvio della risorsa (o con `ensure at-mechanic`).

**Il costo del tuning o della riparazione non viene addebitato al cliente.**
Verifica che il proprietario del veicolo sia **online sullo stesso server** nel momento in cui il meccanico conferma la lavorazione. Il pagamento viene gestito lato server tramite il source del proprietario; se il giocatore è disconnesso la transazione viene annullata e il meccanico riceve un messaggio di errore.

**Come aggiungo una seconda officina o location?**
La versione 1.0.0 supporta una sola officina (single-shop). Una seconda location richiederebbe la duplicazione manuale dei marker in `Config.Markers` e delle zone ox_target in `cl_main.lua`. Il supporto multi-officina nativo è previsto per una versione futura.

**Come resetto il turno di tutti i dipendenti senza riavviare il server?**
Esegui la query `UPDATE mechanic_employees SET on_duty = 0;` direttamente nel database, oppure riavvia la risorsa con `ensure at-mechanic` dalla console del server — il reset viene eseguito automaticamente a ogni avvio della risorsa.

---

## Licenza

Questo script è distribuito sotto **licenza proprietaria Aliens Technology**.

È vietata la ridistribuzione, la rivendita o la modifica senza autorizzazione scritta da parte di Aliens Technology. Acquistando questo script hai diritto a utilizzarlo su **un solo server FiveM**. Per licenze multi-server contatta direttamente Aliens Technology.

---
---

# AT-Mechanic — Aliens Technology

> Mechanic job script for FiveM — ESX & QBCore
> Version 1.0.0 | Developed by Aliens Technology

---

## Requirements

- [`ox_lib`](https://github.com/overextended/ox_lib) — minimum tested version: **3.x**
- [`ox_target`](https://github.com/overextended/ox_target) — minimum tested version: **3.x**
- [`ox_inventory`](https://github.com/overextended/ox_inventory) — minimum tested version: **2.x**
- [`oxmysql`](https://github.com/overextended/oxmysql) — minimum tested version: **2.x**
- **MySQL 5.7+** or **MariaDB 10.3+**
- Framework: **ESX** (any modern version) or **QBCore**

---

## Installation

1. Download and copy the `at-mechanic` folder into the `resources/` directory of your FiveM server.
2. Add `ensure at-mechanic` to your `server.cfg` file, **after** the dependency start lines:

```cfg
ensure oxmysql
ensure ox_lib
ensure ox_target
ensure ox_inventory
ensure at-mechanic
```

3. Start the server — the tables `mechanic_employees` and `mechanic_society` are created automatically in the database on first launch, with no manual SQL import required.
4. Open `config/config.lua` and configure the script according to the **Configuration** section below.

---

## Configuration

All options are located in `config/config.lua`.

| Variable | Default | Description |
|---|---|---|
| `Config.Framework` | `'esx'` | Framework in use. Accepted values: `'esx'` or `'qb'` |
| `Config.Locale` | `'it'` | Interface language. Accepted values: `'it'` (Italian) or `'en'` (English) |
| `Config.Debug` | `false` | If `true`, prints debug messages to console via `lib.print.debug` |
| `Config.JobName` | `'mechanic'` | Job name in the framework database (must match exactly) |
| `Config.SocietyName` | `'mechanic'` | Row name in the `mechanic_society` table for the workshop funds |
| `Config.DutyCommand` | `'mduty'` | Chat command to clock in/out (alternative to the marker interaction) |
| `Config.BossGrade` | `3` | Minimum grade (inclusive) that grants access to the boss management menu |
| `Config.StashName` | `'mechanic_stash'` | Identifier for the ox_inventory stash of the parts storage |
| `Config.StashSlots` | `50` | Number of slots in the parts stash |
| `Config.StashWeight` | `100000` | Maximum weight (in grams) of the parts stash |
| `Config.RepairItems.full.item` | `'toolbox'` | Item required in the stash to perform a full repair |
| `Config.RepairItems.full.count` | `1` | Quantity of the item required for a full repair |
| `Config.RepairItems.wheel.item` | `'tyre_kit'` | Item required in the stash to repair tyres |
| `Config.RepairItems.wheel.count` | `1` | Quantity of the item required for tyre repair |
| `Config.RepairItems.wash.item` | `nil` | Item required for a wash (nil = no item needed) |
| `Config.RepairPrices.full` | `500` | Price charged to the client for a full repair ($) |
| `Config.RepairPrices.wheel` | `150` | Price charged to the client for tyre repair ($) |
| `Config.RepairPrices.wash` | `50` | Price charged to the client for a wash ($) |
| `Config.TuningPrices.color` | `500` | Cost of changing the primary colour in the tuning menu ($) |
| `Config.TuningPrices.color2` | `300` | Cost of changing the secondary colour in the tuning menu ($) |
| `Config.TuningPrices.wheels` | `1500` | Cost of changing wheels in the tuning menu ($) |
| `Config.TuningPrices.pearlescent` | `800` | Cost of pearlescent colour in the tuning menu ($) |
| `Config.TuningPrices.neon` | `600` | Cost of enabling/modifying neon underglow ($) |
| `Config.TuningPrices.turbo` | `3500` | Cost of turbo installation ($) |
| `Config.TuningPrices.xenon` | `800` | Cost of xenon headlights ($) |
| `Config.TuningPrices.tint` | `300` | Cost of window tint ($) |
| `Config.TuningPrices.plate_style` | `200` | Cost of changing the licence plate style ($) |
| `Config.TuningPrices.plate_text` | `100` | Cost of changing the licence plate text ($) |
| `Config.TuningPrices.mod_base` | `400` | Base cost per mod slot change (multiplied by the mod index) |

### Marker coordinates

The coordinates in `Config.Markers` (duty, boss, stash) and `Config.Blip` are set to the defaults of the stock GTA V garage. **You must change them** to match the coordinates of the workshop MLO installed on your server. Each entry accepts a `vector3(x, y, z)` and a `size` field for the interaction zone dimensions.

---

## Grades and salaries

Grades are configured in the `Config.Grades` table in `config/config.lua`. Each entry is indexed by grade number, starting from `0`.

| Grade | Label | Hourly salary |
|---|---|---|
| 0 | Apprendista (Apprentice) | $ 150 |
| 1 | Junior | $ 250 |
| 2 | Senior | $ 400 |
| 3 | Capo (Boss) | $ 600 |

- The boss grade is defined by `Config.BossGrade` (default: `3`). All grades **equal to or above** this value have access to the management menu.
- Salaries are paid through the native salary system of the chosen framework (ESX or QBCore) and are not managed internally by this script.
- You can add or remove grades by editing the `Config.Grades` table. Always make sure `Config.BossGrade` points to an existing grade.

---

## Commands

| Command | Description | Who can use it |
|---|---|---|
| `/<DutyCommand>` (default: `/mduty`) | Clocks in or out of duty. Equivalent to the interaction on the duty marker | Players with job `mechanic` only |

### ox_target interactions

The following are not chat commands but **contextual interactions** triggered by approaching zones or vehicles:

| Interaction | Location | Description | Who sees it |
|---|---|---|---|
| Clock in/out | Duty marker (green zone) | Sets the player's duty status | Job `mechanic` |
| Management menu | Boss marker (orange zone) | Opens the panel to hire, fire, promote employees and manage funds | Grade ≥ `Config.BossGrade` |
| Parts stash | Stash marker (blue zone) | Opens the ox_inventory stash to manage spare parts | Job `mechanic` + on duty |
| Repair vehicle | Any vehicle (global) | Full repair — requires `toolbox` item in the stash | Job `mechanic` + on duty |
| Repair tyres | Any vehicle (global) | Repairs all tyres — requires `tyre_kit` item in the stash | Job `mechanic` + on duty |
| Wash vehicle | Any vehicle (global) | Removes dirt and decals | Job `mechanic` + on duty |
| Vehicle tuning | Any vehicle (global) | Opens the NUI panel to customise colours, wheels, neon, mods and plate | Job `mechanic` + on duty |

---

## ox_target permissions

All interactions use `ox_target` and are automatically made visible only to players with the correct job and grade via the `canInteract` function. **No additional configuration is required** in the ox_target files.

The three static zones use `ox_target:addBoxZone` with the following default coordinates:

| Zone | Default coordinates | How to change them |
|---|---|---|
| Duty (clock in/out) | `362.0, -2078.0, 21.0` | Change `Config.Markers.duty.coords` in `config.lua` |
| Boss (management) | `364.0, -2075.0, 21.0` | Change `Config.Markers.boss.coords` in `config.lua` |
| Stash (parts storage) | `366.0, -2072.0, 21.0` | Change `Config.Markers.stash.coords` in `config.lua` |

Vehicle interactions use `ox_target:addGlobalVehicle` and require no coordinates — they are active on all vehicles within ox_target's standard interaction radius.

---

## File structure

```
at-mechanic/
├── fxmanifest.lua          — FiveM resource manifest (version, dependencies, files)
├── config/
│   ├── config.lua          — Main configuration (framework, prices, markers, grades)
│   └── locales/
│       ├── it.lua          — Italian strings
│       └── en.lua          — English strings
├── bridge/
│   ├── cl_bridge.lua       — Client-side ESX/QBCore bridge (job, grade, notify)
│   └── sv_bridge.lua       — Server-side ESX/QBCore bridge (player, money, identifier)
├── client/
│   ├── cl_main.lua         — Blip, ox_target zones, duty command, dutyUpdate event
│   ├── cl_job.lua          — Duty toggle, boss menu, employee list, society funds
│   ├── cl_repair.lua       — Vehicle repair with animations and lib.progressBar
│   └── cl_tuning.lua       — Tuning NUI: data builder, NUI callbacks, revert logic
├── server/
│   ├── sv_main.lua         — DB table creation, duty reset on resource start
│   ├── sv_job.lua          — Events: duty, employees, hire, fire, grade, society, repair
│   └── sv_tuning.lua       — payTuning callback with fund check and society deposit
└── nui/
    ├── index.html          — HTML structure of the tuning panel
    ├── style.css           — Dark neon Aliens Technology design (vanilla CSS)
    └── app.js              — NUI logic: categories, live preview, 160 GTA colours, cost
```

---

## FAQ

**Does the script work with QBCore and ox_inventory together?**
Yes. Set `Config.Framework = 'qb'` in `config.lua`. ox_inventory is always required as a dependency regardless of the framework, since it manages both the parts stash and item checks for repairs.

**The database tables are not created on first launch.**
Make sure `oxmysql` is started *before* `at-mechanic` in your `server.cfg`. The correct order is: `oxmysql` → `ox_lib` → `ox_target` → `ox_inventory` → `at-mechanic`. If the issue persists, check the server logs for SQL errors.

**The tuning menu shows empty categories or slots with no options.**
This is expected behaviour. The menu is built dynamically by reading the mod slots available on the target vehicle. Vanilla GTA V vehicles may have few enabled slots; modded vehicles have more. Slots with no options are not shown.

**Can I change the tuning and repair prices?**
Yes. All prices are found in `Config.TuningPrices` and `Config.RepairPrices` in `config/config.lua`. Changes take effect at the next resource start (or with `ensure at-mechanic`).

**The tuning or repair cost is not charged to the client.**
Make sure the vehicle owner is **online on the same server** at the moment the mechanic confirms the job. Payment is handled server-side using the owner's source; if the player is disconnected, the transaction is cancelled and the mechanic receives an error notification.

**How do I add a second garage location?**
Version 1.0.0 supports a single garage (single-shop). A second location would require manually duplicating the marker entries in `Config.Markers` and the ox_target zones in `cl_main.lua`. Native multi-shop support is planned for a future release.

**How do I reset all employees' duty status without restarting the server?**
Run the query `UPDATE mechanic_employees SET on_duty = 0;` directly in the database, or restart the resource with `ensure at-mechanic` from the server console — the reset runs automatically every time the resource starts.

---

## License

This script is distributed under the **Aliens Technology proprietary licence**.

Redistribution, resale or modification without written authorisation from Aliens Technology is strictly prohibited. By purchasing this script you are entitled to use it on **one FiveM server only**. For multi-server licences please contact Aliens Technology directly.
