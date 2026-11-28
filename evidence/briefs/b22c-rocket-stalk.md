# Brief b22c (foes n33, item 1): rocket still signature measured with a Rivet that stands (stalk pilot in kind_probe)

Builder (sonnet) in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Hard stop 03:40 (check `date`): report and END. Commit the code part as soon as its checks pass
(target 03:05), the evidence part after.** Pathspec commits only (`git commit -m "..." -- <paths>`), message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`, amend, rebase, stash, `add -A/./-u`, reset, push;
the pre-commit hook can take ~10 min. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time, only through repo tools; free only PIDs you started, never kill by name. Astra and an art builder work in this
tree: never stage or revert their files.

## Why

b22b (`evidence/n33/foes/item1/sig_still/sig_still.md`, "Round 2"): the novice bot stood still for only 3-4 rocket
releases per arm (bar 40). The signature (`--foe-sig=rocket_trooper`: a trooper gives a Rivet that has stood still 0.4 s a
0.35 s tell instead of 0.8 s) needs a Rivet that stands. `StalkPilot` (`project/dev/foes_n31/stalk_pilot.gd`) does that
(walk to 6 m of `target`, hold 4 s, rush, walk away; never presses a button) but is only wired into
`project/dev/foes_n31/play_take.gd` (`--stalk`, target from `--follow`). `kind_probe` (`project/dev/foes_n33/kind_probe*.gd`,
driven by `tools/gauntlet/kinds.mjs`) is ours.

## Do

1. Add `--stalk` to kind_probe (declare it in its `KNOWN` list; and a pass-through in `kinds.mjs` if its flags are filtered):
   the bot is a `StalkPilot` whose `target` is set each tick to the nearest living `rocket_trooper` (copy how play_take sets
   it; keep the plain bot when no trooper lives). Since the stalker never kills, start the run at a wave that has rocket
   troopers (read how play_take reaches `--wave=`; reuse it) and end each seed after N seconds or Rivet's death. Keep the
   file sizes inside the law (200 lines, functions <= 40). Checks: `node tools/godot/check.mjs <changed .gd>`,
   `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`. Commit.
2. Run both arms, 10 seeds, same wave and seconds (pick 60-90 s), observer from round 1 (rivet velocity at each launch, still
   = |vel| < small for >= 0.4 s, as round 1 defines it): none arm `--foe-sig=none`, on arm `--foe-sig=rocket_trooper`.
   Bars: still releases >= 40 per arm; still-Rivet hit rate on/none >= 1.5; moving hit rate within +-20 %; also the median
   time from the trooper's aim start to launch for still Rivet (expect ~0.8 -> ~0.35 s: that is the check that the
   signature is live).
3. Append "Round 3 (stalk pilot)" to `sig_still.md`: table, PASS/MISS each bar, one honest sentence on what a player who
   stops in front of a trooper feels. Commit.
4. Only if the still bar passes and time is left before 03:30: one take `node tools/gauntlet/play_takes.mjs --seed=<s>
   --wave=<n> --seconds=20 --stalk --follow=rocket_trooper --left=flags:--foe-sig=none
   --right=flags:--foe-sig=rocket_trooper --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_still_rocket`; ffprobe;
   read 4 frames yourself; delete raw avis. Otherwise say "take owed".

## Owned files

`project/dev/foes_n33/kind_probe*.gd` (+ `.uid` of any new file), `tools/gauntlet/kinds.mjs` (pass-through only),
`evidence/n33/foes/item1/sig_still/**`, `tools/debt/baseline.json` only via `node tools/debt/debt.mjs --update` (add
`--accept-regression="kind_probe --stalk for n33 foes"` if dev_loc rises), `build/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_still_rocket*`. Any other path: stop and report a NEED.

## End

Report: code change + commit, the round 3 table, verdicts, sentence, take or "take owed", what you could not do. END.
