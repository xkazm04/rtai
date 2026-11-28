# Brief b27b (foes n33, item 5): the novice at share 0.9 + rounds 1.2, and the firing bearing spread at 0.9

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Measurement only, no product change.** Hard stop 50 minutes after launch: report and END; commit
each part as it lands (pathspec commits, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time; run a batch as ONE Godot process where the tool allows. Measure at a fixed commit: `--rev=<sha>` (or a temp
worktree) when the tool supports it, because Astra edits this tree. Never `taskkill /IM`, never `Stop-Process -Name`.

## Why

n32 foes shipped share 0.9 and pistol/rifle rounds 1.2 (`docs/day/2026-11-27/n32-foes/REPORT.md` lines 15-60). Two
things were never measured: (a) the **novice** bot at the final step (at sticky 0.75 the novice took 78.4 vs 70.0 on
main, inside noise); (b) the **firing bearing spread** in the gauntlet at 0.9: in `test_arena_squad`'s 4-cop line it fell
from > 60 deg to 31 deg (a small group fires from where it stands, everyone holds a token). Question: do the shooters
still come at Rivet from several sides, or from one arc?

## Do

1. Novice: `tools/gauntlet/kinds.mjs` (read its header: profile flag) with the novice profile, 20 seeds, waves 1-4, at the
   base `e4927ff3c` (n32 final, the shipped 0.9 + 1.2) with `--foe-sig=none`. Compare with the n32 novice runs at sticky
   0.75 (`evidence/n32/foes/sticky-b5-nov/`) and main if they exist: waves 1-4 damage mean, sd, deaths. If the kinds tool
   cannot run the novice, use the tool n32 used (`evidence/n32/foes/sticky-b5-nov/` names it) and say so.
2. Bearing spread: per firing moment, the bearing of each shooter from Rivet; per wave, the circular spread (max angular
   gap complement, or the method `test_arena_squad` uses: read it and use the same). Average bot, 10 seeds, waves 1-6,
   at share 0.75 vs 0.9 (the share is a dev flag: `--foe-shooters` from n32, `squad_fire_flags.gd`). A dev-only observer
   under `project/dev/foes_n33/**` if no tool records it (allowed; debt through
   `node tools/debt/debt.mjs --update --accept-regression="n33 foes bearing observer"`).
3. Write `evidence/n33/foes/item5/novice_bearing.md`: both tables, PASS/MISS against (a) novice waves 1-4 damage within
   +15 % of the n32 sticky 0.75 novice mean, (b) bearing spread at 0.9 >= 0.8x the 0.75 value; one sentence each on what a
   player feels. Commit.

## Owned files

`project/dev/foes_n33/**` (a new observer only), `tools/debt/baseline.json` (through the tool), `evidence/n33/foes/item5/**`,
`build/**`. Forbidden: product code and data, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`, other
worktrees. Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the novice table, the bearing table, the two sentences, what you could not do. END.

## Addendum (00:50): this call is step 1 only (b27b1)

Step 1 (the novice) only, with `--rev=e4927ff3c` (Astra is flipping the default in this tree right now: never stage,
edit or revert its files: `enemies.json`, schema, `enemy_roster.gd`, tests, `docs/decisions.md`). **Hard stop 01:17
local time** (`date`); write the novice half of `novice_bearing.md` and commit it (evidence only) by 01:14, even with
fewer seeds (say how many). No observer, no debt change in this call. Never `git add -N`, never `git reset`.

## Addendum (01:09): this call is step 2 only (b27b2), bearing spread

Step 2 only. Hard stop **35 minutes after launch** (check `date` at start): write the bearing half of
`evidence/n33/foes/item5/novice_bearing.md` and commit it by 30 minutes in, even with fewer seeds (say how many).
- Measure at `--rev=e4927ff3c` if the tool you use supports `--rev` (it runs from a snapshot, so Astra's dirty tree
  cannot touch it); a new observer under `project/dev/foes_n33/` must then exist at that rev too: if `--rev` cannot
  carry a new file, measure in this tree at HEAD with `--foe-sig=none` and say so (HEAD's flip does not change share).
- First read `tools/gauntlet/kinds.mjs` and `project/dev/foes_n33/kind_tally.gd`: if the tally already writes per-tick
  foe positions and a firing flag into its tracks (`tracks` json), compute the bearing spread in Node from those
  tracks (no new GDScript at all) and say so. **Do not edit `kind_tally.gd`: Astra has it dirty right now.**
- If a new .gd is needed: `node tools/godot/check.mjs <file>` before its commit, `--import` once, commit the `.uid`.
- Never `git add -N`, never `git reset`, never `git stash`, pathspec commits only.
