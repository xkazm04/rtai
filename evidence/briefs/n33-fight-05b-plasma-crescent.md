# n33 fight 05b: the plasma sword's wide sweep draws a clean crescent over its hit arc (item 5)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **55 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, background, log `build/n33/05b/commit.log`, poll; hook up to
12 min; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Cause (read it): `evidence/n33-fight/05-plasma/05a-cause.md` (+ `05a_measure.json`)
Under `--plasma-wide` (off) the hit arc is +-101 deg, 2.2 m + body, ticks 6-16. The fan (`MeleeSmearView._plasma_fan`,
`melee_smear_view.gd:173-181`) is a wedge 65 % of the blade thick (`PLASMA_IN` `:35`), amber alpha 0.8 with a 0.36
tail (`:20`, `:37`), 210 deg kept 40 frames (`:31-32`), lingers 8 + wipes 4 (`:33-34`), no ink rim; plus an 8 px
amber halo on the blade (`rivet_swipe.gd:16-19`). It is drawn about the GRIP (0.7-1.0 m off Rivet's pivot on facings
0, 4, 5, 6, 7), so from Rivet it covers only +-55..79 deg there: cops beside him are cut under no fan. A player sees a
wide amber flash, not a cut.

## Do (view only; NO change to the hit arc, sim, any digest; all of it only under `--plasma-wide`)
1. Levers 1-4 of the cause file: thin band (`PLASMA_IN` ~(0.78, 0.9)), tail alpha ~0.1, an ink outer edge like the
   other weapons' fans, span ~150 deg, linger ~3 frames. Tune to the bars.
2. Coverage: the fan's angular extent measured about Rivet's pivot covers the hit arc (+-101 deg) to within 10 deg in
   every facing (centre it on the pivot or extend it about the grip: your design, say which).
3. A probe (yours, under `project/dev/fight_n33/plasma/`) that renders one wide swing per facing (8 facings) at 32
   and 64 px/m and measures per facing: drawn arc about the pivot (deg), band thickness (px at 32), amber pixel count
   per tick and the ticks it is visible. Bars at 32 px/m: arc within +-10 deg of +-101 in 8/8 facings; band thickness
   <= 25 % of the blade's drawn length; amber visible <= 10 ticks per swing; an ink edge present. Before (HEAD at your
   start) | after table in `evidence/n33-fight/05-plasma/05b.md`.
4. LOOK before the commit: a strip of one swing at 64 px/m in facings 0, 2, 5 (Read them yourself, copy to
   `evidence/n33-fight/05-plasma/05b/`), one sentence: does it read as a crescent cut or a flash?
5. Take in play: `node tools/fight_n33/gauntlet_take.mjs` (read its header; `--blade-primary` drives
   `project/dev/fight_n33/gauntlet_take.gd` `BladePrimary`: add an env/flag there so it can hold the plasma sword, that
   dir is yours) with `--game-flags=--plasma-wide` on your commit beside the same seed/ticks with `--plasma-wide=off`,
   15-25 s, side by side 1920x1080, each half cropped around Rivet at 2x so the swing is visible, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32.mp4`; ffprobe; delete raw .avi. Also
   one 64 px/m still `.../05-plasma/plasma_wide_64.png`.
6. Tests: unit tests for the fan extent about the pivot and the band thickness; `run_unit --changed` green; lint clean
   (fix lint and format findings in your own edit and go on); mutate `melee_smear_view.gd --max=15 --lines=<changed>
   --tests=<yours>`, quote it. Do NOT flip the flag's default (the owner decides); write in `05b.md` your evidence for on/off.

## Owned files (allowlist)
`project/features/player/melee_smear_view.gd`, `project/features/characters/rivet_swipe.gd` (the plasma halo lines),
`project/dev/fight_n33/**`, tests `project/tests/unit/test_melee_smear*.gd`, `test_plasma*.gd` (+ `.uid`),
`tools/debt/baseline.json` (tool only), `evidence/n33-fight/05-plasma/05b*`, `build/n33/05b/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/**`. Forbidden: `melee_weapons.json`, `melee_sweep.gd`,
`melee_hit.gd` (sim), locomotion, `features/combat/ai/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`.
Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: commits, the 8-facing table before|after, look sentence, film + still paths and durations, tests, mutate. END.
