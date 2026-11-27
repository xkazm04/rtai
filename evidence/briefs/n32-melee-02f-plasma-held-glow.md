# n32 melee 02f: under --plasma-wide the sweeping held blade must look like the plasma blade (glow + grip)

Hard stop: report and END **40 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 30 at the latest (hook ~10 min; never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## Where it stands
05f56748e (read it) made the plasma blade itself sweep under `--plasma-wide`: bladeless claw strike grid from the cut,
the held plasma sprite on the `MeleeSwing` curve about the aim (`RivetSwipe.plasma_held/place_held/held_line/held_sweep`,
`project/features/characters/rivet_swipe.gd:39-80`; `RivetHeldView`), an amber smear (`MeleeSmearView`). The director
looked at `evidence/n32-melee/02-plasma/e/look_e_f0_k4_k6_k8_k10.png` and `look_e_f90_k6_k10_k13_f315_k4_k10.png`:
the blade moves, one blade, but:
(a) the held sprite is a THIN PALE line-art sword, far weaker than the strip's glowing yellow plasma blade (compare the
    flag-off strike cell in `evidence/n32-melee/02-plasma/look_64_off_on.png`, top row): a player would feel the weapon
    shrank;
(b) at facing 90 (and 315) the hilt floats ~30-40 px (64 px/m) off the drawn claw;
(c) the smear is a flat amber wedge.

## Deliver (flag on only; flag off byte-identical)
1. (a) Make the held plasma blade read as the plasma blade: a code-drawn glow over the held blade line while
   `plasma_held` (an amber halo + white-hot core along the blade from the guard to the tip, widths taken from the
   strip blade's look at 64 px/m: measure the strip blade's width in the top row of `look_64_off_on.png` and match it
   within 20 %), or recolour/scale the held sprite if that is simpler. Colours: amber `PLASMA_AMBER` (1.0, 0.8, 0.22)
   halo, a near-white warm core (e.g. #fff4d6); never red, teal, vermilion. One `const` per value.
2. (b) The grip: put the hilt on the drawn claw of the strike grid at every octant. Read how `RivetStrike.placed` /
   the claw carry find the hand; if the strike grid has no palm data per cell, measure the claw position per octant
   from the grid cells and add a small per-octant offset table (8 Vector2) in `rivet_swipe.gd` (melee's). Bar: hilt
   within 8 px of the claw at 64 px/m at facings 0, 90, 315 (look at the stills).
3. (c) If time remains: the smear tapers (alpha and width falling toward its trailing edge) rather than a flat wedge.
4. LOOK before committing: 64 px/m stills, flag on, facing 0 ticks 4/8/12 and facing 90 + 315 tick 8 (same tool
   02e used: `project/dev/melee_n32/plasma_group.tscn` windowed or `tools/melee/blade_volume.mjs --game-flags=...`),
   one PNG per facing row to `evidence/n32-melee/02-plasma/f/`; Read each yourself and say what you see. Fix and
   re-shoot if (a) or (b) fail before committing.
5. Tests: extend `project/tests/unit/test_plasma_wide.gd` (the glow consts/plan, the grip offset table per octant);
   `node tools/tests/run_unit.mjs --select=test_plasma_wide,<tests naming RivetSwipe/RivetHeldView/MeleeSmearView>`,
   `node tools/lint/lint.mjs`. Commit (stage per path, `git commit -- <paths>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock `build/n31/godot.lock`:
  tools that take it themselves: do not hold it around them; own direct runs: create exclusively `02f <pid> <HH:MM>`,
  remove in a trap; while another tag holds it, WAIT; never remove a live lock; dead pid and > 10 min old may be
  removed. Windowed `--position 0,1440`, `--rendering-driver d3d12`. Never kill a process you did not start.
- **Allowlist**: `project/features/characters/rivet_swipe.gd`, `project/features/player/rivet_held_view.gd`,
  `project/features/player/melee_smear_view.gd`, `project/tests/unit/test_plasma_wide.gd`, `project/dev/melee_n32/plasma_*`,
  `evidence/n32-melee/02-plasma/**`, `build/n32/02-plasma/**`. Anything else: stop and report a NEED (e.g. a grip file
  that belongs to Rivet's draw code). Forbidden: any `.png` art in `project/`, other lanes' files, `docs/decisions.md`,
  `JOURNAL.md`, `REPORT.md`, `shot_draw.gd`, `enemy_round_look.gd`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Typed GDScript, files <= 300 lines (rivet_held_view.gd is near it: put new code in rivet_swipe.gd or a new small
  class), functions <= 40, <= 5 params. Fix lint and format findings in your own edit and go on.

## End with a report
Commit sha; the glow values and the strip-blade width you matched; the grip table; the still paths and what YOU see;
tests; what is not done. Then END.
