# swjs-splitter

A LiveSplit auto-splitter for **Star Wars Jedi: Survivor** (PC, Steam).

It starts the timer when you gain control of Cal after the intro, and splits at the points you
tick for your category.

## Read-only

The script **only reads** the game's memory. It never writes to it, patches the game's code or
injects anything into the game. It uses only what comes with LiveSplit: no extra downloads or
helper libraries.

## What it does and doesn't do

- **Auto-start:** when you gain control of Cal after the intro (new game).
- **Auto-split:** at the split points ticked in its settings.
- **No auto-reset**, and **no load removal** yet: time it as real time.

## Supported

- Jedi: Survivor on **Steam**, build 15643690. Other stores and other game versions aren't
  tested.
- Categories with their own route, NJ and NJ+: **Any% Restricted**, **Any% Unrestricted** and
  **No Early Tanalorr - Restricted**. **Custom** lists every split point for anything else.

## Setup

1. In LiveSplit: right-click → **Edit Splits**, set the game name to **Star Wars Jedi:
   Survivor**, and press **Activate**. LiveSplit downloads the script for you.
2. Press **Settings** next to it.
3. Under **Route**, tick **one** route and untick the others. **Any% Restricted is ticked by
   default**, so untick it if you run something else: splits from every ticked route fire.
4. Each route's splits are listed under it, with a sensible set pre-ticked. Tick or untick to
   match your splits.
5. Your splits file needs one segment per ticked split, plus one per planet you leave if **All
   planet travels** is on (it is by default), in the order they happen in your run.
6. Start a new game.

### Manual setup (instead of Activate)

To use a copy of the script you downloaded yourself, for example to try a newer version:

1. Download `swjs-autosplitter.asl` from this repository.
2. In LiveSplit: right-click → **Edit Layout** → **+** → Control → **Scriptable Auto Splitter**.
3. Open its settings, point **Script Path** at the file, and tick **Start** and **Split**.
4. Leave **Activate** in Edit Splits off, so only one copy of the script runs.
5. Then pick your route as in steps 3–6 above.

LiveSplit reloads the script whenever the file changes, so don't replace it mid-run.

## Routes

Each route lists every split point for that category. These are ticked by default:

| Route | Ticked by default |
|---|---|
| **Any% Restricted** | TinBin, Early Bode, Cable, Southern Reach, Early Tanalorr, Rehab Tower, Kobolorr End, GG |
| **Any% Unrestricted** | TinBin, NFT, Southern Reach, Early Tanalorr, Rehab Tower, Kobolorr End, GG |
| **No Early Tanalorr - Restricted** | TinBin, Early Bode, Focus, Slow (Death Warp), Cable, Relter Tame End, Nekko Tame End, Imperial Post Completion, Dagan 3, Lucrehulk, Lift/Slam, Archive, Intended Cere, Siege, Darth Vader, Dark Side Slow, Tanalorr, GG |
| **Custom** | Nothing: every split point is listed, unticked |

Leaving each planet comes from **All planet travels** (below), not from the routes. Splits
marked **(NJ+)** only happen in NJ+ runs: every route lists **Skills (NJ+)**, unticked, so
tick it for an NJ+ run.

## Options

- **All planet travels** (on by default): splits **every** time you leave a planet. Leaving
  Coruscant splits when the final Coruscant cutscene (takeoff) is skipped or ends; every other
  planet splits when hyperspace loads.
- **Meditation splits: split when LEAVING** (off by default): meditation-point splits (e.g.
  Southern Reach) fire when you sit down. Tick this to split when you press exit on the
  meditation menu instead.
- **Quit-out splits: split when the RELOG finishes** (off by default): quit-out splits (e.g.
  Kobolorr End) fire when you quit out. Tick this to split when the relog finishes loading
  instead.

## License

MIT: see [LICENSE](LICENSE). Anyone may use, change, fork and host the script, keeping the
copyright notice.

## Credits

Thanks to **Xero**: his Jedi: Survivor load remover and auto-splitter
([jonetiz/JediSurvivor-Autosplitter](https://github.com/jonetiz/JediSurvivor-Autosplitter))
inspired this project. swjs-splitter is a separate, read-only implementation and doesn't use
his code.
