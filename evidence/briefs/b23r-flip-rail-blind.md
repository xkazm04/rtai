# Brief b23r (foes n33, item 1): the rail at the flipped default + the blind "after" pack

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 50 minutes after launch: report and END; commit each part as it is done (pathspec commits
`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a hook can take 12 min). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time. **Never `taskkill /IM`, never `Stop-Process -Name`: free only a PID you started.** Fix lint and format
findings in your own edit and go on. Measurement only: no code or data change. No mutate.

## Why

b23 flipped the default `signature` list (read `docs/decisions.md`'s last "default flip" line and
`project/data/tables/enemies.json` top-level `signature` for the list). Two numbers judge item 1: the guard rail (the
average bot's damage taken in waves 1-4 within base + 15 %: base mean 61.9, sd 22.9, rail 71.2) and the blind test
(base: 4 of 18 clips, 0 of 9 kinds on both clips; bar after: 8 of 10 kinds named).

## Do

1. `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on --seeds=20 --waves=10 --tracks-seeds=1-3`
   at HEAD (no flag = the new default). Check one result says the list is on (the probe's sig field or a kind's
   new numbers, e.g. riot in-slot share > 50 %, gunner tell > 10 %). If the 20 seeds would not finish by 30 minutes in,
   cut to 10 seeds and say so.
2. Write `evidence/n33/foes/item1/flip/flip.md`: per-kind table, same columns as `evidence/n33/foes/item1/base/kinds.md`,
   base | flip side by side; the rail: waves 1-4 bot damage mean, sd, paired diff per seed against
   `evidence/n33/foes/item1/base/runs` (same seeds), verdict against 71.2. Commit (md + kinds json; the runs dir only if
   the base dir's runs are tracked too: follow what `base/` did).
3. Blind pack: `node tools/gauntlet/dot_clips.mjs --tracks=<the dir holding the flip tracks> --out=evidence/n33/foes/blind/flip
   --per-kind=2 --seed=1` (the base pack was made the same way: `JOURNAL.md` 13:32 line; read the tool header for the
   tracks dir arg). Do NOT open the clips, `key.json`, or describe them: a fresh judge does that next. Check only that
   it wrote one `key.json` and 16-20 clips. Commit the pack (pngs, mp4s, key.json) like `evidence/n33/foes/blind/base/`.

## Owned files

`evidence/n33/foes/item1/flip/**`, `evidence/n33/foes/blind/flip/**`, `build/**`. Forbidden: everything else (code,
data, `docs/decisions.md`, JOURNAL, REPORT, other worktrees). No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the rail (mean, sd, paired diff, verdict), the 3 biggest per-kind changes, the pack's clip count, what
you could not do. END.
