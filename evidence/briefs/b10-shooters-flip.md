# Brief b10 (n32 foes item 3 close): more shooters as the default

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Times in the launch prompt. `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot at a time under `build/n31/godot.lock` (create exclusively with tag `b10` and your pid; wait while another tag holds it; never delete a lock that is not yours). Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## The owner
"Cops stop re-picking cover every 0.2 s ... then more shooters." Setting B (share 0.75, pistol/rifle 1.5) is the default.

## What the director measured (20 seeds, average bot, waves 1-7; the numbers are in the launch prompt)
The sweep ran `--foe-shooters=<share>[:<min>]` (b4, `SquadFireFlags`, 116341152) on top of sticky cover. The launch prompt names the chosen step S and its numbers against `evidence/n32/foes/sticky-b5-avg/pool.md`.

## Part 1 (commit 1): the data value
- In `project/data/tables/enemies.json`, set the default fire preset's (setting B: the row/preset the game uses when no `--foe-fire` is given; read `enemy_roster.gd` / `squad_fire_flags.gd` to find which key the production roster reads, and quote it) `max_shooters_share` (and min if S has one) to S. One data value (two if the min moves). `calm` stays as is.
- Tests that pin the default share (grep `0.75`, `max_shooters_share` in `project/tests/`): update to S with a comment; `node tools/tests/run_unit.mjs --changed`, then the full `node tools/tests/run_unit.mjs` once; lint.
- Scenarios: `node tools/tests/run_scenarios.mjs` (or the AGENTS scenario command through the tool); list any digest that moved; re-pin only gauntlet/squad digests the flip moves, else stop and report.
- One line in `docs/decisions.md` (append only, today's date 2026-11-27): `DECISION foes squad shooters: max_shooters_share 0.75 -> S (n32 item 3) ... before/after idle, firing, damage w1-4 mean sd, deaths ...; the rest of the sweep ...; rejected ...; digests moved: ...`.
- Commit by launch + 30 min.

## Part 2 (commit 2): mutate owed
`node tools/mutate/mutate.mjs --file=features/combat/ai/squad_fire_flags.gd --max=12 --tests=test_foe_shooters_flag` then `--file=features/combat/squad/squad_cover_hold.gd --max=12 --tests=test_squad_cover_hold,test_squad_cover_seam` (if the second file path differs, find it). Quote killed/(killed+survived); add a test for any survivor in `test_foe_shooters_flag.gd` / `test_squad_cover_hold.gd` if it is a real gap, then commit. Write the scores to `evidence/n32/foes/mutate.md` (commit).

## Allowlist
`project/data/tables/enemies.json` (the squad block only), tests under `project/tests/unit/` that pin the share or the cover hold, scenario digests of the gauntlet/squad only, `docs/decisions.md` (one line), `evidence/n32/foes/**`, `build/n32/**`. Everything else: stop and report a NEED. Forbidden: `project/boot/prologue/**`, kills/**, shot_draw.gd, souls/**, `tools/melee/**`, other worktrees, JOURNAL.md, REPORT.md.

## Report
Files, commits, tests, digests moved, mutate scores, the decisions line verbatim, what you could not do. END.
