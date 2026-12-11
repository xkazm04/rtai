# n37 lane SERVO: report (2026-12-10 22:00 to 2026-12-11 08:45)

Two sessions. The first ran 22:00-23:15: cycle 1 committed; cycle 2 built, measured and filmed, then the session
died on a rate limit with cycle 2 uncommitted, and the lane sat idle until 06:30. The resumed session fixed what lint
caught in cycle 2, committed it, and built cycles 3-7 (one of them reverted). Everything that changes the fight is
under `--boss-brain`; the numbers are with `--duel-kit` and `--stance` too. The rig changes (legs, flight look, hit
rock, choked pad, vent) are render only.

## How the fight plays now, against 22:00

1. **Grounding.** At 22:00 his legs moved on a sine wave tied to his own body, not the floor. Turning on the spot
   dragged both feet round. The gap-closing dash cycled his legs at 7.7 Hz and slid him side-on over the floor at
   17 m/s in a standing pose: the owner's "flying on the floor". Now his feet plant on the world's floor and step
   one at a time. At flight speed:
   - his legs tuck and the body rides up;
   - the shadow separates from the body;
   - both pads blow rings of dust;
   - he banks to face his dash.
   A landing plants both feet in a burst of dust. Each footfall dips the body and puts down a puff of dust.
   Still left: when he faces up-screen his own upper body hides his legs (the 55 degree view). His shadow in flight
   is faint.
2. **Agility.** At 22:00, after the first dash he stood within 4.5 m of Rivet for the whole close fight and only
   turned. Between blows, 84 % of his close-in ticks were motionless. Now:
   - Between blows he steps in a walking rhythm: back out of a hug, in from range, and across to the side Rivet
     circles to (the cut-off). Motionless between blows: 25-32 %.
   - His kit moves his body: a vault over Rivet that lands him turned round, a 6 m break-off that sets up the led
     dash, and the swipe's lunge.
   Not done: he still has no burst that out-turns Rivet (no pivot hop). Inside his own tells and punish windows he
   stands still 40-52 % of those ticks. That is the d8 rule, not a fault, but it is the stillness a player sees most.
3. **Intelligence.** At 22:00 he used swipe, backhand, spin and little else (1.69 bits of entropy), in one even
   stream of picks. Now:
   - He has eight blows with chains between them (about 3.0 bits for every bot, repeats under 1 %).
   - His blows come in strings: 2 in the first phase, 3 in rush hour, 4 in overtime. After each string he takes a
     0.9 s breath. That gives pressure, then a window, and the pressure rises with the phases.
   - A parried pad's blows leave his kit for 3 s.
   Did not work: an adaptation layer ("what landed comes back, what Rivet beat fades"). It handed the circling
   exploit its win back, so I reverted it (cycle 6).
4. **Interactivity.** At 22:00 a parry only filled the stance meter, and a hit only flashed him white. Now:
   - A parry chokes the pad that led the blow. The pad goes dark, its blades stall and it smokes, and its blows wait
     3 s.
   - During the breath both pads vent steam. That is Rivet's window, and it reads.
   - A hit rocks the whole rig back on its lean spring, while he kneels as well.
   - The new pad slam cannot be guarded or parried (leave the ring). The vault punishes a panic roll backwards.
5. **Visual design.** New poses for the five new blows:
   - the thrust's pull-back and stab;
   - both pads raised over the rack, then driven into the ring (the slam);
   - the vault's crouch and tuck;
   - the break-off's forward blast.
   Also new: the choked pad and the vent. Not done: no new sheet art. I spent the night on the fight, so the body
   is the old one. The hit rock is modest at 32 px/m (about 5 px for a claw bite, 14 px for a heavy blow).

Is it still mediocre? Less than at 22:00. He now moves between blows, asks five new questions, and has a rhythm. A
parry visibly costs him something. What still reads as weak:
- He stands still through every tell and punish window, and those make up half the close fight.
- He has no burst movement that beats Rivet's footwork.
- He does not learn over the fight.
- The body art is a placeholder.

