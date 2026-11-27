# n32 melee 02h: under --plasma-wide the whole sweep must read at 32 px/m in play (the fan)

Hard stop: report and END **28 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 20 at the latest (pre-commit hook ~10 min; never end with a commit in the hook). This is the
lane's LAST product change of the night: nothing after 06:00.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## Where it stands
Under `--plasma-wide` (off) the plasma blade sweeps +-101 deg about the aim, glowing, hilt in the claw
(05f56748e, 8feb1f642; stills `evidence/n32-melee/02-plasma/f/look_f_f0_k4_k8_k12.png`). But in REAL PLAY at
32 px/m (`evidence/n32-melee/02-plasma/g/swing_b.png`, 02g's take) the wide sweep does not read: the blade is a short
stub for a few frames and the amber fan (`MeleeSmearView`, `project/features/player/melee_smear_view.gd`) is a small
flat wedge (`MAX_SPAN` 150 deg, `KEEP` 4, `LINGER` 4 frames). The owner asked "draw a wider sweep and hit that": a
player must SEE the full ~200 deg arc he just cut.

## Deliver (flag on only; flag off byte-identical)
1. Under `MeleeHit.plasma_wide` and weapon `plasma_sword` only: the smear keeps the WHOLE cut (span up to ~210 deg,
   not clamped at 150), radius out to the blade tip, tapered (alpha and/or inner radius falling toward the trailing
   edge; the newest edge brightest), and lingers ~8 frames after the cut before it wipes, so at the cut's end one
   amber fan of the full arc stands around Rivet. Colour: `PLASMA_AMBER` and the warm core only (no red, teal,
   vermilion). One `const` per value (e.g. `PLASMA_MAX_SPAN`, `PLASMA_LINGER`); keep the file <= 200 lines if you
   can (hard 300); functions <= 40 lines.
2. LOOK before committing: a 32 px/m still AND a 64 px/m still, flag on, facing 0, at the cut's end (tick ~k12-k13)
   and mid-cut (k8), via `tools/melee/blade_volume.mjs --game-flags=--plasma-wide,--melee-sweep --weapons=plasma_sword`
   (read how 02f used it: raw frames in `build/n31/01d/raw/`; check which ppm it renders and how to get 32) or
   `project/dev/melee_n32/plasma_group.tscn`. PNGs to `evidence/n32-melee/02-plasma/h/`. Read each yourself. Bar: at
   32 px/m an amber arc spanning >= 160 deg around Rivet is visible at the cut's end; at 64 px/m it tapers.
3. Tests: extend `project/tests/unit/test_plasma_wide.gd` or the smear tests (`test_melee_smear_span`) to pin the
   plasma span/linger under the flag and the unchanged values off; `node tools/tests/run_unit.mjs
   --select=test_plasma_wide,test_melee_smear_bold,test_melee_smear_linger,test_melee_smear_span,test_rivet_held_warm`,
   `node tools/lint/lint.mjs`. Commit (stage per path, `git commit -m "n32 melee 02h: ..." -- <paths>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock
  `build/n31/godot.lock`: tools take it themselves; never remove a live lock; dead pid > 10 min may be removed.
  Windowed `--position 0,1440`, `--rendering-driver d3d12`. Never kill a process you did not start.
- **Allowlist**: `project/features/player/melee_smear_view.gd`, `project/features/characters/rivet_swipe.gd`,
  `project/tests/unit/test_plasma_wide.gd`, `project/tests/unit/test_melee_smear_*.gd`,
  `evidence/n32-melee/02-plasma/h/**`, `build/n32/02-plasma/**`. Anything else: stop and report a NEED. Forbidden:
  art `.png` in `project/`, other lanes' files, `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Fix lint and format findings in your own edit and go on.

## End with a report
Commit sha, the new consts, the still paths and what YOU see at 32 and 64 px/m, tests, what is not done. Then END.
