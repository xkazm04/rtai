# Brief b10 (foes n33, item 2): ship the narrow claw (0.25 m) + the sidestep takes in play at 64 px/m

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law). Wall clock:
hard stop 55 minutes after launch: report and END. Commit the data change by 20 minutes in (pathspec commit:
`git commit -m "..." -- <paths>`; budget 15-25 min per pre-commit hook; never `--no-verify`). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
If `.git/index.lock` exists, check `Get-Process git` for a live holder: wait; a dead holder's lock may go.

## Why

The owner: "a sidestep out of a drawn baton or claw swing is safe". n32 narrowed the enemy melee strike to the
drawn volume, but the thug's claw was drawn wide (half-width 0.57 m), so the strike stayed wide. This run redrew
the claw strike as a forward thrust (committed art: `git log -- project/features/characters/art/view/p70/robot_thug_attack.png`),
drawn half-width 0.25 m (`evidence/n33/foes/item2/claw_width.md`). The lab
(`evidence/n33/foes/item2/sidestep_claw_025.md`) shows at 0.25 m a walk-speed sidestep started 0.2 s or more
before the strike is safe (at 0.57 m it must start 0.35 s before), the same rule the riot baton meets.
Director's DECISION (JOURNAL 13:38): ship `claw.hit_half_width_m` 0.25.

## Do

1. `project/data/tables/enemies.json`: melee weapon `claw` `hit_half_width_m` 0.57 -> 0.25. Find every test or
   scenario that pins 0.57 (`grep -rn "0.57" project/tests tools`) and update it only if it pins this value
   (say which). Re-run the lab on the real data (no post-processing width): the n32 probe
   `project/dev/foes_n32/foe_sidestep.gd` + `node tools/gauntlet/foe_sidestep.mjs --raw=<json> --widths=baton:0.1,claw:0.25
   --label=claw_shipped_025 --before=<the n32 capsule_after json>` (read the tool header; write its output under
   `evidence/n33/foes/item2/`, move it there if the tool writes elsewhere). Bar: sidestep hits <= 11/51 and
   unfair 0; straight-on/standing still 34/34 (a claw that never lands is a bug).
   `run_unit.mjs --changed` green, check, lint. One `docs/decisions.md` line. Commit.
2. **The takes** (the item's real result): `node tools/gauntlet/play_takes.mjs` (read its header):
   - thug: `--ppm=64 --follow=robot_thug --seconds=20 --left=rev:e4927ff3c --right=HEAD`, a seed and wave where a
     thug fights the average bot (find one in `evidence/n33/foes/item1/base/runs/average-*.json`: thugs from wave
     6), `--name=sidestep_thug64`.
   - riot cop: same with `--follow=riot_cop`, wave 3, `--name=sidestep_riot64` (the baton did not change this run:
     this is the n32 change's first take in play; its left side is n32's main = `ba8e470b0` if that rev resolves,
     else e4927ff3c, say which).
   `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes`. Each take runs two Godot sides through the lane lock: expect
   15-25 min a take on this machine. Check each mp4 with `ffprobe` (15-40 s). Then look at it yourself: pull
   frames around 3 swings per side (ffmpeg `-ss`), and write `evidence/n33/foes/item2/takes.md`: per swing, did
   the bot move out of the line during the tell, did it get hit, and one honest sentence on what a player sees
   differently between left and right. If the average bot never sidesteps a swing, say so plainly (that is a
   finding: then the take shows the tell, not the dodge).
3. The 64 px/m still: one frame per side at the claw's strike (the thrust drawn) into the masters dir,
   `claw_strike64_before.png` / `_after.png`, and append rows to the masters `frames.json` (keep existing rows;
   fields `file`, `title`, `ppm`, `before`, `note`).

## Owned files (allowlist)

`project/data/tables/enemies.json` (the claw value only), tests that pin that value, `evidence/n33/foes/item2/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/**`, `docs/decisions.md` (one line), `build/**`. Forbidden: everything
else (code, art, `project/dev/gauntlet/**`, react/kills/decay, JOURNAL.md, REPORT.md). Any other path: stop and
report a NEED. No stash, amend, rebase, `add -A/./-u`, reset; never push. One Godot of yours at a time, through
the repo tools.

## End

Report: commit hashes, the lab line (hits, unfair, straight-on), each take path + duration + what you saw per
swing, the one sentence per take, what you could not do. END.