## Numbers: baseline (22:00, base df26dcc87) -> final

Final sim = cycle 4 (`evidence/bosses/n37-c4-servo.json`; cycles 5 and 7 are render only). duel and humanduel use
seeds 1-3; orbit, hug and kite use seeds 1-2. Dead time is the number of gaps between picks of <0.5 / 0.5-1 / 1-2 /
>=2 s.

| bot | downed | ttk s | taken | deaths | picks/min | repeat | entropy | dead time |
|---|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 81.4 -> 79.9 | 192 -> 214 | 4 -> 4 | 35.0 -> 32.8 | 2.3 % -> 0.9 % | 1.69 -> 3.00 | 54/45/48/0 -> 70/47/26/1 |
| duel | 3/3 -> 3/3 | 53.8 -> 64.3 | 32.9 -> 107.9 | 0 -> 1 | 35.3 -> 34.1 | 2.1 % -> 1.8 % | 1.67 -> 2.77 | 38/39/25/0 -> 57/45/22/0 |
| orbit | 0/2 -> 0/2 | cap -> cap | 383 -> 303 | 6 -> 5 | 30 -> 31.3 | 1.3 % -> 0.4 % | 2.50 -> 3.07 | 103/124/52/4 -> 94/134/63/2 |
| hug | 1/2 -> 2/2 | 209.6 -> 203.1 | 378 -> 407.5 | 6 -> 6 | 32.5 -> 31.8 | 0.4 % -> 0 | 1.86 -> 3.01 | 105/98/82/0 -> 74/97/58/2 |
| kite | 0/2 -> 1/2 | cap -> 237.1 | 306.5 -> 263 | 4 -> 4 | 31 -> 28.4 | 0 -> 0.4 % | 2.36 -> 3.14 | 145/109/49/3 -> 114/132/44/3 |

**Grounding number** (`ServoGaitMeter`, the same motion drawn two ways):
- Drawn-foot slide per foot: 1.29-1.81 m/s with the old gait -> 0.000 now.
- Ticks drawn on standing legs at flight speed: 201 -> 66 (seed 1, 4200 ticks). In the final film it is 569 -> 86
  over 7200 ticks; what is left is the 2-tick take-offs.

**Stillness close in between blows** (seed 1 human fight): 84 % -> 25-32 %.

**The human bot along the night** (deaths over 3 fights / ttk):

| point | deaths | ttk |
|---|---|---|
| base | 4 | 81 s |
| c2 at 23:04 | 5 | 81 s |
| c2 after the schema fixes | 10 | 118 s |
| c3 | 9 | 127 s |
| c4 (strings and breath) | 4 | 80 s |

So the wider kit made him too hard and too long until the breath went in.

Against the target:
- Entropy is over 2.5 and repeats are under 5 %. Met.
- The human bot dies 1-2 times a fight in 70-94 s. Met.
- The human bot wins 3 of 3. The target is about 2 of 3.
- Orbit, hug and kite each take 263-408 hp (2.5-4 lives). Met.
- Hug now downs him in both seeds (203 s), and kite in one of two (237 s). Both are slower and cost far more than
  fighting him straight.

## What landed per cycle

| cycle | commit | what the player gets |
|---|---|---|
| c1 | a15e184cf | Planted feet that step on the world's floor. Flight read at speed: legs tucked, body up, shadow apart, dust rings, banking into the dash. |
| c2 | a26e9c3b6 | Five new questions with chains: thrust lane, unguardable pad slam, vault over Rivet, 6 m break-off, rack spit (two dive drones). |
| c3 | 7977b8a3d | Footwork between blows (with the cut-off). A parried pad chokes for 3 s, drawn dark, stalled and smoking. |
| c4 | 0302d1a5e | Strings of 2/3/4 blows by phase, then a 0.9 s breath with both pads venting. |
| c5 | db2ec209b | A hit rocks the rig back on its lean spring. |
| c7 | 5647d9010 | The rock also applies while he kneels. |

