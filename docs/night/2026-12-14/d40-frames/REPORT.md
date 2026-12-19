# d40 frames: REPORT

Opus 5.5, 2026-12-14 09:07-13:00, worktree `gtai-wt/d40-frames`, branch `d40-frames` from main `b347063fa`.
Journal: `docs/night/2026-12-14/d40-frames/JOURNAL.md`.

## Design note, in three lines

- On main the game's own fights (quest 1, the prologue, free roam) never ran the n40 kill warm (it sat behind
  `--impact-n40`), and main's one-frame hitches, night on or off, were builds, loads and full redraws on the
  frame a player feels: a robot wave arriving, the street's step as a wave starts, the ground FX, a boss's engage.
- Each hitch was named by node (`--spans`), then by a timing probe or the cold-load list (`--frames`), and fixed
  where it is made: asked of a worker ahead, built in a quiet frame, or held instead of re-issued. Every warm
  follows `--warm-kills` (on); the held drawings were proven byte-identical on film.
- No look, tuning or sim change: what moved is WHEN a file loads, a rig is built or a drawing is issued.

## What landed (all on `d40-frames`)

| commit | what the player gets |
|---|---|
| `7876b2f5f` | the game's own fights warm their kills by default (quest 1, prologue, roam): `ImpactN40.warm()` follows `--warm-kills`; `--impact-n40`'s look cuts stay flagged |
| `8ec6cbd97` | a gun picked mid-fight no longer stutters Rivet's first run with it (`CarryWarm`) |
| `fcac07ce3` | the n40 robots' first slump no longer stutters (their down cards warmed); CarryWarm spreads its asks over frames |
| `7e8e03d8d` | a robot wave arrives without the street's full redraw (`GauntletFloorBlocks`) or the rig build on its frame (`RobotRigSpares`) |
| `a31026fc1` | the fire's char on the ground is printed once, not every frame (`FxGroundScorch`); robot spares wait for the wave break |
| `4c542e48a` | the King's fight opens without decoding his sheets on the first poses (`KingWarm` on by default) |
| `aa31070a7` | the first soul press of a street fight no longer stutters (n40 souls' deploy warm on by default) |
| `f2a4a2856` | a weapon switch no longer stutters for a second (the wheel's pips parsed weapons.json every frame) |
| `b8fc12fb5` | quest 1's Dock 9 fight runs without a hitch (Rivet's Gloria and the guard rifle's strips warm ahead) |
| `af201c76b` | the King's engage no longer loads his close-up strip on the pitch-swap frame |
| `b707ea7fa` | Rivet's own strips at the boss pitch load before the King engages (`WarmArts`) |
| `9f09b750c` | a picked gun's held art loads before Rivet first holds it |
| `baae1bdf7` | a boss's engage no longer loads the parked cars' close-up atlas on the swap frame |

Reverted: nothing. Dropped inside a cycle: CarryWarm asking all of a gun's strips in one frame (a 15 ms frame
of its own; now inside 1.5 ms a frame), and robot spares built mid-fight (now only in the wave break).

## Flags and the one command to see it

- No new flag. The n40 warm parts follow `--warm-kills` (on by default). Befores: `--impact-n40=off` (the kill
  warm in the game's fights), `--bossart-n40=off` (KingWarm), `--souls-n40=off` (the soul deploy warm),
  `--warm-kills=off` (every kill warm), `--strip-prefetch=off` (CarryWarm and every strip warm). The held
  drawings (floor blocks, scorch), the robot spares and the readout's table cache have no switch: same pixels.
- See it: `node tools/dev/run.mjs res://dev/gauntlet/gauntlet.tscn --windowed --quit-after=5400
  --fixed-fps=60 -- --bot=average --waves=5 --seed=1 --n40=on --spans=<abs json> --frames=<abs json>`
  (node rows and main-thread loads); quest 1: `node tools/dev/run.mjs res://dev/bench/quest1_frames.gd
  --windowed -- --out=<abs json> --from=13600` (now writes its cold strip list and takes `--spans`).

## Numbers (main -> final; windowed, seed 1, the machine shared with three lanes)

Worst single-frame cost of the node behind each hitch (NodeSpans; one run an arm):

| hitch (where a player feels it) | before | after |
|---|---|---|
| the King's opening, `king_body_view.gd` | 92.6 ms | 6.3 ms |
| Rivet as the King engages (pitch swap), `character_rigs.gd` | 25.7 ms | 1.6 ms |
| the parked cars as a boss engages, `vehicle_stage_cards.gd` (Kronk) | 49.2 ms | 1.6 ms |
| the first soul press, `ghost_deploy_view.gd` (night off) | 56.7 ms | 0.7 ms |
| a robot's arrival / first slump, `arena_robot_rigs.gd` (night on) | 31.5 ms | 9.8 ms (the spare's build, in the wave break) |
| the street's step as a wave starts, `draw: Node2D in gauntlet_floor.gd` | 29.6 ms | 0.3 ms |
| a weapon switch's wheel readout, its draw (night off) | 23.5 ms (p99 9.4) | 2.7 ms (p99 1.8) |
| the ground FX with the fire's char, `draw: fx_ground.gd` (night off) | 14.4 ms (p99 11.6) | 0.7 ms (p99 0.24) |
| a picked gun's first hold, `rivet_held_view.gd` (night on) | 20.2 ms | 7.1-9.0 ms |
| Rivet's first run with a picked gun (gauntlet main-thread strip decodes) | 13, 153 ms (frames 46-67 ms) | 0 |

Frames over 25 ms in the game's own fights (`--impact-n40=off` = main's before):

