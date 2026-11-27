# n32 ground g11b: quest 1 yard first fight, main | HEAD (replaces the g11 text)

Window ticks 1955-4055 (35.0 s, 2102 frames, 1920x1080 side by side, 32 px/m). The old g11 takes (ticks 1141-2100, opening dialogue) were discarded.

## Seed and window
- `prologue_play_take.mjs --bot` passes no `--seed`, so it runs `World.DEFAULT_SEED` = 1 (`project/boot/world.gd:12`).
- NEED: the probe extension (committed file untouched) did not fit the debt ratchet (dev_loc 46143 -> 46150, ground_n32 275 -> 282 lines) and the line-length lint; the measurement was taken with an extended copy of `project/dev/ground_n32/yard_rounds.gd` that writes `first_round_tick` and `first_in_8_tick`; `node tools/dev/run.mjs res://dev/ground_n32/yard_rounds.gd --out=<abs.json> --seeds=1 [--foe-moves=legacy]` (`g11b_rounds_head.json`, `g11b_rounds_legacy.json`).
- Seed 1: HEAD first_in_8 2195, first_round 2212, cleared 4308, 29 rounds (0 inside 4 m); legacy (= main behaviour) first_in_8 2195, first_round 2212, cleared 6415, 94 rounds (22 inside 4 m). Same first ticks on both arms.
- from = 2195 - 240 = 1955; limit = 1955 + 2100 = 4055 (under the cap 4308 + 120).

## Commands (APPDATA=gtai-n32/appdata/ground)
- `node tools/ground/prologue_play_take.mjs --rev=71ef7a745 --out=build/n32/g11b/main --from=1955 --limit=4055`, same with `--rev=62ac7589b` -> `head`.
- `node tools/ground/play_take.mjs --side=build/n32/g11b/main,build/n32/g11b/head --out=build/n32/g11b/q1_yard_fight_side.mp4`: 35.03 s, 63.2 MB.

## Look (stills at 1 s, 17 s, 33 s)
- 1 s: both arms still in the opening dialogue ("DALE WINNICK") with Rivet at the conveyor, one cop on the right firing, two more standing south; identical, the window opens on the same state (tick 1955, the fight starts at 2195).
- 17 s: main: Rivet walks west under the burning hall with cops at left, right and below, three in a spread all holding a gun up. HEAD: the arms have diverged (Rivet is rolling in the middle of the yard, a cop beside a skip firing at him, a dead cop at the conveyor, three cops bunched at the south gate in gun-down travel stance, not shooting).
- 33 s: main: a cop walks along the conveyor with the gun up while Rivet is below him, cops are still strung through the yard. HEAD: Rivet stands in the middle of an almost empty yard, one cop jogging up from the south gun down, the rest dead.
- Read: the HEAD arm shows the intended two modes (bunched/jogging cops gun down while closing, shooters at range), and it clears sooner (4308 vs 6415). Rivet's route differs per arm after the first patrol contact, so the pair is not a frame-identical A/B. Only 3 stills were looked at; I did not count shooters over the whole film.

## Proposed sentence
"The yard cops now run at you with their guns down and stop to shoot from range, so nothing blasts you at point blank and the first fight is over in about 70 s instead of 105 s."
