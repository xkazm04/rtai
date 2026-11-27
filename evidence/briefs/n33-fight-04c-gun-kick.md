# n33 fight 04c: a gun kicks so a player sees it at 32 px/m, in every facing (item 4)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **55 minutes** from
your start: report and END. **Cause by +10, fix + tests committed by +35** (pathspec only, background commit, log
`build/n33/04c/commit.log`, poll it; hook up to 12 min; never END with a commit in the hook), take by +50.
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## The measure (Astra 04a, `evidence/n33-fight/04-moves/phases.md` "Recoil visible on the weapon", `strip_pistol.png`)
At 32 px/m, east facing, the kick alone moves the bore **1.4-1.7 px** (pistol, machine pistol, gloria, hand cannon,
plasma rifle, assault rifle), 0.8-0.9 (gatling, flamethrower), 1.2 (rocket); it returns over 9 ticks. Cause known in
part: `RivetLean.rad` tips the figure about his feet by `KICK_DEG` (3.0) x `RigClips.recoil` (arena.json `rig_kick`
0.4-1.6) x cos(octant): **zero when he faces up or down the screen**, ~1.5 px elsewhere. A player firing a hand cannon
sees the same twitch as a pistol, and nothing at all firing north or south.

## Goal and bars (render only: no change to damage, cadence, spread, the sim, any digest)
1. Cause by +10 in `evidence/n33-fight/04-moves/04c-cause.md`: the whole kick path (`rivet_lean.gd`,
   `rivet_fire_turn.gd`, `RigClips.recoil`, `rivet_fire_cam.gd` if it kicks the camera, `rivet_frames.gd` FIRE cell).
2. Fix: a kick a player reads, scaled by weapon weight, in all 8 facings, the boots planted. Your design; one
   option: keep the lean on the sides and add, in every facing, a short snap of the drawn figure's upper body / card
   back along the barrel (screen direction opposite the aim) for 1-2 ticks then an ease back, pivoting at the feet
   (e.g. a skew or a squash toward the feet for up/down facings). Per-weapon strength in `weapons.json` (a new
   optional field with its schema line, absent = today) or a table in your file. Bars on the 04a probe re-run on your
   commit (`node tools/dev/run.mjs res://dev/fight_n33/moves/move_measure.tscn --out=<abs dir> --commit=<sha>`; read
   `phases.md` "Reproduction"; add a facing option to the probe if it has none: `project/dev/fight_n33/moves/**` is
   yours): kick-only bore movement at 32 px/m >= **4 px** for the light guns, >= **7 px** for the hand cannon and the
   rocket launcher, gatling 2-3 px per round (a shudder while it fires); in facings 0, 90, 180, 270 each; the feet
   (boot line) move <= **1 px**; back to rest within 10 ticks. Table before/after in `evidence/n33-fight/04-moves/04c.md`.
3. LOOK before the commit: the probe's strip for the pistol and the hand cannon after (`--windowed --strips`,
   `--position 0,1440`), Read them yourself beside `strip_pistol.png`; one sentence on what a player sees.
   Copy to `evidence/n33-fight/04-moves/04c/`.
4. Take in play: `node tools/fight_n33/gauntlet_take.mjs` (read its header; the first gauntlet wave with a gun held,
   or `--game-flags=` if a flag lets Rivet start with a gun) base `--game-flags=--rivet-kick=<old>` beside yours, or
   a temp worktree at your start commit, same seed and ticks, 15-25 s, 1920x1080 side by side to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/gun_kick_32_before_after.mp4`; `ffprobe`; delete raw .avi.
5. Tests: unit tests for the kick per facing (non-zero at 90/270, heavier weapon kicks more, feet fixed);
   `run_unit --changed` green; lint clean (fix lint and format findings in your own edit and go on); mutate your main
   file `--max=15 --lines=<changed> --tests=<yours>`; quote it.

## Owned files (allowlist)
`project/features/characters/rivet_lean.gd`, `rivet_fire_turn.gd`, `rivet_fire_cam.gd`, `rivet_muzzle.gd`, the FIRE
lines of `rivet_frames.gd` only, `project/data/tables/weapons.json` + `project/data/schemas/weapons.schema.json`
(a kick field only), `project/dev/fight_n33/**`, tests `project/tests/unit/test_rivet_lean*.gd`,
`test_rivet_kick*.gd` (+ `.uid`), `evidence/n33-fight/04-moves/04c*`, `build/n33/04c/**`,
`tools/debt/baseline.json` (tool only), `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`.
Forbidden: locomotion (`rivet_motion.json`, walk/run cells, bob, stride, shadows), `features/combat/ai/**`,
`souls/**`, `boot/prologue/**`, `docs/decisions.md` (a DECISION line goes in `04c.md`). Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. ONE Godot at a time, repo tools only. Windowed at `--position 0,1440`. Close what you start by PID.

## Report: commits, cause, fix, the table, look sentence, film path + duration, tests, mutate, what is left. END.

## Where (session 9 addendum, overrides the above where they differ)
Work ONLY in the worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04c` (branch `n33-fight-04c`, = n33-fight `96b084748`,
already initialised with DLLs/bake/import cache). Never touch `C:/Users/kazda/kiro/gtai-wt/n23-street` (Astra works
there) or `n33f-04b`. Paths in this brief are relative to n33f-04c (evidence, build, tools).
**Godot slot:** the lane has two Godot slots and both are busy when you start. Do step 1 (cause, from code) and write
the fix + tests WITHOUT Godot first. Before your FIRST Godot run (import, tests, probe, take), poll for the file
`C:/Users/kazda/kiro/gtai-wt/n23-street/build/n33/s9/slot_04c.ok` (check every 60 s with a short `ls`, never a long
sleep). If it does not exist by +35, commit the code you have with the cause file (pathspec; the pre-commit hook runs
Godot: in that case commit ONLY the cause + 04c.md design notes, which are evidence and do not need the hook's Godot
... the hook still runs lint; that is fine) and report "waiting for slot" and END at +40.
New hard stop: **22:40** wall clock. Commit fix + tests by 22:20 at the latest. Report and END.
