# n39 rivet: REPORT (rounds 1 to 4)

## Round 4 (verdict)

The owner approved every call of mine as "keep" (the souls' strike out of duels, 4-tick perfect
until played, the whiff line, attack out of a held block, the loud collar, the armed heavy-hit
lean): none of those numbers moved. Round 4 worked my ranked weaknesses, worst first. All new work
is behind `--rivet-feel` (on under `--n39=on`, `--rivet-feel=off` wins) and render-only. Every
judgement is from film I looked at; nobody has played it by hand.

| # | Weakness | Before | After (round 4) | Commit |
|---|---|---|---|---|
| 1 | His head in the boss pitch | the standing, armed, reload and guard strips drew a slimmer build: helmet 17 % narrower, silhouette 20 % smaller than his walk, run and strike grids at nearly one height; his head grew whenever he moved | every p55 one-row card is drawn x1.15 about its soles (`RivetFit`): one head standing, guarding, walking, striking; the guard's own x1.15 and the fall rows take the same number | `7e71707c4` |
| 2 | Guard and deflect with a weapon out | the weapon vanished for the bare-claw guard (the arena stows any weapon while the guard blocks) | a **blade** stays: its own painted part rides the guard pose's pincer (lift, crouch, cross-block raised, perfect deflect thrown out); a **gun** is still stowed (see below) | `f2744ea30` |
| 3 | Counter stance and blades under the beats, never filmed | - | filmed in the street, staged: bare stance and heavy hit read; with a katana the stance was only a collar glow, now the crouch holds the blade raised; the heavy hit keeps his katana cell | `d8c243ef7` |
| 4 | The claw chain's idle frame after a finisher; the guard sheet's own scale | with a gun carried, the gun's aim cell came back for 15 frames between two chained finishers (a finisher cuts the sim's swing short while his drawn claw runs on) | the claw keeps the stage while its drawn strike runs: follow-through, run, next finisher. The guard's own factor went in #1 | `6e927e83a` |
| 5 | `--n39=on` implies `--stance=on`: a real wave | - | two real gauntlet runs (the shipped bot, guard on blows, seeds 3 and 5) under `--n39=on --stance=on --warm-kills=on`: 2 and 4 perfect parries, the deflect row reads under the impact layer's held frames, a perfect parry opened a cop and a finisher chain followed | (film only) |

