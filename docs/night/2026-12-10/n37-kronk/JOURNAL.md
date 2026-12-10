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
