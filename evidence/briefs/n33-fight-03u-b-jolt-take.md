# n33 fight 03u-b: the robot jolt take in play, the blow class checked, the survivors pinned (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c`, branch
`n33-fight-03u` (already checked out, head `7c5602a68`; do NOT switch). Read `AGENTS.md` there.
**Unattended: never ask, decide and go on.** Hard stop **04:35** (report and END by then). Commit each part as its
checks pass, part 1 by **04:05** (pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes
up to 12 min, wait; never END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip
the hook; when the hook fails on `tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path project
--import` and commit again). Fix lint and format findings in your own edit and go on.
Machine: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours
at a time (you may start now). `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

Read first: `evidence/n33-fight/03-matrix/03u-a.md` (what 03u-a built and why its take failed),
`project/features/combat/react/machine_jolt.gd`, `project/features/characters/cast_far_card.gd`,
`tools/fight_n33/gauntlet_take.mjs` header.

## 1. The blow class against the guns (no Godot; commit by 04:05)
`MachineJolt` guesses the class from the hp a hit took (`< 150` light, `< 500` heavy, else blast). Check it against the
real numbers: for every weapon Rivet can hold in the gauntlet (`project/data/tables/weapons.json`, melee rows in
`melee_weapons.json`; the claw/hands too) write its per-hit damage on a robot (with any robot armour factor from
`enemies.json` / the damage code; find where the damage is applied) and the class it lands in. Intended: pistol, machine
pistol, gatling round, assault rifle, claw = light; shotgun pellet group / hand cannon / katana / chainsaw tick /
plasma sword = heavy; rocket, grenade, Tonnage slam = blast. If a weapon falls in the wrong class, move the thresholds
(or, if a cleaner lever exists in the card's input, e.g. the hit class already known to the view, use that) and pin each
weapon's class in `project/tests/unit/test_machine_jolt.gd` with its table damage. Also pin the two mutate survivors from
03u-a: `machine_jolt.gd:30` (heavy threshold `>=` -> `>`: test the exact boundary value) and `:42` (ease sign: test a
mid-ease value, e.g. tick 7 strictly between 0 and peak, and that it decreases tick over tick after the peak).
Write the table into `evidence/n33-fight/03-matrix/03u-b.md`. `node tools/tests/run_unit.mjs --select=test_machine_jolt`
green; lint. COMMIT ("n33 fight 03u-b: blow class checked against the weapon table, survivors pinned").
Then `node tools/mutate/mutate.mjs --file=project/features/combat/react/machine_jolt.gd --max=14 --tests=test_machine_jolt`
(time budget 15 min; if it times out say so) and quote killed/(killed+survived).

## 2. The take (Godot; the point of this call)
Real play, the gauntlet, `--pick-view`, default wheel controls, the bot, 32 px/m, tilt 70 (the take tool's defaults),
1080p60, off | on (`--game-flags=--machine-jolt`), same seed and ticks.
The 03u-a take failed: seed 38 wave 8 needed 7700 frames from tick 0 and the Movie Maker AVI passed 2 GB (ffmpeg wrote
a 261-byte mp4). Robots unlock at wave 6 (`gauntlet.json` `tier_unlock_wave`). So:
- (a) Find a seed where Rivet, holding a GUN, hits a robot_thug or robot_gunner several times before about tick 4300:
  run headless gauntlet probes (`--result=<json>`, the bot, `--waves=` if it caps the run; read what the result/log
  records: wave start ticks, kills by weapon/kind) over seeds 1-40 in ONE Godot process per seed batch where possible.
  Pick the seed with the earliest gun-on-robot window.
- (b) If no seed has one before ~4300, add `--mjpeg-quality=<0..1>` to `gauntlet_take.mjs` that sets
  `editor/movie_writer/mjpeg_quality` in the STAGED project copy only (never in `project/`; `git status --ignored
  project/` must show no `override.cfg`), with a test in `gauntlet_take.test.mjs`, and use the smallest drop that keeps
  the AVI under 1.9 GB (check the AVI size before ffmpeg; abort and report if over).
Always pass `--scratch=<dir under build/n33/03u-b/>`. Cut 15-25 s around the robot fight; halves 2x side by side
(off left, on right) the way 03u-a/04e-c-b did, to
`C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/machine_jolt_off_on.mp4`; `ffprobe` duration and size; delete
the raw .avi files. Also one 64 px/m pair still from the take tick of a robot hit if the tool supports `--ppm=64`
(else say so): `machine_jolt_take_64.png` beside it.
- (c) Read the frames yourself: extract 6 frames around 2 robot hits (contact -2, 0, +2, +6, +12) from each half to
  `evidence/n33-fight/03-matrix/03u-b_frames.png` (a sheet). Say what you see: does the robot keep one drawing, lean
  back, return; is the lean visible at 32 px/m (top of card moves >= 6 px)? If it is too small to read at 32 px/m,
  say so with the measured px and propose the tilt/push values that would reach 6 px (do not change them).
- One honest sentence for a player in `03u-b.md`, plus the seed, tick window, flags, file sizes. COMMIT the evidence
  (`evidence/n33-fight/03-matrix/03u-b*`, the tool change + test if any).

## Owned files (allowlist)
`project/features/combat/react/machine_jolt.gd`, `project/features/characters/cast_far_card.gd` (only if the class
lever needs it), `project/tests/unit/test_machine_jolt.gd`, `tools/fight_n33/gauntlet_take.mjs` + `.test.mjs`,
`evidence/n33-fight/03-matrix/03u-b*`, `build/n33/03u-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `project/features/combat/squad/**`, `features/combat/ai/**`, every `foe_*_card_view.gd`, `project/dev/gauntlet/**`,
`souls/**`, `boot/prologue/**`, `docs/decisions.md`, the default of `--machine-jolt` (stays off; the director flips it).
Any other path: stop and report a NEED.

Report: commits, the class table and any threshold move, mutate score, the seed and window, the film path + ffprobe,
the frames you read and what they show, the player sentence, what you could not do. END.
