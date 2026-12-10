# n37 lane SERVO: journal

Brief: `C:\Users\kazda\kiro\gtai-n37\briefs\common.md` + `servo.md`. Slot `gtai-wt/n37-servo`, branch `n37-servo`,
base `df26dcc87`. Run ends 10:00 on 2026-12-11; from 09:15 nothing new (lint, full unit, scenarios, REPORT.md).
Takes: `C:\Users\kazda\kiro\gtai-masters\n37\servo\`.

## How I work (for a resumed session)

- Env: `export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"; source C:/Users/kazda/kiro/gtai-cap/gov/env.sh`.
- Numbers: `node tools/bosses/numbers.mjs --boss=servo --bots=duel,humanduel --seeds=1-3 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-servo.json --label=n37-<label> --out=build/bosses/n37-<label>`
  (about 5 min; flank bots `orbit,hug,kite --seeds=1-2` about 8 min).
- Film: `node tools/film/film.mjs arena --lock=<x,y> --ppm=64|32 --seed=1 --ticks=<n> --stills=<a-b> --out=build/film/<name> -- --bot=boss --boss=servo --bot-human --bot-style=duel --boss-brain=on --duel-kit=on --stance=on`
  (`--lock=off` follows Rivet and loses Servo off the edge; `--rev=<commit>` films a commit: the before).
  Seed 1 human fight: Servo at about (17,18) for ticks 2-70 (the first dash and walk-in), (17.5,21.5) for 250-300.
- The grounding number is logged by the rig every 600 ticks and at his fall: `grep "servo ground" <log>`.
- JSON tables: sorted keys, 2-space indent; edited with python json.dumps(indent=2, sort_keys=True) (byte-identical round trip).

## Baseline (22:00, base df26dcc87) `evidence/bosses/n37-base-servo.json`

| bot | downed | ttk s | taken | deaths | picks/min | repeat % | entropy | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|---|
| duel (1-3) | 3/3 | 53.8 | 32.9 | 0 | 35.3 | 2 | 1.672 | 38/39/25/0 |
| humanduel (1-3) | 3/3 | 80.1 | 192 | 4 | 35.0 | 2 | 1.690 | 54/45/48/0 |
| orbit (1-2) | see json | 236 (cap 240) | 383 | - | 30 | 1 | 2.498 | 103/124/52/4 |
| hug (1-2) | see json | 222 | 378 | - | 32.5 | 0 | 1.861 | 105/98/82/0 |
| kite (1-2) | see json | 237 | 306.5 | - | 31 | 0 | 2.355 | 145/109/49/3 |

What the baseline film showed (seed 1, humanduel, `build/film/base-a`, `base-b`):
- Against the duelling bot he barely moves: after the first dash and a 20-tick walk he stands inside 4.5 m for the
  whole fight, turning at 130 deg/s and sliding 0.35 m in each swipe's tell. No repositioning at all: the agility gap.
- The gap-closing dash moves him at 17 m/s TOWARD Rivet while his body still faces wherever it did (130 deg/s turn):
  he flew sideways and backwards over the floor, on a standing pose. This is the owner's "flying on the floor".
- The old gait: feet on a sine of the metres walked, in the body's frame: a turn on the spot dragged both feet round
  (about 4.7 m/s at the feet), a dash cycled the legs at 7.7 Hz, a stop froze them mid-stride.
- Under the 55 degree boss view the upper body is drawn 1.6 m over the feet, so when he faces up-screen his own body
  hides his legs. Feet alone cannot carry the grounding: the body has to rock, dip, lift and cast.

Note on the baseline's flank rows: the seed-2 runs of orbit, hug and kite carry render-side SCRIPT ERRORs (I was
writing `servo_legs.gd` while the batch ran in the background; the headless rig failed to parse). The sim does not
read the rig: the hug row is identical to feel.md's afterd3 row (1/2, 209.6 s, 378, 6 deaths). Lesson: no edits
while a numbers batch runs; films of a commit use `--rev`.

## Cycle 1 (22:10 - 22:40): grounding. He walks on planted feet and flies when he is fast

Worst thing seen: the gap-closing dash flew him sideways on walking legs; every turn dragged his feet.
Premise checked in code: `ServoRig._leg` (sine gait in the body frame), `BossBrainMoves.step` (dash moves along
`to` whatever he faces, turn 130 deg/s).
Built (render only unless said):
- `ServoLegs`: feet hold a WORLD spot, step one at a time when the rest point leaves them by 0.5 m, land 0.45 m
  ahead, settle home after a stop; in the air both tuck; a landing plants both.
- `ServoHover`: `level` 0..1 = rotors carry him (speed >= 7 m/s, or a locked tell with > 1.5 m still to cover: the
  hop, a long swipe lunge). Upper body rides 60 % higher, shadow leaves the body, pads blow dust rings on the floor,
  body leans into travel on a spring (rocks back at a stop), a dash/hop tell crouches, a landing squashes.
- `ServoTread`: contact shadow per foot, dust puff per footfall, wide dust on landing. Body dips on each footfall
  and the rack rocks onto the standing foot (0.055 rad).
- `ServoWings`: the wing drawing split out of `servo_rig.gd` (293 -> 244 lines).
- SIM (under --boss-brain only): `servo.json duel.air_turn_dps` 420: in the gap-closing dash he banks round to face
  where he flies (550 deg/s with his standing 130) instead of sliding side-on.
- `ServoGaitMeter`: the grounding number, logged by the rig (`servo ground: ...`).
Grounding number (seed 1 humanduel, 4200 ticks, same motion both columns): a drawn foot slid 1.29 m/s per foot
(old gait) -> 0.000; ticks at >= 7 m/s drawn on standing legs 201 -> 66 (what is left is the take-off, 2 ticks each).
Seen in film (`gtai-masters/n37/servo/c1_grounding_*`): before, he crosses the yard side-on with his legs cycling;
after, he turns into the dash pads first, legs gone under him, rings of dust under both pads, lands in a dust burst
and walks the last metres on stepping feet. Honest limits: under the 55 degree view his own upper body hides the
legs whenever he faces up-screen; the shadow in flight is faint; in the close fight he still mostly stands.
Tests: `test_servo_legs` (13), `test_servo_duel_moves.test_in_the_air_he_banks_round_to_face_his_dash`.
Next: cycle 2 = agility and kit (he stands still for the whole close fight; entropy 1.69).