**1. Which size is his (DECISION).** A census of every sheet (helmet = the 90th-percentile chord of
the top fifth of each figure; silhouette = the square root of its area; sheet px at one drawn
scale): p55 standing strip helmet 50 / silhouette 81, guard 50, armed strips 51-56; walk8 59 / 97,
run8 58, armed walk grids 60; heights 159 against 165. In the street (p70) every sheet agrees
(helmet 73-78). Converted to one unit, the p55 grids sit 5 % over the street, the p55 strips 13 %
under. So the grids are his size (and most of a duel's screen time); the strips come up x1.15
(previewed at 1.0 / 1.10 / 1.14 / 1.17 beside the walk cell: the helmet within 2 %, the strips'
longer legs then stand about 10 % taller, which reads as one robot on film). Implemented as a draw
scale on the card, not as a texel density: `RivetRes.of` also maps the muzzle, foot-pad and recoil
tables in sheet px, and every published point is card-local. Rejected: shrinking the grids (smaller
than the street), an anisotropic stretch (an oval helmet), regenerating ~100 strips (no budget).

**2. Why a blade keeps its weapon and a gun does not.** Tried first, his own armed cells (code poses
on existing parts): a gun's reload pose reads as a reload and is a paler, taller sheet; a blade's
wind-up cell reads as the strike's tell and snaps his facing from his back to profile. Both filmed
worse than the bare guard and were reverted. What works is the held part (the weapon's painted
sprite in `RivetHeldView`) in the guard pose's pincer, from a table per pitch, row and facing read
off the sheets, with its paper rim hidden and a rust tint (the parts are painted pale for the old
top-down look). For a gun, the street's held part is a top-down view: raised in the pincer it read
as a canister. The guard also holds his fire, so a stowed gun says "no shooting now". No images
generated (0 of 8): armed gun cells would be one generated sheet per grip class; that is a call.

**Takes** (`gtai-masters/n39/rivet`, `frames.json` round 4 first): `r4_one_size_boss_pitch_slow_before_after.mp4`,
`r4_blade_guard_slow_before_after.mp4`, `r4_street_wave_perfect_to_finisher.mp4`,
`r4_counter_stance_and_hit_street.mp4`, plus four stills.

**Shared edits (round 4).** `features/arena/arena_rigs.gd`: `_gun_shown` asks `RivetGuardProp.stows`
(a raised guard keeps a wielded blade; 2 lines replaced by 2), and one added line keeps the claw
pose while his drawn claw strike runs (`RivetGuardProp.claw_clip`); the file went 296 -> 297
lines (accepted in `tools/debt/accepted.jsonl`, 3 lines short of the cap). Everything else is in my
row: `features/characters/rivet_fit.gd`, `rivet_guard_prop.gd` (new), `rivet_frames.gd` and
`rivet_thrust.gd` (the card scale lines), `features/player/move_cells.gd`, `player_guard_pose.gd`,
`rivet_held_view.gd`, `rivet_beats_view.gd`, `project/dev/rivet_motion/frame_grab.gd` (new staging:
`GTAI_GRAB_PERFECT`, and a cell log without pngs).

**Gates (round 4).** On the tree at `6e927e83a` (only this report and the journal changed after): `node tools/lint/lint.mjs` 23 of 23; `node tools/tests/run_unit.mjs --changed=int-n39` 7362 passed, 0 failed, 2 skipped; `node tools/tests/run_scenarios.mjs --changed=int-n39` 71 passed with flags off, **no digest moved** (round 4 is render-only and off by default). Full unit suite not run (the director runs it on the merge).

**Still weak.**
- Guns under the guard: still stowed (the base's behaviour). Armed guard cells for guns need
  generated art per grip class (one hand, long gun, shoulder); I did not spend the 8 images on it
  because three cells per gun class still would not match each weapon's look.
- The blade in the pincer is a part over a painted cell: no ink line of its own, and it is
  thinner and flatter than the blades his eq cells draw. It reads at play zoom; close up it is a prop.
- The p55 pincer anchors are measured off the sheets but not filmed (the arena take runs its own
  Rivet bot and the loadout did not come out in the staged run).
- The standing strips are about 10 % taller than the grids now (their legs are longer): a true
  repack would need regenerated strips.
- In a real wave the perfect parry is crowded: the base's 8-point parry star on his legs (the
  impact lane's seam), the souls' ring, debris passing over him.
- After an ordinary claw swing he shows his idle cell while the sim's recovery runs (n33's reel-in:
  the drawing follows the sim). Left as decided.

Nobody has played any of this by hand. Every judgement below is from film I looked at, frame by
frame and at the game's own zoom, and from bot runs.

## Design note, in three lines

Filmed on the base, a perfect parry changed nothing on Rivet (the reward was the boss lane's
icon), a timed parry showed less than a held block, a blow that landed did not move him and he
died in one frame. Round 1 put what the sim does to him on his own body with the cells he had
(`RivetBeats`); round 2 made "perfect" one rule for every lane, made it pay in the street, and
drew the four cells the parts could not make. Round 3 (Opus, finish) closed the list: a weapon
in his hand no longer blinks out when he is hit, and his boots' dust, which had never fired in
play, now answers a real stop, reversal and start.

**How it plays now against the base (`--n39=off` | `--n39=on`).** A parry is a pose: the
cross-block snaps up on the contact tick and the collar flares. A PERFECT parry is a different
pose: his arms thrown open, collar white, held on the impact layer's flare, and it means the
same thing against a boss, a cop's baton and a round. In the street it opens the attacker. The
swing that takes an opening pulls back, comes through and hangs on its contact. A heavy blow
bends him away from where it came. When he dies he topples and lands before he lies still.
Attack out of a held block swings. A start kicks dust off his heel.

## The single rule for "perfect", in five lines

1. **Parry:** the round or the blow meets the guard inside the first **4 ticks** of a fresh
   raise (the tick it came up counts).
2. **Fresh:** the guard was down at least **24 ticks** before the raise and has not broken since
   its last raise; nothing waives the wait; one raise gives one perfect parry.
3. **Whiff:** a fresh raise that turns nothing doubles that wait (48, then 96 ticks) until the
   guard turns a round or a blow again.
4. **Dodge:** the round or the blow crosses him inside the first **5 ticks** of the roll's
   invulnerable frames.
5. One row (`project/data/tables/perfect.json`), one function (`Perfect.timed(kind, age)`); the
   age lives on every guard (`PerfectTiming`), with or without `--stance`.

### Which numbers changed for whom

| consumer | before | now | hook |
|---|---|---|---|
| the defence economy (`--defence-pays`; under `--duel-stack` the boss's own reel) | first 4 ticks of the stance parry window; armed after 18 ticks down OR at once after a landed parry; a broken guard's return counted; dodge 5 | 4 ticks; armed after **24** down; **no waive**; **not after a break**; one per raise; the whiff line; dodge 5 (same) | 3 lines in `boss_defence.gd` |
| the souls' answer (`SoulAnswer`) | 12 ticks after 24 down; saw deflects and blocks only (a timed parry under `--stance` never paid); dodge: any of the 13 invulnerable ticks, a vault's too | **4** ticks; a timed parry counts; the whiff line; dodge: the first **5** ticks of the roll | `soul_answer.gd`: `parried()` reads the guard's count (13 lines became 4), one call for the dodge |
| the impact layer (`ClashWatch`) | perfect = the shared boss opening was earned (which never happens under `--duel-stack`) | perfect = Perfect: a boss that answers himself and the street too | `clash_watch.gd`: 3 lines in `_on_parried`, a 9-line `_street()` for a perfect parry no duel signals |
| Rivet's beats | 4 ticks of the stance window, timed parries only | Perfect; a perfect deflect or block without `--stance` too | mine |
| the squad's parry answer | any deflect or block (it never saw a timed parry) | every turned contact, timed parries too; no perfect tier | 1 line in `squad_parry.gd` |
| the new foes' parry answers | the stance parry window, their own 1.6 s stagger | unchanged, no line touched (they had no timing of their own); a perfect one also breaks their stance through the street rule | none |

Their tests are green. Three test lines changed, no assertion's meaning: the souls' two helpers
(`guard.deflects += 1` became `guard.strain(0.0, true)`: the block has to go through the guard
for the guard to count it) and one line of `test_boss_defence` (`ParryTiming.fresh(4)` is gone
so nobody can time a perfect there again; the line asks `Perfect.parry`). The squad's tests are
untouched. `ghost_n39.json` answer.window_ticks went 12 -> 4: it and `boss_defence.json`'s
parry_ticks / dodge_ticks are mirrors now, held equal to the row by `test_perfect`; delete the
columns at a quiet merge.

Boss fights under `--duel-stack=on` with the new rule, against the unify lane's round-1 table
(`tools/bosses/numbers.mjs --bots=duel,humanduel --seeds=1-2 --quit=9000`): Kronk duel 50.6 s
(was 50.5), humanduel 56.5 s (56.5); King duel 50.1 s (50.1), humanduel 51.6 s (51.6); deaths
0 / 2 / 0 / 2 as before. The tighter freshness did not change one of the eight fights.

## The street's perfect parry: it pays, and it cannot be farmed

Behind `--rivet-feel` (`PerfectStreet`): the attacker of a perfectly parried blow or round is
held open 72 ticks (his swing, tell and burst end: one free heavy strike) when he stands within
16 m; with `--stance` his stance breaks outright and the finisher is on. A boss and a boss's add
pay through the boss's own layer. From that one event the impact layer's big answer, the souls'
ring and refund, the squad's wariness and Rivet's deflect all fire (filmed in the gauntlet
under `--n39=on`).

Measured with `node tools/dev/run.mjs perfect_take --bot=average --seed=<n> --waves=3
--guard-bot=<pattern> -- --rivet-feel=on`: the shipped gauntlet bot, three waves, its guard hand
on a pattern and its roll taken away.

| guard hand | attackers opened, seeds 3 / 5 | hp lost, seeds 3 / 5 |
|---|---|---|
| hold (never lets go) | 0 (seed 3) | 77 |
| mash (4 up, 4 down) | 0 (seed 3) | 95 |
| the shipped bot (raises 10 ticks ahead, to be safe) | 0 (seed 3) | 46 |
| tap, blind at the old rule's edge (4 up / 24 down), BEFORE the whiff line | **5 / 6** | 96 / 76 |
| the same tap, with the whiff line | **0 / 1** | 106 / 44 |
| slow, blind at the new edge (4 up / 96 down) | 3 / 1 | 187 / 68 |
| late: a person, pressing 3 ticks ahead, off by up to 5 either way | 1 / 1 | 66 / 24 |
| sharp: 2 ticks ahead, off by up to 2 | 1 / 5 | 46 / 25 |

Holding and mashing earn nothing. The first rule could be farmed: a blind rhythm opened five to
six attackers a run where a late person opened one, because in a gunfight rounds are dense
enough for luck. With the whiff line no blind pattern out-earns a reader, and the best blind one
pays two to three times the reader's hp for it. What this does not show: a late person gets
about one opening a wave, which is not much; and every perfect parry in these runs was a round.
The shipped bot that guards BLOWS (`--bot-style=duel`, pressing 4 ticks ahead, off by up to 5)
got 1 opening in three waves on seed 3 and 0 on seed 5 (0 and 0 with `--stance`), from 14 to 21
turned contacts: the street's perfect parry is a rare reward as built.

**What the whiff line costs a person.** The humanduel bot's parry of Kronk at t424 was perfect
before the line and is a plain parry with it: it had raised the guard early and then attacked
out of the held block (round 1's input), so that fresh raise turned nothing. Whoever guards
early and swings out of it waits 0.8 s, not 0.4 s, for the next perfect parry.

## Flag and one command

`--rivet-feel=on` (experiment, default off, sim true; on under `--n39=on`; `--rivet-feel=off`
wins over the umbrella). `--rivet-feel=draw` is the body without the sim half (no attack out of
block, no street pay, the souls' strike as it was).

```
node tools/bosses/take.mjs --boss=kronk --bot=humanduel --seed=2 --ticks=560 --ppm=64 --follow=mid --stills=418-470 --out=build/take -- --n39=on
```

To play: the arena line of `node tools/play/play.mjs`, or the gauntlet (raise the guard just as
a round arrives).

## The ranked move list (worst first, as filmed on the base) and where each stands

| # | Move | Base, as filmed | Now (`--n39=on`) | Still weak |
|---|---|---|---|---|
| 1 | Perfect parry | nothing on his body; the icon is the reward | its own cell: arms thrown open, popped, collar white, on the contact tick; held 9 frames by the impact layer with the flare beside him | the cell is generated: a slightly softer ink line than his painted sheets |
| 2 | Death | standing, then the sprawl, in one frame | 5 ticks toppling, 7 on his back, then the sprawl settles; drawn facing the blow; collar gutters out | filmed staged in the boss pitch (the film tool deals the blow); the street pitch's two cells are NOT on film falling (the gauntlet and the yard end a dev take two frames after his death) |
| 3 | Heavy hit (15 hp or more) | no reaction | bare-handed, from his front: a hit cell that bends away from the blow, drawn facing it; from behind: thrown forward, arms flung; the impact layer's flare on the struck side. **With a gun or a blade out (round 3):** his armed cell keeps the weapon and the lean and slide carry the blow | while he swings, and while armed, only the lean shows; a light hit only tips him |
| 4 | Timed parry | less than a held block | cross-block on the contact tick, pop, collar flare; holds 3 ticks even if attack is pressed on that tick | - |
| 5 | Counter (the swing that takes an opening) | an ordinary swing | pulls back, comes through 8 % bigger, hangs 5 ticks on its contact; now also against a boss that reels by himself | same cells as any swing |
| 6 | Street perfect parry | did not exist | deflect cell (drawn over the flares for its first ticks), attacker opened, the impact layer's and the souls' answers | against gunfire about one a wave for a late bot; against batons the duel-style bot landed 5 in 33 s in the melee yard. In a clinch the base's 8-point parry star still sits on his legs (the impact lane's switch to the small star is its round-2 work) |
| 7 | Attack under a held block | the press is lost | swings; the guard returns on a new guard press | - |
| 8 | Guard in the boss pitch | the standing strip's head size, 15 % under his walk and strike grids | fitted x1.15 to the grids | round 1 shipped x1.5 from a wrong measurement (28 % too big); corrected in round 2 |
| 9 | Perfect dodge | the icon | the ball pops and its stripes flare; against a boss that answers himself too (round 2) | not on film in round 2 (no bot rolled perfectly in the takes) |
| 10 | Dodge roll | a full ball pops in and out | tucks in over 5 ticks with a puff where he pushed off; lands 24 % low and wide for 8 ticks in his own dust | small at the arena's zoom: weight, not an effect |
| 11 | Counter stance | none | collar pulses, he leans at the foe; standing with bare hands he crouches | the crouch is filmed staged only (the bots hold a gun or swing) |
| 12 | Held block | no recoil | rocks back, slides, squashes; a round weighs 0.35 of a slab | - |
| 13 | Start, stop, turn | no weight | leans the way he accelerates; a start kicks a dust puff off his heel; a sprint that stops dead or reverses skids, on film (round 3: the rule never fired in play before, see below) | the lean is small (3-5 px); the dust is small and grey at the game's zoom; no footfall bob by decision (the owner asked twice for less bounce) |
| 14 | Walk in the boss pitch | three grids 27 % brighter (pink copper) | levelled | his head still grows 15 % when he starts to walk there: every standing strip against the 8-direction grids (found in round 2, not fixed: it needs a repack) |
| 15 | Claw chain | one frame of the walk cell between every two chained swings | the strike cell holds from swing to swing, with a gun in the other hand too, and through an answer's hang | round 1's fix never held (the claw's reel-in ended the clip); found by a cell log in round 2 |
| 16 | Blades and guns under the beats | not filmed | filmed with a pistol (round 3): a heavy hit keeps the pistol and his facing (it vanished for 16 ticks and his facing snapped to his back); the guard and deflect rows still draw bare claws, as the base's guard pose always did | a blade not filmed (the same `gun_out` switch covers it); the guard rows have no armed version |

## What landed

Round 3 (Opus, finish):
- `d6541fd56` the cut-off session's journal times and the report's last hash (the pose fit for
  the fall and the staged-hit tool were already in `fef658b69`)
- `585af6b69` a gun or a blade stays in his hand when a heavy hit lands; his boots' skid and
  start fire on the sim's real stop, reversal and start; the frame grabber stages the stick

Round 2:
- `259c80e06` one meaning of "perfect" (the row, the function, five consumers re-pointed), the
  street pays, and four clashes with the other lanes on his body fixed
- `00b99049d` the four generated cells, the whiff line and its measure, the souls' strike kept
  out of a boss duel, the guard fit corrected, dust under his boots
- `6c0778f37` a perfect roll pops again against a boss that answers it himself
- `fef658b69` his fall keeps the size of the sprawl it ends on; a hit or a kill can be staged
  for film with `--n39` off too
- `41c5d8abf` a roll pushes off with a puff and lands low in its own dust
- `f7f828567` his claw chain keeps its strike cell from one swing to the next
- `1eb7fcfef` tests that every lane hears the same perfect parry
- `2c96bdb87` the deflect is drawn over the flares that answer it

Round 1: `64e7d44c6` parry, perfect parry and answer on his body; `d92a6a41c` hurt and block
weights, the frame grabber; `64db134a9` attack out of a held block; `759f938dd` his weight, a
heavy blow, the pink walk, `--rivet-feel=draw`; `fc2b23cfa` the answer hangs, death drops;
`c8e7499ba`, `2d9261fc7`, `572e69c27` guard rows against swings and ghosts; `cfe27d2b6` the roll;
`c3b748cbf` every pilot; `e58ef0a3f` the claw chain.

Tried and dropped: a pay on the returned round instead of at once (it can miss: luck); keeping
the waive after a landed parry (a mashed guard is then fresh on every raise); a slide of the
corpse along the killing blow (it left its cast shadow behind); the first p70 sheet (his head a
fifth too small).

## Round 3: what the finish found

- **A weapon blinked out on every heavy hit.** Staged in the gauntlet with a pistol (`--start-
  loadout=weapon_pistol`, a 22 hp blow from behind while he walked and shot): the arms-flung row
  is bare-handed, so the pistol vanished for 16 ticks and his facing snapped from profile to his
  back, then both came back. With a weapon out the hit now keeps his armed cell; the lean, the
  slide and the impact layer's flare carry it. A weaker picture of the hit than the flung arms,
  but one body (`r3_armed_hit_slow_before_after.mp4`).
- **The skid had never fired.** Round 2 tested it with step changes. A staged sprint (the frame
  grabber now holds the stick: `GTAI_GRAB_STEER`) logged his position every tick: a dead stop
  sheds 0.6 m/s a tick, a reversal and a sprint start 0.4. The old rule (all but 35 % of the
  speed gone in 6 ticks; 3 m/s from standing in 6) needed 11 ticks and 7.5: skids 0, starts 0 in
  the staged run. Now: a sprint that sheds 3 m/s within 8 ticks, or turns round, skids; 2 m/s from
  standing within 8 is a start; letting go of sprint with the stick held is not a skid. Re-filmed:
  start, stop, start, reversal, each with its dust (`r3_skid_stop_and_reversal.mp4`).
- **No footfall bob**, by decision: the owner asked twice (n11, n31) for less bounce.

## What clashed under `--n39=on`, and what was done

- The impact layer's flare for a hard hit sat on his chest and hid the reaction: seated on the
  struck side (one hook line in `hit_spray.gd`).
- A turned blow's contact point was reported on his body's edge, so the parry star, the 1.7 m
  perfect flare and the sparks sat on the pose: now 0.8 m past his edge toward the blow
  (`duel.gd`, `boss_stance.gd`, `player_deflect.gd`, one line each).
- Attack pressed on the parry's own tick erased the parry pose: the brace holds 3 / 5 ticks.
- Under `--duel-stack` no finisher signal exists, so the counter never hung: his first swing
  that lands in an opening he earned is the answer.
- **The souls' answer in a boss duel.** With one definition the souls see timed parries, and a
  perfect parry with one of the boss's adds in reach was answered by Tonnage's whole body
  stamped over Rivet and the boss for the 22 ticks the parry had opened. Under my flag the
  souls' STRIKE stays out of an arena where a boss stands; the refund and the teal ring pay.
- In a street clinch the attacker stands a metre away, so "between the bodies" is on both of
  them: the deflect cell is drawn above everything for its first 5 ticks (and the frames the
  impact layer holds), the flare behind him like a burst.
- The pop and the impact layer's held frame do not fight (the pop's first tick is its peak);
  the collar glow reads under the look pass.
- Input with the held frames on: the impact lane's latch (`live_input.gd`) carries a tap made
  inside a hold to the next tick, and the attack out of a held block takes it; a guard
  RE-press made wholly inside a hold is not seen as a new press (the button reads as held on
  both sides of it), so the guard that an attack lowered comes back one release later. Read in
  the code, not felt by hand.

## Art

3 of 12 images. One 5 x 4 sheet per pitch in the guard sheet's own layout (five facings; rows:
deflect, hit, falling, landing), refs: the pitch's guard sheet on chroma green and the camera
guide. `tools/art/rivet_beat.py` keys, cuts, scales to the guard sheet's helmet width, puts the
soles on the baseline and levels the colour. Shipped: `project/features/characters/art/view/
p55/rivet_beat.png`, `p70/rivet_beat.png` (provenance lines written). Rejected: the first p70
take (in `gtai-masters/n39/rivet/art/`).

## Shared edits (files outside my row)

| file | lines | why |
|---|---|---|
| `features/bosses/defence/boss_defence.gd` | 3 | the perfect parry and dodge ask `Perfect` |
| `features/bosses/stance/boss_stance.gd` | 1 | the parry's contact point at arm's length (`RivetBeatPose.clash_at`) |
| `features/souls/soul_answer.gd` | about 8 changed, 13 removed | `parried()` reads the guard's count, the dodge asks `Perfect.dodge`, the strike stays out of a boss duel under `--rivet-feel` |
| `features/fx/impact/clash_watch.gd` | about 14 | perfect = `Perfect`; a perfect parry with no duel (the street) is polled |
| `features/fx/impact/hit_spray.gd` | 1 | Rivet's hit flare on the struck side |
| `features/combat/squad/squad_parry.gd` | 1 | `guard.turned()` |
| `features/combat/duel/duel.gd`, `duel_parry.gd`, `parry_timing.gd` | 2, 2, 9 | Rivet's side of the duel: the contact point, the street pay, the shared `PerfectTiming` |
| `data/tables/ghost_n39.json` | 1 value | answer.window_ticks 12 -> 4 (mirror) |
| tests of other lanes | 3 lines | see above |
| `tools/debt/accepted.jsonl` | 5 lines in round 2, 1 in round 3 | dev lines of mine (`project/dev/rivet_motion`); one line carries the squad lane's `arena_squad.gd` (named in round2.md) so my commit hook passes |

Round 3 touched no file outside my row (`features/player/`, `features/characters/rivet_*`, my
dev folder, my tests).

## Digests and gates

Round 3, on the tree at `585af6b69` (nothing edited while they ran):

- `node tools/tests/run_unit.mjs --changed=main`: 7068 passed, 0 failed, 2 skipped.
- `node tools/tests/run_scenarios.mjs --changed=main`: 63 passed with flags off. **No digest
  moved.** Round 3's changes are render-only (the hit row's choice, the boots' dust) and a dev
  staging hook.
- `node tools/lint/lint.mjs`: 22 of 22 in the commit hook of `585af6b69`. My first full lint of
  round 3 had two reds: `debt-ratchet` (my dev folder grew; accepted with a ledger line) and
  `tool-tests` (the tooling lane's `snapshot.test.mjs`, red only under the governor env, as in
  round 2).
- Full unit suite not run (the director runs it on the merge).

Round 2, on the tree at `f7f828567` (04:16 - 04:37, nothing edited meanwhile; the test file added after
it ran green by itself):

- `node tools/tests/run_unit.mjs --changed=main`: 7062 passed, 0 failed, 2 skipped. The full
  suite was not run (round2.md: the director runs it on the merge).
- `node tools/tests/run_scenarios.mjs --changed=main`: 63 passed with flags off. **No digest
  moved.** With `--rivet-feel=on` (or `--n39=on`) a fight plays differently by design (attack
  out of block, the street's pay, the souls' strike kept out of a boss duel);
  `--rivet-feel=draw` changes no sim state.
- `node tools/lint/lint.mjs`: 21 of 22. The red check is `tool-tests`: five cases of
  `tools/lib/snapshot.test.mjs`, the tooling lane's, red only under the governor's
  `GTAI_SNAPSHOT_KEEP_MIN=15` (8 of 8 pass with the variable unset; they were red on the
  untouched round-1 tree at 01:33 too). Every pre-commit lint of mine passed 22 of 22.
- Debt: accepted rises only for dev lines of mine (`project/dev/rivet_motion`); no file of mine
  past the 200-line soft cap (`rivet_beats_view.gd` 177, `rivet_beats.gd` 193,
  `player_motion.gd` 200). Smoke, headless, 1800 frames, `--n39=on`: quest 1, the prologue, the
main menu, the gauntlet (two control sets), the arena (Servo, Torque), the melee yard: exit 0,
SCRIPT ERROR 0.

## Takes worth two minutes (`gtai-masters/n39/rivet`, `frames.json` best first)

Round 3: `r3_armed_hit_slow_before_after.mp4` (the pistol stays in his hand when he is hit),
`r3_skid_stop_and_reversal.mp4` and `r3_skid_cells.png` (his boots on a dead stop and a
reversal, staged).

1. `r2_perfect_parry_boss_slow_before_after.mp4`: the perfect parry against Kronk, base | n39.
2. `r2_street_perfect_slow_before_after.mp4`: the street pays: a round met by a fresh guard.
3. `r2_death_slow_before_after.mp4` and `r2_death_cells.png`: he falls when he dies (staged).
4. `r2_perfect_parry_play_zoom.mp4`: the same parry at the zoom you play at.
5. `r2_hit_slow_before_after.mp4`: a heavy hit from his front (staged).
6. `r2_street_baton_perfect_parry.mp4`: a baton perfectly parried in the melee yard.
7. `r2_counter_stance.mp4`: the counter stance (staged).
8. `r2_new_cells_beside_the_guard_sheet.png`, `r2_street_farm_measure.txt`.
The base side of each pair is `--n39=off`; the two fights of a pair are not the same fight
(ten lanes change it), each side is aligned on its own event. Three round-1 clips that showed
the guard rows at the wrong x1.5 were removed; four round-1 clips remain, marked.

## Calls for the owner

1. **The souls' answer in a boss duel.** I kept the soul's strike out of duels (it buried the
   parry it rewards); the ring and the refund still come. If you want the soul to strike in a
   duel too, it needs a smaller picture than Tonnage's whole body. Recommendation: keep it out.
2. **How tight "perfect" is.** 4 ticks (67 ms) before the blow, from a guard that was down 0.4 s.
   A late bot gets about one a wave in the street; the sharp one up to five. If it feels
   unreachable by hand, the one number to raise is `parry_ticks` (6 = 100 ms); it moves the
   bosses, the souls and the street together. Recommendation: play it at 4 first.
3. **The whiff line.** A fresh raise that meets nothing makes the next perfect parry wait
   longer (0.8 s, then 1.6 s) until you block or parry something. It is what stops blind
   tapping; it also taxes a nervous guard. Recommendation: keep.
4. **Attack out of a held block** swings and the guard stays down until you press guard again
   (round 1). Recommendation: keep.
5. **The collar** goes white on a perfect parry and pulses while an opening is live.
   Recommendation: keep it this loud in duels; say if it is too much in a street crowd.
6. **A heavy hit with a weapon out** keeps the weapon and shows as a lean and a slide, not the
   flung arms you get bare-handed. Recommendation: keep (the weapon blinking out read worse).
7. **His head in the boss pitch** is 15 % bigger in the walk, run and strike grids than in every
   standing strip. I fitted the guard and the new cells to the grids. The strips need a repack
   (or the grids do): which is his size?

## What I would do next

- Repack the boss-pitch standing strips (bare and armed) to the grids' head size.
- A perfect DODGE that pays in the street (today only the parry does), detected once for the
  souls, the impact layer and his beats.
- Armed versions of the guard and deflect rows, if the owner wants the weapon seen while he
  guards (one generated sheet per grip class: one hand, two hand long, shoulder).
- A reading bot that guards blows in the gauntlet, so the street measure covers batons.
