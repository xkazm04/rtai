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
