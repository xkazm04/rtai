# n37 lane KRONK: report (night of 2026-12-10, two sessions)

Branch `n37-kronk`, 23 commits on `int-n37` (`df26dcc87`). Session 1 ran 21:59-02:45 and died on a rate limit
after `0e26e260f`. About 4 hours were lost. Session 2 ran 06:30-08:35. Everything the duel does is under
`--boss-brain`, and with the flag off he fights as on the base (scenario digests unchanged).

## How the fight plays now, against 22:00

1. **Grounding.**
   - At 22:00 he was the war machine's walk sheet blown up 2.4x and tinted rust. His feet slid about 2.2 m for
     every metre he walked. He had no shadow, started and stopped instantly, and a pistol round halted him
     for 0.1 s.
   - The worst slide was found only this morning: every landed blow of Rivet's fists shoved the 900 kg giant
     about 1 m at 15 m/s. That melee shove was built for cops. In one 83 s fight it moved him 61 times, and more
     than half of his 109.5 m of travel was being pushed. That is the owner's "flying on the floor" on the
     biggest body in the game.
   - Now his stance foot stays planted (0 slide by the gait's meter). He has a shadow, and each footfall
     leaves a dent and dust, kicks the camera and makes a sound. He speeds up and brakes like a mass. The lurch
     is crouch, push, landing, drawn as a bound with the legs split. Rivet's hits rock him and knock plates off
     him, but no longer slide him (0 jolts, 52.6 m of travel in a fight).
   - What is still weak: he hardly walks at all now. He stands and reaches, or he bounds, so the planted walk
     is seldom on screen.
2. **Agility.**
   - The walk heads for where Rivet is going.
   - The lurch is a three-beat move, and its landing flows into the stomp, the jab or the sweep.
   - He takes one heavy step back from a Rivet glued to his feet.
   - He turns with stepping feet.
   - He still never sidesteps (strafe 0 by design for a giant). Against a pure kiter a 5 m bound does not
     close the gap, so the pull and the hurl do that work.
3. **Intelligence.**
   - He learns the player: a row that cost Rivet hp comes back more often, a row Rivet read or parried less.
   - He has a delayed slam (a 1.7 s tell against roll spam).
   - He answers shots, a reload, a sprint and a Rivet under 35 % hp.
   - His storm phase fights differently: the lurch lands as a quake and comes more often.
   - What did not work: the instant reaction layer still misses most of its triggers (duel 64 of 91 missed,
     human bot 58 of 80). Most triggers are Rivet's swings during Kronk's own recovery, where answering would
     make the punish window a lie. The brief's "misses under a third" is met only against the kiter (21 of 44).
4. **Interactivity.**
   - The magnet stuck in the ground after a slam is a body Rivet can hit. Its cream ring shows the window and
     five pips show the jam. A jam takes his slam, pull and hurl away for 7 s and makes him come in.
   - Plates fly off him for every twelfth of his health.
   - His blows throw Rivet 3 m.
   - A stance break drops him to his knees.
   - The storm rises with a beat of its own.
   - Not done: a stagger step that is dangerous to stand under, and the halo as a part with more to it than
     chunks to shoot.
5. **Visual design.**
   - He has his own generated upper body: a chained scrap trunk with an amber lamp slit, a truss crane out of a
     turret ring, a painted magnet in three states, a claw, scrap and cultists (4 of the 12 allowed images).
   - He is drawn at 2.0x, so he fits the 32 px/m screen.
   - Hits flash cream instead of orange.
   - Debris on the yard goes flat and dusty, so only the halo's chunks read as live scrap.
   - Still weak: the legs are the war machine's sheet tinted to his browns. At 64 px/m he does not fit the
     screen.

Is it still mediocre? In stills and numbers it is a different fight from 22:00: a heavy body that plants,
bounds and stays put when punched, with a part to work on (the magnet) and a second phase. I have not played
it with hands, and two weak spots remain. Between blows he is mostly a standing turret with reach. The reaction
layer looks smarter in the logs than it does on screen.

## Numbers: baseline (22:10) -> final (08:07)

`evidence/bosses/n37-base-kronk.json` -> `n37-final-kronk.json` (duel, humanduel: seeds 1-3) and
`n37-finalf-kronk.json` (orbit, hug, kite: seeds 1-2). Cap 240 s. Dead time is the stretches between blows,
counted per bucket: under 0.5 s / 0.5-1 s / 1-2 s / 2 s or more.

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead time | reactions answered / missed |
|---|---|---|---|---|---|---|---|---|
| duel | 3/3 -> 3/3 | 74.3 -> 69.8 | 41.8 -> 28.7 | 0 -> 0 | 31.2 -> 34.1 | 2.41 -> 2.38 | 53/28/52/0 -> 49/77/0/0 | 32/54 -> 27/64 |
| humanduel | 3/3 -> 3/3 | 83.6 -> 74.5 | 219.7 -> 168.7 | 5 -> 3 | 27.6 -> 29.9 | 2.65 -> 2.74 | 53/27/52/4 -> 41/78/0/3 | 24/44 -> 22/58 |
| orbit | 2/2 -> 2/2 | 209.4 -> 197.6 | 270.5 -> 187.5 | 4 -> 1 | 22.7 -> 24.5 | 2.62 -> 2.61 | 40/30/105/4 -> 23/151/0/1 | 1/35 -> 11/39 |
| hug | 2/2 -> 2/2 | 188.4 -> 199.5 | 292 -> 425 | 5 -> 7 | 26.8 -> 27.1 | 2.26 -> 2.71 | 18/61/92/2 -> 22/159/1/2 | 0/40 -> 14/39 |
| kite | 0/2 -> 1/2 | - -> 233.8 | 345 -> 245 | 5 -> 3 | 23.4 -> 22.9 | 2.43 -> 2.57 | 41/57/100/2 -> 31/156/5/2 | 2/39 -> 23/21 |

**Against the brief's target shape:**
- Calm stretches of 1 s or more: cut by far more than half (duel 52 -> 0, human bot 56 -> 3, flank 294 -> 11).
  They became 0.5-1 s stretches, and his longest idle fell from 3.6 s to 2.2 s against the human bot.
- ttk: 70-75 s, just under the 75-90 s band.
- Reaction misses under a third: not met (see Intelligence).
- The human bot wins 3 of 3 with 1 death a fight: the brief asked for about 2 of 3 with 1-2 deaths, so it is a
  little easier than the target.

**Grounding numbers:**
- Stance-foot slide per metre walked: about 2.2 m -> 0 (`KronkGait` meter, `test_kronk_gait.gd`).
- Body jolts above 8 m/s from Rivet's hits in a full human-bot fight: 61 -> 0. His travel over that fight:
  109.5 m -> 52.6 m (`build/jolts.js` over the film probes `b2-full` and `final-full`).
- Dazes from pistol rounds in 12 s: 17 -> 0.

## What landed, per cycle

| commit | what the player gets |
|---|---|
| `80858bf03` | feet stay where he puts them (planted gait, shadow, dents, dust, camera kick) |
| `491a9942d` | mass: accel and brake, the lurch in three beats, a pistol round no longer stops him |
| `9fa9ea426` | a magnet you can hit and jam, a crane drawn as machinery, blows told on his body |
| `399c39133` | he learns what works on you, a delayed slam, the storm's lurch lands as a quake |
| `dd1f19186` | no second wait after heavy blows, longer heavy tells, plates fly off him, he stays in frame |
| `7e1329428` | the crane rises over his shoulder, cultists behind him drawn behind him |
| `d56927e74` | answers to a kiter's shots and a reload, the stuck magnet's "hit me" ring |
| `192daab09` | his blows throw Rivet and stop the screen, a slot for his own trunk |
| `cb69d01aa` | he fits the screen (2.0x, 8 m of headroom) |
| `23df8a9a1` | the storm rises: he draws himself up, the magnet goes live |
| `1fbf9ebfc` | the log says when the magnet jams |
| `75e8a149d` | the duel's numbers apply under the flag only (the flag-off fight is the base's again) |
| `8f22ffdef` | he steps back from a Rivet glued to his feet |
| `f9edb55ee`, `24299ec23` | his own generated body and painted parts |
| `0e26e260f` | a long lurch leaves the ground in the view, the legs take the trunk's browns |
| `77dbe9e85` | the bound with the legs split, a darker shadow, debris on the yard that no longer looks like his halo |
| `3d7306af4`, `aa2e4ef11` | Rivet's fists no longer slide the giant across the yard (`shoved_k` 0.12) |
| `9d1c8f85a` | a hit lights him cream instead of an orange glow |
| `49548ef68` | his lurch lands into a blow: the stomp, the jab or the sweep |
| `a311eb033` | doc for the morning |

