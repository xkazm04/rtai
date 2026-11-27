# n32 melee 02b: the plasma sword draws a wide sweep and hits that (behind a flag, off)

Hard stop: report and END **at 02:40** (the session dies at 02:47 and you die with it). Commit by **02:28**
(the pre-commit hook can take ~10 min: start the commit by then, never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## The owner (verbatim)
"Plasma sword after the fix: Draw a wider sweep and hit that".

## What 02a found (commit eebabc9b6, `evidence/n32-melee/02-plasma/before.md`: read it)
- The plasma sword in the drawn figure is NOT in `RivetStrips.NO_ARC` (`features/characters/rivet_strips.gd:34`),
  so `hides_held` hides the held sprite; what shows is the baked strike cell (`features/characters/rivet_windup.gd:56-80`)
  with a painted arc of ~99 deg (p5-p95 -60..+39 at facing 0). The `MeleeSwing.angle` curve (+-101.5 deg from
  `cone_dot` -0.2) never reaches the screen.
- `RivetSwipeView` (`features/player/rivet_swipe_view.gd`) already draws a tapered ink-edged crescent that trails
  the swing's lead angle (`MeleeSwing`) about the aim, for strikes whose cell cannot show the arc
  (`RivetSwipe.needs_arc`, `features/characters/rivet_swipe.gd`). The hit arc is the data clamp
  `sweep_arc_deg` [-48, 41] of `plasma_sword.swing` in `data/tables/melee_weapons.json` (read in `features/player/melee_hit.gd:55`).
- Group of 4 dummies at 1.6 m (+-80/+-27 deg): today 2.0 hits/swing, old cone 4.0.

## Deliver (code + data + test, NO measurement films in this call)
1. A launch flag `--plasma-wide` (declare in `boot/launch_args.gd` `KNOWN_FLAGS`, one appended line; accept the debt
   rise with `node tools/debt/debt.mjs --update --accept-regression="--plasma-wide for n32 melee"`), **off by default**.
   When on, for the plasma sword only:
   a. `RivetSwipe.needs_arc` (or the narrowest equivalent) returns true so `RivetSwipeView` draws its crescent over
      the strike cell for the swing's cut, sweeping the `MeleeSwing` curve (~+101 -> -101 deg). Make it read as the
      plasma blade's sweep, not a cream ribbon: tint it from the plasma blade's own colour (sample the strike cell's
      painted arc), widen it if needed; colour law: never red, teal or vermilion. One `const` per value.
   b. The hit clamp uses a second data value in the same row, `sweep_arc_wide_deg` (add it to the schema
      `data/schemas/melee_weapons.schema.json` if the schema is strict), set to the crescent's drawn angle range
      (compute it from `MeleeSwing.angle` over the cut ticks, rounded to whole degrees; write how you got it in the doc line).
   With the flag off nothing changes (digests, the strike cell, the hit arc).
2. GUT unit test `project/tests/unit/test_plasma_wide.gd` (+ `.uid` from a Godot `--import`, never hand-written):
   flag off -> `sweep_arc_deg` used and `needs_arc` false for the plasma sword; flag on -> the wide range and
   `needs_arc` true for plasma and unchanged for katana/chainsaw/baton; the wide range covers a dummy at +-80 deg.
   Also commit 02a's probe `project/dev/melee_n32/plasma_group.gd/.tscn` with a Godot-generated `.uid`
   (DELETE the hand-written `plasma_group.gd.uid` first, then `--import` makes a real one) and the dev_loc debt
   accept (`--accept-regression="plasma_group probe for n32 melee"`).
3. `node tools/tests/run_unit.mjs --select=test_plasma_wide,<the tests that name MeleeHit/RivetSwipe/RivetSwipeView>`,
   `node tools/lint/lint.mjs`, then commit (stage per path). If time is left before 02:28: one 64 px/m still of the
   flag-on strike tick at facing 0 via `node tools/melee/blade_volume.mjs --overlay=plasma_sword` (check whether it
   passes extra flags; if not, say so) to `build/n32/02-plasma/wide_f0.png`, and LOOK at it with the Read tool.

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock `build/n31/godot.lock`:
  create exclusively `02b <pid> <HH:MM>` around your own Godot runs (test runner, import), remove it in a trap; wait
  while another tag holds it (< 30 min); a lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than
  10 min may be removed. Builder 01c may still be filming until ~02:20: do not touch its files
  (`tools/melee/round_clips*`, `tools/melee/play_takes_audio*`, masters, `docs/decisions.md`).
- **Allowlist**: `features/characters/rivet_swipe.gd`, `features/player/rivet_swipe_view.gd`, `features/player/melee_hit.gd`,
  `features/player/melee_sweep.gd`, `data/tables/melee_weapons.json` (plasma_sword row only), `data/schemas/melee_weapons.schema.json`,
  `boot/launch_args.gd` (one KNOWN_FLAGS line), `tools/debt/baseline.json` (through the debt tool only),
  `project/tests/unit/test_plasma_wide.gd(.uid)`, `project/dev/melee_n32/plasma_*`, `build/n32/02-plasma/**`
  (paths under `project/` except the last two). Anything else: stop and report a NEED.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Fix lint and format findings in your own edit and go on. Files <= 300 lines, functions <= 40, typed GDScript, `Log` not print.

## End with a report
Commits, the wide range and how it was derived, the tint values, tests run and results, the still path (looked at?),
what is not done. Then END.
