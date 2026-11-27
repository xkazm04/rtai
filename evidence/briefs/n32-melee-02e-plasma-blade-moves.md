# n32 melee 02e: under --plasma-wide the plasma BLADE itself sweeps the wide arc (view only, flag off)

Hard stop: report and END **at 03:55** (run `date +%H:%M` first). Commit the code by **03:38** at the latest (the
pre-commit hook can take ~10 min; never end with a commit in the hook). First commit earlier if a part is green.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## The owner (verbatim)
"Plasma sword after the fix: Draw a wider sweep and hit that". The hit side is done (flag `MeleeHit.plasma_wide`,
`sweep_arc_wide_deg` [-101, 101] = the `MeleeSwing` sweep curve; group of 4: 4.0 hits/swing). The DRAWING is not.

## What is known (read these first: `evidence/n32-melee/02-plasma/before.md`, `wide.md`, `git show c30f55b94 df90d77df`)
- With the drawn figure, the plasma sword is drawn by the baked strip cells: `RivetWindup.path_or`
  (`project/features/characters/rivet_windup.gd:56-80`) shows a wind-up cell, then the strike cell, ONE still with the
  blade fixed (~99 deg painted arc at facing 0). `RivetStrips.hides_held` (`rivet_strips.gd:143`) hides the held
  sprite because the strip owns the weapon; NO_ARC (`:34`, the baton) does not help: the baton's strike cell also draws
  its weapon and only `MeleeSmearView` sweeps.
- 02b/02c's crescent (`RivetSwipeView` over the strike cell, amber) was LOOKED at
  (`evidence/n32-melee/02-plasma/look_64_off_on.png`, top row off, bottom on, ticks 6/10/13 facing 0): a flat amber
  sliver detached from a blade that never moves; it jumps ~140 deg in 4 ticks and is gone at tick 13. It does not
  read as a sweep. Drawn p5-p95 with the flag: f0 -68..+42, f90 -95..+37, f315 -86..+44 (bar: within 10 deg of +-101).
- `RivetHeldView` (`project/features/player/rivet_held_view.gd`) already poses a held weapon sprite along
  `MeleeSwing.angle` (the +-101 sweep curve, `melee_swing.gd:19,42`), and `MeleeSmearView`
  (`features/player/melee_smear_view.gd`) draws a 6-tick smear behind it. Both are hidden/unseen for the plasma
  sword today because the strip owns the weapon.

## Deliver (flag `--plasma-wide` only; flag off = byte-identical behaviour)
1. Find the narrowest change so that, with `MeleeHit.plasma_wide` on, during the plasma sword's cut window the BLADE
   visibly rotates through the sweep curve, attached to Rivet's hands, and no second fixed blade shows. The likely
   shape (verify by reading; pick a better one if the code says so): for the plasma strike ticks, the body shows a
   cell WITHOUT the baked blade (the unarmed/hands strike or idle body cell of the same octant, whichever exists in
   the strip set: `RivetStrips.has_file`), `hides_held` returns false so `RivetHeldView` draws the plasma held sprite
   rotated by `MeleeSwing.angle`, and `MeleeSmearView` draws the smear behind it tinted plasma amber
   (`PLASMA_AMBER` (1.0, 0.8, 0.22) from 02b). Drop the 02b crescent for plasma if the smear replaces it.
   Colour law: never red, teal or vermilion. The windup cell may stay as it is.
2. LOOK before committing: a 64 px/m still at facing 0, ticks 6 / 10 / 13 (and one at facing 90), flag on, through
   the windowed probe `project/dev/melee_n32/plasma_group.tscn` or `tools/melee/blade_volume.mjs --game-flags=--plasma-wide`
   (read their headers; render to `build/n32/02-plasma/e/`). Read the PNGs yourself. Bar: the blade is at three
   clearly different angles spanning >= 150 deg across the three ticks, held in the hands, one blade only. If it
   reads wrong, fix and re-shoot before committing.
3. Tests: extend `project/tests/unit/test_plasma_wide.gd` (flag on: plasma `hides_held` false during the cut, the
   body path is the bladeless cell; flag off: unchanged; katana/chainsaw/baton unchanged), run
   `node tools/tests/run_unit.mjs --select=test_plasma_wide,<tests naming RivetStrips, RivetWindup, RivetHeldView,
   MeleeSmearView, RivetSwipe: grep them>`, `node tools/lint/lint.mjs`. Commit (stage per path, `git commit -- <paths>`).
4. If time remains after the commit: `node tools/melee/blade_volume.mjs --label=n32-02e --weapons=plasma_sword
   --game-flags=--plasma-wide,--melee-sweep --out=evidence/n32-melee/02-plasma/volumes-e` and report drawn p5-p95 at
   facings 0/90/315 against the bar (within 10 deg of -101..+101) and drawn-not-hit / hit-not-drawn in front.

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock `build/n31/godot.lock`
  (one Godot per lane): builder 01g also uses it (a short unit run, then `round_clips.mjs` ~20 min from ~03:25).
  Tools that take the lock themselves: do not hold it around them. Your own direct runs: create it exclusively
  `02e <pid> <HH:MM>` when free, remove it in a trap; while another tag holds it, WAIT (poll 30 s); never remove a
  live lock; a lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be removed. Windowed
  `--position 0,1440`, `--rendering-driver d3d12`. Never kill a process you did not start. `mem-budget: waiting` = wait.
  If the lock is busy when you need a still, prefer the 3-tick still over the blade_volume run.
- **Allowlist**: `project/features/characters/rivet_strips.gd`, `rivet_windup.gd`, `rivet_swipe.gd`,
  `project/features/player/rivet_held_view.gd`, `melee_smear_view.gd`, `rivet_swipe_view.gd`, `melee_hit.gd` (read the
  flag only), `project/tests/unit/test_plasma_wide.gd`, `project/dev/melee_n32/plasma_*`, `tools/melee/blade_volume*.mjs`
  (fix-only), `evidence/n32-melee/02-plasma/**`, `build/n32/02-plasma/**`. Anything else: stop and report a NEED.
  Forbidden: `shot_draw.gd`, `enemy_round_look.gd`, `stage_audio.gd`, `audio_cues.json` (01g), other lanes' files
  (`features/combat/ai/**`, `features/combat/squad/**`, `features/souls/**`, `boot/prologue/**`, `dev/gauntlet/**`,
  `tools/gauntlet/**`), any `.png` art, `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Typed GDScript, files <= 300 lines, functions <= 40, <= 5 params, `Log` not print. Fix lint and format findings in
  your own edit and go on.

## End with a report
Commit sha(s); the cause you confirmed and the change (file:line); the still paths and what YOU see in them (angles at
the three ticks, one blade or two, hands attached?); the blade_volume numbers if run; what is not done. Then END.
