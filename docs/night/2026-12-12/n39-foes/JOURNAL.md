# n39 foes: JOURNAL

## Design note (2026-12-12 22:10)

**What I saw.** Filmed the base gauntlet (seed 3, average bot, wave 4, 20 s at 32 px/m:
`gtai-masters/n39/foes/base_wave4_before.mp4`). Riot cops and patrol cops walk in, Rivet stands in
the middle of the lane and shoots; his health goes 106 -> 100 over 15 s and he never has to move.

**The questions the cast asks today** (`enemies.json` docs, the n33 signatures, the take):
patrol cop / contractor / SWAT = "shoot me before my burst, use cover"; riot cop and shield robot =
"get round my front"; robot thug = "keep your distance from a slow claw"; robot gunner / rocket
trooper / turret / war machine = "step off a slow, announced round". Every one of them is answered
by standing off and shooting, or by one sidestep with no follow-up.

**The worst three things a player would notice.**
1. Nothing closes the distance suddenly, so backing up and shooting answers the whole street.
2. Nothing moves Rivet against his will, so where he stands never matters.
3. No street attack rewards a timed dodge or parry with a window: defence only avoids damage.

**Approaches weighed.** A shield-bearer (the riot cop and the shield robot already ask it); a
lobber (the rocket trooper already asks "leave the spot"); an elite duellist (the richest, but it
is a boss in small and the unify lane is rewriting boss logic tonight); a leaper; a hook unit.

**Chosen.** Two machines, each a new question, both drawn from generated sheets:
- **Pouncer** (question 1 and 3): circles at 6 m, folds down (0.7 s, the body is the tell, the aim
  locks for the last 0.22 s), leaps the locked line and skids past. Sidestep in the lock = a 0.9 s
  open landing; roll = it passes through; raised guard = it bounces (0.6 s); perfect parry = 1.6 s
  on its back. Shooting it while it circles provokes the leap (the answer to kiting); a rush is
  answered with a told rake.
- **Winch** (question 2 and 3): holds 7 m, winds the hook arm back (0.8 s, locked for the last
  0.25 s), throws, and reels a caught Rivet in to a piston punch. Roll or sidestep the throw = it
  stands reeling its cable in (0.9 s); parry the hook = 1.6 s open; hit it during the reel = the
  cable is cut; parry the punch on arrival = 1.6 s open. A raised guard does not stop the hook
  (the answer to turtling); a rush meets the punch and its knockback.