- Prologue, the game's first kills: **3 -> 0** (main: two runs, the same three kill frames 26-47 ms each time;
  after: two runs alone, 0 and 0).
- Quest 1 at Dock 9 (bench, 1200 frames from tick 13600, two back-to-back pairs): **5 -> 0 and 4 -> 0**; p99
  15.6 -> 13.7 and 15.2 -> 12.3 ms. (My first reading, "13 -> 2", was mostly a quieter machine; corrected.)
- Free roam pin take: 0 -> 0 (no gain to claim, no harm).
- King duel arena: main-thread strip decodes 4 (49 ms) -> 0. A last confirming run (12:36, spans, 900 frames):
  `king_body_view.gd` max 5.4 ms, the engage frame 31 summed 32 ms (it was 114 ms with only the first warm),
  the worst frame after the load 40 ms summed (frame 30: `prop_occlusion.gd` 18 ms + the floor's ease redraw).
- Gauntlet night on, the whole run (spans on): frames over 50 ms 25 -> 0, over 33 ms 172 -> 2, p99 45.4 -> 26.9
  ms; the morning run had a busier machine, so the node rows are the claim and these totals only a reading.

## Shared edits

- `project/boot/collect_call/view/fx_ground.gd` (+6/-2): the scorch layer as its first child, synced in `sync`.
- `project/features/gauntlet/gauntlet_floor.gd` (+2/-7): the blocks handed to `GauntletFloorBlocks`.
- `project/features/arena/arena_robot_rigs.gd` (+4/-3): `_spares.step`, the spare taken before a build.
- `project/features/player/rivet_held_view.gd` (+1): `CarryWarm.attach(self)` (debt: one line past the soft cap,
  accepted in `tools/debt/accepted.jsonl`).
- `project/features/combat/damage/damage_readout.gd` (+17/-2): `weapons()`, weapons.json parsed once (read only).
- `project/features/bosses/king/king_warm.gd` (+30/-3): the default gate, the boss pitch, the poll budget.
- `project/features/souls/ghost_deploy_warm.gd` (+8) and `ghost_deploy_view.gd` (one condition): the default gate.
- `project/dev/bench/quest1_frames_run.gd` (+2): `--spans` and the cold strip list (debt: dev_loc +2, accepted).
- `project/data/tables/launch_flags.json`: the `impact_n40` note. `docs/decisions.md`: seven DECISION lines.
- `tools/debt/accepted.jsonl`: the two accepted rises above (baseline untouched).
- Mine (new): `features/combat/kills/{carry_warm,warm_arts}.gd`, `features/arena/robot_rig_spares.gd`,
  `features/gauntlet/gauntlet_floor_blocks.gd`, `features/fx/fx_ground_scorch{,_mark}.gd`, seven test files;
  edits in `features/combat/kills/{first_kill_warm,kill_outlines,shader_warm,fight_warm}.gd`,
  `features/fx/impact/impact_n40.gd`.

## Digests and gates

- Digests: **none moved**. Every change is a load's timing, a build moved to a quiet frame, or a drawing held;
  headless (the scenarios) runs none of the drawing and no worker loads. `run_scenarios.mjs --changed=main`:
  **42 passed** (11:48 and again at 12:32 on `baae1bdf7`).
- `run_unit.mjs --changed=main`: **1896 passed, 0 failed, 0 skipped** (12:24, `baae1bdf7`; 10 leak-allowlisted
  scripts, none of mine).
- `node tools/lint/lint.mjs`: **all 23 checks pass** over 3741 GDScript files (12:35, `baae1bdf7`).
- `node tools/night/smoke.mjs --quick` on this tree (11:52-12:22): **PASS** on all three passes: headless 43 runs
  0 failed, windowed 8 runs 0 failed, the five bosses 40 s with the night on 0 failed. One headless outlier
  against the base: `arena:krump@on` 22 frames over 25 ms (worst 266 ms, tick 312, "script"), the night-on arm
  only and headless (no drawing code of mine runs there); one error line the base prints too (`kill_char_fx.gd:189`,
  impact's folder, older than today). Report: `gtai-d40/frames-work/smoke_quick.md`.
- Debt: two accepted rises (`rivet_held_view.gd` 282 -> 283 lines, the hook; `dev/bench` +2 lines); baseline untouched.

## Takes worth the owner's two minutes (`gtai-masters/d40/frames/`, `frames.json`)

1. `02_hitches_by_node.png`: every hitch above, before | after, each named where a player feels it.
2. `01_kill_warm_game_fights.png`: the prologue's first kills and quest 1 at Dock 9, frames over 25 ms.
3. `03_soul_deploy_before_after.png`: the first soul press, before (left) | after (right): the same picture.

## Calls for the owner

1. **The first soul press's warm is not byte-identical.** n40 souls' rig cache keeps Tonnage's rig between
   presses, so its hoses carry their sway: 69 of 200 frames differ inside its body by under 30 levels, and side
   by side the crops read the same; the press's 57 ms frame is gone. Recommendation: keep it on (look at
   `03_soul_deploy_before_after.png`; `--souls-n40=off` is the before).

## Still weak (what a player would still notice)

- Every boss's engage (frames 30-32 of a duel) still sums 45-51 ms with spans: `prop_occlusion.gd` 22-33 ms at
  frame 30, which is `PropCardPolys` tracing a prop card's alpha (a GPU read) the first time a body stands behind
  it at the new pitch (gfx/city's file: bake it like `KillOutlines`, or trace the boss art's cards at the load);
  and the floor's redraw on every frame of the pitch ease, which gfx fixed on `d40-gfx` (`fbf8663f6`).
- A robot spare is built in the wave break (the pick card): 10-12 ms in that frame (spans up to 30). Not a fight
  frame, but the card can drop one; a rig built part by part over several frames would clear it.
- `world.gd` (the sim step) now heads the worst lists, 22-36 ms on a few frames a run: not a view cost.
- Souls' `ghost_form_view.gd` 12-16 ms and the `ghost_form_hud` draw 12-13 ms show in the night-on worst ten;
  `rig_cast_shadows` draw up to 18 ms once in a night-off run (gfx).
- Quest 1 was measured only at Dock 9 (the bench fast-forwards); its earlier fights were not timed.
