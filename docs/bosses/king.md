# King: Act 1 boss (moveset)

Lane n7-king, 2026-11-05. Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_king.jpg`
(r5 k3, Codex 0.166). Owner: "follow original king's approach to cover the character and his gang in
luxury and wealth. Keep name King". Numbers live in `project/data/tables/bosses.json` (`bosses.king`);
this page is the design they implement. Framework: `project/features/bosses/` (shared with servo).

## Who he is, at game zoom
REG-1, the original press king: a squat hydraulic press-operator robot, about 1.6x Rivet's bulk, two
piston arms ending in flat press plates (gold-leafed), a dented tin crown under a heavy jewelled one,
a vermilion fur-lined cape (vermilion is allowed here by verdict: the King's cape), a shoulder
megaphone, gold chains. He rides a gilded black stretch car with a throne on its back and a gold hood
cannon; his gang (grey bodyguard bots in gold chains and black visor shades) push it and ride on it.

**The top-down read (the sheet's 90-degree panel is the brief):** a long black slab with a gold rim,
a gold cannon barrel forward, the throne mid-car with a vermilion fan (the cape) and a white fur
edge, a gold crown disc; four grey heads at the corners. On foot: a wide grey disc between two gold
plates, a vermilion cape fan behind, a gold crown. Nothing else on the street is that long, that
black-and-gold, or carries vermilion at that size, so he reads against Rivet (tan), cops (blue) and
the crowd (paper greys).

## The telegraph rules (enemy-ai's, scaled up for a boss)
- Every attack has a **windup** (the tell) of at least 1.0 s, an **aim that tracks then locks**
  `aim_lock_s` before the active window (0.3-0.45 s, against enemy-ai's 0.2 s for a cop: the zones
  are bigger), an **active** window and a **recovery**.
- **The tell draws the real zone** (`BossTellView` from `BossZone`, the same numbers that land the
  hit): a thin vermilion outline that firms up while the aim tracks; at the lock it fills and
  thickens. Moving out after the lock always dodges; the planted fault (lock off) is caught by
  `test_boss_fight.gd`.
- **The punish window** is the first `punish_s` of each recovery: hits take `punish_k` (1.25-1.5).
- **Hits never cancel an attack.** A phase change cuts a tell but never an active attack or its
  recovery; the transition (2.5 s) is invulnerable and plays the phase change.
- **Floors (registry encounter-balance-simulation):** reference hit = Rivet's 100 hp. No single hit
  over 30 % of it (the ram, 30). A death inside 5 s of the fight's start is a fail.

## Phase 1: the procession (hp 100-66 %)
The throne-car rolls down the boulevard, the gang riding the running boards. It keeps 12 m off
Rivet (`KingMoves.CAR_KEEP_M`) so the ram has room.

| Attack | Tell (windup / lock) | Active | Recovery (punish) | Counterplay | Punish |
|---|---|---|---|---|---|
| **Ram** (charge, 22 m x 3.2 m lane, 15 m/s, 30 dmg) | 1.3 s / 0.45 s: the engine revs (body shake), headlights flare, the car backs off 1 m; the lane draws from the grille | 1.4 s along the locked line | 1.6 s (1.2 s x1.5): the car skids, the gang hops off to push it straight | step sideways out of the lane after the lock; walls stop the car | shoot the stalled car; Tonnage's slam or Kerf's chain on the pushing gang |
| **Coin fan** (cone, 14 m, 50 deg, 10 dmg per hit; was 14, tuned it5) | 1.0 s / 0.3 s: the hood cannon swings to Rivet and glows | 0.6 s: a hail of gold coins down the cone | 0.9 s (0.6 s x1.25) | get inside 3 m (under the barrel) or out of the cone's side | close in during the recovery |

## Phase 2: the court (hp 66-33 %)
**Transition (2.5 s):** the car hits a hydrant and stalls (wrecked, smoking); the gang leaps off
(4 adds, `robot_thug` archetype re-dressed as the rich gang); King stays enthroned on the stopped car
and rules. Every 14 s, if fewer than 6 stand, more gang arrive.

| Attack | Tell | Active | Recovery (punish) | Counterplay | Punish |
|---|---|---|---|---|---|
| **Coin fan** (as phase 1, from the stopped car) | 1.0 s / 0.3 s | 0.6 s | 0.9 s | as above; use the gang as cover (the coins hit them too, later) | close in |
| **Decree** (no zone; buffs the gang 6 s: x1.3 damage, x1.2 speed) | 1.2 s: King raises the megaphone, a vermilion shout ring pulses | 0.5 s: the shout | 1.8 s, all of it punish x1.5 | interrupt nothing (hits never cancel), so kill gang before it lands or step away from them | the longest punish window in the fight: the best moment to hit King |

## Phase 3: the king on foot (hp 33-0 %)
**Transition (2.5 s):** King stands and, from 45 % into the transition, steps down off the car's
right side with his cape (`KingBeats`, `KingMoves.step_down`); the car stays where it stalled,
smoking (render only so far: not yet cover); the remaining gang stays (they are not refreshed).

| Attack | Tell | Active | Recovery (punish) | Counterplay | Punish |
|---|---|---|---|---|---|
| **Press slam** (a leaping circle: the 3.2 m ring tracks Rivet up to 6 m out, `leap_m`; 28 dmg; a shockwave ring and a coin shower on impact) | 1.1 s / 0.35 s: both plates rise over the head while the thin ring follows Rivet; at the lock the ring fills and King hops onto it | 0.25 s | 1.3 s (1.0 s x1.5): plates down in the cracked street | leave the filled ring after the lock (a 3.6 m step, or a roll) | the plates are down: free hits from close range |
| **Charge** (10 m x 2 m lane, 11 m/s, 24 dmg) | 1.0 s / 0.35 s: shoulder dips, cape flares | 0.9 s | 1.4 s (1.0 s x1.5): he stumbles | sidestep after the lock | shoot his back while he stumbles |
| **Coin fan** (from the megaphone hand: a shorter, faster fan; first pass reuses phase 1's row) | 1.0 s / 0.3 s | 0.6 s | 0.9 s | as above | as above |

## Defeat
At 0 hp: the crown falls first (spins on the street), the press plates hiss and drop, King sags to
his knees and powers down (oil, never red: a robot), the cape settles. The gang runs. The boss
stinger plays and the loop fades (`assets/audio/sfx/boss_stinger_01.wav`, `boss_loop_01.ogg`).

## How Rivet's weapons and the four ghosts meet the fight
King's body is an arena hostile (`Fighter.brain_owned`), so everything that hits anyone hits him;
the framework routes the hp through `BossFight.hurt()` (punish window, phase floors, invulnerable
transitions).
- **Guns** (pistol, rifles, the Gatling, rockets, molotov): full damage. Rockets and molotovs are
  the punish-window tools; the car in phase 1 is the big target.
- **The claw / melee:** full damage; the punish windows are long enough to close in (1.0-1.8 s).
- **Tonnage** (plates 0.3, press slam, ram): Rivet can tank one ram with the plates on (30 -> 9);
  his slam wrecks parked cars that shield the gang and flattens the gang adds; on King it is a big
  hit, never a stagger.
- **Dent** (seize, ride, steer a car, overload blast): the counter to the procession. A seized car
  rammed into the throne-car during its recovery is the phase 1 highlight. Phase 2 (stalled car):
  ram the gang. Locked in quest 1 until his act (d7-calls), so it is a replay-strength option.
- **Kerf** (blink-slice chain, robots take 4): blinks through the gang in phase 2; on King each cut
  is a hit; a blink to behind King during the charge's recovery is the read.
- **Ohm** (forked bolt, stun 1.2 s, machine_k 3 on robots): King and his gang are robots, so Ohm is
  strong here (x3). A stun on King **during IDLE or a tell** cancels the tell and dazes him 0.6 s
  (half a human's stun: a boss resists); in an active window or recovery it only deals damage
  (hits never cancel an attack). NOT BUILT YET (iteration 2+).

## Numbers (first pass; measured, not balanced)
Iteration 1 (seed fixed, n=1 per bot, CONTENDED, Rivet on the arena's default weapon):
dodging bot kills King in 68.5 s and takes 128; the standing bot leaves him at 7 % after 90 s and
takes 254. The coin fan hits the dodging bot 7 of 8 times: it is not dodgeable sideways from 8 m.
Envelope for this fight (boss: long build, late climax; registry combat-pacing-and-dramatic-arc):
60-120 s for a player who reads the tells, Rivet's damage taken 40-80 % of his hp without a death,
every attack's hit rate against the dodging bot under 35 % and against the standing bot over 60 %
(it must be readable and still threaten). Next: n >= 10 seeds per bot, per-attack damage share
(over 30 % from one attack is a finding), then tune.

Iteration 2 (King's boulevard, the walk and adds fixes, the rigs; seed fixed, n=1 per bot,
CONTENDED; `evidence/king/bot-{dodge,stand}-it2d.json`): the dodging bot kills King in 81.9 s and
takes 30 from King and the gang (King 1 of 17 attacks landed: one ram; gang 5 of 16), no death;
the standing bot kills him in 88.5 s, King lands 13 of 17 (coin fan 9/9, ram 2/2, two late body
hits), the gang 11 of 20, one death. Both inside the 60-120 s envelope; the middle (a bot that
reads about 70 % of tells) is still unmeasured, so this is not called balanced.

## Build order and state
1. Framework + this moveset: done (iteration 1).
2. Body: a KingPlan cutout rig from new part sheets (gold plates, jewelled crown, fur cape, chains),
   the throne-car as a boss-owned vehicle (DECISION below), the rich gang variant. NOW (iteration
   2): King on `KingPlan(1.55)` and the gang on `GangPlan` (the thug in gold chains and a black
   visor, `tools/art/gang_parts.py`) through `KingRigs`; the car, the cape, the coins and the gold
   accents at game zoom (`KingAccents`) are drawn; `--boss-shapes` is the drawn first pass.
   Iteration 3: King's chest and press arms print gold (print swap 5, `KingRigs.king_plan`, a
   DECISION instead of a part sheet: the sheet's gold is lost to the stickers at 32 px/m); every
   attack plays on the rig from its windup; the leaping slam with `KingShock`; the stall smoke,
   the step-down and the car left behind (`KingBeats`); the crown falls on the defeat; the boss
   music in the arena (`BossMusic`).
3. Phase 1, 2, 3 as above; the arena: King's boulevard (dev-arena area `boulevard`, 80 x 30 m:
   planters, centre line, plaza plinths; iteration 2); the bot's numbers; clips.

DECISION (iteration 1): the throne-car is a **boss-owned vehicle** drawn and driven by King's own
moves, not a city-sim car. The sim's cars are a fixed set driven by traffic and Dent's seize; a
6.6 m stretch body with a throne, a gang and a scripted ram would need a new sim car class and
parity re-bless. The alternative (a re-skinned sim car) stays open if the owner wants Dent to be
able to seize the throne-car itself.

## The duel (`--boss-brain`, boss-duels night 2026-12-05, lane bd-king)

Owner: "he just spams 2-3 of his slow attacks like a machine". Under `--boss-brain` King is a different
fight on the same body, car, cape and gang. Everything above is still the fight with the flag off: the
duel's rows are extra rows of `bosses.king.attacks` that no shipped phase lists, and
`data/tables/king.json` (`KingDuel`, armed by `KingMoves.bind` only under the flag) swaps them in, with
its own hp, stance, per-phase movement block and gang. Design with `--stance=on --duel-kit=on`.

Two tiers (owner): **quick** blows are told in 0.5 s, cost at most 12 of Rivet's 100, and the raised
guard takes them (the body blows can be parried too); **heavy** blows keep a tell of 0.9 s or more,
cost at most 28, and the ones marked "breaks the guard" must be left, not blocked. Every ring, lane
and cone is fixed from the tell's first tick, aimed where Rivet is running to (`lead_s`).

### Phase 1: the hunt (hp 100-66 %)
The car no longer holds 12 m: it drives at Rivet at 7.5 m/s, turns its nose at 200 deg/s, and bursts
9 m at 18 m/s when he is past 15 m or has been kiting.

| Row | Tier | Shape | What it answers |
|---|---|---|---|
| `coin_shot` -> `coin_shot_b` -> `coin_volley` | quick, quick, heavy | two 18 m coin lanes, then the fan | the string; the guard takes all three |
| `coin_volley` | heavy 0.95 s | the coin fan grown to 64 deg x 20 m, led | kiting, circling: too wide to run out of at range, so guard it or close in |
| `hunt_ram` | heavy 1.0 s | a 24 m lane at 18 m/s, led 0.3 s | kiting, hiding (breaks the guard) |
| `car_spin` | heavy 0.9 s | the whole car whips one full turn: a 4.8 m ring | hugging its flank or back, turtling (breaks the guard) |
| `board_swat` -> `car_spin` | quick, heavy | the gang on the running boards swat a 3.8 m ring round the car | a Rivet beside the car with a blade: block or parry, then leave the spin |
| `gang_leap` | - | two of the gang leap off the running boards | circling, hiding |

### Phase 2: the court comes down (hp 66-33 %)
The car stalls AND King steps down in the same 2.5 s beat (`step_down: court`): the court is a brawl
with three of the gang (one wave, no refill), not a wait on a stalled car. He walks at 5.2 m/s to 3.2 m, strafes to cut off
a circle, dashes 8 m at 16 m/s at a Rivet past 9 m.

| Row | Tier | Shape | What it answers |
|---|---|---|---|
| `press_jab` -> `press_jab_b` -> `duel_slam` | quick, quick, heavy | two 3.8 m plate jabs, then the slam | the duel string: block, block (or parry), leave the ring; the jab also punishes a whiffed swing or a reload in his face |
| `duel_slam` | heavy 0.9 s | the leaping 3 m ring, led | turtling (breaks the guard), roll spam; punishes a roll's end and a broken guard |
| `turn_sweep` | quick | a 4.2 m ring round his own body; outlasts a roll along it | hugging, standing at his back, circling at arm's length |
| `royal_charge` -> `press_jab` | heavy 0.9 s | a 13 m lane at 15 m/s, led 0.3 s; parryable | kiting, backing off |
| `coin_toss` | heavy 0.95 s | a 56 deg x 17 m fan from the megaphone hand, led | circling, kiting; the guard takes it |
| `decree_blast` | heavy 1.0 s | a 70 deg x 20 m megaphone cone THROUGH cover; buffs the gang | hiding (breaks the guard); its 1.3 s recovery is still the best window |

### Phase 3: the king alone (hp 33-0 %)
The same blows without the decree and without new gang, faster: gap 0.35 s, walk 6.2 m/s, the dash every
2.2 s from 8 m.

### What did not change
His art, cape, gang art, the tell views, the shockwave and the coins (the new coin rows spray the same
coins; a body blow throws none). No floor hazard anywhere: every answer is a move of the car or of King.

## n37: the fight on its feet (night run 2026-12-10, lane n37-king)

Owner: "the combat is still mediocre ... their movement often looks like they are flying on the floor even
if running". Everything below is under `--boss-brain` (the duel); the flag-off fight is byte for byte the old one.

### Grounding on foot
His card is one drawing per facing, so weight cannot come from new poses; it comes from how the whole figure
moves about his feet and from what his feet leave on the street.

| What | Where | Numbers |
|---|---|---|
| Mass (sim) | `king_stride.gd`, `king.json` `stride` | he gets up to speed at 70 m/s2, brakes at 55 m/s2, slows as he nears his keep distance (v2 = 2 a d, never under 4 m/s); a tell that still tracks takes the last of his speed as a planting step (from 4 m/s at most, never after the lock); the charge ends in a 1 m stumble past its lane |
| Lean, squash, hop (render) | `king_motion.gd` | lean 4 degrees walking, 15 running, 11 skidding, on a spring that overshoots when he stops; the slam's leap is an arc of g T2 / 8 (1.0 m for the 0.9 s leap) with a squash on landing; the dash and the charge are a bounding run: a footfall every 1.9 m with a 16 cm hop between, the legs one row per footfall |
| Shove | `king_motion.gd` | travel he did not make himself (Rivet's blade) is a braced skid: standing legs, body thrown the way he slides, scuffs under both feet; never the walk cycle |
| Dust and scuffs | `king_ground_fx.gd` | cream puffs with an ink edge on the push-off, each footfall of the run, the stop, a skid and the landing; ink scuffs after a hard stop and a skid, fading over 1.8 s |

The grounding number (`docs/night/2026-12-10/n37-king/ground.mjs` over a `king_film` probe): the share of
moving ticks whose drawn figure does not show the kind of travel the sim makes (shove, leap, run, walk).

### Grounding on the throne-car (cycle 2)
Verified in the base: the engine's mover slid the 6.6 m car straight at Rivet whatever way its nose pointed,
and `BossTurn.track` set the car's facing to the aim on the first tick of every tell (a snap).

| What | Where | Numbers |
|---|---|---|
| It drives (sim) | `king_car_drive.gd`, `king.json` `car` | its own heading: it goes where the nose points, 16 m/s2 up, 26 m/s2 down, steering at 200 deg/s at speed and half that standing, slowing for a corner (speed x cos2 of the angle off its nose), 4 m/s in reverse when Rivet is 1.5 m inside its keep distance; the tyres hold 38 m/s2 sideways, so the 18 m/s burst slides in a hard turn |
| Tells | `KingMoves._car_tick` | the cannon swivels for the coin rows (no turn of the car); a ram's tell turns the nose onto the locked lane at the full rate; the ram ends in a ~4 m skid; no tell starts above 9 m/s (the shared mover's `hold`), then it rolls to a stop inside a metre |
| Body (render) | `king_car_sway.gd`, `KingCarWalls.sway` | the roof, the throne and the King shift over the wheels against the push: 0.2 px per m/s2 along the nose (squat, dive), 0.22 across it (roll), 7 px at most, on a spring; each wall slice shifts by its height; an idle shake of 0.6 px |
| Tyres (render) | `king_car_sway.gd`, `king_ground_fx.gd` | dust off the back wheels on a launch, above 9 m/s and in a slide; black marks from all four wheels in a slide and through the spin (a circle on the street), from the front pair under hard braking; marks fade over 4.3 s |

### The duel has a rhythm and he learns (cycle 3)
At the base the fight on foot was one string on repeat: of the human bot's 89 picks on foot, 79 were
`press_jab`, `press_jab_b` or `duel_slam`, each recovery chaining straight into the next blow.

| What | Where | Numbers |
|---|---|---|
| The string has two endings | `bosses.json` `press_crush`, `follows` | `press_crush`: heavy, 0.9 s tell, a 70 degree cone out to 4.6 m, 20 hp, breaks a raised guard, parryable. It may follow either jab (so the string is jab-crush, jab-jab-slam or jab-jab-crush), and `turn_sweep` now opens a string (sweep-jab-...). The slam says "leave the ring", the crush says "parry or step out": holding block through the jabs no longer answers the finisher |
| Bursts and breaths | `king_rhythm.gd`, `king.json` `rhythm` | a burst is at most 3 blows (4 in the last phase), chained or not; then he breathes 1.0 s (0.45 s in the last phase): backs off to 5.5 m at 3.2 m/s, circling. No breath while Rivet is under 35 % health: he presses. A breath is a longer gap, so an opening (a broken guard, a whiff) or a trigger of Rivet's hands is still answered at once (cycle 12: a burst used to count chained blows only, and he breathed 0-3 times a fight) |
| Memory | `king_memory.gd`, `king.json` `memory` | each finished blow scores its row: landed +0.5, blocked -0.15, missed -0.25, parried -0.6; all scores fade x0.92 per blow; the row's weight is its table weight x (1 + 0.8 x score) inside 0.4..1.8 |
| Reactions per phase | `king_wits.gd`, `king.json` `phases.<id>.brain.reactions` | the car answers a wind-up beside it with `board_swat`, a reload with `coin_shot`, a sprint in with `coin_volley`; on foot a wind-up gets the jab (which opens the string), a reload in his face the slam, a sprint in the charge, a whiffed swing the crush. Before, the boss row's reactions ran in every phase and he threw the plate jab from the throne |

### Steps with intent (cycle 4)
| What | Where | Numbers |
|---|---|---|
| The sidestep | `king_steps.gd`, `king.json` `steps.side` | Rivet winds up a swing within 4.6 m while the King is free: he hops 1.8 m at 12 m/s across the blow and 0.35 of it back, alternating sides, once per 5 s. The whiff it makes is punished by the phase's `whiff` reaction (the crush) |
| The cut-off | `king_steps.gd`, `king.json` `steps.cut` | the orbit or kite habit counts and Rivet is 5-14 m off: he runs 0.45 s at 15 m/s at where Rivet will be in 0.5 s (re-aimed each tick), once per 4 s, and stops when he is on him |
| No blow mid-step | `KingMoves.brain_step` | the shared mover's `hold`, as for the full run |

### His blows and his hurts show on him (cycle 5, render only)
| What | Where | Numbers |
|---|---|---|
| Thrown plates | `king_plates.gd` | each blow of his body throws the engraved press plates (the court's own art, 1.05 x 0.95 m) on steel pistons: the jab draws one back 0.45 m through its tell and punches it to 0.82 of the row's reach; the crush draws both back wide, trembling, and drives them through; the sweep stands both out at 0.75 of its radius and whips one full turn with a gold arc; the slam's plates lie flat on the ring through the first 0.7 of the recovery; the charge holds one out in front |
| A hit on him | `KingFooting._struck`, `KingMotion.rock`, `KingGroundFx` | every hit rocks him away from Rivet (3.2 rad/s into the lean's spring) and knocks 3 gold coins off his chains; they fly a low arc, lie where they fell and fade over 1.8 s |
| The stance break | same | a purse of 14 coins spills all round, he sags to 0.86 of his height while he is down, and three coins circle over his crown |

### The car phase answers back (cycle 6)
| What | Where | Numbers |
|---|---|---|
| The shunt | `bosses.json` `bumper_shunt`, `king.json` `car.shunt`, `KingCarDrive.rammed/steer_axis` | quick (0.5 s tell), a 4.2 m lurch at 14 m/s down a 3 m lane, 14 hp, the guard takes it; nose first, or tail first when the lane lies behind the car (it never swaps ends to bump somebody). Answers `hug` 3 and `rush` 1, and may follow the gang's `board_swat` as the spin does: standing on its bumper and hacking is no longer free |
| The stall | `KingBeats.smoke_amount`, `KingPlates` | a stance break in the car phase stalls it: the hood smokes at 0.9 and three coins circle the King on his throne until it restarts |
| Wear | `KingBeats.smoke_amount`, `KingFooting._struck` | the hood smokes more as the phase's health goes (0.55 x worn2), and every hit knocks coins off the car |
| The step-down | `KingBeats.step_lift`, `KingMotion.land` | he leaves the throne in a leap (0.9 m over the falling line) and lands with a squash and a ring of dust |

### The arc: showman, brawler, last stand (cycle 7)
| Phase | How he fights | What marks it |
|---|---|---|
| The hunt (car) | from range and with the car's mass: coin strings, the ram, the spin, the shunt, the gang's swat | the car's own heading and tyre marks; it stalls when his stance breaks; the hood smokes as it wears |
| The court (on foot, three of the gang) | strings of three with two endings, a breath of 1 s after each, the megaphone blast through cover | the leap down from the throne; thrown plates; coins knocked off him |
| The king alone | strings of four, breaths of 0.45 s, and the second slam: `frenzy_slam` (0.9 s tell, a 2.6 m ring led 0.25 s, 20 hp, recovery 1.3 s) chains off `duel_slam`, so leaving the first ring is not the end of it | the roar as the phase turns (three stomps with dust rings, a spilled purse, vermilion rings), then steam off him every 16 ticks |

### Polish (cycle 8)
- Under a card view the rig's top-down arm parts hung out beside his bust like a placard on a stick (the hand
  part is the press plate); they are hidden there (`KingFooting.HIDE_ARMS`): `KingPlates` shows his plates.
- The marks sound, from cues the game already has, through the fight's own `AudioService` (BossMusic's):
  footfalls of the run, the push-off and the stop are `footstep`, a landing is `ghost_press_land`, a sliding or
  spinning tyre is `tyre_screech` (`KingGroundFx.CUES`). Checked only as a difference in the film's audio track,
  not by ear.
- A parried blow shows: the thrown plate is knocked 1.3 rad off its line and sags back over 0.7 of the recovery
  (`KingPlates._knocked`, from `KingWits.met`), and he reels (2.2 x the rock of a hit).
- The defeat is a beat (`KingFooting.fallen`): for 50 ticks he reels on his feet, sinking to 0.62 of his height and
  toppling, two purses spilling, before the rig lies down. Before, his card popped to a top-down heap in one frame.
- Every render change of the night is gated on the duel being armed (`KingFooting.armed`): with `--boss-brain` off
  the King is drawn as on the base.
- The slam's tell is on his body (`KingPlateBlows.slam`): both plates rise on their pistons to 7.2 m of drawn height
  (over the crown of his 2.0x card), growing 1.3x and straining at the top, then lie flat on the ring. The old
  accent plates (0.5 m, `KingAccents._raised_plates`) stand down while the duel is armed. A slam on the spot hops
  0.65 of the full arc (was 0.45). `KingPlates` draws over every rig (z 900): the depth sort put it behind him.
- The entourage is stripped as the car wears (`KingBeats.rider_on`, `RIDER_OFF`): the two riders on the running
  boards are shaken off at 35 % and 70 % of phase 1's health gone, each with a spilled purse and dust
  (`KingFooting._shed`); the two pushers stay to the stall. Render only.
- `BossReactions` telemetry now runs across the phases (each phase builds its own rows; the counts used to restart).
- While he breathes he flips a coin beside him (`KingSigns.coin_flip`, one flip per 30 ticks): the showman's idle
  hand, and the player's sign that this is the window. The step-down's leap is 2.4 m of drawn height.
- The sweep turns HIM (`KingFooting._spin`): through its 0.3 s active window his card and his legs card run once
  round their eight facings, so the spin is his body's and not only his plates'.

### His blows throw Rivet (cycle 16)
Verified in `BossHook._land`: a boss's blow only took health; a 26 hp slam left Rivet standing where he was.
`BossKnock` (shared engine, `brain/boss_knock.gd`, opt-in per row by `knock_m`): a blow that costs Rivet health
slides him `knock_m` metres over 10 ticks, out of a ring or along the aim; a blocked blow by the share of its damage
that got through (0.3 at least); a parried or rolled blow not at all; a wall stops the slide.

| Row | knock_m | | Row | knock_m |
|---|---|---|---|---|
| `press_jab`, `press_jab_b` | 0.6 | | `hunt_ram` | 4.0 |
| `turn_sweep` | 1.8 | | `car_spin` | 3.0 |
| `press_crush` | 2.4 | | `bumper_shunt` | 2.2 |
| `duel_slam` / `frenzy_slam` | 2.6 / 2.2 | | `board_swat` | 1.0 |
| `royal_charge` | 3.0 | | | |

### The flank (cycle 17)
Against a guard held up within 4.6 m (the turtle habit counts) he does not hammer the shield: he hops 2.4 m at
12 m/s round Rivet, across the line and a quarter of it inwards, once per 4 s, and strikes from where the guard does
not face (`KingSteps`, `king.json` `steps.flank`). Probe, turtle bot, 70 s from the step-down: 2 flanks, blocked
blows 6 -> 0, taken 189 -> 210. The human duel bot only raises its guard for a few ticks, so it never draws one.

### A blade does not bat him about (cycle 18)
Measured on the final takes: in 17 s on foot Rivet's blade slid the King 20 m (he walked 11.6 m himself): every
third hit of a chain shoved him a metre, and the throne-car skidded the same way. `Fighter.shove_k` (shared, default
1: the share of a melee blow's shove a body takes; `PlayerMelee` multiplies by it) is 0.35 for him on foot
(`king.json` `stride.shove_k`) and 0 for the car (`car.shove_k`). After: 4 m of shove in the same 17 s, and the
speed pops (a change of more than 4 m/s in a tick) fall from 82-88 to 53 a minute.

### He stops feeding a parrier (cycle 20)
`king.json` `memory.swap` {from `press_jab`, to `duel_slam`, below 0.65}: while the jab is remembered under 0.65
(one parry does it; it fades back over about four blows), the reactions that threw the jab throw the slam instead:
parry his jab, and your next wind-up in his face is answered by the leap no parry takes (`KingWits._adapt`).
Measured, seeds 1-3: 0-3 swaps a fight; the perfect duel bot is not hurt by it (taken 13.9 -> 13.6: it leaves the
ring every time), the human bot is the same (135.7 -> 133.1). It is adaptation a player can see, not difficulty.

### He walks round his own car (session 2, cycle 21)
The stalled car is solid on foot (`KingMoves.WRECK_SOLID`, three 2.3 m boxes), and the engine's mover walks straight
at Rivet. Seen in a probe of a whole human-bot fight (seed 1): after Rivet died and respawned 98 m down the
boulevard, the King stood pressed against his own wreck for 14 s, dashing in place every 3.5 s, until Rivet had
walked all the way back to him. A Rivet who stood behind the car had a wall the King could not get round.
`KingDetour` (`king_detour.gd`): while the straight line to Rivet runs within a box's half diagonal + his radius +
0.25 m of a box, his walk heads for the near end of the car on his own side, then round it to Rivet's side; the
end he picked holds until the line is clear. Only the direction bends (the distance stays Rivet's, so keep, dash and
arrival are as before). Probe, seeds 1-3, the human bot: the 14 s stand-off is gone (he walks out to meet the
respawned Rivet), time with Rivet more than 12 m off 18.7 / 10.5 / 9.8 s -> 10.0 / 9.8 / 9.9 s, Rivet's damage
taken 164 / 129 / 100 -> 170 / 152 / 134.

### He aims where a circling Rivet will be (session 2, cycle 23)
Against the orbit bot his blows on foot missed almost without being rolled (slam 1 in 24, jab 0 in 19, coin toss 3
in 13): `BossBrain.idle` begins a tell at Rivet + his velocity x the row's lead (0.2-0.45 s), and a Rivet running
round him through a 0.9 s tell is metres past that point when it lands. `KingLead` (`king_lead.gd`, `king.json`
`aim.orbit_lead_k` 1.0): while the orbit habit counts, a tell of a leading row that he begins on foot is re-aimed (in
the same tick, on the fight's `attack_windup`) at Rivet + the part of his velocity that goes round the King x the
whole tell x orbit_lead_k; the part toward or away from him keeps the row's lead. The zone is fixed and drawn from
the tell's first tick, so a circling player sees it ahead of him and can stop or turn back. Orbit bot, seeds 1-3:
taken 75.3 -> 90.0 in the same 144 s, almost all of it the coin toss (3 -> 9 landed in 13-14): his melee rows still
miss a circler who stays outside their 3-4 m reach.

## n38: he tells with his body and answers where Rivet goes (night run 2026-12-12, lane n38-king)

Owner, after n37: the floor zones did the telling, the boss did not answer Rivet. Every fight of this night is judged
with the zones off (`--tell-zones=auto` under `--boss-brain`).

### Attack poses (gap 1)
| What | Where | Numbers |
|---|---|---|
| Pose card | `king_pose_card.gd`, `art/p55/king_bust_poses.png` | generated (gtai-art/king-n38, 7 of 15 images): the bust card's 5 facings x wind-up (deep squat, collar hunched, piston elbows cocked back), strike (lunge along his facing, pistons driven forward, cape streaming), recovery (slumped, crown askew, steam off the shoulders). Through a shaped blow on foot it stands in for the bust card (same column and flip, so the sweep's spin turns it; the strike holds 8 ticks into the recovery); a broken stance and the defeat show the recovery. Drawn at the card's scale; only at the 55 pitch |
| The coil | `king_coil.gd` (KingMotion's springs) | through the tell he leans back off the aim (to 9 degrees) and crouches (to 0.9); at his lock he is set: crouched to 0.84, leaned back 13 degrees, trembling 2.2 degrees; the blow stretches him (1.08) and throws his weight in (14 degrees); the recovery sags (0.9) and leans over the spent blow (7 degrees), rising over its first half |

### He tracks Rivet until the lock (gap 2)
Verified in the base: bosses.json `aim_lock_at_windup` sets every row's lock to its whole windup, and `BossBrain.idle`
locks led rows on the tell's first tick, so every blow of his on foot was committed 0.5-0.95 s before it landed.

| What | Where | Numbers |
|---|---|---|
| Tracking | `king_track.gd`, `king.json` `aim.track` | (c8: on the throne-car too, `car`) a led tell's aim follows Rivet + his velocity x the row's lead (round a circler, the round-him part over the rest of the tell: KingLead's factor) at his turn rate (240 deg/s) until `lock_s` 0.3 s before the blow (`rows`: duel_slam 0.45, frenzy_slam 0.4: the hop onto the fixed ring starts at the lock and is the last tell); fixed from there (d8). Each tracking tick unlocks the fight before its step (the engine tracks through `BossMoves.track_target`) |
| Dropping a blow | same | a Rivet farther than the blow's reach (a ring: leap + radius; else its range) x `reach_k` 1.2 before the lock: the tell is dropped and he is on his feet again (chase, dash, another pick) |
| The gauge | same, telemetry `stand_reach`, `stand_away` | ticks idle and still (under 0.5 m/s) with Rivet within 4.4 m, or past 9 m |

### Defending him pays (gap 4, the King's side)
| What | Where | Numbers |
|---|---|---|
| Stagger | `king_stagger.gd`, `king.json` `defence.stagger` | a parried blow: his recovery clock stands on its 2nd tick for `parried_s` 0.8 s, all of it the row's punish window (punish_k 1.0-1.5 on every hit); the recovery pose, the plate knocked wide, three coins over his crown. A blow whose active window met Rivet's i-frames and did not land: `rolled_s` 0.4 s the same way |
| Break-out | `king_shrug.gd`, `king.json` `defence.shrug`, bosses.json `royal_shrug` | `hits` 4 hits with Rivet within `near_m` 3.5 m inside `within_s` 1.5 s between his blows (c3: hits in his recovery are the player's punish and never count): he begins `royal_shrug` (quick: 0.5 s tell, a 2.8 m ring round him, 6 hp, knock 2.8 m, the guard takes it, a parry turns it). Once per `cd_s` 5 s |
| Pistons from his elbows | `king_plates.gd` | under a card the plates' pistons start at his elbow sockets (`SOCKET_M` 5.0 m of drawn height, 0.9 m out), the pose cells' arm stubs, not at his hem |
| The car tells (gap 1) | `king_car_tells.gd`, `king_pose_card.gd` | a coin row: the hood cannon recoils 0.35 m into its mount through the tell and its muzzle glows amber (an ink-rimmed disc from 4 to 20 px, pulsing once set), a flash as it fires; the spin: the car rocks across its heading, up to 9 px, faster as the tell runs; on the throne he takes the wind-up pose through every car tell and the strike pose as it lands, then sits back |
| He presses a Rivet who does not defend | `king_rhythm.gd`, `king.json` `rhythm.landed_free` | a blow that lands gives back its place in the burst (string - 1), so a Rivet who neither blocks, parries nor dodges meets the next blow instead of his breath; one who defends gets the breaths as before |
| The hand tells (gap 1) | `king_hand_tells.gd` (drawn by KingPlates) | the coin toss: 1 to 7 coins gather at his throwing hand (4.2 m of drawn height, 1.1 m out), swirling in from 0.9 m, fanned and still once his aim is set; the decree blast: three vermilion sound arcs grow off his megaphone along his aim and burst wide as he shouts. Before, both were told only by the wind-up pose the plate jab also uses |
| The lock glint (gap 1) | `king_signs.gd` `glint`, drawn on every thrown plate | from his lock for 10 ticks a cream four-pointed glint (30 px, shrinking) flashes on the plate(s) of the blow: the moment the aim is fixed, the beat to leave it |
| The reel (gap 4's window, seen) | `king_pose_card.gd`, `art/p55/king_bust_reel.png` (generated, 2 more images: 9 of 15) | dazed, thrown sideways, the crown sliding off, the arm stubs splayed, coins popping off his chains: the pose of his stagger and of a broken stance (the recovery row is for an ordinary recovery). The row was cut 4 % smaller and is drawn up by 91.1 / 87.1 |

### How each blow tells with the zones off (the n38 final build)
Every blow on foot: the wind-up pose and the coil from the tell's first tick, the aim (and so his facing) following
Rivet until his lock, the set (lowest crouch, a tremble) and a glint on the plate at the lock, the strike pose as it
lands, then the recovery pose (or the reel if it was parried).

| Blow | What is his own on top of that |
|---|---|
| `press_jab` / `press_jab_b` | one plate drawn back beside him on its piston from his elbow, then punched out |
| `press_crush` | both plates drawn back wide, trembling, then driven through |
| `duel_slam` / `frenzy_slam` | both plates rise over his crown; at his lock (0.45 / 0.4 s out) he hops onto the fixed ring |
| `turn_sweep` | both plates stand out at his sides; he and the pose card spin one full turn |
| `royal_charge` | he rocks back off the aim and shakes, one plate held out in front as he runs |
| `coin_toss` | coins gather and swirl in at his throwing hand, fanned and still once set |
| `decree_blast` | vermilion sound arcs grow off his megaphone along his aim |
| `royal_shrug` | the quick wind-up pose (a hunch), no plates |
| the car: coin rows | the hood cannon recoils and its muzzle glows amber, a flash as it fires; the King hunches on the throne |
| the car: `car_spin` | the car rocks on its wheels, faster as the tell runs |
| the car: `hunt_ram`, `bumper_shunt` | the nose turns onto the lane (tracking until the lock), the car backs and shakes |
