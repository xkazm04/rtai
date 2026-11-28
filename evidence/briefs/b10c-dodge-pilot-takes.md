# Brief b10c (foes n33, item 2): a dodge pilot, and the sidestep takes in play at 64 px/m

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 55 minutes after launch: report and END. Pilot + test committed by
25 minutes in, evidence by 50 (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; a hook can take 12 min). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time (Astra holds the lane's other slot). Astra edits code in this tree: never stage or revert its files. Fix lint and
format findings in your own edit and go on.

## Why

Owner (n31 verdict): "a sidestep out of a drawn baton or claw swing is safe". The lab proves it
(`evidence/n33/foes/item2/claw_shipped_025.md`: a walk-speed sidestep started >= 0.25 s before the strike is always safe;
riot baton the same). The thug now draws its claw tell and strike in play (`dfe90e885`, take `claw_tell64_*`). What is
missing is the owner's sentence on film: Rivet sees the wind-up, steps aside, the swing misses. The average bot does not
dodge, so it cannot show it. `--stalk` (`project/dev/foes_n31/stalk_pilot.gd`, wired through `play_take.gd` /
`take_args.gd` / `tools/gauntlet/play_takes.mjs`) is the pattern to copy.

## Build

1. `project/dev/foes_n33/dodge_pilot.gd` (`class_name DodgePilot extends GauntletTestPlayer`, about 60 lines): Rivet walks
   at the followed kind's nearest live member to 1.6 m and stands; when that enemy's melee wind-up is live (read the same
   field the thug card reads for its tell: `Fighter.swing_left` > 0; for the riot cop find its baton tell field and name it)
   and at most `REACT_TICKS` (24 = 0.4 s) are left before the strike, Rivet walks perpendicular to the enemy's aim for
   `DODGE_TICKS` (30) at walk speed, then walks back in. No buttons pressed. Wire `--dodge` exactly like `--stalk`
   (`play_take.gd` KNOWN list + `_bot()`, `take_args.gd`, `play_takes.mjs` boolean). A unit test or a tiny probe proving
   the dodge fires on the tell (one GUT test with a stub stage is fine; if that costs more than 10 minutes, a dev run of
   300 ticks logging "dodge at tick t, strike at t+k, hit yes/no" is the proof).
2. Debt: a new dev file may trip the dev_loc ratchet: `node tools/debt/debt.mjs --update --accept-regression="n33 foes
   dodge pilot"`, commit `tools/debt/baseline.json` with it.

## Takes (64 px/m, through `play_takes.mjs`, `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes`)

- thug: `--ppm=64 --dodge --follow=robot_thug --seconds=20 --left=rev:e4927ff3c --right=HEAD --name=sidestep_thug64`, a
  seed and wave with >= 2 thugs (from `evidence/n33/foes/item1/sig_charge/on2b/runs/*.result.json` or base runs; thugs from
  wave 6). Note: `rev:e4927ff3c` lacks the pilot. Read how `play_takes.mjs` builds a `rev:` side (a temp worktree): if
  copying your three dev files into it before its import is a few lines, do that (b20a2 did the same for
  `cast_foot_film.gd`) and say so in the md; otherwise film HEAD alone (one side) and say the take shows the dodge,
  not a before | after. Do not spend more than 10 minutes on the left side.
- riot cop: same with `--follow=riot_cop`, wave 3 or 5, `--name=sidestep_riot64`.
- `ffprobe` each (15-40 s). Check frame 0, the middle and the last show Rivet and the followed enemy.

## Look and write

Pull frames around every swing in the takes (`ffmpeg -ss`, Read the png): per swing, tell visible (y/n), Rivet moved out
before the strike (y/n), hit (y/n). Write `evidence/n33/foes/item2/takes.md`: the table, counts, and one honest sentence
per take on what a player sees. One 64 px/m still per kind at a dodged strike (`sidestep_{thug,riot}64_still.png` in the
masters dir) + a `frames.json` row each (keep existing rows). Delete raw avis. Commit `evidence/n33/foes/item2/takes.md`.

## Owned files

`project/dev/foes_n33/dodge_pilot.gd` (+ `.uid`), `project/dev/foes_n31/play_take.gd`, `project/dev/foes_n31/take_args.gd`
(the `--dodge` lines only), `tools/gauntlet/play_takes.mjs` (the flag only), a test for the pilot under
`project/tests/unit/` (+ `.uid`), `tools/debt/baseline.json` (through the tool), `evidence/n33/foes/item2/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sidestep_*` + their frames.json rows, `build/**`. Forbidden: everything else
(game code, data, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`, other worktrees). Any other path: stop
and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the pilot's tell field per kind (file:line), take paths + ffprobe, the per-swing table, the sentences,
what you could not do. END.
