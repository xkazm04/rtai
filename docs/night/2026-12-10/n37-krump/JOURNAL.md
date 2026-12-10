# n37 KRUMP journal (lane: General Krump, branch n37-krump, slot gtai-wt/n37-krump)

Brief: `C:\Users\kazda\kiro\gtai-n37\briefs\common.md` + `krump.md`. Run ends 10:00 on 2026-12-11; start nothing new after 09:15.
Clock: use PowerShell `Get-Date` or bash `date` (both agree). Godot runs here are fast (a 180 s fight ~35 s headless, a 640-tick film ~1 min).

## How I run things (resume here)

```
cd C:/Users/kazda/kiro/gtai-wt/n37-krump
export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
source C:/Users/kazda/kiro/gtai-cap/gov/env.sh
export APPDATA="C:/Users/kazda/kiro/gtai-wt/n37-krump/build/appdata"     # films only
# numbers (one bot group per call):
node tools/bosses/numbers.mjs --boss=krump --bots=humanduel,duel --seeds=1-3 --quit=10800 --out=build/bosses/<label>-a \
  --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-krump.json --label=n37-<label>
# film (arena shot; the extra --bot=boss overrides the shot's reel bot). "UNVERIFIABLE: rivet off screen" is fine, stills exist:
F="--boss=krump --bot=boss --boss-brain=on --duel-kit=on --stance=on --boss-cam"
node tools/film/film.mjs arena --out=build/film/<name> --ticks=640 --ppm=64 --lock=off --seed=1 --stills=388-420,566-614 -- $F --bot-style=kite
#   before side: add --rev=df26dcc87 --native=donor ; last stand: add --phase=3 ; human bot: --bot-style=duel --bot-human ; max 240 stills
# strips of crops that follow the boss (the probe's own `screen` for the boss is wrong; strip.py maps pos through cam, y x 0.819):
python -I build/strip.py <out.png> <box px> before=<film dir> after=<film dir> <a-b:step>      # PPM env for non-64
```
`build/strip.py` is git-ignored scratch; rewrite it from this note if lost (crop box round `ppm*x+cam_x, ppm*0.819*y+cam_y`).

## Baseline (22:00-22:15, base df26dcc87, flags brain+duel-kit+stance, cap 180 s)

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|
| humanduel (s1-3) | 3/3 | 90.8 | 321.9 | 9 | 36 | 2.965 | 90/44/38/0 |
| duel (s1-3) | 3/3 | 54.2 | 10.9 | 0 | 37.7 | 2.677 | 56/32/20/0 |
| orbit (s1-2) | 0/2 | - | 220 | 9 | 24.4 | 2.48 | 62/29/85/1 |
| hug (s1-2) | 0/2 | - | 294 | 10 | 28.6 | 2.445 | 100/46/68/1 |
| kite (s1-2) | see cycle 1 | | | | | | (seed 2 ran while I edited: 20 script errors, re-run) |

humanduel hit rates (what lands on a person): sidearm 4/4, sabre_lunge 7/12, fist_jab 21/38, backhand 8/15, megaphone 6/12, airstrike 2/4,
fist_cross 8/18, sabre_back 7/16, stomp 6/20, shield_charge 1/4, sabre_cut 3/15. Perfect duel bot: jab 8/36, everything heavy 0.
Files: `evidence/bosses/n37-base-krump.json`, `build/bosses/n37-base-a|b/`.

## What I saw in the first films (22:10)

- The suit: no shadow at all, legs cycling at 0.55 m a frame under a sheet whose stride at 8 m a cell is 1.3 m a frame (measured from the
  sheet's contact frames), so the legs ran 2.4x too fast for the ground; the jet dash (17 m/s) slid the walk pose with frames flipping every
  2 ticks; the medal shield was a 1.36 m disc at leg height that hid his feet whenever he faced the camera.
- The general: the sergeant sheet's soles sit at 0.975 of the cell, the view anchored it at 0.86, so he stood 0.4 m "below" his own position;
  he is a green cop with a shotgun and a drawn line for a sabre (the worst visual thing in the fight; art is cycle >= 02:00).
- Against the kite bot the suit almost never walks: dash, stand and blow, dash.

## Cycle 1 (22:00-22:40) grounding, both bodies: commit "bosses(krump): he stands on the floor"

- Built `KrumpGait` (meter in `KrumpMoves`, view reads it), `KrumpFloor` (shadow, dust, marks, jets), rewired `KrumpBodyView` (body is a
  child node under the gait's transform: bob, lift, lean, plant squash). krump.json `gait` + schema. Tests: `test_krump_gait.gd` (9).
- Grounding number (kite, seeds 1-2, same fights judged both ways): share of moving ticks whose pose explains the travel 0 % -> 100 %
  (was: every tick a walk at 0.55 m a frame under a 1.3 m stride, dashes walked at 31 frames/s); metres of ground per leg cycle 1.98 -> 4.2-4.3
  against 5.2 drawn (the rest is the shorter sideways step, side_k 0.6). 34-43 air phases a fight (jet dashes and charges).
  The number is true by construction once the stride is matched; the frames are the proof.
- Frames (64 px/m, kite seed 1): the dash now shows two amber jets, an amber wash on the floor, the shadow under him and a dust ring with
  skid streaks where he lands; before it was the standing sprite translated. Feet visible because the shield moved to his arm.
  General: soles now on his shadow (was 0.4 m under his position).
- Not judged yet at normal speed by eye beyond strips; mp4 pair saved: `gtai-masters/n37/krump/c1_grounding_suit_before_after.mp4`.
- Sim untouched: scenarios --changed 5/5 ok, unit --changed 37 ok, kite baseline re-run after the edit matches the afterd3 row (0/2, 249, 11).
- Lint: gdformat/gdlint clean, debt ok (gait at exactly 200 lines).
- Next: cycle 2 = why the human bot dies (per-blow hp and deaths per phase in KrumpHook telemetry), then tempo (pressure and breath).
