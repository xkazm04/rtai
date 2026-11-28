# Brief b15b (foes n33, item 1): make the SWAT pair READ on screen (holder fires while the partner sprints)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Hard stop 60 minutes after
launch: report and END. Code + tests committed by 25 minutes in, evidence by 50 (pathspec commits, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 15 min a hook). Before every
Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of
yours at a time. Fix lint and format findings in your own edit and go on.

## First thing

`git status --short`: if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`, `enemies.schema.json` or `test_foe_sig.gd`
show uncommitted edits (another builder mid-change), do not edit or stage them: report a NEED and END.

## Where it stands

`project/features/combat/squad/foe_sig_pair.gd` + `foe_sig_pair_gait.gd` (`89cbb58f9`, pins `5d659b1d1`), evidence
`evidence/n33/foes/item1/sig_pair/sig_pair.md`: numbers pass 4 of 6 (flank 17 %, bar 20; close+back 55 %, bar 50),
damage unchanged. The director looked at the take (`gtai-masters/n33/foes/sig_pair_swat_side.mp4`, t 4.5 and 9 s):
the pair is NOT legible: a player cannot see "one fires while the other runs round". Reasons read from the code:
the mover walks at `arch.speed_mps` (no run gait), the holder fires only when its own gun cycle allows (so most mover
ticks have a silent holder), and in the 8 m street the flank goal (`_flank`, preferred_m 90 deg off) clamps to the
kerb next to Rivet, so the "flank" is a short walk to the kerb.

## Build (only in `foe_sig_pair*.gd` and the swat row's `signature`)

1. **The mover sprints**: its gait is the kind's run (find how FoeGait / the arch give a run speed: n31 "two ways of
   moving"; name the file:line you used), not `speed_mps`.
2. **The holder covers the run**: while the mover is moving, the holder fires (its `may_fire` stays true and its
   burst cadence for the pair window is the rifle's burst, not a long wait: if the shot cycle is owned by
   `FoeOwnGun`/`EnemyWeapon`, do NOT change those files: instead start the mover's run on the tick the holder's
   next burst begins (sync the swap to the holder's shot), so the two read together).
3. **A flank worth the word**: the goal goes along the street, past Rivet's x, to the far side of him from the holder
   (a crossfire: the angle holder-Rivet-mover >= 60 deg measured, inside `pit.bounds`), not to the near kerb.
Unit tests in `project/tests/unit/test_foe_sig_pair.gd`: mover speed is the run speed; the mover starts on the
holder's burst tick; the flank goal makes >= 60 deg with the holder at Rivet inside an 8 m street.

## Measure

Count from the tracks (`kind_probe` tracks or a small read of your on runs) a **pair moment** = a tick where one
member of a pair fired within the last 0.5 s AND its partner moves > 2.5 m/s. Base value with today's code first
(seeds 1-4, `--foe-sig=swat` at HEAD before your change: use `--rev=<HEAD sha>`), then after.
`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=swat`.
Bars: pair moments x2 or more vs today's code; flank >= 20 %; close+back <= 55 %; dmg/min within +-25 % of none
(`sig_charge/none`); rail: waves 1-4 bot damage paired diff + sd (rail <= 70.94). Append "round 2" to `sig_pair.md`
with PASS/MISS and your decision line at its top. Commit.

## Take

A swat-majority wave (>= 3 swat, <= 3 others; pick from your on2 runs, both arms reach it):
`node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --follow=swat --left=flags:--foe-sig=none
--right=flags:--foe-sig=swat --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_pair_swat2`; ffprobe; Read 4
frames yourself where a pair is on screen; one honest sentence on what a player sees right vs left. Replace the
`sig_pair_swat_side.mp4` row in `gtai-masters/n33/foes/frames.json` if the new take reads better.

## Owned files

`project/features/combat/squad/foe_sig_pair*.gd`, the `swat` row of `enemies.json` (`signature` only; a new field
needs `foe_sig_row.gd` + `enemies.schema.json`: allowed, one field), `project/tests/unit/test_foe_sig_pair.gd`,
`evidence/n33/foes/item1/sig_pair/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your take + frames.json row),
`build/**`. Forbidden: everything else (`docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`,
`foe_own_gun.gd`, `enemy_weapon.gd`, other sig files, react/kills/decay). No stash, amend, rebase, `add -A/./-u`,
reset, push.

## End

Report: files, commits, the run-speed source, pair moments before -> after, round 2 table, take + what it shows,
what you could not do. END.
