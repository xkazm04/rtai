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

## Cycle 2 (22:40 - 23:15, committed at 06:50 by the resumed session): a wider kit

The first session died on a rate limit at about 23:15 with this cycle built, measured and filmed but not committed.
The resumed session (06:30) read the diff, ran the changed tests (341 passed) and lint, fixed what lint caught
(servo.json not canonical: `5.0` written by Python; `rotor_backhand.answers.behind` 60 is over the schema's 30, set
to 30; `rotor_backstep.recovery_s` 0.1 under the schema's 0.2, set to 0.2; two files one line over their debt
ratchet, trimmed back) and committed it. The numbers below were measured at 23:04-23:10 with behind 60 and the
0.1 s recovery; the next cycle's measurement carries the two schema fixes.

Worst thing seen: his kit repeats (entropy 1.69 bits: swipe, backhand, spin and little else close in).
Built (`ServoKit`, `servo.json duel.kit`, five rows in `bosses.json`, docs/bosses/servo.md section 9.2):
- `rotor_lance` (quick 0.55 s): a 7.5 x 1.5 m lane; backing off is in it, a sidestep clears it; block or parry.
- `pad_slam` (heavy 0.9 s): both pads rise over his head and come down on a 2.7 m ring set on Rivet 2.8-5 m ahead;
  no guard or parry takes it; leave the ring and punish 0.9 s.
- `rotor_vault` (heavy 0.9 s): crouch 0.5 s, fly over Rivet, land 3.4 m past him turned round on a 2.6 m ring; the
  backhand or the thrust chains out of it. A roll back is into the ring.
- `rotor_backstep` (rush hour): he flies 6 m straight back and the led dash or the rack spit follows.
- `rack_spit` (rush hour): two dive drones leave the rack on Rivet's spot while he keeps swinging.
Chains and the `answers.behind` weights are in section 9.2.

| bot (seeds 1-2) | downed | ttk s | taken | deaths | picks/min | repeat | entropy | dead <0.5/0.5-1/1-2/>=2 | idle |
|---|---|---|---|---|---|---|---|---|---|
| duel base -> c2 | 3/3 -> 3/3 | 53.8 -> 64.5 | 32.9 -> 98.6 | 0 -> 1 | 35.3 -> 39.5 | 2 % -> 0 | 1.67 -> 2.80 | 38/39/25/0 -> 84/50/3/0 | 41 -> 32 % |
| humanduel | 3/3 -> 3/3 | 81.4 -> 80.9 | 192 -> 240 | 4 -> 5 | 35.0 -> 35.3 | 2 % -> 0 | 1.69 -> 2.98 | 54/45/48/0 -> 76/71/6/2 | 44 -> 34 % |
| orbit | 0/2 -> 2/2 | cap -> 220 | 383 -> 211 | 6 -> 3 | 30 -> 36 | 1 % -> 1 % | 2.50 -> 2.98 | 103/124/52/4 -> 133/136/19/3 | 41 -> 37 % |
| hug | 1/2 -> 0/2 | 210 -> cap | 378 -> 502 | 6 -> 8 | 32.5 -> 38.1 | 0 -> 0 | 1.86 -> 3.01 | 105/98/82/0 -> 143/140/27/0 | 45 -> 36 % |
| kite | 0/2 -> 0/2 | cap | 307 -> 346 | 4 -> 6 | 31 -> 33.2 | 0 -> 0 | 2.36 -> 3.16 | 145/109/49/3 -> 119/135/26/2 | 40 -> 35 % |

Read: entropy is past the 2.5 target for every bot with no repeats; the 1-2 s dead gaps fell from 48 to 6 against
the human bot. The duelling bots now take three times the damage (the slam and the vault go through a guard). The
human bot still wins 3 of 3, with 5 deaths over 3 fights (target: 2 of 3, 1-2 deaths each): about right.
NOT better: the orbit bot now downs him in both seeds (it took 383 and never won; now 211 and wins in 220 s). The
new rows are front-loaded (lane, ring ahead, vault along the aim) and a circling Rivet is rarely in front long
enough; the backhand weight against a Rivet behind him helps only while he turns. Hug and kite got harder.
Seen in film (`build/film/c2-moves`, `c2-fight`, `gtai-masters/n37/servo/c2_full_fight_humanduel_32.mp4`): the slam
reads (pads up over the rack, a ring, both pads in the floor, a white stagger ring when the bot punishes it); the
vault and the break-off are hard to read at 32 px/m when he is pinned against the bay doors and the van (he cannot
back off 6 m there, so the break-off is a short shuffle). He still stands still between blows close in: the next
cycle.

## Cycle 3 (06:40 - 07:35): he keeps his feet between blows, and a parry chokes a rotor

