# n32 melee 02d: the plasma sword's wide sweep, LOOK and numbers with the flag on (Godot; no product change)

Hard stop: report and END **32 minutes after you start** (run `date +%H:%M` first, write the stop time down).
You are the only Godot user in this lane while you run. Commit only evidence docs (`evidence/n32-melee/02-plasma/**`),
by minute 26 if you have anything (never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## Context
Owner: "Plasma sword after the fix: Draw a wider sweep and hit that". Read `evidence/n32-melee/02-plasma/before.md`
(the cause and the before numbers), `git show c30f55b94` (the `--plasma-wide` flag: an amber crescent over the strike
cell, hit clamp `sweep_arc_wide_deg` [-101, 101]) and the latest commit by builder 02c (`git log --oneline -6`: the
flag now lives on `MeleeHit`, and the probes accept `--plasma-wide`; its report lines are in the commit message).
Measure at HEAD (say the sha).

## Deliver, in this order (stop at the hard stop wherever you are and report)
1. **LOOK first.** A 64 px/m still at facing 0 of the plasma strike at 3 ticks spread over the cut window
   (early, middle, late; the window is MeleeSwing's cut window, check `melee_sweep.gd`), flag on and flag off, same
   ticks, via `node tools/melee/blade_volume.mjs` (with the game-flag pass-through 02c added) or the plasma_group probe
   windowed. Put them in one labelled PNG `build/n32/02-plasma/look_64_off_on.png` and LOOK at it with Read. Say
   honestly: does the crescent read as the plasma blade sweeping wide (not a ribbon pasted on), and does it sweep
   across ticks (not a fixed shape)? Is any of it red, teal or vermilion?
2. **Drawn arc = hit arc.** The drawn arc with the flag on at facings 0, 90, 315 (blade_volume, same method and window
   as before.md's table: p5-p95 of the blade, deg off the aim). Bar: drawn p5-p95 within 10 deg of the hit arc
   [-101, 101] at each facing; and drawn-not-hit / hit-not-drawn in front = 0 (blade_volume's own columns, if it has them).
3. **The group.** `plasma_group` probe with the flag (20 swings, headless, `--result`): bar 4.0 hits per swing (old
   cone 4.0, today 2.0). Write hits/swing and damage per second of swinging (hits x 3 / swing time, as before.md does).
4. Write `evidence/n32-melee/02-plasma/wide.md` (the three tables beside before.md's, the still path, your look
   sentence) and commit it (stage per path, `git commit -- <path>`).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock `build/n31/godot.lock`:
  tools that take it themselves: do not hold it around them; your own direct runs: create it exclusively
  `02d <pid> <HH:MM>`, remove it in a trap. A lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than
  10 min may be removed; never a live one. Windowed `--position 0,1440`, rendering `--rendering-driver d3d12`.
  Never kill a process you did not start. `mem-budget: waiting` = machine full, wait. Run long tools in the
  background with an out file and poll.
- **Allowlist**: `evidence/n32-melee/02-plasma/**`, `build/n32/02-plasma/**`. Tool fixes only if a tool cannot do the
  job: `tools/melee/blade_volume*.mjs`, `project/dev/melee_n32/plasma_group.*` (say why). Anything else: stop and
  report a NEED. No product file (`project/features/**`, `project/data/**`). Forbidden: other lanes' files,
  `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.

## End with a report
HEAD sha; the still path and your look sentence; the drawn-arc table vs the bar; the group numbers vs the bar; what
you could not do. Then END.