Tried and reverted, or changed after a try:
- **c6 `ServoMemory` (adaptive pick weights): reverted.** The orbit bot went from 0/2 to 2/2 wins, and nothing
  changed for the human bot.
- **c3 first footwork tuning: retuned.** At near 2.6 m and 3.4 m/s he backed off from every exchange.
- **c3 smoke-only choke: replaced.** It did not read, so the pad now darkens as well.
- **c5 first flinch strength: raised.** It was invisible in the before | after film.
- **c2 schema fixes made at commit time:** `rotor_backhand.answers.behind` 60 -> 30 (the schema caps it at 30), and
  `rotor_backstep.recovery_s` 0.1 -> 0.2.

## Shared edits, flags, digests, status

- **Shared edits:** none. Every change is in `project/features/bosses/servo/`, `servo.json` and its schema, Servo's
  row in `bosses.json`, `docs/bosses/servo.md`, servo tests and `evidence/bosses/n37-*-servo.json`, plus my lines in
  `docs/decisions.md`.
- **Flags:** no new flag.
- **Digests:** none moved. The scenarios pass 71 of 71.
- **Tests:** the full unit suite passes except 3 city tests:
  - `test_city_cop_fire.test_told_rounds_are_bit_exact_native_vs_reference`
  - `test_city_police_run` (two tests)

  They fail with `Out of bounds get index '6' (on base: 'PackedInt32Array')` because the slot's native DLLs are older
  than `native/` commits e93e59b1b and 6283f3a23. That is not caused by this lane.
- **Lint:** all 22 checks pass, including the debt ratchet. No regression was accepted; I trimmed lines instead.

## Takes in `C:\Users\kazda\kiro\gtai-masters\n37\servo\` (best first; frames.json says the same)

1. `final_full_fight_humanduel_32.mp4`: the final build, seed 1 human bot, 2 min 10 s. You can see the strings with
   venting breaths, the footwork, the new blows, chokes and stance breaks. In this film harness Rivet brings him to
   57 of 420 hp, with no win inside the take.
2. `c3_footwork_before_after_32.mp4`: 12 s of the close fight. Before, he stands and turns. After, he steps.
3. `c3_parry_stutter_64.mp4` with `c3_parry_stutter_zoom_64.png`: a parried swipe chokes the right pad.
4. `c1_grounding_dash_before_after_64.mp4`: the dash, before (flying side-on on walking legs) and after.
5. `c5_hit_flinch_before_after_64.mp4`: the hit rock. It is subtle.

## Calls for the owner

1. **The human bot now wins 3 of 3 (4 deaths over 3 fights, 80 s).** The target was about 2 of 3. Recommendation:
   if he plays easy, lengthen the strings (3/3/4 instead of 2/3/4) before touching damage or hp.
2. **The pad slam cannot be guarded or parried, only left.** It is his one "move your feet" heavy close in.
   Recommendation: keep it.
3. **A parried swipe or thrust takes both of them away for 3 s.** The duel bot parries a lot and profits from this
   (taken 98.6 -> 42 at c3). Recommendation: keep 3 s. Shorten it to 2 s only if parrying makes him feel helpless
   in play.

## What I would do next

- **An exploit-aware memory.** A miss on a circler should raise his answers to circling, not just lower the blow.
- **A burst pivot.** A short rotor hop round to Rivet's side when Rivet gets behind him, so he out-turns Rivet once,
  then commits.
- **Movement inside long tells.** Weight shift and a pad wind-up that moves the body without moving where the blow
  lands.
- **His sheet art.** The opus sub-agent path, now that the fight is in hand.
- **More seeds for the human bot (5-6).** The 3-seed numbers swung from 4 to 10 deaths on a small data change.
