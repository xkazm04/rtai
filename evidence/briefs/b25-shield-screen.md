# Brief b25 (foes n33, item 1): shield robots screen the gunners

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. Code + tests committed by 25
minutes in, evidence by 50 (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 12 min a hook). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time. **Free only the PID you started; never kill by name.** Fix lint and format findings in your own edit and go on.
Mutate at most `--max=12`, `--tests=<your test>`, the changed lines.

First: `git status --short`; if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json` or its schema are dirty, report a NEED and END.

## Why and design

Owner: each kind fights its own way. The shield robot's row: "Slow shield carrier with a wide armoured front. Circle behind
it to land a full hit." Today it walks head-on at Rivet (`project/features/combat/squad/foe_shield.gd:29-34`) and lunges.
Plan row 8 (`evidence/n33/foes/item1/b5_cause_and_plan.md`): **screen**: while a ranged ally (any squad member whose weapon
is ranged: gunner, swat, contractor, patrol, rocket) lives within 12 m, the shield robot's walk target is the point 1.5 m
in front of the nearest ranged ally on the segment ally -> Rivet, facing Rivet (its slab between the gun and Rivet). No
ranged ally, or Rivet within `attack_m` + 0.5 m of it: today's head-on approach and lunge (unchanged). Row:
`"signature": {"kind": "screen", "screen_m": 1.5, "ally_m": 12}`. Base (`evidence/n33/foes/item1/base/kinds.md` line 22):
only 16 shield robots in 20 seeds (tier 4, waves 9+).

## Build

1. `foe_sig_row.gd` + schema parse `screen`; the shield_robot row gets it; a small `foe_sig_screen.gd` (about 40 lines,
   `static func target(e, pit) -> Vector2`, INF when no ally) called from `FoeShield.step` behind `FoeSig.on` (+ about 4
   lines; keep `foe_shield.gd` <= 200 lines). Name file:line.
2. Tests `project/tests/unit/test_foe_sig_screen.gd`: target sits `screen_m` in front of the nearest ranged ally toward
   Rivet; no ally within `ally_m` = INF; a melee-only ally is not screened; sig off = today's walk.

## Measure

Base has 16 shield robots, too few. Find how to start the gauntlet at a later wave in `tools/gauntlet/kinds.mjs` /
`play_takes.mjs` (`--take-wave`, a start-wave flag, or more seeds / waves); report what you used. Per arm (`--foe-sig=none`,
`--foe-sig=shield_robot`), >= 40 shield robots: share of living ticks with the slab between a ranged ally and Rivet (the
ally within 3 m behind it and the robot within 30 deg of the ally->Rivet line) — bar >= 40 % (base: say it); ranged
allies' life p50 with a screen (report); shield dmg/min within +-25 %; the rail on waves 1-4 is untouched (tier 4 spawns
from wave 9: say so, no rail run needed if `--foe-sig=shield_robot` cannot reach waves 1-4; prove with a seed-1 parity of
waves 1-4). `evidence/n33/foes/item1/sig_screen/sig_screen.md`, PASS/MISS, one honest sentence. Commit.

## Take (only if the screen bar passes)

The wave with a shield robot and a ranged ally both arms reach: `node tools/gauntlet/play_takes.mjs ... --follow=shield_robot
--left=flags:--foe-sig=none --right=flags:--foe-sig=shield_robot --name=sig_screen_shield`, 20 s 32 px/m, a window where
the screen is live; ffprobe; frame 0 / middle / last show the followed robot; Read 4 frames yourself; one `frames.json` row.
Delete raw avis.

## Owned files

`foe_sig_screen.gd` (+ `.uid`), `foe_shield.gd` (the hook), `foe_sig.gd` (only if needed), `foe_sig_row.gd` (the `screen`
fields), `enemies.schema.json` (those fields), the `shield_robot` row of `enemies.json` (`signature` only),
`project/tests/unit/test_foe_sig_screen.gd` (+ `.uid`), `evidence/n33/foes/item1/sig_screen/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_screen_*` + its frames.json row, `build/**`. Forbidden: everything else
(other sig files, `foe_shield_card_view.gd` hit/death code, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`,
react/kills/decay, other worktrees). Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset,
push.

## End

Report: files, commits, the hook file:line, how you reached the late waves, the table with PASS/MISS, mutate score, take +
what it shows, what you could not do. END.
