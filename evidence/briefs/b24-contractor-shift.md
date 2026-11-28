# Brief b24 (foes n33, item 1): the contractor fires, then shifts its angle

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. Code + tests committed by 25
minutes in, evidence by 50 (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 12 min a hook). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time (a sub-agent may hold the lane's other slot; it does not edit the files below). Fix lint and format findings in your
own edit and go on. Mutate at most `--max=15`, `--tests=<your test>`, the changed lines.

First: `git status --short`; if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json` or its schema are dirty, report a NEED and END.

## Why this signature

Owner: each kind fights its own way; "AI is waiting to shoot too much". The plan's contractor row (peek + flank,
`evidence/n33/foes/item1/b5_cause_and_plan.md` row 4) rode on the patrol peek, which is PARKED (four rounds: hiding cut
shots, `evidence/n33/foes/item1/sig_peek/sig_peek.md`). Base contractor (`evidence/n33/foes/item1/base/kinds.md` line 16):
close 51 % + back 31 %, cover 4 %, flank 0 %, rel/s 0.62, dist 4.3/9.3/19.8 m. Its row reads as a professional rifleman
(fastest strafe 2.4 m/s, flanks, cover_bias 1). Distinct from the others: SWAT pair (one fires, one runs), gunner (plants,
slow turn), patrol (presses). The contractor's own way, director's design: **fire, then shift**: after each burst it
moves sideways round Rivet to a new angle at its preferred range and fires again from there; it never fires two bursts
from the same spot and never walks straight in or out.

## Build

1. Signature kind `shift` (`foe_sig_row.gd` + schema + the contractor row):
   `"signature": {"kind": "shift", "shift_deg": 40, "shift_mps": 2.4}`. A new `foe_sig_shift.gd` (about 80 lines) plugged
   through `FoeSig.make` like `FoeSigPair` (read `foe_sig_pair.gd` / `foe_sig_plant.gd` for the hooks: `velocity`,
   `may_fire`).
2. Behaviour: when its burst ends (find where a burst completes for a squad shooter: `burst_left` reaching 0 after a
   release; name file:line), pick the next spot: rotate the contractor's bearing about Rivet by `shift_deg` (the side
   with a clear `map.clear_line(spot, rivet)`, else the other side, else keep the spot), radius = clamp(current distance,
   `preferred_m` - 1, `preferred_m` + 1). Move there at `shift_mps` facing Rivet (strafe, gun up: it may NOT fire while
   shifting), then on arrival (0.5 m) fire as soon as the squad lets it. If Rivet comes inside `danger_m`, today's
   behaviour (back off) wins. Blind = today's route.
3. Tests `project/tests/unit/test_foe_sig_shift.gd`: the spot is `shift_deg` round Rivet at preferred range; no fire
   while shifting; arrival releases fire; a blocked side picks the other; sig off = `velocity` INF / `may_fire` true.

## Measure

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_shift/on --seeds=10 --waves=10
--game-flag=--foe-sig=contractor` against `evidence/n33/foes/item1/sig_charge/none` (none arm, seeds 1-10). Bars,
contractor: strafe+flank share >= 30 % (base 0 + its strafe column); close+back <= 55 % (base 82); rel/s >= 0.62 (base);
dmg/min within +-25 % of none; life p50 within +-30 %; rail: waves 1-4 bot damage paired diff with sd (<= 71.2).
`evidence/n33/foes/item1/sig_shift/sig_shift.md`: table, PASS/MISS, one honest sentence on what a player sees. Commit.

## Take (only if strafe+flank and rel/s pass)

The highest-contractor-share wave both arms reach: `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n>
--seconds=20 --follow=contractor --left=flags:--foe-sig=none --right=flags:--foe-sig=contractor
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_shift_contractor`. Pick the tick window from the on track where
a shift is live and start there; ffprobe; frame 0 / middle / last show the followed contractor; Read 4 frames yourself;
one sentence right vs left; one `frames.json` row. Delete raw avis.

## Owned files

`project/features/combat/squad/foe_sig_shift.gd` (+ `.uid`), `foe_sig.gd` (`make` line), `foe_sig_row.gd` (the `shift`
fields), `project/data/schemas/enemies.schema.json` (those fields), the `contractor` row of `enemies.json` (`signature`
only), `project/tests/unit/test_foe_sig_shift.gd` (+ `.uid`), `evidence/n33/foes/item1/sig_shift/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_shift_*` + its frames.json row, `build/**`. Forbidden: everything else
(other sig files, `enemy_motor.gd`, `foe_gait.gd`, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`,
react/kills/decay, other worktrees). Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`,
reset, push.

## End

Report: files, commits, the burst-end file:line, the table with PASS/MISS, mutate score, take + what it shows, what you
could not do. END.
