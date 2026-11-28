# n33 fight 04g-b: a body the drawn claw passes through answers (graze, behind --claw-graze) (item 4; the owner's complaint)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **50 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04g-b/commit.log`; the hook takes up to 12 min,
wait; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: the director names the worktree (on `n33-fight` after 04g, `29256cca5` or later). ONE Godot at a time.

## Known (read `evidence/n33-fight/04-moves/04g.md`, `04f-cause.md`, `pass_through.md`)
After 04g the claw still draws through an untouched living body in 39 of 239 swings (bar <= 12): 34 of them on a cut
tick with the body's centre BEYOND the hit reach (claw 1.4 m + body radius; the painted pincer reaches about 2 m),
12 outside the cut window, 4 outside the padded sector. The owner: "Melee weapons are visible smashing through
enemies and nothing happenned". DECISION (director): answer with a graze, not a reach change.

## Do
1. Graze (sim, flag-gated): with `--claw-graze` on, on each claw cut tick a living hostile NOT hit this swing whose
   body overlaps the drawn pincer's reach (hit reach < distance - radius <= the drawn reach: measure the drawn reach
   per octant from the cells, or use 2.0 m and say so) and lies inside the padded sector gets ONE no-damage reaction
   per swing: the existing flinch/stagger (short, smaller than a hit; humans flinch, metal throws a spark, no blood),
   no damage, no kill, no shove beyond 0.1 m. Find where `MeleeSweep` applies hits and the react path a hit uses
   (`project/features/combat/react/**`); keep the graze in its own small file. Flag off = bit-identical to now
   (scenarios/digests unchanged; prove it with `run_unit --changed` + the scenario that pins melee if one does).
2. `KNOWN_FLAGS` one line in `project/boot/launch_args.gd` (`"--claw-graze",  # n33 fight 04g-b: ...`) and add it to
   `ReplayLog.SIM_FLAGS` (`project/core/replay/replay_log.gd:20` list) so a flagged take replays; debt:
   `node tools/debt/debt.mjs --update --accept-regression="--claw-graze for n33 fight"` if it asks.
3. Re-measure with the flag on exactly as `04g.md` "Reproduction" (10 seeds, ONE Godot, `--commit=<full hash>`, add the
   flag to the game flags), score with `score_streets.py`, counting a graze event as an event. Bars with the flag:
   untouched swings <= 12, no-event +-3 <= 25. Table into `evidence/n33-fight/04-moves/04g-b.md`.
4. Tests (`test_claw_graze.gd`): graze fires once per swing on an in-band body; never on one inside the hit reach; no
   damage; off by default. `tests/load_all.gd` 0 failed; mutate the graze file `--max=15 --tests=test_claw_graze`.
5. If 12+ minutes are left: a gauntlet take seed 2 wave 1 (`tools/fight_n33/gauntlet_take.mjs --seed=2 --target-wave=1`)
   flag off | on, same ticks, 15-25 s, halves 2x around Rivet, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/claw_graze_off_on.mp4`; ffprobe; delete raw .avi. One sentence
   for a player in `04g-b.md`. The flag stays OFF in this call; the director flips it on evidence.

## Owned files (allowlist)
`project/features/combat/react/**`, a new graze file under `project/features/combat/` or `project/features/player/`
(melee), the call site in the melee sweep path (one guarded call, flag off = nothing), `project/boot/launch_args.gd`
(one line), `project/core/replay/replay_log.gd` (SIM_FLAGS one entry), `tools/debt/baseline.json` (tool only),
`project/dev/fight_n33/**`, `project/tests/unit/test_claw_graze.gd` (+ `.uid`), `evidence/n33-fight/04-moves/04g-b*`,
`build/n33/04g-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`. Forbidden: `docs/decisions.md`,
locomotion, `features/combat/ai/**`, `features/combat/squad/**`, `souls/**`, `boot/prologue/**`, `enemies.json`.
Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, the flag-on table, tests, load_all, mutate, take or "not made", look sentence, what is left. END.
