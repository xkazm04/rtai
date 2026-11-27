# n32 melee 02a: the plasma sword's wide sweep - the before numbers and the cause (no product change)

Hard stop: report and END **35 minutes after you start** (write the stop time down from `date +%H:%M`).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## The owner (verbatim)
"Plasma sword after the fix: Draw a wider sweep and hit that". n31 made the hit follow the drawing: the hit
arc went from the old 203 deg cone (`cone_dot` -0.2) to the drawn ~89 deg (`sweep_arc_deg` [-48, 41],
`melee_weapons.json` `plasma_sword.swing`). He wants the swing DRAWN about 180-200 deg wide and the hit to match.

## What the director knows (verify)
- The angle curve is code: `features/player/melee_swing.gd` `MeleeSwing.angle` with `SHAPES[&"sweep"] =
  (1.0, -1.0, 0.42)` x half-arc `acos(cone_dot)` = 101.5 deg: by the formula the blade runs +101 -> 0 in the
  2 `CUT_TICKS` before the hit tick and 0 -> -101 easing over the 6 active ticks. Yet the n31 pixels measured the
  DRAWN blade over the cutting ticks at only -60..+41 (p5-p95, facing 0; `evidence/n31-melee/02-sweep/geometry.md`,
  `volumes/drawn_ticks.json`). Find out why, from the code, before anything else. Candidates: the baked strike
  cell (`features/characters/rivet_windup.gd`, `_windup`/`_strike` cells, `BLADE_LEFT`) replaces the rotated held
  sprite in some octants (`RivetSwipe.needs_arc`, `BLADE_DRAWN`, `hides_held`, `NO_ARC` in
  `features/characters/rivet_swipe.gd`); the cream crescent `features/player/rivet_swipe_view.gd` is gated off;
  the held view `features/player/rivet_held_view.gd:147-178` uses a different arc (`_arc()`, `SWEEP_MIN`);
  the measure's p5-p95 cuts the fast 2-tick cut; the smear `MeleeSmearView.trail_frames` 6.
  Which of these draws the plasma sword in the GAUNTLET street (the owner's mode,
  `res://dev/gauntlet/gauntlet.tscn -- --pick-view`, wheel controls) at 32 px/m tilt 70?
- Tools: `node tools/melee/blade_volume.mjs --label=<x> --weapons=plasma_sword` (drawn vs hit cells, facings
  0/90/315; outputs `evidence/n31-melee/01-volumes/<label>/`), `--model` headless, `--overlay=plasma_sword` one GPU
  frame; `tools/melee/sweep_clip.mjs`; `node tools/melee/play_baseline.mjs --weapons=plasma_sword --seeds=<n>
  --waves=4` (kills per swing, damage taken); probes in `project/dev/melee_n31/` (`blade_probe.gd`).

## Deliver (numbers on HEAD; nothing in product files changes)
1. The cause in 5-10 lines with file:line: which drawing the player sees per octant during the plasma swing
   and why its visible sweep is ~89 deg, not ~200.
2. The BEFORE numbers, written to `evidence/n32-melee/02-plasma/before.md`:
   - drawn arc (deg, lo..hi, facing 0, 90, 315; over the cutting ticks: say p5-p95 AND min-max) and the hit arc;
   - **hits per swing on a group of 4 dummies in front** (spread across +-80 deg at 1.6 m, standing still; a probe
     scene under `project/dev/melee_n32/plasma_group.tscn` if nothing existing does it; 20 swings) for today and
     for the old cone (`--melee-sweep=off`);
   - DPS: plasma damage dealt per second of swinging in that probe, and `play_baseline.mjs` kills per swing over
     **20 seeds** (seeds 1-20, waves 4) with its sd: the noise band.
3. A 64 px/m strip of the swing (every tick from windup start to recovery end, facing 0 and 90) from HEAD:
   `build/n32/02-plasma/before_strip_f0.png`, `_f90.png` (`blade_volume.mjs --overlay` or `sweep_clip.mjs`).
4. A recommendation (one paragraph): the cheapest lever that makes the DRAWN swing sweep 180-200 deg in the
   gauntlet at 32 px/m (a code angle/cut-window change, un-gating the crescent, or new art cells), and what it
   changes for other weapons (must be plasma-only).
5. Commit the probe (if any, with `.uid`, lint-clean) and `evidence/n32-melee/02-plasma/before.md`.

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock
  `build/n31/godot.lock`: the tools take it themselves (do not hold it around them); for your own direct Godot
  runs create it exclusively `02a <pid> <HH:MM>`, wait while another tag holds it (< 30 min old), remove only yours.
  Rendering `--rendering-driver d3d12`, windowed `--position 0,1440`. Never kill a process you did not start.
  Another builder may be filming in this tree: run your measures with `--rev=HEAD` where the tool has it.
- **Allowlist**: `project/dev/melee_n32/plasma_*`, `evidence/n32-melee/02-plasma/**`, `build/n32/02-plasma/**`.
  Everything else read-only. Forbidden to edit: other lanes' files, `JOURNAL.md`, `REPORT.md`, `docs/decisions.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`.
- Fix lint and format findings in your own edit and go on. No mutate.

## End with a report
The cause, the numbers table, the strip paths, the recommendation, commits. Then END.

## Added 01:34 (director)
- Builder 01c is rendering item 1's after and play take in this tree and has PRIORITY on the lane Godot lock.
  Do deliverable 1 (the cause, code reading only) first. Take the lock only when it is free, and keep each of
  your Godot runs short (under ~5 min) so 01c is never blocked long; release between runs. If the lock is held
  by 01c when you need it, keep reading/writing and retry.
- A lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be removed.
- Commit `evidence/n32-melee/02-plasma/before.md` as soon as the cause and the first numbers are in (by minute 25),
  then add numbers in a second commit. The pre-commit hook can take ~10 minutes; never end with a commit in the hook.