**Tried and reverted or replaced:**
- First adapt rule: "the zone reached Rivet" counted a blocked claw as a success. The orbit bot then took 490 hp.
  It became "cost Rivet hp".
- A 0.7 m twitch-lurch: lurches now need 3 m of ground to cover.
- A backstep of 2.2 m that walked back in.
- The trunk art at 165 px with the joint pins wrong.
- The hop with the legs hanging in a walk frame: kept the hop, split the legs. The footfall frame was tried
  first and turned out to be feet-together in the three-quarter column.
- Pacing edits to bosses.json that changed the flag-off fight: moved into `kronk.json duel`.
- My first two guesses at the slide's source: the gun-round shove does not move him, and HitLink's knock was
  the wrong path. It was Rivet's melee `_slide`.
- The lurch follow-up with stomp and jab only fired on 0-10 % of lurches. The sweep was added.
- One numbers batch was thrown away because I edited scripts while it ran.

## Shared edits (each opt-in by data or by a default that keeps the base)

- `features/bosses/boss_moves.gd`: `shrugs()` (default false) and `strike_first()` (default the boss), so Kronk
  ignores short stuns and the duel bot hits the stuck magnet.
- `features/bosses/boss_hook.gd`: `_stun_check` asks `shrugs()` (1 line).
- `features/bosses/boss_bot_duel.gd`: `_nearest` asks `strike_first()` (1 line, no growth).
- `features/bosses/brain/boss_brain_moves.gd`: `hold` (default false), so a boss script's own movement holds
  the pick (the lurch's crouch).
- `features/combat/weapons/fight_shove.gd`: per-fighter `mass_k` (empty = the table) and `share()`.
- `features/combat/hit_feel/hit_link.gd`: the knock is scaled by `share()` (1 line).
- `features/player/player_melee.gd`: `_slide` is scaled by `share()` (1 line). It sits deliberately off lane
  n37-king's line in `_strike`, which scales the same shove by its own `Fighter.shove_k`. The hook's
  merge-tree check reports no conflict with any lane; at the merge both scale factors multiply.
- `data/tables/bosses.json`: Kronk's row only. It adds an unlisted row `magnet_slam_slow` and brain-only
  `brain.reactions`.
- `data/tables/audio_cues.json`: five `kronk_*` cues.
- `steam/ai-provenance/2026-12.jsonl`: 4 lines.

**Status at the end (08:27):**
- Flags: none added.
- Digests moved: none.
- Unit tests: 6280 passed, 3 failed, 2 skipped. The 3 failures are the known native-DLL city tests
  (`test_city_cop_fire`, `test_city_police_run` x2): they fail on this slot's older DLLs, failed the same way
  at 01:28 and are not this lane's.
- Scenarios: 71 of 71 pass (the full suite).
- Lint: all 22 checks pass. No debt accepted.

## Takes in `gtai-masters/n37/kronk/` (best first)

1. `final_full_fight_humanbot_32ppm.mp4`: the final build, a whole 70 s fight against the human bot.
2. `b4_storm_lurch_hop_before_left_bound_after_right_t333-362.png`: the bound, before | after.
3. `b8_lurch_then_sweep_kite_t1326-1436.png`: he bounds in and sweeps.
4. `a3_full_fight_humanbot_32ppm_own_body.mp4`: the 02:27 build, for comparison.
5. `c1_grounding_before_after_kite32.mp4`: base | planted feet.

`frames.json` lists them all.

## Calls for the owner

1. **The camera and a giant.** BossCam keeps 4 m of a boss's top (a shared constant). Kronk is drawn 8 m tall,
   so he must keep 8 m off the street's far edge and does not fit at 64 px/m. Recommendation: a per-boss drawn
   height in BossCam, which lifts both limits.
2. **Every boss slides under Rivet's fists.** The melee shove (and a pistol round's daze) hit every boss at full
   strength. Kronk now takes 0.12 of the shove. Recommendation: give every boss above Rivet's scale a
   `FightShove.mass_k` entry. The hook is in place; the other lanes need one data line each.
3. **A pure kiter fights him for about 4 minutes** (1 of 2 kite bots downs him inside 240 s) because a 5 m bound
   does not catch a 7 m/s runner. Recommendation: keep it (kiting should be the slow way). If a human finds it
   dull, lengthen the storm lurch to 8 m rather than adding a gimmick.
4. **Hugging him is now expensive**: the hug bot takes 425 hp and dies 7 times in 2 fights (292 and 5 at the
   base). Recommendation: keep it. The hug bot backs out of the stomp facing him, which a player does not
   have to do.
5. **His legs.** The trunk is his own, but the legs are the war machine's sheet. Recommendation: spend part of
   the 8 images left in the cap on a walk sheet for his legs at his scale.

## What I would do next

1. His own legs: a generated walk sheet, so the bound and the plant are his own drawing.
2. A stagger step after a heavy hit or a stance break that is itself a told danger under him.
3. Make the reaction layer answer what Rivet does at the end of Kronk's recovery, so his "reads" show on
   screen.
4. Something for him to do between blows besides standing: the boom repositioning as a threat, or a slow turn
   that sweeps.
5. Play it with hands at least once before trusting any of the numbers above.