Worst thing seen: between blows close in he stands and turns (`ServoDuel.stands`, the c2 film: 84 % of his close-in
ticks between attacks are motionless). Second: a parry does nothing to him beyond the stance meter, so the
duel bot's 21 parries a fight leave no mark on the fight.
Premise checked: `ServoDuel.stands` only faced Rivet; `BossBrain.idle` calls `brain_step` every idle tick, so a
step there runs every idle tick. A parry is `BossStance.meet` -> `BossFight.cut_short` (ACTIVE -> RECOVER early).
Built (sim under `--boss-brain` only; servo files only, no shared edit):
- `ServoFootwork` (`servo.json duel.footwork`): 0.45 s steps at a half-sine walk up to 3 m/s, 0.3 s planted;
  back from a true hug (< 2.1 m from his centre), in past 3.6 m, across to the side Rivet circles to (> 20 deg/s,
  the cut-off), else alternating. First try (near 2.6, far 3.8, 3.4 m/s) backed off from every exchange: the human
  bot's deaths went up (11 in 3 fights); tuned to 2.1 / 3.6 / 3.0 and a full side step.
- `ServoStutter` (`servo.json duel.stutter`): a parried swipe or thrust chokes the right pad for 3 s, a parried
  backhand the left; every row that pad leads waits that long. The rig draws the choked pad dark, its blades
  nearly still and kicking round in jerks, ink smoke coughing off it (`ServoPad._choked`). First look: the smoke
  alone did not read at 64 px/m; darkening the pad made it read.
Measured (`evidence/bosses/n37-c3-servo.json`; the "c2" column is the committed c2 re-measured at 07:00 with the
two schema fixes, `build/bosses/n37-c2b`, humanduel only):

| bot | c2 (committed) | c3 |
|---|---|---|
| humanduel 1-3 | 3/3 downed, ttk 118 s, 10 deaths, entropy 3.04 | 3/3, ttk 127 s, 9 deaths, 39.4 picks/min, entropy 2.84, repeat 0.3 %, dead 135/98/20/0 |
| duel 1-3 | (23:04: 3/3, 64.5 s, taken 98.6, 1 death) | 3/3, 59.8 s, taken 42.3, 0 deaths, entropy 2.73 |
| orbit 1-2 | (23:10: 2/2 downed, 220 s, taken 211) | 0/2 downed, taken 260.5, 4 deaths, entropy 3.09 |
| hug 1-2 | (0/2, taken 502) | 1/2, 217 s, taken 451.5, 8 deaths |
| kite 1-2 | (0/2, taken 346) | 2/2, 205 s, taken 191.5, 2 deaths |

Stillness (seed 1 human fight, close in = Rivet within 4.5 m, up to his defeat; `still2.mjs` over film probes):
between attacks 84 % of ticks motionless (c2 film) -> 29 % (c3 film). Inside his attacks it is 56 % -> 37 %, and
that part is by design: a tell that does not lunge and a punish window stand still (the d8 rule; a body drifting in
a wind-up is a grounding fault). Seed 1 human fight: he went down at 66 s with 7 parries and 5 breaks (the c2 film of
the same seed ran 100 s without a win).
Read: the footwork answers the circling bot (orbit no longer wins: the cut-off keeps it in front); the duel bot
parries a lot and now profits from the stutter (taken 98.6 -> 42.3). The human bot is unchanged and still dies
about 3 times a fight in 2 minutes: too hard and too long against the target (2 of 3, 1-2 deaths, 60-100 s). Kite
now downs him in both seeds (slowly, 205 s); the footwork does not run at range, so that is the run-to-run spread
of a changed fight, not a kite answer lost.
Seen in film (`c3-close`, `c3-full` vs `c3-full-before`, `c3-stutter`): between blows he now takes short steps on
his planted feet, sidestepping with Rivet and backing out of a hug, legs stepping, dust at each footfall; the choked
pad hangs dark with its blades stalled while the other one keeps working.
Next: the human bot's difficulty and the fight's rhythm. He chains 130 of 230 picks back to back: one even stream.

## Cycle 4 (07:30 - 08:00): pressure and breath

