# n37 TORQUE journal (branch n37-torque, base df26dcc87)

Resume notes: briefs are `C:\Users\kazda\kiro\gtai-n37\briefs\{common,torque}.md`. Run until 09:15 (2026-12-11),
close by 10:00. Env for every run: `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`
and `source C:/Users/kazda/kiro/gtai-cap/gov/env.sh &&`. One heavy job at a time, foreground, with a timeout.

Tools I built (use them):
- `node tools/bosses/take.mjs --boss=torque --out=build/take/<name> --bot=humanduel|duel|orbit|hug|kite --seed=1 --ticks=1500 [--ppm=64 --follow=boss] [--movie] [--stills=a,b-c]`
  films the arena (windowed on the second screen), writes probe.json (a row per tick), stills, take.mp4, ground.json. ~30 s per 1500 ticks.
- `node tools/bosses/ground.mjs <take dir>`: grounding numbers. `node build/sum.mjs <label> <bots...>` (scratch) prints per-run rows.
- Numbers: `node tools/bosses/numbers.mjs --boss=torque --bots=<one> --seeds=1-3 --quit=9600 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-torque.json --label=n37-<label> --out=build/bosses/n37-<label>-<bot>` (~35 s a run; 160 s cap as the older tables).
- Strips from a movie: `ffmpeg -i take.mp4 -vf "select='between(n,A,B)',crop=280:280:500:260,tile=12x2" -frames:v 1 strip.png`.
- `tools/godot/check.mjs` reports cyclic compile errors that are not mine; trust `run_unit --select=` instead.

## Baseline (22:00-22:10), label n37-base, seeds 1-3, cap 160 s

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 | 104.5 | 288 | 8 | 47.1 | 2.08 | 193/19/33/1 |
| duel | 3/3 | 77.2 | 56.5 | 0 | 48.5 | 2.02 | 163/19/16/1 |
| orbit | 0/3 (82 % dealt) | - | 105 | 2 | 36.9 | 2.30 | 224/72/22/16 |
| hug | 3/3 | 154.8 | 50 | 0 | 38.0 | 1.98 | 247/28/31/2 |
| kite | 0/3 | - | 121 | 1 | - | - | see evidence/bosses/n37-base-torque.json |

What the first filmed take showed (humanduel seed 1, `build/take/base-h1`):
- He almost never walks: of 1353 ticks 51 are IDLE walking. The fight is jab -> spin -> jab -> punch -> jab -> cross ...
  with 1-tick gaps (a machine; that is the mediocre feel). Most of his travel happens INSIDE attacks: the spin's dart
  (windup), the lunge (active), the dash, and the shove of Rivet's hits.
- Grounding, baseline: 89-90 % of his moving ticks drew no stepping pose (a frozen attack or hit cell sliding);
  the dash drew the walk cycle at 20 m/s (2.8-2.95 m per 8-drawing cycle against a drawn stride of ~1.1 m).
- The hit sheet (0.2 s) replaced the tell's pose whenever Rivet hit him mid-tell: the tell on his body vanished.
- The brief's claim "no close row reaches a Rivet at his skin" is wrong: BossZone measures from his centre, a hugger
  IS inside the jab's cone and the spin's ring. The hug bot wins because it reads every tell perfectly at 18 ticks and
  rolls (3.2 m, i-frames 2-14) out of every quick blow while shooting; it is a perfect dodger at point-blank range.
  spin_kick "landed" 61/62 on the human bot (it blocks it: chip + 36 guard drain; 20 spins a fight).

## Cycle 1 (22:10-22:35) grounding: he bounds instead of sliding  [render only, no sim change]
- `TorqueGait` (new): beyond a prowl he BOUNDS (dash = low bounds of 2.4 m, hop = one arc, spin dart = skips,
  wall-kick = one high leap, lunge = low charge, a blow = SHOVE with skid scuffs). Lift, lean into travel,
  landing squash, contact shadow shrinks in the air. `TorqueDust` (new): push-off kick, footfall puff, landing ring, scuffs.
- `TorqueCard`: the sheet now walks in its own full-size space and is scaled about the world origin (stride and
  planted sole fit card_k 0.8); a tell or live blow keeps its pose through a hit; the spin whirls 1.5 turns over
  its live window; held stride pose in a bound, tuck in a hop.
- Numbers (humanduel s1, 64 px/m, 700 ticks): moving ticks with no pose of their own 90.2 % -> 0.4 %.
  HONEST: that number counts "a pose of his own" by the gait's kind, so it is close to a tautology; the eye test is the
  strip `gtai-masters/n37/torque/c1_dash_{before,after}.png` and the side-by-side mp4. The lift is small at 32 px/m.
- NOT yet proven: the walk's sole slide. He walks so little (and at 7.5 m/s, 2 ticks per drawing) that the number
  (0.89 of the ground covered in the orbit take) is not readable. Re-measure when he prowls (cycle 2).
- Tests: test_torque_gait (8). Lint: gdformat, banned-api fixed; debt rise accepted (dev folder).

## Plan from here
C2 rhythm + prowl: phrases (2-3 blows) then a breath where he circles/hops/baits; slow prowl that fits the walk cycle.
C3 the hug/point-blank shooter; C4 intelligence (adapt to parry/block/roll); C5 interactivity (stagger, overheat cash-in);
C6 his own sheet (after 02:00, one Opus sub-agent, gtai-art/gen.mjs).