Machines, so their deaths are the robot type deaths that exist. Damage rows sit beside their
neighbours (pounce 6, rake 3.6, punch 8, hook 0; claw is 3.6, the shield's slab 28): nobody knows
Rivet's final weapons, the kinds are dangerous by position and tempo, not by a big number.
Rejected: a third kind before these two are filmed.

## Cycle 1 (22:00 - 22:30): the two kinds exist

- Art: 4 generated sheets (`gtai-art/foes-n39`, 2 per kind: move = stand / walk a / walk b / hit,
  attack = tell a / strike a / tell b / strike b; five facing bands each). All four kept first
  try. `tools/art/new_foe_pack.py` keys the green, finds the 20 figures, and packs a 5 x 8 card per
  kind on one foot point and one scale (`project/features/combat/foes/art/`).
- Sim: `NewFoes` (flag, hand-off), `NewFoeBrain` (phases on absolute ticks), `PouncerBrain`,
  `WinchBrain`, `NewFoeStrike` (hit / parried / blocked / missed), `new_foes.json` + schema.
- View: `NewFoeCard` (the pose row is the brain's pose), `NewFoeMarks` (shadow, cable and hook).
- Gauntlet: `NewFoeWaves.mix` replaces the composer's last picks under the flag (wave 2 one
  pouncer, wave 3 one winch, wave 4 both, one more every third wave, 5 at most).
- Tests: 24 pass (`test_new_foe_pouncer`, `test_new_foe_winch`, `test_new_foes`).
- Shared hook lines: `arena_squad.gd` (2), `arena_robot_rigs.gd` (1), `robot_deaths.gd` (1),
  `gauntlet_composer.gd` (1).

## Cycle 2 (22:30 - 23:25): played, measured, fixed what the lab showed

The lab (`node tools/dev/run.mjs foe_lab --lab=<kind> --answer=<what Rivet does> --fire=punish`)
puts a scripted Rivet on the real gauntlet street. Worst things it showed, in order, and the fix:

1. **A lone pouncer never reached a Rivet with a pistol** (7 dead in 30 s, 0 tells). Cause: it
   walked a straight line into 2.5 shots a second with 4 hp. Fix: it hops 1.4 m off the line of a
   round coming at it, once per 0.9 s, never while folded, in the air or landed. The fold and the
   landing are now the moments to shoot it. Rejected: more hp.
2. **Both kinds walked into props and stuck** (a winch stood inside a cover box for 15 s). Cause:
   my roam used only a line test. Fix: `NewFoeBrain.slide` (along the prop's face) and `keep_out`
   (pushed out of nearby boxes; the read hands its count back to the squad's planning budget).
3. **A held guard was a free answer to both** (0 hp lost in 40 s). Fix: a blocked pounce strains
   the guard by 40 more (two break it), the punch that follows a reel lands through a guard that is
   merely held. Against one pouncer a held guard is still a stalemate (he cannot attack either);
   two pouncers come from two sides of the guard arc.
4. A dead zone between the winch's punch (2.3 m) and its shortest throw (3.0 m): both are 2.6 m now.
5. A parried pouncer stood inside Rivet: it is thrown 0.9 m back along its own line.
6. The cards were half Rivet's height (he draws at about 2.3 m): 2.0 m and 2.2 m now.
7. Their blows were silent: the launch and rake take the claw's cue, the throw the catcher pole's,
   the punch the shield slab's (`NewFoeSound`; no new audio tonight).

**Lab numbers** (seed 3, pistol, Rivet attacks only a kind that is open, 40 s; `build/n39/labs.txt`):

| kind | Rivet's answer | tells | hits taken | hp lost | kills |
|---|---|---|---|---|---|
| pouncer | ignores it | 9 | 9 | 54 (81 / min) | 2 |
| pouncer | walks across the locked line | 5 | 0 | 0 | 2 |
| pouncer | rolls across it | 8 | 0 | 0 | 3 |
| pouncer | holds the guard up | 9 | 0 | 0 | 0 |
| pouncer | parries (`--stance=on`) | 2 | 0 | 0 | 1 at 4.2 s |
| winch | ignores it | 9 hooks | 9 | 72 (108 / min), 4.0 s on the hook | 2 |
| winch | walks across the locked line | 7 hooks | 0 | 0 | 0 (it fires 2 shots per missed hook) |
| winch | rolls | 5 hooks | 0 | 0 | 0 |
| winch | holds the guard up | 10 hooks | 9 | 72 | 0 |
| winch | parries (`--stance=on`) | 7 hooks | 0 | 0 | 3 |

**The game's own bot** (average, greedy picks, 6 waves, flag off -> on; it does not know the new
tells, so it is the player who ignores them): seed 1 survives both (138 -> 130 hp lost); seed 2
dies in wave 6 -> dies in wave 3 (85 hp in the wave with the first winch and five riot cops);
seed 3 survives -> dies in wave 5. Three seeds: an indication, not a measurement.

**What I see in the takes** (`gtai-masters/n39/foes/`): the fold, the arc with the shadow left on
the ground, and the skid past read at 64 px/m; the parry take ends in the robot type death that
exists (parts, oil, a wreck). The winch's arm goes up and back, the cable sags while it flies and
goes taut on a catch. At 32 px/m in the mixed wave the two read as dark machines among the blue
cops but their poses are small; the pouncer's cream is duller in game than on the sheet.

## Cycle 3 (23:25 - 23:50): a third kind, the lobber

The two kinds were filmed, so the third went in. What was left over after them: standing behind
cover still answered everything. The lobber (catapult robot, 2 more generated sheets, both kept
first try; 6 of 16 images used tonight) swings a long sling arm back (0.9 s) and lobs a canister
over anything at where Rivet stood when the arm locked; it lands 1 s later and bursts with the
blast drawing that exists. It needs no line of sight, lobs twice as often at a Rivet who has
stood still for a second, and swats a rush away. A parry of the landing bats the canister back
onto the lobber (2 hp and the 1.6 s stagger).

Scenarios with the flag off, on the two-kind tree: 47 of 47 pass (no digest moved).

**Lab numbers, lobber** (seed 3, pistol, 40 s):

| Rivet's answer | lobs | hits taken | hp lost | kills |
|---|---|---|---|---|
| walks in and attacks only when it is open (never minds the canister) | 9 | 3 | 28.6 (43 / min) | 3 |
| stands still with the guard up | 11 | 10 | 100, dead at 37.9 s | 0 |
| walks off the landing spot | 10 | 0 | 0 | 3 |
| rolls | 9 | 0 | 0 | 1 |
| parries it back (`--stance=on`) | 8 | 0 | 0 | 4 |

The first row is the honest weak spot: a Rivet who is simply walking toward it is missed 6 times
in 9, because the canister goes where he stood at the lock. That is the design (it punishes
standing, not moving), but it means the lobber alone is the mildest of the three; it earns its
place beside the other two and the shooters, who make him want to stand behind something.

Found on the way: my lab pilot's sidestep flipped sides on the street's centre line and walked
back into the burst (6 hits in 10); it now walks straight off the landing spot. A production
row's `uses_cover` is overwritten from `cover_bias` (EnemyRoster line 122), so the lobber carries
`cover_bias` 0.05 to be offered an attack token without sight; its own brain never reads it.

## Cycle 4 (23:50 - ): films, the bot on the final build, the closing gate

Masters in `gtai-masters/n39/foes/` (10 clips, 7 stills, `frames.json`). Looked at contact sheets
of every clip before listing it. What they show: the parry clips are the best of the night (the
pouncer is thrown back off Rivet and dies in the robot type death; the lobber is blown up by its
own canister); in the mixed fight at 48 px/m all three read by silhouette (hook blades, cable
drum, sling arm). Not good: in game the three palettes pull together (the scene's print look
turns bone-cream, chocolate and mustard into neighbouring olive-greys); at 32 px/m the poses are
small.

**The game's own bot on the final build** (average, greedy picks, 6 waves; hp lost per wave, the
new kinds in that wave): 

| seed | flag off | flag on |
|---|---|---|
| 1 | 6 waves, 138 hp | 6 waves, 132 hp |
| 2 | dies in wave 6, 219 hp | dies in wave 3 (85 hp in the wave with the first winch and 5 riot cops) |
| 3 | 6 waves, 159 hp | 6 waves, 117 hp |

Three seeds. The bot does not read the new tells (BotArenaFoe lists the kinds whose wind-up it
rolls from), so it is the player who ignores them; even so it loses no more hp on two seeds of
three. The one death is the winch doing its job (reeled into five riot cops). Read: in a mixed
wave one new kind among a dozen cops changes little for a player who is already shooting
everything; the lab is where the questions show.

## Cycle 5 (00:00 - 00:15): the lock glint; a bot change tried and reverted

- **Lock glint (kept).** At the street's 32 px/m the fold and the arm are small. For the ticks a
  first attack's aim is locked a cream four-point star sits on the kind's head (on the body, never
  on the floor; the guns' muzzle glint is the precedent). Looked at it in the re-filmed
  `pouncer_dodge_punish.mp4`: it shows over the folded pouncer for the lock's 13 frames.
- **The dev range** listed every `enemies.json` kind, so three more dummies pushed the robot row
  out of the rig bubble (`test_range_dummies` failed: 13.7 m > 13). The new kinds now stand on the
  range only with `--new-foes`; flag off it keeps its 12 posts.
- **Teaching the game's bot the tells: tried, measured, reverted.** One line in `BotArenaFoe` made
  the new kinds' wind-ups "large" tells, which the bot rolls from or takes cover from as soon as
  it notices them. Same three seeds, flag on, before -> after: seed 1 132 -> 162 hp lost; seed 2
  dies in wave 3 both; seed 3 survives 6 waves (117 hp) -> dies in wave 5 (203 hp). Worse: it
  rolls while the aim is still following, so the roll is spent before the lock. The right bot
  answer waits for the lock (as the lab's scripted Rivet does); that is a bot change of its own,
  not a list entry. Reverted with `git checkout`.
- Closing gate on the three-kind tree: `run_unit.mjs --changed=main` 2262 passed, 2 failed, both
  mine and both fixed after it (they count the kinds of `enemies.json`); the 46 tests of the new
  kinds and those two pass on the final tree. `run_scenarios.mjs --changed=main` 49 of 49 pass
  with the flag off (no digest moved). Full lint: 22 of 22 checks pass (the commit hook's run).

## Cycle 6 (00:15 - 00:45): the lobber's lead, masters re-filmed on the final build

- **The lobber leads a walking Rivet** (`425f2b6d2`). The lab's Rivet who simply walked at it was
  missed 6 times in 9. The canister is now aimed 0.6 of the way ahead of his walk over its 1 s
  flight. Same lab, before -> after: 3 hits and 28.6 hp -> 6 hits and 57.5 hp in 40 s; leaving the
  spot, a roll and a parry still cost 0; the parry answer kills 4 -> 7 lobbers (they stand under
  their own canisters more often). One seed.
- Every master was filmed again on `425f2b6d2` (the glint and the lead are in all of them) and the
  stills cut from the new clips. Looked at the lobber sheet: arm back with the glint, the parry
  star on Rivet, the burst on the lobber with its damage number.
- `node tools/enemy/register.mjs --check`: exit 0, 0 issues, 17 waivers (unchanged); the three
  kinds stand at `in_pipeline`, 1 of 14 stages.

## Close (00:45)

- `node tools/tests/run_unit.mjs --changed=main` on the final tree: 2265 passed, 0 failed.
- `node tools/tests/run_scenarios.mjs --changed=main`, flag off: 49 of 49 (three-kind tree).
- Lint: 22 of 22 checks pass at the last code commit's hook.
- Smoke with the umbrella: gauntlet `--n39=on --stance=on --squad-reads=on` seed 4 and the mixed lab
  with the same flags: 0 script errors.
- Masters: 10 clips, 9 stills, `frames.json` (19 rows), 51 MB. No raw frames left under `build/n39`.
- Not done: the register's evidence stages; a bot that answers the tells; quest 1 placement.

## Cycle 7 (00:45 - 01:10): a freeze found by measuring a claim, and fixed

I had written that two pouncers beat a held guard without measuring it. The lab said the
opposite: a pair made 2 leaps in 40 s and then both stood still in their walk pose for the rest
of the run. Traced it (`--lab-trace`): phase 0, positions frozen, one of them 3.3 m from Rivet.

**Cause, verified in code.** My kinds tested every step with `GuardRouteMap.clear_line`, whose
boxes carry the route margin. `ArenaStage` pushes every body out of the real boxes each tick
(`arena_stage.gd:139`), which leaves a body at a prop's face, inside that margin: from there
every line is "blocked", `slide` returned the same spot, and the kind froze. The squad's own
members never test a line at all, which is why they never showed it. My earlier "keep out of
props" fix (cycle 2) treated the symptom with the wrong list of boxes.

**Fix.** `NewFoeBrain.blocked` asks the stage's own boxes (`arena.walls.blocks`), `slide` never
refuses a step outright, `keep_out` is the stage's own push. Leap, hook flight and reel use the
same test. Pair of pouncers, same lab, before -> after: held guard 2 leaps, 0 hp lost -> 36 leaps,
8 hits, 48 hp lost; ignored 12 leaps, 4 hits -> 14 leaps, 5 hits; sidestepped 22 leaps, 3 hits ->
18 leaps, 2 hits and 4 kills both.

**What this does to tonight's earlier numbers.** Any earlier run could have had a kind frozen at
a prop. The single-kind lab tables above are superseded by the rerun below; the bot's gauntlet
numbers were taken before the fix and are marked so in the report.

**Rerun on the fixed build** (`b2a61b2e7`; seed 3, pistol, 40 s; `build/n39/labs_final.txt`; the
tally's count of tells was doubled by its own phase test and is fixed too):

| kind | ignores | sidestep / leave | roll | holds guard | parries |
|---|---|---|---|---|---|
| pouncer | 9 leaps, 9 hits, 54 hp | 0 hp, 4 kills | 0 hp, 3 kills | 1 leap and 9 rakes, 0 hp, 0 kills | 0 hp, 7 kills |
| two pouncers | 14 leaps, 5 hits, 30 hp | 18 leaps, 2 hits, 12 hp, 4 kills | - | 36 leaps, 8 hits, 48 hp | - |
| winch | 9 hooks, 9 hits, 72 hp | 0 hp, 2 kills | 0 hp, 2 kills | 9 hooks, 9 hits, 72 hp | 0 hp, 3 kills |
| lobber | 9 lobs, 6 hits, 57.5 hp | 0 hp, 3 kills | 0 hp, 3 kills | 11 lobs, 11 hits, dead at 37.9 s | 0 hp, 7 kills |

The game's bot, 6 waves, flag off -> on at `b2a61b2e7`: seed 1 138 -> 100 hp; seed 2 dies in wave
6 -> dies in wave 3; seed 3 159 -> 203. No clear direction over three seeds.

## Close (01:10)

`run_unit.mjs --changed=main` after the fix (`b2a61b2e7`): 2265 passed, 0 failed. Masters were filmed one commit before the
fix; the contact sheets I looked at show no frozen kind. Not re-filmed after it.

# Round 2

## R2 cycle 1 (01:25 - 02:15): the kinds next to the other nine lanes

Ran and filmed the gauntlet and the mixed lab under `--n39=on --stance=on` (32 and 48 px/m).

**What holds.** The impact layer treats the kinds as the robots they are (`HitSpray.robot` asks
`machine`): a round on a pouncer throws the flare and the spark fan, the kill is the robot type
death with plating left on the ground. The souls' fear leaves them alone (`SoulDread.fears`
skips machines) and a soul answer after a perfect parry lands on a pouncer and kills it like any
foe (seen at 4.2 s in the parry take: Tonnage's stamp under Rivet, the pouncer in pieces). Rivet's
parry beat plays on their blows: they go through `FoeAttacks.strike_hit`, so `duel.parried` fires.

**What broke, verified in code, and the fix.**
1. *The squad's slots and my brains did fight over a body.* `SquadSlots.steerable` is true for
   every kind without a signature, so all three were given a bearing round Rivet that none of
   them walked to: a place on the circle taken from a cop. Now only the pouncer takes a slot and
   walks to it (`pit.tactics.strafe`); the winch and the lobber are left out (one hook line in
   `squad_slots.gd`).
2. *Under `--stance` a blow costs three times its row* (`stance.json blow_k` 3 for every
   parryable blow: the lab's rule that a blow he fails to read hurts). Round 1 measured without
   it. A pounce is 18 hp and the punch 24 of his 100. The game's bot, which reads none of the
   tells, died in the mixed lab in 12 s (haul punch 48, swat 21, pounce 18 of the 100) and in
   wave 3 of the gauntlet at seed 3 (with `--new-foes=off` it clears 5 waves for 116 hp). Not
   tuned tonight: the rows keep their ratio to the cast (claw 3.6, baton 2.4 before the factor);
   whether it is fair is item 3's question (a bot that answers late).
3. *Two blows could arrive on the same tick* (two pouncers on one token each). `NewFoePace`: no
   two first attacks are due inside 0.65 s of each other; a pouncer with a mate circles away
   from it and holds its leap until the two stand 1 rad apart (2.5 s at most).
4. The lab pilot watched only the nearest new kind; it now answers the blow that is due first.
   The tally says who hurt him (`by`: hp per weapon id).

**Lab, pair of pouncers, seed 3, `--n39=on --stance=on`, 40 s** (hits of leaps):

| answer | before the pace (0.45 s gap, pilot on the nearest) | now (0.65 s, pilot on the most urgent) |
|---|---|---|
| ignores | dead at 14 s (6 of 6) | not rerun |
| holds the guard up | dead at 30 s (6 of 14) | dead at 31 s (6 of 14) |
| sidesteps the lock | 6 of 13, 108 hp | 1 of 12, 18 hp, 5 kills |
| rolls | 5 of 12, 90 hp | 1 of 12, 18 hp, 5 kills |
| parries | 0 of 7, 6 kills | 0 of 7, 6 kills |

## R2 cycle 2 (02:00 - 02:15): the paint

The director's decision: brighten the cards. Measured the three bodies first: all warm (hue
15-60), saturation about 0.35, the winch's median value 0.28. `tools/art/new_foe_grade.py`
re-paints the warm body plates only (ink lines, steel and shapes untouched): **pouncer white,
winch yellow, lobber green**. Looked at the cells (the first green was neon and took the
canisters and the arm: narrowed to the saturated plates and toned down) and at a 32 px/m take
under `--n39=on` (`c2_paint_32`): each kind is told from the blue cops, from copper Rivet and
from the other two at a glance. The first take showed no change at all: a game run does not
re-import a changed png; `godot --headless --import` first. The unpainted round-1 cards are in
`gtai-masters/n39/foes/art/`.

## R2 cycle 3 (02:15 - 02:45): a place in the wave, and ground of their own

**Verified first.** `NewFoeWaves.mix` replaced the composer's last picks whatever they were, so a
winch could arrive in a wave of pistols only (nothing to be dragged into) and a lone pouncer was
one more body. Both brains took any ground: the winch strafed its ring, the lobber stopped
wherever it lost sight of Rivet.

**Built.**
- *Waves* (`new_foe_waves.gd`): pouncers come as a pair (wave 2); the winch (wave 3) takes a
  gunman's place, keeps the batons and turns gunmen into riot cops until the wave has 2 melee
  members; the lobber (wave 4) takes a melee member's place and keeps 3 shooters. From wave 6 two
  units come together in turn, from wave 9 all three, a second pair from wave 12, 6 bodies at
  most. A boss wave is left alone (round 1 put two kinds beside Torque in wave 5).
- *The winch's ground* (`NewFoeGround.behind_line`): behind the melee members still walking at
  Rivet, on their bearing, so the reel drags him into the batons. Alone it holds its ring as
  before. It is slow (1.8 m/s): it keeps a place behind a line it arrived with, it does not
  race round the street to one.
- *The lobber's den* (`NewFoeGround.den_box`): the nearest prop that hides it from Rivet inside
  its range; it shuffles round the prop as he moves and lobs over it. Cover is no answer to it
  and a gun is no answer to it: he has to walk round. No prop in range: its ring as before.
- *Pace* (cycle 1) is what keeps the three fair together.

Tests: `test_new_foe_ground` (4), `test_new_foe_seams` (5), the wave tests in `test_new_foes`
(pairs, a line for every winch, gunmen for every lobber on 3 seeds x 13 waves, boss rosters
untouched). 55 tests of the new kinds pass.

First look at the result (seed 3, the game's bot, `--n39=on --stance=on`): it clears waves 1-4
(before: dead in wave 3) for 104 hp, 36 of it two pounces. One seed: the 20-seed batch is next.

## R2 cycle 4 (02:45 - ): a bot that answers late, like a person

Round 1's one-line attempt made the game's bot roll on the wind-up, before the lock, and play
worse. `FoeReaderPilot` wraps the game's bot instead: it plays as that bot plays and lays an
answer over its input only when a cue a player can see has shown (`FoeReaderCue`: the lock of a
leap or a hook, a canister leaving the scoop, a close blow's wind-up, the hook biting). It reacts
10-20 ticks after the cue (0.17-0.33 s), misses 15 % of cues outright, steps off the line
keeping the side it was already moving to, rolls when the blow is under 9 ticks away, walks off
a landing spot, rolls out of a reel. `reader-parry` raises the guard about 4 ticks before the
blow, 5 early or late (so some are plain blocks and some land). The brains now refine `lands_at`
at the launch (the leap's and the hook's real length), so the parry bot times the blow a player
sees, not the one booked at the wind-up.
`tools/film/foe_lab_batch.mjs` runs the waves on many seeds (off | ignore | reader | parry),
one run at a time, resumable.

**First nine runs of the batch (seeds 1-3) named the worst thing.** The winch's wave killed the
bot on seeds 2 and 3, with and without the reader: 85-94 hp of the 100 went to `haul_punch` with
0-1 hooks thrown. It was the rush punch, not the reel: under `--stance` the bot walks up to an
8 hp robot to hit it and the punch costs 8 x 3 = 24 a time. The pouncer's rake and the lobber's
swat cost 3.6; the winch's close answer was the outlier (round 1 set one figure for both of its
punches). Now the rush punch is `punch_damage` 3.6 and pushes him 1.6 m off, the punch after a
reel keeps the full 8. The batch was stopped and restarted on that build; the nine old rows are
kept as `build/n39/r2/batch_before_punch.jsonl`.

Reader, mixed lab, seed 3, 40 s, `--n39=on --stance=on` (before the punch change): the game's
bot dead at 10.2 s; the reader alive with 4 kills (19 cues seen, 13 answered, 4 missed); the
parry reader alive with 7 kills (27 seen, 18 answered).

Kills pay the kinds' own tier under the flag (`NewFoeWaves.score`: pouncer 2, winch 3, lobber 3;
they paid as tier 1 because the composer's tier map does not hold them).

Outline check of the three cards at 32 px/m (flat black, feet aligned; the share of the union
only one outline covers): standing 0.49-0.70 between any two kinds, in the first tell 0.54-0.72;
a kind's own tell changes 1565-1804 px against its standing cell. My own measure, not the
register's judges.

**Second partial batch (21 runs, seeds 1-7, after the punch's cost) named the next thing.** Still
3 of 7 dead in the winch's wave: seed 2, nine rush punches in a row and not one hook. Verified in
the brain: the close answer wound up on the tick Rivet came into reach and again on the tick its
recovery ended (no beat, no cooldown): a 1.3 s loop, where the robot thug waits 0.6 s and then
tells for 0.8. `NewFoePace.close_ready` / `faces`: the three kinds' close answers now wait the
kind's own reaction beat, planted and facing him, and the beat starts over after every attack
(tell 0.5, blow, recovery 0.8, beat 0.6). First try of it broke six tests, rightly: during the
beat the kind walked off to its ring and never answered at all; it has to stand. The 21 rows are
kept as `build/n39/r2/batch_before_close_beat.jsonl`; the batch runs again on this build.

## R2 cycle 5 (03:00 - 03:35): the batch says the leap is not answerable by a late person; fixed

First full batch (20 seeds, waves 1-6, `--n39=on --stance=on`, the game's average bot;
`build/n39/r2/batch_final_lock022.jsonl`):

| config | survived | died in wave | hp lost median | hp to the new kinds (mean) |
|---|---|---|---|---|
| off (`--new-foes=off`) | 10 of 20 | w3 1, w4 1, w5 8 | 136 | 0 |
| ignore (the game's bot) | 12 | w3 2, w4 1, w5 4, w6 1 | 177 | 68 |
| reader (answers late) | 13 | w3 3, w5 3, w6 1 | 163 | 45 |

Two things in it. (1) The kinds make a run cost about 40 hp more over six waves and do not make
it deadlier: more runs survive with them on (the boss wave kills fewer; my guess, not measured,
is the purse: their kills pay tier 2 and 3 now). (2) Answering barely helped against the
pouncer: 28.8 hp a run against 31.5 for ignoring it, while the haul punch halved (21.7 -> 11.7).

Traced one seed tick by tick (a temporary log in the reader, removed). Two causes: his walk
takes about 10 ticks to turn and 13 more to clear the line, and the lock gave 13 before the
leap; and the reader's panic roll never fired, because the leap's arrival tick was booked at the
wind-up and went stale when he closed in (it said 29 ticks, the blow came in 7). Fixed both
sides: the lock is 0.34 s, the brain keeps `lands_at` true through the crouch, the reader rolls
when under 20 ticks are left. Pair against the reader, 4 seeds, hits of cues: 20 of 37 ->
12 of 32 (lock alone) -> 6 of 36; the 4 cues it missed outright are most of what still lands.
The batch runs again with these (ignore, reader, and the parry reader).

Where they stood over the 40 flag-on runs of that batch: the winch behind its melee line on 65 %
of the ticks it had one; the lobber out of Rivet's sight on 36 % of its ticks (it walks to its
prop at 1.6 m/s and the street does not always have one in range).

## R2 cycle 6 (03:35 - 03:55): the mixed waves on 20 seeds, final build

`node tools/film/foe_lab_batch.mjs --out=build/n39/r2/batch_d.jsonl --seeds=1-20 --waves=6
--configs=off,ignore,reader,parry` (waves 1-6, `--n39=on --stance=on --bot=average`, greedy
picks; 80 runs, 0 script errors; rows kept in `gtai-masters/n39/foes/r2_waves_20_seeds.jsonl`):

| config | survived | died in wave | hp lost median (mean) | hp to the new kinds (mean) | cues seen / answered / missed |
|---|---|---|---|---|---|
| off (`--new-foes=off`) | 10 of 20 | w3 1, w4 1, w5 8 | 136 (144) | 0 | - |
| ignore (the game's bot) | 10 | w3 5, w5 3, w6 2 | 149 (172) | 52 | - |
| reader (answers late) | 16 | w2 1, w3 3 | 128 (138) | 29 | 333 / 270 / 40 |
| parry reader | 9 | w3 4, w4 1, w5 4, w6 2 | 151 (163) | 26 | 277 / 206 / 43 |

Per seed: the reader loses less hp to the new kinds than the ignoring bot on 16 seeds of 20
(median 28 hp less) and less hp in all on 14 of 20. Flag on against off for the bot that ignores
them: more hp lost on 12 seeds of 20 (median +27), the same 10 survivors, but the deaths move
from the boss wave to wave 3. By weapon (hp a run, ignore -> reader): pounce 20.7 -> 12.6, the
haul punch 22.0 -> 6.1, the canister 7.4 -> 3.5; the hook itself costs no hp.

**What it says.** There is a direction now: answering the tells pays (16 survivors against 10),
which the three-seed runs of round 1 could not show. The winch's wave is the dangerous one for
a player who ignores it: 5 of 20 die in wave 3 (1 of 20 with the kinds off), and in those runs
the hp went to the batons he was dragged into (50-94) and to rush punches, not to the hook. The
parry reader takes as little from the kinds as the dodge reader but survives no better than the
bot: its guard is up for 6-11 ticks around every cue with the wave's rounds still coming, and
nine of its deaths are in waves where the kinds played no part. I did not chase that further.
The winch stood behind its melee line on 69 % of the ticks it had one; the lobber was out of
Rivet's sight on 35 % of its ticks.

## Design note for a fourth kind (written 03:55, built only after items 1-4 are filmed)

**The question still missing.** The three kinds ask "are you watching me", "where are you
standing", "are you standing still". All three are answered by a roll: it passes through the
leap, lets the hook through, clears the canister's landing. With the late reader the roll is in
fact the answer a person falls back on (it fires whenever a blow is under a third of a second
away). Nothing in the street makes the roll a decision.

**Weighed.** (a) A guard for another kind (a robot that stands in front of the lobber and takes
his rounds): the shield robot already stands in front of the guns, and it asks nothing of the
player's hands. (b) A long sweep that outlasts the roll's 13 safe ticks: a floor-time trick, and
it teaches "roll later", not "do not roll". (c) A trap that follows a roll and bites as it ends.

**Chosen: the snapper** (c). A tall stilt-legged robot whose head is a bear-trap jaw on a crane
neck; matte black with bone-white teeth (the dark one beside white, yellow and green). It
stands close (4.5 m) with the jaw held open: armed, and the open jaw is the standing tell.
- Its strike is told (the neck coils back for 0.75 s, the aim locked for the last 0.3 s): step
  off the line or parry it. A raised guard is strained, not held.
- While armed it watches. A roll begun inside 5.5 m of it, for any reason, is followed by the
  jaw and bitten on the first tick the roll's safe frames end; a roll through its own strike
  turns the strike into that. So its strike is the bait and the reflex roll is the one wrong
  answer; beside pouncers it turns "roll the leap" into "step off the leap or parry it".
- A bite costs what a rake costs and holds him where he stands for 0.7 s (a hit on the snapper
  or a roll lets go): the price is being pinned among the others.
- After every snap, hit or miss, the jaw hangs shut while it cranks its spring (1.4 s): disarmed
  and planted. That is when rolling is free and when to kill it (5 hp, no close answer of its
  own: walk up to it, do not roll up to it).
The neck's reach is drawn as struts by code, like the winch's cable; the body and its eight
poses are a generated card (2 sheets; a third replaced the attack sheet, whose front and back
bands had turned the figure sideways). Rejected: a floor marker for its watch range (the body
tells: jaw open or shut), more damage for the bite.

## R2 cycle 7 (03:55 - 04:25): the takes, and two things they showed

Twelve takes filmed on `1cbeef17c` (all `--n39=on --stance=on`, seed 3), looked at as contact
sheets: the pair (two white pouncers from two sides, the fold with the glint, robot deaths with
sparks and plating), the winch with its line (yellow, unmistakable at 32 px/m; Rivet reeled into
two riot cops, 98 hp gone in 12 s when he ignores it), wave 3 off | on at one seed (the winch is
the one yellow body in a dozen blue ones).

1. **The lobber's den did not exist in the game.** The den take showed it standing in the open:
   hidden on 0 of 788 ticks. Verified: the gauntlet's `pit.cover` is empty (the street's props
   live in the route map), and my unit test had filled `pit.cover` by hand, so it tested my
   assumption and not the game. (The 35 % "out of sight" of the batch was props getting in the
   way by chance.) `NewFoeGround.props` now reads the route map's raw faces near the lobber, a
   prop's size only, and hands the read back to the squad's cover-search count; the test builds
   its box into the map. Measured after it: out of sight on 36 %, 0.4 % and 10 % of its ticks in
   three lab runs, 16 % in its wave at seed 1. It takes a prop when Rivet is busy elsewhere and
   cannot when he hunts it (the spot swings round the prop faster than 1.6 m/s can follow).
   Kept, as a small thing: it is not the lobber's main trait.
2. **The reader ate close blows** (7 of 10 swats in one run): stepping out of a 0.45 s tell at
   arm's length is not what a person does. It now gets its guard up for a close blow (a block,
   sometimes a parry): 1 of 4 swats landed in the same lab.
Both change what the 20-seed batch measured for the flag-on rows; it is rerun at the end.

## R2 cycle 8 (04:20 - 04:40): the register's stages, as far as they go

**Tell stills: pass for all three kinds** (2 of 14 stages each now). `node tools/dev/run.mjs
foe_tell_stills --windowed --out=<abs dir>` runs the n33 tell studio on the six attacks. Three
things stood between the studio and the kinds, none of them in the kinds: the studio reads a
cell only off the cast's view sheets (a plate subclass reads their card), a parked wave held
the squad's attack tokens (each kind stands alone), and the studio holds a melee kind's first
swing by a cooldown that the cast's swing counts down and my brains never read, so no token was
ever offered (counted down in the studio subclass). First run: every first attack "forced", 0 px.
Now, mid-tell against idle at 32 px/m (the bar is 300 px and a different cell): winch hook
3678, punch 4196; pouncer leap 1946, rake 2046; lobber lob 2460, swat 2976. The six rows are
merged into the stage's evidence file; the plates are `evidence/n39/foes/tells/`.

**React matrix: not passed, and why.** `react_matrix.mjs --kinds=winch,pouncer` captured the claw
and the chainsaw (the strips are in `evidence/n39/foes/matrix/`: the claw's hit flashes and the
winch recoils, its death is the robot cut in two; the chainsaw takes the pouncer apart) and
stopped at the electro baton: no kill after its one press on the winch. Most likely the winch's
rush punch reaches Rivet first and shoves him out of reach (the two that worked made contact at
ticks 55-60, the punch lands at 66); not verified further. The stage needs all 14 weapons, so
hit_react, react_matrix and deaths_by_type stay failed with that note.

**The rest, stated in the rows' notes rather than waived:** behaviour (their movement is their
own brain, not a FoeSigRow; the winch stood behind its line on 69 % of the ticks it had one),
sheets and facings (one card, one pitch), fatality (the robot type deaths), audio (cues of their
own now, but the judge reads round cues), feet (own measure: soles planted, the winch's walk
jump 7.2 px; the lobber's up-right walk 22 px, over the bar), silhouette and dots (need fresh
judges; a builder spawns none), ttk band (no type rows, left alone on purpose).
`register.mjs --check`: 0 issues, 17 waivers (unchanged).

# Round 3 (Opus, finish)

## R3 step 1 (13:05): the cut-off session's tree was the snapper, finished

The tree held 34 uncommitted files: not a refactor and not the paint, but item 5, the fourth
kind of the 03:55 design note, built almost to the end (round 2's items 1-3 were filmed by then,
so it was allowed). Read the diff against the note: brain (`snapper_brain.gd`: stalk with the
jaw armed, a told strike, a catch that follows a roll begun inside `watch_m`, a hold, a
re-cock), the clamp on lazy tongs drawn by code (`snapper_neck.gd`), its card (2 generated
sheets kept + 1 rejected, provenance line present, sha matches), rows in `enemies.json` (archetype
and the `snap` / `snap_catch` weapons), `enemy_register.json`, `stance.json`, `new_foes.json`
(+ schema), `audio_cues.json` (two cues on existing sounds), `gauntlet.json` roster_exclude,
the waves (met in wave 6 beside a pair; from wave 7 units in turn of four), the lab
(`--lab=snapper|snapper_pair`, `--answer=reader-reflex`: a reader who rolls near an armed
snapper as near anything else; the default reader is wary), two test files (15 tests) and the
kind counts in three tests. Nothing was missing in the hooks the last words named (NewFoes,
card, sound, waves, lab, tally, reader are all in the diff). Finished rather than reverted:
- the batch tool knows the snapper (`reflex` config, `snap` / `snap_catch` counted as the new
  kinds' blows) and its test says so;
- two `.uid` files the import had not made (`godot --import`);
- `run_unit --changed` (it ran the full suite, launch_args is in the diff to main): 7049 passed,
  0 failed, 2 skipped; the 15 snapper tests among them.
- lint: 20 of 22 at first; `debt-ratchet` was the lab folder's growth (817 lines; accepted with
  a reason), `tool-tests` is `tools/lib/snapshot.test.mjs` (tooling lane), red only under the
  governor env (`GTAI_SNAPSHOT_KEEP_MIN=15` leaks into its expectation; 8 of 8 pass without it).
Committed as the snapper's landing; filming and the batch next.

## R3 step 2: the snapper's strike could not be stepped by a late person; fixed

First look (snapper_pair lab: one snapper and a pair of pouncers, seed 3, `--n39=on --stance=on`):
the wary reader (who never rolls by an armed jaw) was hit by 3 of 3 told strikes, and did no
better than the reflex one. A tick trace (temporary log, removed) named it: the game's bot walks
*into* the coiled snapper during its 0.75 s tell (5.5 m -> 1.0 m), so at release the jaw starts
on top of him; and the arrival tick booked at the coil's start stayed stale (the reader was told
27 ticks left when 1 was). Also, lock 0.3 s + a 22 m/s jaw gave 28 ticks from lock to contact,
where the pouncer gives about 44 and a late person needs 33-43 to turn and clear a line.
Fixed, as the pouncer was in round 2:
- `new_foes.json` snapper: `lock_s` 0.3 -> 0.4, `jaw_mps` 22 -> 15 (lock to contact at 4.5 m:
  28 -> 39 ticks; the clamp's flight is also easier to see). Timings, not damage.
- the brain keeps `lands_at` true through the coil (he may walk in), like the pouncer's crouch.
- the reader sees the coil itself (`FoeReaderCue.COIL`, before the lock) and, after his
  reaction, stops walking toward that snapper until its strike has come; at the lock he steps
  off the line as before. Both readers do this; only the roll differs. (Coil cues now count in
  the reader's seen / answered / missed.)
Test: `test_a_rivet_who_walks_into_the_coil_is_told_the_blow_is_nearer` (arrival follows him in,
the cue before the lock is COIL). 21 snapper / new-foe tests and 9 reader-cue / seam tests pass.

snapper_pair lab, 40 s, `--n39=on --stance=on`, hp lost (of it, the snapper's: strike + catch):

| seed | game's bot | wary reader | reflex reader | parry reader |
|---|---|---|---|---|
| 3 | 144 (43 + 0) | 54 (0) | 54 (0) | 86 (22 + 11) |
| 1 | - | 29 (11 + 0) | 40 (0 + 22) | - |
| 2 | - | 58 (11 + 11) | 90 (11 + 43) | - |
| 4 | - | 83 (11 + 0) | 65 (0 + 11) | - |
| 5 | - | 65 (11 + 0) | 65 (11 + 0) | - |

Five seeds: the snapper takes 54 hp from the wary reader and 97 from the reflex one (catches 1 vs
8); in all 288 against 313. The roll it taxes is the pouncer's answer: on seed 4 the wary reader
lost more to leaps it would not roll (72 vs 54) than the reflex one lost to the jaw. That is the
designed tension (step or parry the leap beside it), and a late person does not always win it.

## R3 step 3: filmed; the register's matrix and the snapper's tells

**Takes** (`gtai-masters/n39/foes/`): `r3_snapper_reader.mp4` and `r3_snapper_reflex.mp4` (the
snapper_pair lab, seed 1, 48 px/m, `--n39=on --stance=on`; wary: 1 strike of 4 lands, 29 hp;
reflex: 2 catches, 22 hp), `r3_wave6_snapper_n39_on.mp4` (the gauntlet's wave 6 at 32 px/m,
seed 1, the reader). Looked at as frames: the dark snapper with its white jaw reads apart from
the white pouncers and the blue cops at 48 and 32 px/m; the coil (neck back, jaw up, the cream
lock glint) and the clamp on its lazy tongs shooting past a Rivet who stepped off are clear at
normal speed (`r3_still_snapper_coil_and_clamp.png`). Wave 6 is a crowd in a plaza under the
souls' answers and lasts 12 s: the snapper is in it and visible, its question is not the
story of that wave (the lab is where it shows). The thin red ring that closes on it during its
tell is the `--stance` lab's parry-timing ring (StanceMarks), on every parryable attacker, the
same in round 2's takes: not a clash.

**React matrix (item 4).** Round 2's note guessed the winch's punch shoved Rivet out of reach.
Wrong: the matrix holds the whole squad still (`MatrixInput.StandSquad` replaces its step). The
cause is the electro baton: on a `machine` kind its first contact only overloads (primes, 0
damage), and the matrix primes first only for `shield_robot` and `sentry_turret`. My kinds are
machines. One hook line in `project/dev/fight_n33/matrix/matrix_take.gd` adds them
(`NewFoes.is_kind`). `react_matrix.mjs --kinds=winch,pouncer,lobber,snapper
--game-flags=--new-foes=on --ppm=64` now captures 56 of 56 cells (14 weapons x 4 kinds, hit and
death strips; `evidence/n39/foes/matrix/`, 62 MB, LFS). By eye on the sheet every hit flashes and
moves the body and every death is its weapon's robot type death. The stages still fail on their
own terms: every cell wants a 0-3 score by a fresh judge, and I do not score my own kinds. The
register's notes say so (react_matrix, hit_react, deaths_by_type for all four).

**Tells (snapper).** `foe_tell_stills` now runs the snapper's strike too (`snapper_snap`, 4.5 m):
mid-tell 1818 px changed against the standing cell at 32 px/m (bar 300); idle (jaw open), coil
(neck back, jaw up) and strike (tongs out) are three drawings. The row is merged into
`evidence/n36/tells/tells.json`; `register.mjs --sync`: the snapper's `tells` passes (2 of 14,
like the other three). `register.mjs --check`: 0 issues, 17 waivers (unchanged).

## R3 step 4: the mixed waves on 20 seeds, final build (item 3's rerun)

`node tools/film/foe_lab_batch.mjs --out=build/n39/r3/batch_r3.jsonl --seeds=1-20 --waves=6
--configs=off,ignore,reader,reflex,parry` (waves 1-6, `--n39=on --stance=on --bot=average`;
100 runs, 0 script errors; rows in `gtai-masters/n39/foes/r3_waves_20_seeds.jsonl`). The `off`
rows were first checked against round 2's on two seeds: identical, as they must be.

| config | survived | died in wave | hp lost median (mean) | hp to the new kinds (mean) | cues seen / answered / missed |
|---|---|---|---|---|---|
| off (`--new-foes=off`) | 10 of 20 | w3 1, w4 1, w5 8 | 136 (144) | 0 | - |
| ignore (the game's bot) | 6 | w3 5, w5 4, w6 5 | 178 (179) | 70 | - |
| reader (answers late, wary of the jaw) | 10 | w3 4, w5 4, w6 2 | 152 (156) | 35 | 326 / 264 / 50 |
| reflex (the reader, rolls by the jaw) | 8 | w3 4, w5 4, w6 4 | 154 (161) | 38 | 314 / 252 / 46 |
| parry reader | 6 | w3 4, w5 5, w6 5 | 171 (173) | 44 | 307 / 240 / 43 |

Per seed: the reader loses less to the new kinds than the ignoring bot on 16 of 20 seeds
(median 29 hp less) and less in all on 14 of 20. Flag on against off for the ignoring bot: more
hp lost on 14 of 20 (median +39), 6 survivors against 10. By weapon (ignore -> reader, hp a run):
pounce 38.5 -> 24.3, haul punch 15.1 -> 0.5, canister 4.1 -> 1.0, the snapper's strike 6.0 ->
4.9 and its catch 4.3 -> 1.9; the reflex reader's catch is 8.4 (the snapper takes 10.6 a run from
him against 6.8 from the wary one) and 4 of them die in wave 6 against 2.

**What it says.** A late person who answers the tells ends six waves as often as with the kinds
off (10 of 20), for about 16 hp more; one who ignores them dies more (6 of 20) and earlier (wave 3
is the winch's, wave 6 the snapper's beside a pair). The snapper's question shows, modestly: the
reflex reader takes 1.6 times its toll and dies twice as often in its wave. The parry reader again
does no better than the bot overall (its guard is up with the wave's rounds still coming).

**Against round 2's batch** (16 reader survivors, 10 ignoring): round 2's numbers predate its
own last cycle (the lobber's den on real props, the reader's guard against close blows). A
reader run over waves 1-5 only (`batch_r3_w5.jsonl`: 12 of 20 survive; dead in w3 x4, w5 x4;
pounce 13.5 a run against round 2's 12.6) puts the drop before the snapper's wave: the extra deaths
are in the winch's wave and the boss wave, with only 16 hp a run to the kinds, so most likely the
reader's held guard (no fire while it is up) costs it time against the cops. Not chased: it is
the bot's model of a person, not the game; noted in the report. The doubled pounce share of the
six-wave run is wave 6's new pair.

## R3 close

Round-2 list: 1 done (round 2); 2 done (round 2); 3 done (round 2's bot, round 3's rerun on
the final build); 4 as far as it goes honestly (tells pass for all four kinds; the matrix is
captured for all four on all 14 weapons but unscored, since it needs a fresh judge; the other
stages are named in the register's notes); 5 done (the snapper, finished, tuned to be steppable,
filmed). Gate: lint 22 of 22 (commit hook), unit `--changed=main` 7050 / 0 / 2 skipped, scenarios
`--changed=main` 63 passed, register 0 issues. REPORT.md rewritten for the whole night;
`frames.json` rewritten best first.

# Round 4 (verdict)

Approved: keep the snapper's rule (first met in wave 6); keep all four until the owner has played.
Round 4 list: (1) the late reader's drop (16 -> 12 of 20 past wave 5): bot or game; (2) a tell and a
strike sound of each kind's own, and the snapper's armed-jaw cue; (3) the register for the winch and
the snapper as far as it goes honestly; (4) a reward tier for their kills if it is a data row;
(5) the reader on the shared `BotHand` if cheap. Play line: `--n39=on --stance=on --warm-kills=on`.

## R4 step 1 (18:10 - ): the reader's drop, measured again on today's tree

The same reader, unchanged, over waves 1-5 on 20 seeds (`--n39=on --stance=on --warm-kills=on
--bot=average`, `build/n39/r4/w5_reader_now.jsonl`): **17 of 20** past wave 5 (dead w3, w4, w5 one
each), hp lost median 124 (mean 127), 16 hp a run to the new kinds. Round 3 measured 12 with the
same bot code (dead w3 x4, w5 x4; mean 125), round 2 16. Per seed: seed 1 the same run, the other
19 differ: the game under the reader changed between round 3 and today (the other lanes' round 3
is merged into int-n39), not the reader. Mean hp lost hardly moved (125 -> 127); what moved is how
many runs cross Rivet's health in the boss wave, a threshold on 20 seeds that swings 12 to 17 on a
shift of a few hp. By weapon (round 3 -> today, hp a run): rocket 18.7 -> 12.8, rifle 8.5 -> 13.6,
pistol 20.2 -> 24.1, haul punch 0.5 -> 4.0, pounce 13.5 -> 10.8; stomp and the war cannon alike.
So the round-3 drop was not the guard's alone; to know what the guard costs, an A/B on today's
tree: the reader against the same reader backing off a close blow while still firing (round 2's
answer, lab answer `reader-backoff`, batch config `backoff`), with two new counters on the reader:
`guard_ticks` (ticks his guard was up) and `fire_held` (of those, ticks the bot wanted to fire).

**The A/B** (`build/n39/r4/w5_ab.jsonl`, waves 1-5, 20 seeds, today's tree, play line flags). The
reader re-run repeats the first batch exactly on all 20 seeds (deterministic).

| reader | past wave 5 | died | hp lost median (mean) | close-blow hp a run | guard up, ticks a run (max) | ticks a shot was held back, all 20 runs |
|---|---|---|---|---|---|---|
| guards a close blow (as shipped) | 17 of 20 | w3, w4, w5 | 124 (127) | 4.0 | 24.7 (82) | 17 |
| backs off firing (round 2's answer) | 16 of 20 | w3 x2, w5 x2 | 143 (129) | 8.8 | 0 | 0 |

Per seed the backoff reader loses more on 7, less on 7, the same on 6 (median 0). **It is neither
the bot's guard nor the game's guard rule**: the guard is up 0.4 s a run on average, and in all 20
runs the game's bot wanted to fire on 17 of those ticks (it is usually swinging or closing at arm's
length then, not shooting). The guard halves what the close blows cost (8.8 -> 4.0 hp a run), so a
block of a rake, a punch or a swat pays a little, as a defence should. Round 3's 12 of 20 was the
game as it stood at round 3 (the other lanes' round-3 work has moved the street since: same mean
hp lost, fewer runs over the line) plus a threshold on 20 seeds; not the reader. Nothing to fix in
the bot; the guard stays. `reader-backoff` / `backoff` stay as the A/B arm. A real player cannot
fire while guarding either; this measured that it costs him next to nothing against these kinds.

## R4 step 2: their own sounds (item 2), the kill tier (item 4), the register's audio (item 3), BotHand (item 5)

- **Sounds.** Every cue of theirs was another kind's sample (the warden's hinge for the leap, the
  thug's tines for the rake, the shield's sheet metal for the lob, the baton for the swat, the
  riot cop's baton draw for the snap). Now each kind has a tell cue the tick its first attack starts
  winding and strikes of its own (decisions.md); `NewFoeTells` (render side, a hook line in
  StageAudio) plays the tells and the snapper's armed-jaw tick (every 0.4 s while its jaw is set and
  Rivet is inside 6 m; silent while it re-cocks). `test_new_foe_tells` holds: one tell per kind,
  once a wind-up, none for a close blow, the tick only while armed and in its watch, no sample of
  another kind, and no cue of theirs within 0.15 pitch of any other cue on its sample. No sound was
  heard here (no speakers on a builder): the takes in step 3 carry the audio for the owner.
- **Kill tier.** Already paid since round 2 (pouncer tier 2, the others 3: 2 / 4 / 4 / 4 scrap); the
  tiers were a copy in code. `NewFoeWaves.kill_tiers()` reads enemies.json's `tier` now. No pay
  changed; the existing test checks the tiers against enemies.json.
- **Register audio.** The stage looked only for a hostile branch in `StageAudio.shot_cue` (their
  blows are not Shots). It now also reads `NewFoeSound.WEAPON_CUES`, the map the game plays from.
  All four pass audio: 3 of 14 stages. `register.mjs --check`: 0 issues, 17 waivers.
- **BotHand.** The reader asks `BotHand.named(<its --bot profile>)`: `sees` on first sight of a cue,
  `reacts` before he answers, `presses` before a roll or a guard (a fumble is counted), `feel` once
  a tick. Its own REACT_MIN/MAX (10-20 ticks) and MISS (0.15) are gone; under `--bot=average` he is
  now 16-26 ticks late, notices 70 % and fumbles 8 % (the shared average person), so he is a slower
  reader than rounds 2-3's. `missed` now counts every cue seen and never answered (unnoticed, or
  over before he reacted). The snapper / lobber queries moved into `FoeReaderCue` to keep the pilot
  at 200 lines. `test_new_foe_reader_hand`: the row follows the profile (unknown = average), the
  perfect hand answers on sight and once, the average one in its window or not at all (~70 %), a
  novice fumbles about 20 %.
- Gate: 43 tests of the touched files pass; lint 22 of 23 (`tool-tests`: `tools/lib/godot.test.mjs`'s
  tree-kill timing test failed under a machine at 84-100 % CPU and passes 19 of 19 alone: not this
  lane). Debt: the lab folder 834 -> 868 lines, accepted with a reason.

## R4 step 3: the takes with their sound

`foe_lab_take.mjs --audio` (engine movie with the Dummy driver, the mp4 cut from it with its sound),
and the lab's tally line now says which of the kinds' cues played (`cues`, from the take's
StageAudio). Both takes under the play line, 48 px/m, audio normalised to -1 dB peak:
- `r4_three_kinds_sound.mp4` (`--lab=mixed --answer=reader --seed=3`, 24 s): cues played
  foe_pounce_tell 2, foe_pounce 2 (+ twang 2), foe_winch_tell 2, foe_winch_throw 2 (+ cable 2),
  foe_winch_punch 2 (+ piston 2), foe_lob_tell 3, foe_lob 3.
- `r4_snapper_pair_sound.mp4` (`--lab=snapper_pair --answer=reader-reflex --seed=2`, 20 s):
  foe_snap_tell 3, foe_snap 3 (+ clap 3), foe_snap_armed 5, foe_pounce_tell 4, foe_pounce 4.
Looked at as frames and a waveform: the pictures are the labs as before; the sound track has
clear transients at the strikes and a lower bed under the tells. I cannot listen on this machine,
so whether each reads as its kind is the owner's ear; the counts prove they fire.

## R4 step 4: "the foe lab spawns no enemies on int-n39" (coordinator, from the impact lane)

Merged int-n39 (`bff70e2ff`/`9e5381050`: impact, bossart, ghosts with the street cars under the
umbrella, rivet round 4) into the branch and ran the lab: with `--n39=on --bot=average` every lab
spawns and fights (pouncer: 3 kills; mixed: winch, lobber and pouncer tells; snapper_pair: 5 kills;
wave 3). Not another lane's change. The lab itself had **two silent traps**, both mine:
1. without `--new-foes=on` or `--n39=on` the kinds are off: a named lab fights nothing, prints a
   tally of zeros (`seconds: 0`) and exits 0;
2. without `--bot=<profile>` the gauntlet's run profile is `human`: headless, it waits for a
   person, no wave starts, and again a tally of zeros.
Fixed in `foe_lab.gd`: a named lab refuses to run with its kinds off (exit 2, "invalid argument
--lab=pouncer needs --new-foes=on or --n39=on"), and `--bot` defaults to `average`. Checked: no flag
-> exit 2 with that line; `--new-foes=on` alone (no `--bot`) -> the pouncers fight (12 hp of pounces
in 10 s). `--lab=wave` with the kinds off stays valid (the batch's `off` config).

## R4 close

Final batch on the BotHand reader (six waves, 20 seeds, `r4_waves_20_seeds.jsonl`): off 14,
ignore 9, reader 14, reflex 12 survive. The reader gives the kinds 50 hp a run against the ignoring
bot's 80 (lower on 14 of 20). The snapper takes 17.1 a run from the reflex reader against 10.8, and
wave-6 deaths are 4 against 2. Gate: lint 23/23; unit `--changed=int-n39` 7409 / 0 / 2 skipped;
scenarios `--changed=int-n39` 45 passed; register 0 issues. REPORT.md has a `## Round 4` section,
and frames.json has the round-4 takes on top.