Worst thing measured and seen: the human bot died about 3 times a fight and needed 2 minutes (c3: 9 deaths in 3
fights, ttk 127 s), and the fight read as one even stream: 130 of 230 picks against it were chains, a blow out of
every recovery.
Premise checked: `BossPicker` takes a chain row with no gap whenever the recovered blow lists one that is ready;
nothing ever ends a string except a cooldown.
Built (`ServoBreath`, `servo.json duel.breath`; servo files only): his blows come in strings of 2 (depot), 3 (rush
hour), 4 (overtime). After a string's last blow recovers he breathes 0.9 s: every row of the phase waits (the shove
too), the footwork steps him, and both pads vent steam (the punish window's own cue, `ServoPad.steam`), so the
player sees the window. A 0.9 s gap on its own, a break or a phase change starts a new string.

| bot | c3 | c4 |
|---|---|---|
| humanduel 1-3 | 3/3, ttk 127 s, taken 373, 9 deaths, 39.4/min, entropy 2.84, dead 135/98/20/0 | 3/3, ttk 80 s, taken 214, 4 deaths (1, 2, 1), 32.8/min, entropy 3.00, repeat 0.9 %, dead 70/47/26/1 |
| duel 1-3 | 3/3, 59.8 s, taken 42, 0 deaths | 3/3, 64.3 s, taken 108, 1 death, entropy 2.77 |
| orbit 1-2 | 0/2, taken 260.5, 4 deaths | 0/2, taken 303, 5 deaths |
| hug 1-2 | 1/2 at 217 s, taken 451.5, 8 deaths | 2/2 at 203 s, taken 407.5, 6 deaths |
| kite 1-2 | 2/2 at 205 s, taken 191.5, 2 deaths | 1/2 at 237 s, taken 263, 4 deaths |

Read: the human bot now lands in the target band (1-2 deaths, 70-94 s; it still wins 3 of 3, the target is 2 of 3).
Every exploit still costs 2.5-4 lives and takes 2.5-3 times as long as fighting him straight. The 1-2 s dead gaps
rose (6 -> 26 against the human bot): that is the breath, on purpose, and no gap is over 2.4 s.
Seen in film (`build/film/c4-fight`, seed 1, 80 s): the windups now come in visible strings (swipe, backhand, then a
gap; in rush hour swipe, backhand, spin, then a gap), and in each gap he steps on his feet with both pads venting.
Between attacks close in he is motionless 25 % of the time (c3 29 %, c2 84 %).

## Cycle 5 (07:50 - 08:05): impact on the rig

Worst thing seen in the c4 film: a hit only flashes him white; the body does not move, so a claw chain or a punish
on 5 m of machine reads as nothing. Built (render only, `ServoHover.kick`, called by the rig when the body's
`hurt_tick` changes): the drawn body is shoved away from Rivet on the existing lean spring, 0.12 m/tick of spring
speed + 0.01 per hp of the bite, capped 0.35: a 1-2 hp claw bite presses him back about 0.17 m, a heavy blow 0.43 m,
settled in a third of a second. First try (0.08 + 0.006/hp, cap 0.2) was invisible in the before | after film;
raised. Seen (`gtai-masters/n37/servo/c5_hit_flinch_before_after_64.mp4`, frame diff at tick 268): the whole rig
rocks back a few pixels under each bite. Honest limits: modest at 32 px/m, and nothing while he is down (the
kneel draws him without the lean), where the biggest hits land. Sim untouched: no numbers to re-run.
Tests: `test_servo_flinch` (4).

## Cycle 6 (08:00 - 08:12): he remembers what worked. REVERTED

Tried (`ServoMemory`, `servo.json duel.memory`, servo files only): each of his blows judged on its first recovery
tick; landed and not parried = its row's pick weight x1.3, parried or met nothing = x0.85, kept within 0.5-2.5 of
the table weight for the fight. Tests passed (6).

| bot | c4/c5 | memory |
|---|---|---|
| humanduel 1-3 | 3/3, 80 s, taken 214, 4 deaths, entropy 3.00 | 3/3, 78 s, taken 182, 4 deaths, entropy 2.96 |
| duel 1-3 | 3/3, 64 s, taken 108, 1 death | 3/3, 67 s, taken 96, 1 death |
| orbit 1-2 | 0/2, taken 303 | **2/2 downed at 209 s, taken 203** |
| hug 1-2 | 2/2 at 203 s, taken 407.5 | 1/2 at 234 s, taken 566.5 |
| kite 1-2 | 1/2 at 237 s, taken 263 | 1/2 at 236 s, taken 250 |

Reverted file by file (`git checkout HEAD --` on servo_duel.gd, servo.json, its schema; the two new files removed;
a copy kept outside the repo). Why: nothing a player would see changed against the human bot, and the circling
exploit got its win back: against an orbiting Rivet his front-loaded blows miss, so the memory turned their weight
down and fed the circler. An adaptation layer needs an exploit-aware judge (a miss on a circler should raise the
answers to circling, not just lower the blow); that is a bigger piece than the time left.

## Cycle 7 (08:32 - 08:40): the hit rocks him while he kneels too

The c5 flinch did nothing while he was down after a stance break, where the biggest hits (the finisher, 27 hp) land:
the rig only added the lean while he stood. One line in `servo_rig.gd`: the lean is added unless he is defeated
(the fall keeps its own curves). Seen at tick 463 of the seed 1 close-up (`build/film/c7-down-flinch.png`): the
kneeling rack is thrown back under the finisher. Render only; tests and scenarios unaffected.

## Close-out (08:20 - 08:45)

Full unit suite: all pass except 3 city tests (`test_city_cop_fire.test_told_rounds_are_bit_exact_native_vs_reference`,
`test_city_police_run` x2), which fail with `Out of bounds get index '6' (on base: 'PackedInt32Array')`: the slot's
native DLLs are older than the `native/` commits e93e59b1b / 6283f3a23 (the counters array grew). Not mine (common.md).
Lint: all 22 checks pass. Scenarios: 71 of 71 pass (no digest moved).
