# n37 lane KRONK: journal (night of 2026-12-10, ends 10:00 on 2026-12-11)

Brief: `C:\Users\kazda\kiro\gtai-n37\briefs\common.md` + `kronk.md`. Slot `gtai-wt/n37-kronk`, branch `n37-kronk`,
base `df26dcc87`. Takes go to `C:\Users\kazda\kiro\gtai-masters\n37\kronk\`. Close-out starts 09:15.

How to run (every command: `export GODOT_BIN=...gtai-spike\tools\godot\Godot_v4.7.2-stable_win64_console.exe` and
`source C:/Users/kazda/kiro/gtai-cap/gov/env.sh &&` first):
- numbers: `node tools/bosses/numbers.mjs --boss=kronk --bots=duel,humanduel --seeds=1-3 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-kronk.json --label=n37-<label> --out=build/bosses/n37-<label>` (flank bots `orbit,hug,kite` seeds 1-2, a second call)
- film: `node tools/film/film.mjs arena --lock=off --ppm=32 --view=tilt --out=build/film/<name> --ticks=<n> --movie -- --bot=boss --boss=kronk --boss-brain=on --duel-kit=on --stance=on --bot-human --bot-style=duel`

## 21:59 start

Read both briefs, kronk.md, brain.md, feel.md, the Kronk code.

Premise check on grounding (brief's suspect confirmed in the sheet, not yet on film): the war machine's planted
walk sheet moves its stance foot 19.3 px a frame in the side column (15.5 front/back, 17.6 three-quarter). At
2.4x on the 48 px/m ink scale that is 0.965 m of ground a frame; `KronkBodyView.STRIDE_M` advances a frame every
0.55 m. So the stance foot slides forward 0.55 m inside each frame and jumps back 0.965 m at each frame change:
about 2.2 m of foot slide per metre walked (KronkGait's meter, `planted = false`). No shadow under the body, no
footfall, instant starts and stops, the boom is rigidly glued to the facing.

## 22:10 baseline (n37-base, `evidence/bosses/n37-base-kronk.json`)

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 | instant n / missed |
|---|---|---|---|---|---|---|---|---|
| duel (1-3) | 3/3 | 74.3 | 41.8 | 0 | 31.2 | 2.407 | 53/28/52/0 | 32 / 54 |
| humanduel (1-3) | 3/3 | 83.6 | 219.7 | 5 | 27.6 | 2.645 | 53/27/52/4 | 24 / 44 |
| orbit (1-2) | 2/2 | 209.4 | 270.5 | 4 | 22.7 | 2.616 | 40/30/105/4 | 1 / 35 |
| hug (1-2) | 2/2 | 188.4 | 292 | 5 | 26.8 | 2.261 | 18/61/92/2 | 0 / 40 |
| kite (1-2) | 0/2 | - | 345 | 5 | 23.4 | 2.428 | 41/57/100/2 | 2 / 39 |

(The cap here is 240 s, numbers.mjs's default for kronk, so orbit and hug do down him, late.)

## 22:30 cycle 1: grounding, view only (commit "the giant's feet stay where he puts them")

- `KronkGait` (new): a walk frame per measured stride of the sheet column (0.775 / 0.88 / 0.965 m), the legs'
  shear inside a frame so the stance foot stays put, footfalls every 4th frame, steps while turning in place
  (feet on a 1.3 m circle), a stop that runs on to a two-footed frame and stands mid-frame. Its meter:
  stance-foot slide per metre walked: before (planted = false) > 2.0 m/m, after 0 on a straight walk and a dash
  (`test_kronk_gait.gd`).
- `KronkTrunk` (new): the sheet cell as two quads (trunk leans, legs shear, the trunk dips on a footfall).
- `KronkSteps` (new): a dent, a shock ring and dust per footfall. `KronkWeight`: a small camera kick per
  footfall through the view's FeelCam (none under --feel=off).
- `KronkBodyView`: a shadow ellipse under him; lean = behind a start, ahead of a stop, into a walk.
- Film: `build/film/base-kite32` vs `build/film/c1-kite32` (kite bot, 32 px/m, 720 ticks, seed 20261109).
  Seen in world-fixed crops (ticks 644-654): the rear striped foot holds its spot for about 10 ticks while the
  body moves on 22 px, then lifts. Before, feet changed shape under a gliding body. The shadow reads but is
  faint; the legs stretch visibly at full shear (a look to judge in motion).
- Keeper: `gtai-masters/n37/kronk/c1_grounding_before_after_kite32.mp4`.

Found while filming (not fixed yet): with the film's pistol every hit sets a 6-tick stun on the boss body, and
`BossHook._stun_check` turns it into `fight.daze(6)`: the giant halts 0.1 s per pistol round and a tell is
cancelled by it (17 dazes in 12 s). The numbers bots show 0 dazes (other weapons), so the tables never saw it.
Next: cycle 2 = weight in the sim (he shrugs light stuns, speed ramps, the lurch gets a crouch and a landing).

## 22:45 cycle 2: weight in the sim (commit "a giant with mass: he lurches in three beats and a pistol round no longer stops him")

Premise verified: `FightShove.land` (hit_feel.json `shove`, on by default) holds every living body a gun's round
shoves for the hit class's `stagger_ticks` (6 for the pistol), boss included (`mass_scale.boss` 0.24 only scales
the push); `BossHook._stun_check` turns any new stun into `fight.daze()`, which also cancels a tell. So every
pistol round stopped Kronk for 0.1 s and cancelled his wind-up. All five bosses have this; only Kronk is fixed
here (report: cross-boss finding).

- `KronkStride` (new, sim, hashed only once it has stepped = only under --boss-brain): the walk accelerates at
  9 m/s2 and brakes at 14 m/s2, heads for Rivet's position 0.35 s ahead (cuts a circler off), and the lurch is
  crouch 0.2 s (holds the pick) -> push 5 m at 11 m/s along a line fixed at the push -> landing 0.15 s, after
  which the next blow comes with no gap. He lurches only with 3 m of ground to cover beyond keep_m (a first
  film showed a 0.7 m twitch-lurch at 4 m).
- `KronkMoves.shrugs`: stuns under 0.4 s do not daze him (Ohm's bolt, 0.6 s, still does).
- Shared edits: `BossMoves.shrugs()` (default false) + one condition in `BossHook._stun_check`;
  `BossBrainMoves.hold` (a boss script's own movement holds the pick; default false).
- View: the crouch sinks the trunk 22 px, the landing is a heavy footfall (dent 1.8x, dust, camera kick).
- Numbers n37-c2 (duel, humanduel, seeds 1-3): duel 3/3, ttk 78.2 (74.3), taken 66.5 (41.8), 0 deaths, dead
  52/22/59/0; humanduel 3/3, ttk 82.9 (83.6), taken 205.7 (219.7), 4 deaths (5), dead 47/25/53/4. Within seed
  noise: the fight is as hard as it was; what changed is how he moves. Film `build/film/c2-kite32`: 0 dazes
  (17 before), tells are no longer cancelled by pistol fire.
- Scenarios --changed: 19 passed (no digest moved).

Not judged yet: how the lurch reads in motion (the moving camera crops him in the stills I cut).

Next (cycle 3, interactivity): the magnet stuck in the ground after a slam becomes a body Rivet can hit; what it
takes goes to Kronk's hp and stance, and enough of it jams the magnet (no slam, pull, hurl for a few seconds: he
has to come in). Then cycle 4: the boom and claw drawn as machinery (`kronk_boom.gd` is written, not wired).

## 23:30 cycle 3: the magnet is a thing Rivet works on, the crane is drawn as machinery, blows are told on the body

Sim (under --boss-brain only, hashed only then):
- `KronkMagnet`: through a slam's active window + the first 0.8 s of its recovery the magnet is an arena body at
  the ring (radius 1.3 m; `KronkMoves.bodies()`, so BossHook keeps it in the hostiles and the bot aims at it).
  `KronkHook._pass_on` listens to `arena.damaged` and lands what it took on Kronk through `arena.damage`
  (hp_k 1; the punish window and the stance see it). 20 hp on it = a jam of 7 s: slams, pull, hurl off
  (`ready_at` pushed), `KronkStride.eager` (he lurches in from any distance worth a lurch).
- Shared: `BossMoves.strike_first()` (default: the boss) replaces one line of `BossBotDuel._nearest` (zero
  growth; a first version with a loop tripped the debt ratchet on the file's soft cap).
View:
- `KronkBoom` (lattice jib over a raised elbow, cable, the magnet as a striped disc seen from above, live ring,
  dark + amber sparks when jammed, a claw arm with fingers), `KronkSway` (the magnet trails on its cable:
  0.55 s swing, rigid where a blow needs it), `KronkCarriage` (he rears back in a slam's tell and throws his
  weight after it, rises for the stomp and drops, twists into the sweep, rocks from a hit, kneels in a stance
  break, sags when beaten), `KronkBeats` + `KronkSound` (mark + camera kick + cue when the magnet or his feet
  land, the lurch lands, the magnet is struck or jams; five `kronk_*` rows added to audio_cues.json).
Mistakes: I edited scripts while a numbers batch was running, twice; the second time the batch came back with
7 script errors and had to be thrown away. Rule from here: no project edits while a Godot batch runs.
Seen in `build/film/c4-human32` (human duel bot, 32 px/m): the crane now reads as a crane; hit bursts appear
on the stuck magnet. Bad: Rivet standing behind Kronk is drawn on his chest (the body is 9 m of sprite), and
the halo's flat chunks clutter the picture. Next: fade the trunk when Rivet is behind it; then the halo.
Committed 23:31 as 9fa9ea426. Numbers n37-c3 (duel, humanduel 1-3; the bot aims at a stuck magnet in reach):
duel 3/3, ttk 73, taken 23.6, 0 deaths, dead 43/27/52/0; humanduel 3/3, ttk 86.7, taken 239.3, 6 deaths, dead
42/26/53/5; magnet hits 10-31 a fight (12-42 hp, mostly the bot's pistol at 1 hp a round), jams 0 for the
perfect bot and 1-2 a fight for the human bot. The bots barely melee the magnet (they stand at his skin), so
the tables cannot say whether the mechanic is good: only a person can. View: Rivet behind the body now shows
through it (`hides_rivet`), halo chunks passing behind him are drawn under the body.

## 23:40 cycle 4: he learns the player, and a delayed slam (running numbers on all five bots)

- `KronkAdapt` (sim, brain only): on `attack_recovered` the row's weight is scaled +0.3 if the blow reached Rivet,
  -0.15 if he got out, clamped 0.6..1.8 of the table weight.
- New row `magnet_slam_slow` (both phases, weight 1, answers roll_spam 3 / hug 1, cooldown 7 s): the slam's ring
  told 1.55 s instead of 1.0 s (lead 0.35 s); in `kronk.json` reach + magnet rows.
- First numbers with adapt judging by "the zone reached him" (n37-c4 run 1, thrown away): the duel bot blocks
  the claw, so claw rows went to 1.8 although they cost it almost nothing; the orbit bot took 490 hp and died
  9 times in 2 fights (270 / 4 at the baseline) because sweep and pull saturated at 1.8. Changed: a blow counts
  as working only if it cost Rivet hp (`BossHook.landed`, handed in by KronkHook; a parried blow is a loss),
  gain 0.2, most 1.5.
- The storm (phase 2): the lurch's landing spot is fixed when the crouch begins and the landing is a quake
  (4.6 m, 8 hp, a late hit: roll or step out), told by a ring from the crouch's first tick; lurch cooldown x0.6,
  halo spin x2. While the magnet is jammed the lurch cooldown is x0.5 in either phase (the first numbers showed
  the human bot's >= 2 s calm stretches going from 4 to 8: a jammed Kronk 15 m from Rivet had nothing to do).
- Film `build/film/c5-storm-kite` (--phase=2, kite bot): four lurches in 15 s, each with its ring on the floor
  before he moves; still at `gtai-masters/n37/kronk/c4_storm_lurch_quake_t228-276.png`.
- Numbers n37-c4 (`evidence/bosses/n37-c4-kronk.json`; duel, humanduel 1-3; flank 1-2), against n37-base:
  duel 3/3 ttk 76.1 (74.3) taken 41.9 (41.8) deaths 0, dead 45/27/57/0; humanduel 3/3 ttk 86 (83.6) taken
  227 (220) deaths 5 (5), dead 54/31/46/4; orbit 2/2 ttk 215 taken 377 (270) deaths 5 (4); hug 2/2 ttk 183
  taken 281 (292) deaths 4 (5); kite 1/2 (0/2) taken 427 (345) deaths 7 (5), 43-44 lurches a fight. The duel
  is as hard as it was; distance costs more (the storm's lurch). Dead time has NOT moved: the 1-2 s bucket is
  heavy recoveries (0.9-1.4 s) plus the 0.35 s gap. Next cycle: that.
- Where the human bot's damage comes from (3 fights, raw): slam 8 of 27 landed = 208 hp, sweep 8 of 15 = 160,
  stomp 7 of 7 = 98, twin 4 of 7 = 88, jab 8 of 17 = 72. The slam at 26 hp is a quarter of Rivet's health.

## 00:20 cycle 5: pacing (heavy recoveries, no second wait) and plates knocked off him

Committed 00:05 as 399c39133 (adapt, delayed slam, storm).
- Premise: the 1-2 s calm bucket was heavy recoveries (slam 1.1, sweep 1.2, twin 1.3, hurl 1.4 s) + the 0.35 s
  gap. Changed (bosses.json kronk rows): those recoveries are 0.9 s (punish_s capped to it), and after a heavy
  blow's recovery the next pick waits 0.05 s instead of the gap (`weight.heavy_gap_s`, `KronkMoves._heavy_done`).
  Damage trimmed with it because he now throws more: slam and slow 26 -> 22, twin 22 -> 18, sweep 20 -> 17,
  hurl 18 -> 16. `magnet.stuck_s` 0.8 -> 0.75.
- `KronkPlates` (view): a plate flies off his trunk for every twelfth of his health, away from Rivet, and lies
  on the yard.
- Numbers n37-c5 (`evidence/bosses/n37-c5-kronk.json`) against n37-base:
  | bot | downed | ttk | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 |
  |---|---|---|---|---|---|---|---|
  | duel | 3/3 | 77.6 (74.3) | 19 (41.8) | 0 | 34.8 (31.2) | 2.416 | 50/88/0/0 (53/28/52/0) |
  | humanduel | 3/3 | 83.2 (83.6) | 214.7 (219.7) | 5 (5) | 30.8 (27.6) | 2.812 | 44/91/0/3 (53/27/52/4) |
  | orbit | 2/2 | 199.9 (209.4) | 191.5 (270.5) | 1 (4) | 25.3 (22.7) | 2.602 | 22/160/2/1 (40/30/105/4) |
  | hug | 2/2 | 193.4 (188.4) | 375.5 (292) | 6 (5) | 29.3 (26.8) | 2.569 | 21/167/1/2 (18/61/92/2) |
  | kite | 2/2 | 232.2 (0/2) | 319 (345) | 5 (5) | 22.9 (23.4) | 2.516 | 34/148/6/5 (41/57/100/2) |
  Calm stretches of 1 s or more: duel 52 -> 0, humanduel 56 -> 3. Honest reading: they did not vanish, they
  moved to the 0.5-1 s bucket (a heavy blow is now followed by about 0.95 s of calm instead of 1.45 s); the
  waiting after each heavy blow is a third shorter and he picks 11 % more often.
- Still too hard for the human bot by the brief's target (1-2 deaths): 5 deaths in 3 fights, as at the
  baseline. Sources (3 fights): slam 10 of 28 landed = 220 hp, sweep 7 of 12 = 119, stomp 7 of 8 = 98 (the
  bot backs out slowly, a known bot limit), backhand 11 of 26 = 88. Trying longer heavy tells (slam 1.0 ->
  1.15 s, twin 0.9 -> 1.0, sweep 0.95 -> 1.05, slow 1.55 -> 1.7) so a late reader can still leave the ring.
- Longer heavy tells (n37-c5t, duel + humanduel 1-3): duel 3/3 ttk 72.1 taken 49.6 deaths 0, dead 41/80/0/0;
  humanduel 3/3 ttk 76.3 taken 156.3 (214.7 without them) deaths 4, dead 41/80/1/3. Kept.
- A whole filmed fight showed Kronk standing in the top strip of the street with most of his 9 m body under the
  boss bar (BossCam keeps 4 m of a boss's top, a shared constant). Lane-local fix: `weight.headroom_m` 6.5, he
  never walks or lands nearer than that to the floor's far edge (`KronkStride.top_y` from the hook's bounds).
- Committed 00:35 as dd1f19186. Keeper: `gtai-masters/n37/kronk/c5_full_fight_humanbot_32ppm.mp4` (87 s).
- 64 px/m close view (`build/film/c6-human64`): at 64 px/m he does not fit the screen (9 m of sprite on a
  12.5 m screen), the drawn arms are flat beside the painted body, the halo's chunks are plain shapes. The dev
  arena plays at 32 px/m by default, where he fits.
- 00:39 commit 7e1329428: the magnet rests higher and farther out (3.9 m ahead, 5 m up: the jib rises over his
  shoulder like the target sheet's crane), cultists behind him are drawn under his body.

## 00:45 cycle 6: reactions and the "hit me" ring (numbers running)

- bosses.json kronk `brain.reactions`: the ranged answers wait longer for him to be free (sprint -> slam
  react_s 1.0, shoot -> pull 1.2), and two more: Rivet under 35 % hp -> the pull (he goes for the kill), a
  reload inside 9 m -> the sweep.
- View: the stuck magnet shows a cream ring that runs out with the time it can be hit and five pips that fill
  toward the jam (`KronkBoom.open_ring`), so a player can find out it is a target.
- 02:00 plan (art, one Opus sub-agent, cap 12 images): his own trunk in five views to replace the war machine's
  upper body (KronkTrunk already draws trunk and legs as two quads, so the walk's legs can stay), and painted
  parts for the magnet, claw and scrap chunks. Refs prepared in `C:\Users\kazda\kiro\gtai-art\kronk-n37\refs`.
- Numbers n37-c6 (`evidence/bosses/n37-c6-kronk.json`), against n37-base:
  | bot | downed | ttk | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 | instant n / missed |
  |---|---|---|---|---|---|---|---|---|
  | duel | 3/3 | 65.3 (74.3) | 44.9 (41.8) | 0 | 33.7 | 2.466 | 45/71/0/0 | 27 / 51 (32 / 54) |
  | humanduel | 3/3 | 77.8 (83.6) | 159.3 (219.7) | 4 (5) | 30.5 | 2.733 | 43/81/1/3 | 21 / 74 (24 / 44) |
  | orbit | 2/2 | 184.4 (209.4) | 142 (270.5) | 0 (4) | 24.7 | 2.627 | 21/138/0/0 | 6 / 28 |
  | hug | 2/2 | 184.1 (188.4) | 275.5 (292) | 4 (5) | 28.2 | 2.573 | 18/158/1/2 | 16 / 38 |
  | kite | 2/2 | 216.4 (0/2) | 170.5 (345) | 2 (5) | 23 | 2.579 | 28/153/2/2 | 36 / 20 (2 / 39) |
  Reaction misses did NOT fall in the duel (51 of 78, 74 of 95): a `windup` trigger is Rivet swinging, and he
  swings in Kronk's recovery, exactly when Kronk cannot answer; the low_hp row holds for seconds and expires
  again and again. Against a kiter the layer now answers (36 answered, 20 missed; 2 / 39 at the baseline).
  The brief's "misses under a third" is met only at range. Not chasing it further: a counter out of a
  recovery would make the punish window a lie.
  Flank styles are softer than at the baseline (orbit 142 hp and no death, kite 170 hp and 2 deaths, both
  still need 3 minutes or more against 65-78 s for the duel): the longer heavy tells and lower heavy damage
  that the human bot needed also help a bot that walks out of every ring. 2 seeds; noted for the report.
Committed 00:52 as d56927e74 (reactions, the open ring).

## 01:00 cycle 7: his blows throw Rivet; scaffolding for his own trunk (numbers running)

- `KronkHook._throw` (sim, brain only): a new `BossHook.landed` count = a blow that cost Rivet hp; Rivet is
  moved 3 m (heavy, quake) or 1.2 m (claw) at 14 m/s away from the slam's ring or from Kronk (walls stop it).
  View: `KronkWeight.blow` -> `FeelCam.hit(boss_kronk, slam | heavy)`.
- `KronkTrunk.torso` + `KronkBodyView.TORSO` (`features/bosses/kronk/art/kronk_trunk.png`, optional): when
  the file exists the sheet's trunk quad is replaced by his own trunk (5 views x 320 px, hip point at
  (160, 250)); the legs keep walking. Proved with the war machine's own trunks cut by
  `gtai-art/kronk-n37/cut.py` (blue trunk on rust legs, aligned in all four stills); the test file is removed.
- The art brief for the 02:00 Opus sub-agent: `C:\Users\kazda\kiro\gtai-art\kronk-n37\BRIEF.md`.
- Numbers n37-c7 (`evidence/bosses/n37-c7-kronk.json`): duel 3/3 ttk 68.7 taken 43.1 deaths 0 dead 42/77/0/0;
  humanduel 3/3 ttk 84.3 taken 183.9 deaths 4 dead 49/85/0/2; orbit 2/2 191.1 / 167.5 / 0; hug 2/2 184.9 /
  297 / 4; kite 2/2 228.9 / 236.5 / 3. The throw costs the human bot a little time and health (it is thrown
  off its swing), nothing else moved.
Committed 01:10 as 192daab09 (the throw, the trunk slot).
- 01:20 A film of that build showed his stacks under the boss bar again at headroom 6.5 m: the sprite was 9.8 m
  tall at BODY_SCALE 2.4 on a body of 2 m radius (the trunk alone 7.5 m wide). BODY_SCALE 2.4 -> 2.0 (8.2 m
  tall, about 3.5 Rivets; strides, track, shoulder heights, shadow, plates scale with it: `KronkGait.scale_k`)
  and headroom 8 m. Film `build/film/c8-human32`: at his highest stand (tick 1040) the whole body is under the
  bar's lower edge. Still: `gtai-masters/n37/kronk/c8_scale2_in_frame_six_stills.png`.
  Cost: his feet never enter the top 8 m of the 30 m street; his sweep (9.5 m), slam, pull and hurl reach it,
  his claw (6.4 m) does not reach its far edge. A call for the owner (the camera keeps 4 m of a boss's top,
  a constant in the shared BossCam; a per-boss drawn height there would lift this restriction).
- 01:22 commits cb69d01aa (scale 2.0, headroom 8 m) and 23df8a9a1 (the storm's rising beat: he draws himself
  up, the magnet goes live over him, a ground thud). Numbers n37-c8 (duel, humanduel): duel 3/3 ttk 68.8 taken
  48.5 deaths 0 dead 42/75/0/0; humanduel 3/3 ttk 82.2 taken 161.5 deaths 4 dead 49/81/0/3.
- 01:28 full unit suite: all green except 3 tests in `test_city_cop_fire.gd` and `test_city_police_run.gd`
  ("Out of bounds get index '6' (on base: 'PackedInt32Array')" in `dev/sim/police_run_episode.gd` / the cop
  fire parity test): the city's native path, not touched by this lane (the slot's DLLs are older than the
  last native commit, as the brief says). Noted once; not mine to fix.
- Scaffolding for painted parts is in the tree, uncommitted until art exists: `KronkArt` (optional
  `art/<name>.png`), used by the magnet, the hand, the scrap and the cultist with the drawn shape as fallback.

## 01:50 a rule I had broken: the flag-off fight must be the base's

My pacing cycle had edited Kronk's rows in bosses.json (recoveries, damage, tells) and listed the delayed slam
in both phases: that changes his fight with `--boss-brain` OFF too. Fixed: bosses.json's kronk rows and phase
lists are the base's again (only the new, unlisted row `magnet_slam_slow` and the brain-only `brain.reactions`
differ), and the duel's numbers live in `kronk.json duel` (`KronkDuel.apply`, on the fight's own spec, on the
first tick under the brain). Proof it is the same duel: n37-c8 re-run after the move gives the same row to
the digit (duel 68.8 / 48.5 / 0 / 42-75-0-0, humanduel 82.2 / 161.5 / 4 / 49-81-0-3). Tests: the base rows
without the brain (`test_without_the_brain_his_rows_are_the_bases`).
Committed 01:51 as 75e8a149d.

## 02:00 art round started (one Opus sub-agent, cap 8 images this round)

Brief `C:\Users\kazda\kiro\gtai-art\kronk-n37\BRIEF.md`; outputs land in `...\kronk-n37\out\`. Deliverable A: his
own trunk in five views (cut with `cut.py` into `project/features/bosses/kronk/art/kronk_trunk.png`);
B: painted magnet, hand, scrap. The game side is ready (`KronkTrunk.torso`, `KronkArt`, uncommitted edits in
kronk_boom / kronk_draw / kronk_scrap + `kronk_art.gd`). If the session dies here: the art agent's images
are in that out folder; integrate only what looks better in a filmed fight than the tinted trunk.
Meanwhile: flank numbers of the current build.
- Numbers n37-c8 flank (2 seeds): orbit 2/2 198.1 s taken 188.5 deaths 1; hug 2/2 184.9 / 297 / 4; kite 2/2
  230.8 / 227 / 3.

## 02:20 cycle 8: he gives ground to a hugger (and the art is back)

- `KronkStride._give_ground` (`weight.back`): Rivet inside keep_m by 1.2 m -> one step back, facing him, at
  5 m/s, at most 2.2 m and never past keep_m (a first version stepped 2.2 m and then walked back in), once
  per 4 s. `KronkGait` runs the walk backwards when he moves against his facing (still planted: test).
- Numbers n37-c9: duel 3/3 ttk 71.4 taken 52.9 deaths 0 dead 43/80/0/0; humanduel 3/3 ttk 89.4 taken 197.9
  deaths 5 dead 49/89/0/2; orbit and kite as c8 (they never come that close: 0 backsteps); hug 2/2 195.9 s
  taken 395 (297) deaths 6 (4), 16 backsteps a fight. The duel bots trigger it once a fight at most (they
  stand at the skin, outside keep_m - 1.2), so their rows moved only by seed noise: the human bot's band over
  the last four builds is 160-200 hp and 4-5 deaths.
- The art sub-agent finished in 8 minutes with 4 images, all kept (`gtai-art/kronk-n37/out/`): the trunk in
  five views (a turret ring on top: the crane's mount), magnet live / idle, claw open / closed, door, wheel,
  girder, plate, a truss jib, a dead magnet and a cultist. Keyed and cut (`cut.py`, `cut_parts.py`) into
  `gtai-art/kronk-n37/final/`. Integrating next; it lands only if the filmed fight looks better with it.
Committed 02:20 as 8f22ffdef (the backstep).

## 02:35 cycle 9: his own body (generated art, in the fight)

- 4 generated images (of the 12 allowed), all used: `gtai-masters/n37/kronk/art/`. Game files:
  `project/features/bosses/kronk/art/` = `kronk_trunk.png` (5 views x 320 px, cut with --height=140 --drop=26),
  `magnet`, `magnet_live`, `magnet_dead`, `claw_open`, `claw_closed`, `scrap_0..3`, `jib`, `cultist`.
  Provenance: 4 lines in `steam/ai-provenance/2026-12.jsonl` (file = the game files cut from each image).
- Wiring: `KronkTrunk.torso` replaces the war machine's trunk quad (the legs still walk and plant); the jib
  is the painted truss as two textured beams (`KronkBoom.truss_beam`) mounted in the trunk's turret ring
  (SHOULDER_H_M 6.8), one chain to the magnet's lifting ring; the magnet is painted in three states (idle,
  live while a tell uses it, dead while jammed); the claw arm leaves from his shoulder stub (ARM_H_M 5.0,
  ARM_SIDE_M 3.0) and ends in the painted hand (open in a tell, closed otherwise); the halo's chunks, the
  hurled scrap, the knocked-off plates and the heaps use the four painted scrap pieces; the cultists are the
  painted hooded robot.
- First try put the trunk at 165 px (8.3 m tall again, joint pins in the middle of his chest because I had
  the hip maths wrong); 140 px and the mount at 6.8 m fixed both. Stills:
  `gtai-masters/n37/kronk/a2_own_trunk_and_painted_parts_four_stills.png`.
- Verdict from the stills: he no longer reads as a tinted war machine: a chained scrap trunk with an amber
  lamp slit, a truss crane out of a turret ring, a real magnet. Still the war machine's: the legs.
Committed 02:27 as f9edb55ee (his own body). Keeper: `gtai-masters/n37/kronk/a3_full_fight_humanbot_32ppm_own_body.mp4`.
- 02:45 the legs' tint follows the painted trunk's browns (0.95, 0.78, 0.6; it was a saturated rust); a long
  lurch (2 m or more) is a hop in the view: the drawn body lifts up to 50 px on a sine through the push, the
  shadow shrinks, the legs hang (`KronkStride.airborne`, `KronkGait.glide`); the sim's body stays on the floor.
  Found on the way: the backstep test's tolerance fix had not been applied before commit 8f22ffdef (I had not
  read that test run's output); fixed here, all 80 Kronk tests green.

## 06:30 session 2 (the first died on a rate limit after 0e26e260f; 4 hours lost)

- Filmed the hop (`build/film/b1-hop`, storm kite, phase 2; locked-camera stills `b1-hoplock` t324-372): the lurch
  pushes 5 m in 28 ticks; the body rises about 25 px and comes down on the quake ring. It reads as a bound, but
  the legs hung in a mid-walk frame and his shadow was barely visible under the ring (alpha 0.34 ink on the road).
  Kept the hop; tuned: in the air the legs split into the column's widest frame (`KronkGait.WIDE`: measured
  leg spread per frame on the sheet, front 73 px deep, 3/4 167, side 185, 3/4 back 165, back 73 deep; the
  footfall frame PLANT was tried first and was the feet-together frame in the 3/4 column), shadow alpha 0.44.
  Still: `gtai-masters/n37/kronk/b4_storm_lurch_hop_before_left_bound_after_right_t333-362.png` (left before:
  legs hanging mid-stride; right after: the front foot reaches, the rear trails, shadow under him).
- A full human-bot fight of HEAD (`build/film/b2-full`, 91 s, 1 death): the worst thing I could see in stills
  was the yard: up to 14 knocked-off plates lying for 25 s, drawn with the same painted scrap as the halo's
  floating chunks (which stop shots), 20+ similar pieces on screen. Now a lying plate goes flat and dusty in
  0.5 s and is gone after 9 s, 6 kept (`KronkPlates.tint`, test). After (`build/film/b3-plates`): the floating
  chunks with their shadows are the bright pieces; the debris reads as floor.

## 07:00 cycle 11: Rivet's fists no longer push the giant across the yard (sim, under --boss-brain)

- Found in the probe of the full human-bot fight (`build/film/b2-full`): Kronk jumps to 15 m/s and slides
  about 1 m, decaying by 0.75 a tick, every time Rivet's melee lands (61 such jolts in an 83 s fight, plus 126
  smaller ones of 0.15-0.4 m). The cause is Rivet's melee shove (`PlayerMelee._slide`: knockback_m eased out
  25 % a tick), which ignores the victim's mass: a 0.4-1 m knockback built for cops moves the 900 kg giant just
  as far. Over the fight he travelled 109.5 m, and more than half of it was being pushed. That is the owner's
  "flying on the floor" on the biggest body in the game. (My first two guesses were wrong and are in the diff
  history of this cycle only: FightShove, the gun-round shove, does not move him; HitLink's gun knock is a
  separate path.)
- Change: `FightShove.mass_k` (per fighter id, empty = the table) and `FightShove.share(arena, f)`; the
  gun-round shove, HitLink's knock and Rivet's melee shove each scale by it (one line each; the melee one where the shove is applied, `_slide`, off lane n37-king's line that scales the same shove by its own `Fighter.shove_k`: at the merge both multiply). KronkHook sets
  Kronk's entry to `kronk.json weight.shoved_k` 0.12 under --boss-brain only. Test `test_kronk_shoved.gd`
  (the first tick of a round's push is exactly k of a boss's).
- Measured (same seed, `build/jolts.js` over the probe): jolts above 8 m/s 61 -> 0, small ones 126 -> 55,
  his path over the fight 109.5 m -> 52.6 m. A hit still shows on his body (the carriage rocks, the flash,
  plates fly); he no longer slides.
- Unit --changed: 6228 of 6231 pass; the 3 failures are the known native-DLL city tests (01:28 note).
- Numbers n37-c10 (`evidence/bosses/n37-c10-kronk.json`, duel + humanduel 1-3) against c9 (the same sim
  without this): duel 3/3 ttk 74.0 (71.4) taken 25.3 (52.9) deaths 0, dead 53/80/0/0, reactions 33 answered /
  42 missed (24 / 84); humanduel 3/3 ttk 73.7 (89.4) taken 145.3 (197.9) deaths 3 (5), dead 39/76/3/2,
  reactions 22 / 49 (26 / 61). Reading: a Rivet who no longer shoves him out of his own reach every blow has
  him in reach for the next blow and is not walking back in after each combo; Kronk's answers start from where
  he stands, so fewer of them expire. The human bot is inside the brief's band (1 death a fight, ttk 74 s).

## 07:25 cycle 12: a hit lights him cream, not orange

- In the full fight's contact sheet he was a saturated orange in 5 of 32 sampled frames: the hit flash was a
  warm gain (1.5, 1.3, 1.1) on rust legs and a brown trunk, and under steady fire (a hit every 0.3-0.5 s,
  5-tick flash) it stayed on. Orange-amber is fire in the colour law. Now `KronkCarriage.FLASH` (1.32, 1.3,
  1.26): a cream lift (test). Before | after at the same tick:
  `gtai-masters/n37/kronk/b7_hit_flash_before_top_after_bottom_t486-488.png`.

## 07:30 cycle 13: he bounds in and strikes (the blow after a lurch's landing)

- `KronkMoves._after_landing` (sim, brain only): when the landing beat ends and one of `weight.land_rows`
  fits Rivet and is off its cooldown, the other rows wait one tick, so the pick made on the landing is a land
  row (no shared edit; tests: a landing beside Rivet picks a land row, a far one holds nothing back).
- First with stomp and jab only (n37-c11, all five bots): it fired 0 times in 15 duel lurches and 1-4 times in
  9-41 flank lurches: after a lurch Rivet is usually past 4.4 m (stomp) and 6.2 m (jab). A lurch is the gap
  closer for a runner, so the sweep (9.5 m) joined the rows (n37-c12f, orbit + kite): 9 of 19 orbit lurches and
  12 of 87 kite lurches now flow into a blow. Against the kiter most landings are still 14 m short (a 5 m bound
  does not catch a 7 m/s runner; the pull and the hurl are his answer there).
- n37-c11 (stomp + jab rows): duel 3/3 ttk 70.4 taken 42.2 deaths 0; humanduel 3/3 ttk 74.0 taken 171.3
  deaths 4; orbit 2/2 209.8 / 181 / 2; hug 2/2 201.1 / 392.5 / 6; kite 2/2 223.1 / 186 / 2. With the sweep
  (n37-c12f): orbit 2/2 197.6 / 187.5 / 1; kite 1/2 downed inside 240 s, taken 245, 3 deaths. Within the seed
  noise I have seen all night for these bots; the effect is in how a lurch ends, not in the totals.
- Seen (`build/film/b8-follow`, kite bot, t1326-1436): he lands beside Rivet, turns, and the sweep's fan comes
  over him about 0.7 s after the landing. Still:
  `gtai-masters/n37/kronk/b8_lurch_then_sweep_kite_t1326-1436.png`.

## 08:30 close-out

- Final feel gauge (`evidence/bosses/n37-final-kronk.json`, `n37-finalf-kronk.json`) and the final film
  (`gtai-masters/n37/kronk/final_full_fight_humanbot_32ppm.mp4`). A 64 px/m look (`build/film/final-64`):
  with the camera on Rivet the giant is mostly off the screen's edge (the BossCam limit, a call for the owner).
- Full gates at 08:27: unit 6280 passed / 3 failed (the known native-DLL city tests) / 2 skipped,
  scenarios 71/71, lint all pass. Report: `REPORT.md` beside this journal.
