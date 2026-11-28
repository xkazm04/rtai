# n33 fight 04a: measure Rivet's combat moves (phases per move, and the blade passing through bodies)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.**
Your own worktree (never work in `C:\Users\kazda\kiro\gtai-wt\n23-street`):
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-04a C:/Users/kazda/kiro/gtai-wt/n33f-04a n33-fight`,
then `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-04a --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` from the donor if needed), one `--import`. Name the commit you measured in every table.
Hard stop: **55 minutes** from your start: report and END. **Commit the probe by minute 30**, the tables by minute 50. If time is short, part 1 (phases + strips) first; part 2 (pass-through) may be left to a follow-up call: say how far it got.
This call MEASURES; it changes no product file.

## Why
The owner (2026-11-25): "Melee weapons are visible smashing through enemies and nothing happenned ... Animations from
weapons/projectiles and impact on enemies are inconsistent". Lane item 4: every swing, shot and throw Rivet makes
must read at 32 px/m as anticipation -> contact -> follow-through -> recovery, guns with recoil. Before fixing
anything we need two numbers on the base build:

1. **Phases per move.** For each move Rivet has in the gauntlet (claw jab and its combo steps, katana, electro_baton,
   plasma_sword, chainsaw, the guns: pistol, machine_pistol, gloria, gatling, hand_cannon, plasma_rifle,
   flamethrower, rocket_launcher, assault-rifle; the throw if the gauntlet has one), from the press tick to back at
   rest, per sim tick: which drawn state/cell/pose the view shows (read what the views actually draw:
   `project/features/player/{rivet_swipe_view,melee_smear_view,melee_weapon_view,rivet_held_view,rivet_carry*,player_melee,melee_swing,melee_combo}.gd`,
   the strike cells, `project/features/combat/weapons/{shot_draw,gun_fx,gun_fx_art}.gd`), and from it:
   anticipation ticks (press -> contact tick), contact tick, follow-through ticks (contact -> the weapon stops
   moving forward), recovery ticks (-> rest pose), and for guns: muzzle flash ticks, recoil displacement of the
   weapon/arm in px at 32 px/m and its return ticks. Unmeasured is not zero: a phase the view does not draw is
   `0 (not drawn)`, one you could not read is `?`.
2. **Pass-through count (the owner's complaint; bar 0).** In real gauntlet play (`res://dev/gauntlet/gauntlet.tscn`
   with its bot, wheel controls, `-- --pick-view`, `--fixed-fps 60`), seeds 1-10, the first 3 waves: count swing
   ticks where the DRAWN weapon (the strike cell's blade + the swipe/smear arc as drawn that tick: use the views'
   own geometry, e.g. `RivetSwipeView.radius_m()` and the swing's drawn angular span, plus the baked blade length)
   overlaps a living enemy's body circle (`combat.json` radius) and that enemy gets NO hit, block, wound or
   reaction event within the swing (contact tick +-3). Report per weapon: swings, swings with a pass-through, and
   the worst 5 cases (seed, tick, weapon, enemy kind, distance, angle off the hit arc). Also count the opposite
   (a hit landed with the drawn weapon nowhere near the body: > 0.5 m gap) since reach was just changed.

## How
- A headless dev probe under `project/dev/fight_n33/moves/` (one `.tscn` + small `.gd` files, each <= 200 lines,
  functions <= 40 lines, typed; `const KNOWN_FLAGS` and `const RUN_TICKS` so `node tools/dev/run.mjs` can run it):
  part 1 drives Rivet in an empty arena (reuse `project/dev/fight_n33/matrix/matrix_input.gd` / StagePilot for a
  press), part 2 runs the gauntlet with the bot and listens to the existing signals (CombatArena wounded /
  kill_landed, MeleeLethal block, HitFeel reaction, PlayerMelee land ticks). Prefer one Godot process for all
  seeds (machine is memory capped). Output JSON + a markdown table to `evidence/n33-fight/04-moves/`
  (`phases.md`, `pass_through.md`, raw `*.json`).
- If part 2 needs reading a view's per-tick geometry the views do not expose, compute it from the same data the
  view reads (say which) rather than editing the view.
- 64 px/m strip of 3 moves (katana, claw, pistol) frame by frame from press to rest
  (`evidence/n33-fight/04-moves/strip_<move>.png`), so the phase numbers can be checked by eye; LOOK at them
  yourself and say whether the table matches what is drawn.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
  Godot only through runGodot (`node tools/dev/run.mjs <entry> ...`), ONE Godot process at a time, close what you start
  (by PID). Do not use `tools/melee/with_lock.mjs`. `mem-budget: waiting` = machine full, wait.
- Commit on YOUR branch: `git add <your paths>` then `git commit -m "n33 fight 04a: ..." -- <your paths>`, in the
  background with a log `build/n33/04a/commit.log`, polled (a foreground call dying mid-hook leaves a stale lock).
  project/dev commits skip tool tests; never skip the hook. A `debt-ratchet` failure from new dev lines:
  `node tools/debt/debt.mjs --update --accept-regression="n33 fight 04a move probe"` and commit
  `tools/debt/baseline.json` with it. Fix lint and format findings in your own edit and go on.
- Banned: `git add -A/./-u`, `git commit -a`, `git stash`, `reset --hard`, amend, rebase, push.

## Owned files (allowlist)
`project/dev/fight_n33/moves/**` (new), `evidence/n33-fight/04-moves/**`, `tools/debt/baseline.json` (only via the tool).
Read anything; edit nothing else. Never touch `n23-street`'s tree or another `n33f-*` worktree.
Any other path: stop and report a `NEED`.

## Report (your final message)
Files, commits, the phases table (one row per move), the pass-through table, the 5 worst cases, your look at the
strips, what you could not measure. Then END.
