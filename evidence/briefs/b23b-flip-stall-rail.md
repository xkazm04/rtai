# Brief b23b (foes n33, item 1): the flip's seed-14 stall, then the combined rail

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 75 minutes after launch: report and END. Pathspec commits (`git commit -m "..." -- <paths>`,
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); never `--no-verify` or `core.hooksPath`; every
code commit runs `node tools/godot/check.mjs` on the changed .gd first. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (a sub-agent may hold the lane's other slot, files under `evidence/` only). Never `taskkill /IM` or
`Stop-Process -Name`: free only a PID you started. Fix lint and format findings in your own edit and go on (including
the debt-ratchet if `enemy_roster.gd` grew: shrink it, do not accept a regression).

## Where we are

b23 (`a8114c6f7`) set the roster default `signature` to `robot_thug+riot_cop+swat+robot_gunner+contractor`; prologue and
quest 1 byte-identical, parity kept. Its rail (`evidence/n33/foes/item1/flip/flip.md`): 19 seeds paired +16.2 HP (sd 37),
flip mean 76.4 vs rail 71.2: MISS. **Seed 14 stalls in wave 3**: no damage or enemy event after tick 2863, the runner gives
up at 6463, twice; with `--foe-sig=none` it completes byte-identical. A wave that never ends is a game-breaking bug: the
shipped default must not keep it.

## Do, in order

1. **Cause (first 25 min).** Seed 14, average bot, waves up to 3: bisect by kind (`--foe-sig=<one kind>` each of the
   five) to find which signature stalls. Then read that foe's state over ticks 2863-6463 (position, plan state, sees,
   token, target, Rivet's position; a dev log or the tracks): is a foe parked where the bot never goes (out of reach,
   behind a wall, off the street), a loop with no exit (e.g. a shift/plant/hold that never ends, a gait that never
   arrives), or the bot? Say the cause in one sentence with file:line.
2. **Fix (by 45 min in)** in the signature's own file (`project/features/combat/squad/foe_sig_*.gd`,
   `project/features/combat/ai/**`), with a GUT test that fails on the old code and passes on the fix (the stuck case in
   miniature), seed 14 completing, and `--foe-sig=none` still byte-identical (seed 1 result sha). Commit.
   **If there is no tested fix by 45 minutes in: remove the stalling kind from the roster default `signature` in
   `enemies.json` (one commit, seed 14 completes) and report the cause.** Never leave HEAD with a default that stalls.
3. **Rail (the rest).** From b23's per-kind table and `on/runs` (per-kind damage attributed to Rivet, `dmg/min` x alive
   time), name which kinds' damage rose most in waves 1-4 against base. Then run the 20-seed rail
   (`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on2 --seeds=20 --waves=10`) at the fixed default.
   If it still misses 71.2, run ONE more 20-seed arm without the biggest contributor
   (`--game-flag=--foe-sig=<list minus it>`, out `flip/minus_<kind>`) and report both; do not change balance numbers.
   Write a "Round 2" section in `flip.md` (stall cause, fix, both rails, paired diffs, sd). Commit. If the minus arm passes
   and the full list misses, leave the default as is: the director picks.
4. One line to `docs/decisions.md`: `- [2026-11-28] DECISION foes n33 flip round 2: seed 14 stall = <cause>, fixed in
   <file>; rail <full> / <minus kind> vs 71.2; <default unchanged | kind removed>.`

## Owned files

`project/features/combat/squad/**` (signature files), `project/features/combat/ai/**`, `project/data/tables/enemies.json`
(top-level `signature` only) + schema, the GUT tests you add, `project/dev/foes_n33/**` (a dev log if needed),
`evidence/n33/foes/item1/flip/**`, `docs/decisions.md` (one line), `build/**`. Forbidden: `project/dev/gauntlet/**`,
`project/boot/**`, other lanes, JOURNAL, REPORT. Any other path: stop and report a NEED. No stash, amend, rebase,
`add -A/./-u`, reset, push.

## End

Report: the cause (file:line), the fix + test + commits, seed 14 result, the rails with sd, what you could not do. END.
