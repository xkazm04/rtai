# n32-g06 (ground lane, item 2 fix): why the seed-7 prologue pilot stalls south of the trimmed forklift, then fix it

You are a builder in the RTAI repo worktree `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Work ONLY there.
Read `AGENTS.md` first. Note the time. **Find the cause first (read before you change), commit the fix by 02:00. Hard stop: report and END by 02:10 local time.** Never end uncommitted; never end with a commit sitting in the pre-commit hook.

## What is known
- Item 2 (commits `92b1fb1f6`, `0355ff679`) trimmed the arched_line (default dressing) `press_carcass` and `burnt_pickup` (= the forklift) rows in `project/data/tables/prologue_yard_dressings.json` from one box to `solid` rects (press 4, forklift 3). `project/boot/prologue/prologue_yard.gd:109-115` reads `solid`; with none, the footprint is the solid.
- `evidence/n32-ground/g04_pins.md`: with the trim, the arched_line prologue pilot seeds 3/11/21/42 finish, **seed 7 does not**: the bot stands at (42.455, 19.0), 0.6 m (Rivet's radius) south of the forklift body solid (south edge 18.4), pushing north, until the 18000-tick budget runs out in encounter 2. Before the trim the forklift was one box down to 18.75. Log: `build/n32/g04/pilot2.log`.
- The bot: `project/dev/bots/prologue_bot.gd` (+ `bot_route.gd`). The scenario: `project/tests/scenarios/scenario_prologue_pilot.gd`.

## Step 1: the cause (write it down before any change)
Find what makes the bot push north into a solid. Candidates, check each and say yes/no with the line: (a) the bot's route / waypoint / nav grid is built from `size_m` or the drawn footprint, not from `solids`, so it thinks there is floor (or a wall) where there is not; (b) a hard-coded waypoint or cover spot in the bot or the encounter now lies inside or behind the new solid outline; (c) a cover spot / guard grid in `project/boot/prologue/**` reads the old footprint; (d) the bot targets an enemy or pickup straight north and has no unstick (it relied on sliding along the old box edge, and the new rect corner traps it). Use a short probe if reading is not enough (a lane probe under `project/dev/ground_n32/`, run through `node tools/dev/run.mjs`). Write `evidence/n32-ground/g06_seed7_cause.md`: cause, file:line, evidence.

## Step 2: the fix (in this preference order)
1. If the cause is in `project/boot/prologue/**` (a grid, cover spots or nav built from the footprint instead of `solids`): fix it there so every reader uses `solids`. This is the right fix.
2. If the cause is the bot (b or d): the smallest change in `project/dev/bots/prologue_bot.gd` or `bot_route.gd` that keeps the bot honest (it must not walk through solids or skip the fight); one-line rationale in the md. Allowed tonight for this cause only.
3. Only if neither works by 01:55: the forklift body solid's south edge back toward the old 18.75 (one data value), the smallest move that lets seed 7 finish; record the empty-floor margin it costs (bar was 0.25 m).
Then: `node tools/tests/run_scenarios.mjs --only=prologue_pilot` and record every arched_line seed's finish tick (3, 7, 11, 21, 42) in `evidence/n32-ground/g06_seed7_cause.md`. **Do NOT re-pin the pilot scenario constants** (item 3 re-pins once for items 2 and 3 together); the scenario may stay red on its pins only, say so in the commit message. Unit tests the change touches: `node tools/tests/run_unit.mjs --changed`.
Commit: `n32 ground g06: seed-7 pilot stall south of the trimmed forklift: <cause> -> <fix>`.

## Repo law (binding)
- Before EVERY Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground`. Lane Godot lock `build/n31-godot.lock`: create it exclusively with `g06 <pid>` for your own runs and remove it after; the take tools hold it themselves. **If creating the lock fails, STOP the command chain** and wait. Godot only through repo tools (`tools/dev/run.mjs`, `tools/tests/*`, `tools/godot/check.mjs`). Windowed runs `--position 0,1440`. One Godot at a time. If a run leaves `project/override.cfg`, delete it, never commit it.
- Stage per path. No `git add -A/./-u`, no `git stash`, no amend, no rebase, no `reset --hard`, no `git commit -a`. `node tools/gate/quick.mjs` before commits; fix lint and format findings in your own edit and go on. Pre-commit hook may take ~12 min; never skip it (no `--no-verify`). If the hook fails only on the prologue pilot pins, report it and stop: do not skip the hook.
- Allowlist: `project/boot/prologue/**`, `project/data/tables/prologue_yard_dressings.json` (press_carcass / burnt_pickup arched_line rows only), `project/dev/bots/prologue_bot.gd` and `bot_route.gd` (only for cause b/d), `project/dev/ground_n32/**` (new probe, with its `.uid`), `project/tests/unit/test_prologue_*.gd`, `evidence/n32-ground/**`, `build/n32/**`. Any other path: stop and report a NEED. Forbidden: `project/features/combat/**`, `project/features/souls/**`, `docs/decisions.md` (the next call writes it), the other lanes' worktrees, `main`.
- Quest 1's script, the owner's lines, the native city sim and its parity digest must not change.
- End with a report: cause, files, commits, the five seed ticks, what you could not do. Then END.
