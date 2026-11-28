# n33 fight 04c-c: the gun kick take with a granted gun (item 4), the two owed probe rows

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **40 minutes** from your start: report and END. Commit each part
as its checks pass (pathspec only; log `build/n33/04c-c/commit.log`; the hook takes up to 12 min, wait; never END with a
commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only; windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in
your own edit and go on.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04c`, branch `n33-fight-04c` (head `6cb728b15`: the lane head merged in,
machine pistol SNAP 0.18, a gun log in the take). Read `evidence/n33-fight/04-moves/04c.md`. Never touch another worktree.

## Why
04c-b's take failed as evidence: seeds 1-10 give no pistol or hand cannon before tick 2500 (gloria at 0 deg kicks
like before), so both halves look the same.

## Do
1. **(by +15)** A granted gun in the take: `gauntlet_take.mjs --gun=<weapon id>` sets `GTAI_TAKE_GUN`; in
   `project/dev/fight_n33/gauntlet_take.gd` grant it at tick 2 through the ordinary pickup path, exactly as `BladePrimary`
   grants the plasma sword (`session.bonuses.apply({"kind": "weapon", "ref": <id>})`), and mask the wheel switch
   actions so the bot keeps it; the bot's attack intent fires it (map melee -> fire as BladePrimary does, for that
   gun). Weapon ids from `project/data/tables/weapons.json` (pistol, hand cannon: check the exact ids). Test in
   `gauntlet_take.test.mjs` (the env is set). COMMIT.
2. **Take:** seed 1, wave 1, `--gun=<pistol id>`, `--frames` <= 2400, `--scratch=build/n33/04c-c/take-<arm>`: before =
   `GTAI_TAKE_NO_SNAP=1`, after = default; same seed and ticks. Then the same for the hand cannon. One film, 20-30 s:
   pistol 10-15 s then hand cannon 10-15 s, side by side 1920x1080, each half a 2x crop round Rivet, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/gun_kick_32_before_after.mp4` (replace 04c-b's); ffprobe;
   delete raw .avi. A 64 px/m still `gun_kick_64.png` (after, a hand-cannon shot frame).
   READ 5 frames round a hand-cannon shot and 5 round a pistol shot (before | after): does the body throw back along the
   barrel on the shot in the after half and not in the before? Is the hand cannon's throw clearly bigger than the
   pistol's? One honest player sentence into `04c.md`. COMMIT the evidence.
3. If >= 10 min left: the 270 row for the machine pistol (04a probe, the command is in `04c.md`; bar >= 4 px) and, only
   if time, the chest reading at 90 (`move_reading.gd`; pistol >= 4 px, hand cannon >= 7 px). Table rows in `04c.md`.

## Owned files (allowlist)
`tools/fight_n33/gauntlet_take.mjs` + `.test.mjs`, `project/dev/fight_n33/**`, `project/features/characters/rivet_lean.gd`
(only if a bar fails), `project/tests/unit/test_rivet_kick.gd`, `tools/debt/baseline.json` (tool only),
`evidence/n33-fight/04-moves/04c*`, `build/n33/04c-c/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`.
Forbidden: `project/dev/gauntlet/**`, locomotion, `features/combat/ai/**`, `souls/**`, `boot/prologue/**`,
`docs/decisions.md`, JOURNAL/REPORT/briefs. Other path: stop, NEED in your report.

## Report: commits, the film path + ffprobe, still, the frames you read and your sentence, the 270/90 rows or "not run",
tests, what is left. END.
