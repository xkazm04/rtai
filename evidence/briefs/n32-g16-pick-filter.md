# n32-g16 (ground lane, item 4 Rivet): `--pick-filter` passthrough in the gauntlet play take tool

Builder in `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Read `AGENTS.md`. `date +%H:%M` at start. **Commit by 05:48 local; hard stop report and END at 05:58.** NO Godot in this call (another builder holds the lane Godot).

## Why
The armed Rivet take needs the gauntlet bot to take a weapon card in wave 1. The game already has `--pick-filter=<prefix>` (in `project/boot/launch_args.gd` KNOWN_FLAGS; read in `project/dev/gauntlet/bot/gauntlet_bot.gd` ~line 26 -> `BotPick.excluded_prefix`: the bot avoids cards whose id starts with that prefix). `tools/ground/play_take_lib.mjs` `godotArgs` (line ~44) does not pass it.

## The job
1. Read `tools/ground/play_take_lib.mjs`, `tools/ground/play_take.mjs`, `tools/ground/play_take.test.mjs`, and the flag read in `gauntlet_bot.gd` (confirm the exact flag spelling and value form; read only, do not edit it).
2. Add an optional `pickFilter` option (CLI `--pick-filter=<prefix>` in `play_take.mjs`, per arm or shared, whichever matches how `seed`/`waveTimeout` are passed) that appends `--pick-filter=<prefix>` after `--seed` in the Godot args only when given. Under 15 lines of product change.
3. A test in `tools/ground/play_take.test.mjs`: args contain the flag when given, and do not when absent.
4. `node --test "tools/ground/*.test.mjs"` green; `node tools/lint/lint.mjs` no new finding in your files (fix lint/format in your own edit and go on).
5. Commit ONLY with a pathspec: `git commit -m "n32 ground g16: play_take --pick-filter passthrough (armed Rivet take)" -- tools/ground/play_take_lib.mjs tools/ground/play_take.mjs tools/ground/play_take.test.mjs` (only the files you changed). Another builder commits beside you: never `git add -A/./-u`, never plain `git commit`. Never skip the hook; if the hook is slow, wait for it (up to 05:58).
6. Report: commit, test counts, the exact CLI to film seed 1 with the ghost-card prefix filtered (find the ghost cards' id prefix in `project/data/tables/` upgrade/card table, name it). END.

## Repo law
No stash, amend, rebase, `reset --hard`, `commit -a`. Allowlist: the three `tools/ground/play_take*` files above. Any other path: stop, report a NEED.
