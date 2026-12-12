# Servo, Act 2's boss: moveset (designed before it is built)

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_servo.jpg` (r4 b5).
Servo is a collaborator and scab: a courier-hub robot that delivers for the human corporations
(crates stencilled **CS**). His back is a launch rack of delivery drones. The drones are the
fight's identity; Servo himself is the slow, heavy hub that aims them.

Numbers here are the first draft; the live values are in `project/data/tables/servo.json` and
are re-measured by the bot (`--bot=boss --boss=servo`). Never call a number balanced without the
measured table at the end of this file.

## 1. Body and the top-down read (32 px/m, straight above)

The sheet's 90-degree panel is the read: a **wide bar of rack cells** (two wings of 2x3 drone
bays, about 5.4 m across and 1.6 m deep) with the slim **visor head and cargo belly** in the middle
and the two **round hover pads** hanging at the sides on long arms. Two long walker legs step under
the bar. At 32 px/m that is ~173 px wide against Rivet's ~35 px: four to five Rivets across, never
mistaken for a cop (no blue), a car (legs and pads move) or the crowd.

- Palette: bone/tan plates (the print's light tan), gunmetal joints, **hazard stripes in a
  muted orange-brown** on the rack ends and pads (not vermilion: vermilion is reserved for danger,
  so it appears only on the scanner beam, the drop markers and the kamikaze drones' tells).
- Layers (depth order, top-down): legs (lowest) < pads + arms < belly + head < rack wings
  (top) < drones docked in the rack cells (the rack is its own animated layer: each of the 18
  cells, 3 rows of 6 like the sheet's wings since iteration 4, shows a docked drone, empty after
  launch, refilled during the dock window; `servo.json rack.rows` 2 / `cells` 12 = the it3 rack).
  Each 3-row wing is one frame (`rack3.png`, composed by `tools/art/servo_rack3.py` from the cut
  2-row wing). Since iteration 8 a **central spine** (`ServoSpine`, render only) splits the wings
  from their back edge to the belly, its back capped by a panel box whose copper hose loops break
  the rack's back edge (since iteration 12 two bigger copper loops beside the cap, and a light
  horseshoe rail round the lower column, its bottom under the torso): the sheet's wing | spine |
  wing read. Since iteration 9 the wings stand
  `servo.json rack.spine_m` apart (0.94 m: the spine 1.5 m wide, the sheet's heavy body; the
  cells move with the wings, so the drones launch from there; 0 = the it8 narrow column).
  Since iteration 10 the spine is the sheet's tan steel (a darker fill under three stacked
  lighter boxes, `ServoSpine.STEEL_TONE`), each wing's front edge carries the sheet's hazard
  ledge in copper and ink (`ServoWingBand`), and the pads hang in front of the wings like the
  sheet's (`ServoRig.PAD_OUT_M` 2.35 / `PAD_AHEAD_M` 2.0; render only, outside the 1.6 m hit body
  as before). Since iteration 14 the pads' rims ring in the sheet's ink and copper hazard stripes
  (`ServoRig.PAD_ART`, `tools/art/servo_pad_rim.py`), and the legs stand parallel under the torso
  between the pads, pad | leg | leg | pad like the sheet's top view (`ServoRig.LEG_SPLAY_M` 0.25,
  `KNEE_OUT_M` 0.2; were 0.9 / 0.5, splayed). Since iteration 19 the pads hold square to the
  body, octagons like the sheet's, and the rotor's spin-up (any tell, a dash, the transition,
  the defeat's wind-down) shows as pale blades blurring inside them (`ServoPad.TURN` false; true
  = it8-it18, the whole pad turning, a round wheel at 32 px/m). The pad arms and legs draw wider than
  their art, the sheet's chunky blocks (`ServoRig.ARM_W_K` 1.6, `LEG_W_K` 1.3; 1.0 = the art).
- The drone: a small quad-rotor with a CS parcel slung below; ~0.7 m across (22 px at 32 px/m),
  four rotor discs read as a + shape; its **shadow on the ground** is the read of where it is,
  offset by its height.

## 2. Telegraph rules (the enemy-ai rules, scaled up for a boss)

- Every attack has a **windup** with a tell drawn on the ground in vermilion, the aim **tracks
  then locks** `aim_lock_s` before the active window (enemy-ai: 0.2 s; Servo: 0.3-0.5 s, he is
  big and the drops land on a spot, not on Rivet), and moving after the lock dodges.
- A thin tell while tracking, a thick one once locked (the cop gun-line rule).
- Every drop shows its **marker on the ground for at least 0.6 s** before the package lands: a
  dashed ring the size of the blast, filling as the package falls; the drone's shadow sits on it.
- Hit reactions never cancel an active window. A heavy hit (rocket, Tonnage slam, a seized-drone
  blast, Ohm's bolt) during a **windup** spends one poise; at 0 poise the windup is cancelled
  into a stagger (poise refills each phase).
- At most **8 drones alive** at once (6 in phase 1); at most 2 attacks' tells on screen at once.
  Never noise: the ground marks are the read, the drones are the dressing.

## 3. Attacks

| id | Telegraph (windup + tell) | Active | Recovery / punish | Counterplay |
|---|---|---|---|---|
| `scan_lock` | Servo plants, visor slit glows; a thin vermilion beam sweeps a 70 deg arc (1.1 s). Crossing Rivet it **tracks** (thin), then **locks** 0.4 s before the end: thick beam + a vermilion ring stamped on Rivet's spot | The ring becomes the **mark** (lasts until the wave drops) | 0.9 s, stationary: the punish window (x1.25) | Break line of sight behind a crate or bay pillar while it tracks (beam blocked = no mark); or just leave the marked spot |
| `drop_wave` (follows a mark) | 3 drones (phase 1) launch from the rack cells (0.5 s, cells go empty), fly to the mark in a loose V, hover 0.7 s over **their own drop rings** (dashed vermilion, 1.6 m) | Packages fall 0.35 s. Each package is `bomb` (blast 1.6 m, 22 dmg) or `crate` (a CS crate that stays 12 s as an obstacle and cover, 3 hp; landing on Rivet it is harmless: `parcels.crate_damage` 0, the owner call) by the `servo_swarm` stream | Drones return to dock (1.6 s): the **dock window**, Servo's rack is open, x1.5 damage | Leave the rings; shoot drones before the drop (they die in 1 hit and drop their parcel early, where they are) |
| `rotor_dash` | The pads spin up, a dust ring, a vermilion **lane arrow** (2.4 m wide) drawn along the dash line, tracking Rivet; locks 0.35 s before go (windup 0.9 s) | 14 m at 22 m/s; 30 dmg + knockback; smashes crates in the lane | 1.2 s skid and vent: punish x1.5 | Sidestep after the lock; Kerf blinks through the lane to behind him |
| `package_carpet` (phase 2) | 4-5 drones form a **line** and fly a lane across the yard; the lane is painted first (dashed stripes, 1.4 s), 1-2 lanes at once with a clear gap | Parcels every 1.5 m along the lane | Drones dock (1.6 s) | Read which lane is safe; stand in the gap |
| `bay_hop` (phase 2) | Rotors lift Servo; his shadow slides to another loading bay; a **landing ring** (3 m) fills 0.8 s | Landing 20 dmg in 3 m | 1.0 s landing settle: punish x1.25 | Stay out of the ring; Tonnage's slam hits him on landing |
| `kamikaze` (phase 3) | The damaged rack spits drones (sparking); each draws a **vermilion dive line** from itself to a ground point at Rivet (thin, tracking 0.6 s, locks 0.3 s) | Dives, 2.2 m blast, 18 dmg | none (each drone is spent) | Step off the line after the lock; shoot or chain them in the air |

Phase 3 changes `rotor_dash`: cooldown halves; **two dashes in a row overheat him**: a 2.5 s vent
(steam, glowing pads), the fight's biggest punish (x2).

## 4. Phases

| Phase | hp | Attacks | What changes (read at a glance) |
|---|---|---|---|
| 1 **the depot** | 100-65% | `scan_lock` -> `drop_wave`, `rotor_dash` | Teaches the loop: mark, drop, dock window, dash. Max 6 drones. Crates from the drops build up as cover. |
| 2 **rush hour** | 65-30% | + `package_carpet`, `bay_hop`; waves of 4-5 | Transition (2 s, invulnerable): a horn, the **conveyor starts** (it carries crates and Rivet along a belt across the yard) and the bay doors roll up; Servo starts hopping between bays. Max 8 drones. |
| 3 **overtime** | 30-0% | `kamikaze`, `rotor_dash` (overheat), `scan_lock` -> short waves | Transition (2 s): half the rack blows off (sparks; the silhouette loses one wing's cells); drones fly kamikaze; Servo dashes often, overheating. |
| defeat | 0 | - | Servo sinks to his pads, the rack's last drones drop dead around him, the visor goes dark; parcels spill; stinger. |

**As built (iteration 3, render beats in `servo_shift.gd` / `servo_fall.gd`, the sim's in
`ServoSwarm.ground`):** into rush hour he rises 8 % on revving pads while the rack reloads in a
ripple, bay by bay (the conveyor starts at the phase's first tick). Into overtime the failing wing
shakes harder and spits sparks through the 2 s; at the phase's first tick it blows off in six
pieces of debris and a ring, and the socket smokes until the end. The defeat: a white flash and a
spark burst, the pads spin down and sag in, the body slumps forward with one settling bounce and
greys out over 1.5 s, the head droops, the docked drones spill off the rack, the flying ones crash
onto their shadows (a carried crate lands, a bomb is a dud: nothing hurts Rivet after the defeat)
and the rack smoulders for good, the visor stuttering out in cream. Rush hour opens with the depot's
shift horn (`ServoHorn`, `audio_cues.json servo_horn`) as the bay doors roll up (1.6 s) and the belt
starts; the stinger and the boss loop are the framework's (`BossMusic`).

## 5. Ghosts and Rivet's weapons in the fight

- **Dent** (seize a vehicle): the depot's **delivery van** is parked at bay 3 from the start
  (`bosses.json arenas.depot.parked`). Dent's fire seizes it (teal tether), steers it through
  Servo and the drones (car strike on each, once per seize) and blows it (blast). Built and
  filmed in iteration 5 (`--bot=boss --servo-ghost=dent`). Not built: seizing a drone (drones are
  arena bodies, not vehicles); the van is Dent's answer to the swarm.
- **Ohm** (forked bolt, forks within 3 m): drones fly in formation 1.2-1.6 m apart, so a bolt
  **chains through a swarm** (each drone 1 hp, robot); the tier-1 mass arc clears a wave. On
  Servo: machine_k damage and a stun scaled by the boss stun_k (0.33); a bolt during the
  `rotor_dash` windup spends poise.
- **Kerf** (blink-and-slice line): the blink line **cuts every drone it crosses** (a line of a
  `package_carpet` formation); blinking through the dash lane puts Rivet behind Servo in the vent.
  Built: `bosses.json servo.kerf_line_m` 0.6 (BossKerfLine): drones within 0.6 m of a blink line
  are cut with the target (Kerf's `path_cut_m` stays 0: humans are cut one at a time).
- **Tonnage** (plates 0.3, press slam): plates make packages survivable; the slam breaks crates
  and hits Servo on a `bay_hop` landing; it cannot hit drones in the air.
- **Rivet's weapons:** any gun kills a drone in one hit (they are the light targets); the
  flamethrower clears a hovering V; the rocket is the punish tool for the vent; melee on the legs
  in the dock window.

## 6. Envelope (judged by the bot)

- Fight 60-150 s (boss class); each phase 20-60 s; dead zone = no consequential event for >= 4 s.
- Rivet damage taken by a dodging bot: under 60% of hp per phase on average; a standing bot must
  lose (proof the attacks bite).
- Hit rate per attack: standing >= 0.6, dodging <= 0.25 (the enemy-ai pit measured 0.50 / 0.24).

## 7. Measured (the bot)

Not measured yet.

## 8. The duel (`--boss-brain`, boss-duels night 2026-12-05)

Owner: "he just spams 2-3 of his slow attacks like a machine". Under `--boss-brain` Servo stops
being the hub that keeps 9 m and backs off: he is in Rivet's face and fights with his rotors and
rack. With the flag off nothing here is read (sections 1-7 are the fight; `test_servo_moves` and
the other Servo tests pass unchanged, `test_servo_duel.test_flag_off_the_row_is_todays`).

How it is wired: the new attacks are ordinary rows of `bosses.json servo.attacks` that no phase of
the row names. `servo.json duel` holds what replaces the row under the flag (`ServoDuel.apply`, on
that fight's own spec, at bind): the attack ids of each phase, his hp (270; 220 was tuned for the
single swing) and his stance block. Movement is the engine's (`bosses.json servo.brain`): walk
5.2 m/s (was 2.0; Rivet walks 6.75) to 3.3 m, a 9 m gap-closing dash at 17 m/s when Rivet is
beyond 10 m or kiting, a strafe that cuts off the side Rivet circles to, 0.5 s between attacks
(was 0.6-1.0). Inside 4.5 m (`duel.stand_m`) he stands his ground and only turns: a 5 m body
strafing at blade range slid out from under every swing (the duel bot whiffed 57 % of its claws).

| id | Tier, tell | Shape | Hit | Guard / parry / roll | What it answers |
|---|---|---|---|---|---|
| `rotor_swipe` | quick 0.5 s | 100 deg cone, 4.4 m; he lunges up to 4.5 m | 8 | blockable, parryable, rollable | the bread and butter; a Rivet who backs off (the lunge); punishes a whiff, a roll's end, a reload with no gap; chains into the backhand or the spin |
| `rotor_backhand` | quick 0.45 s | 150 deg cone, 4.4 m; lunges up to 3.5 m | 7 | blockable, parryable; waits out a roll | the second beat: it catches the roll through the swipe (roll spam) and a sidestep (orbit); chains into the spin or the led dash |
| `rotor_spin` | heavy 0.9 s | 4.8 m ring round him, turning 0.5 s | 24 | breaks the guard, no parry; waits out a roll | a turtle, a hugger at his back, a blade chain (the shove) |
| `rotor_hop` (phase 2+) | heavy 0.95 s | 3 m ring he lands on, up to 11 m away | 20 | no parry, rollable | an orbit (the ring is fixed 0.6 s ahead of Rivet's motion), cover (he comes over it), a kiter |
| `rotor_dash_lead` | heavy 0.9 s | 14 m lane, 2.4 m wide | 28 | parryable, rollable | range and an orbit: the lane is fixed 0.5 s ahead of Rivet's motion |
| `rotor_dash_vent` (phase 3) | heavy 0.9 s | the same lane | 28 | parryable, rollable | only as the second dash in a row: it overheats him into a 2.4 s vent (x2) |
| `swarm_call` | heavy 1.0 s | the drone wave on a led mark | parcels 22 | - | range (7 m and more) and cover: the drones fly over crates; he is moving again 0.4 s later |
| `carpet_call` (phase 2) | heavy 1.1 s | a carpet along Rivet's retreat | parcels 22 | - | a kiter (10 m and more) |
| `dive_call` (phase 3) | heavy 0.9 s | kamikaze drones | dives 18 | - | range and cover |

- **The lunge** (`duel.lunge`): a swipe's cone is drawn, from the first tick of its tell, where it
  will land: up to 4.5 m ahead along the fixed aim, far enough to stand 3 m short of where Rivet's
  motion is taking him, and Servo slides there through the tell (9 m/s at most, under Rivet's
  9.3 m/s sprint). Backing straight off no longer dodges a swipe; a sidestep, the guard or a parry
  does. Before it, a kiting bot was never touched: every swipe died in the air behind him.
- **Sustained blows** (`duel.sustained`): the backhand and the spin do not land on a rolling
  Rivet, they wait for the roll to end (their active windows, 0.3 s and 0.5 s, outlast the roll's
  i-frames). Rolling through the swipe is fine; rolling through everything is not: block or parry
  the backhand, walk or roll OUT of the spin's ring. The dash and the hop stay rollable.
- **The swarm is reserved.** Close in he never calls it (its band starts at 7 m and its weight is
  low until `kite` or `hide` counts); the old 2.6 s dock recovery is gone, so a wave no longer
  buys Rivet a free window: Servo dashes in under his own drones.
- **The shove** (`duel.shove`): the hp Rivet takes from him inside 5 m adds up and halves every
  1.2 s; past 8 hp, between attacks, he starts the spin at once, gap or not. A --duel-kit chain
  trips it; so does the finisher, so he rises from a break spinning. Leave the ring, then punish
  its 0.9 s wind-down (x1.5).
- **Stance** (`duel.stance`): 30, refilling 0.4 per second, growing x1.1 per break. A blade hit
  takes its hp in stance (x1.5 in a punish window), a gun 0.4 of it, a parry 20: a parried dash or
  swipe and one chain in its wind-down break him. Down 2.6 s (hits x1.6), the finisher takes 26.
- **Unbuilt ideas of sections 2-4:** the overheat is built (the second dash in a row, phase 3);
  the poise that cancels windups is dropped (the stance break does that job).
- **Render** (`ServoStrike`, reads the fight only): the swipe throws the right pad out and across
  his front, the backhand the left one, the spin holds both wide and turns the whole body once.

### Measured (the bot, 2026-12-05)

`node tools/bosses/numbers.mjs --boss=servo --styles=... --game-flag=--boss-brain=on
--game-flag=--duel-kit=on --game-flag=--stance=on` (headless, contended machine, 0 script errors).
A win = Servo down with no Rivet death (a death respawns Rivet and the fight goes on).

| Bot style | Seeds | Wins | Servo down in | Rivet took | Beyond 12 m | Longest idle | Notes |
|---|---|---|---|---|---|---|---|
| `duel` | 1-10 | 8 / 10 | 81 s mean (66-72 s the wins, 123-126 s the two with a death) | 96 | 1 % | 1.6 s | 2 breaks and 2 finishers a fight, 27-48 blocks, 32 openings punished, 178 chains |
| `duel`, `--stance` off | 1-5 | 2 / 5 | 90 s | 122 | 1 % | 1.4 s | no break, no finisher: the 30 % longer fight is what kills the blocking bot |
| `kite` | 1-2 | 1 / 2 | 132 s | 124 | 14 % | 2.9 s | picks: kite 8, hide 6, orbit 5, roll_spam 5; 32 gap-closing dashes |
| `orbit` | 1-2 | 0 / 2 | 143 s | 160 | 4 % | 2.9 s | picks: orbit 21 |
| `turtle` | 1-2 | 0 / 2 | never (68 % hp left) | 1109 | 3 % | 1.4 s | 65 guard breaks: the spin |
| `hug` (gun, at his back) | 1-2 | 0 / 2 | 234 s | 434 | 1 % | 2.9 s | picks: hug 80, roll_spam 32; the backhand and the spin catch its rolls |
| `--boss-brain` off: `duel` | 1-2 | 2 / 2 | 55 s | 86 | 2 % | 4.2 s | today's fight: 9-11 attacks in the whole fight |
| `--boss-brain` off: `kite` | 1-2 | 1 / 2 | 140 s | 57 | 41 % | 3.6 s | he never reaches the kiter |

Not met: `--stance` off (2 of 5, the target is half); the longest idle gap against the kiting and
circling bots is 2.9 s (target 2.5). The duel bot blocks every quick blow and never parries one
(27-48 blocks a fight, about 1.5 hp of chip each): its wins are 9-35 hp from a death. Re-measure
when lane torque's duel bot lands.

## 9. n37 (2026-12-10 night): grounding, and a wider kit

Owner: "combat is still mediocre... bosses look like they fly over the floor even when they run". What changed
under `--boss-brain` (with the flag off sections 1-7 stand, except the rig's legs, which are render only).

### 9.1 What is ground and what is flight (render: `ServoLegs`, `ServoHover`, `ServoTread`)

| Movement | Speed | Read as | How it is drawn |
|---|---|---|---|
| walk, strafe, turn on the spot, a short lunge | up to 7 m/s | ground | feet planted on the WORLD's floor; one steps when its rest point has left it by 0.5 m; a contact shadow per foot, a dust puff per footfall, the rack dips on the footfall and rocks onto the standing foot; the body leans into its travel and rocks back at a stop |
| gap-closing dash (17 m/s), rotor dash (22), a long swipe lunge, the hop, the vault, the break-off | 7 m/s and more, or a told move with > 1.5 m to cover | flight | legs tuck under him, upper body rides 60 % higher, its shadow leaves the body, both pads blow rings of dust over the floor, he banks to face his travel (`duel.air_turn_dps` 420) |
| a dash or hop tell | 0 | launch | he crouches on his feet (22 % lower) while the wash builds under the pads |
| coming down | - | landing | both feet plant, a wide ring of dust, the body squashes for 0.2 s |

The grounding number is `ServoGaitMeter` (the rig logs `servo ground: ...` every 600 ticks): metres a foot drawn on
the floor slides per second, the old sine gait against the planted feet on the same motion, and the ticks he moves at
flight speed while drawn on legs.

### 9.2 Five new rows (`bosses.json servo.attacks`, placed by `ServoKit`, `servo.json duel.kit`)

| id | Tier, tell | Shape | Hit | The question | The answer |
|---|---|---|---|---|---|
| `rotor_lance` | quick 0.55 s | lane 7.5 x 1.5 m in front | 10 | "will you back off?" | sidestep, block or parry; backing off is in it |
| `pad_slam` | heavy 0.9 s | 2.7 m ring set on Rivet, 2.8-5 m ahead of Servo | 22 | "will you turtle or trade?" | leave the ring, best round his side; then punish 0.9 s (x1.5). No guard, no parry |
| `rotor_vault` | heavy 0.9 s (0.5 s crouch, 0.4 s flight) | 2.6 m ring 3.4 m PAST Rivet; Servo lands on it turned round | 14 | "will you panic-roll?" | stand or step toward where he was; turn and answer the backhand or thrust that follows |
| `rotor_backstep` (rush hour on) | quick 0.45 s | none: he flies 6 m back | 0 | "will you chase?" | stay on him and hit the dash's wind-up, or set the parry |
| `rack_spit` (rush hour on) | quick 0.5 s | none: 2 dive drones on Rivet's spot | dives 18 | "can you fight on the move?" | step off each dive line after its lock while the swipes keep coming |

Chains: swipe -> backhand / spin / thrust; backhand -> spin / led dash / slam / vault; thrust -> swipe / vault;
spin -> break-off; vault -> backhand / thrust; break-off -> led dash / rack spit; rack spit -> swipe / slam.
A Rivet behind him is answered by the backhand (`answers.behind` 30, the schema's cap) or the vault (16), both `snap`.

### 9.3 Footwork between blows (`ServoFootwork`, `servo.json duel.footwork`)

Before n37 he stood his ground between blows with Rivet inside `stand_m` (4.5 m) and only turned. Now he steps on
planted feet in a rhythm: 0.45 s on the move (a half-sine speed up to 3 m/s, a walk the legs carry), 0.3 s planted.
Each step goes back when Rivet is inside 2.1 m of his centre (a true hug), in when Rivet is past 3.6 m, and across
by a full step to the side Rivet circles to when he circles faster than 20 deg/s (the cut-off keeps Rivet in front
of the pads), else alternating sides. A blow in between restarts the rhythm from a step.

### 9.4 A parried rotor stutters (`ServoStutter`, `servo.json duel.stutter`)

A parry cuts a blow's active window short (`BossStance.meet` -> `BossFight.cut_short`). When that blow is one a pad
leads (swipe and thrust: the right pad; backhand: the left), that pad's rotor chokes for 3 s: every row it leads
waits that long (its cooldown is pushed out), and the rig draws the pad's blades nearly still, kicking round in
jerks, with ink-dark smoke coughing off it. A parried swipe takes the swipe and the thrust away for 3 s, so the
fight turns on his backhand, spin, slam and vault; a parried backhand leaves him the right pad's blows.

### 9.5 Pressure and breath (`ServoBreath`, `servo.json duel.breath`)

The picker chains a blow out of every recovery while a chain row is ready (130 of 230 picks against the human bot
were chains), so the fight read as one even stream. Now his blows come in strings: 2 in the depot phase, 3 in rush
hour, 4 in overtime (the pressure rises with the fight). When a string's last blow has recovered he breathes 0.9 s:
every row waits (the shove too), and his footwork steps him while Rivet gets a free window. A gap of 0.9 s on its
own (Rivet out of reach, a turn) starts a new string; a stance break or a phase change ends one.

### 9.6 Impact on the rig (`ServoHover.kick`, render only)

A hit (the body's `hurt_tick` changes) shoves the drawn body away from Rivet on the lean spring that already rocks him
at a stop: 0.12 m a tick of spring speed plus 0.01 for each hp of the bite, 0.35 at most. A claw bite of 1-2 hp
presses him back about 0.17 m (5 px at 32 px/m), a punish or a finisher throws him back 0.43 m (14 px), and the
spring settles him within a third of a second. The white hit flash stays. First try (0.08 + 0.006/hp, cap 0.2:
0.11-0.25 m) did not read in the before | after film.

## 10. n38 (2026-12-11 night): he answers Rivet, and his body tells

Owner gaps of 2026-12-11 (`docs/bosses/next.md`): the zones are hidden under `--boss-brain` and the body must tell;
the boss must follow Rivet until the lock and never stand while Rivet is in reach. Everything here is under
`--boss-brain` (sim) or render only.

### 10.1 Tracked tells (`ServoTrack`, `servo.json duel.track`)

On the lock tick the aim leads Rivet's motion by the row's own `lead_s` (at most 30 degrees, 10 inside 3.5 m: 30 there threw blows past a hugger), as the first-tick
lock used to: without it a circling Rivet was always 2 m past the blow (n38 c7).

`bosses.json aim_lock_at_windup` (the d8 call) freezes every tell on its first tick, and his close rows are led, so
until n38 his aim, his body and the blow's zone were fixed on where Rivet stood when the wind-up began. For the
swipe, backhand, thrust, slam and vault the lock now comes `lock_s` before the blow (0.3 s the quick blows, 0.45 s
the vault, 0.55 s the slam: from the ring's centre a walk still leaves it). Until then the engine's own tracking
turns his aim and body after Rivet each tick, a lunging row walks him in at `stalk_mps` (4, a walk), and a Rivet who
leaves the row's band drops the tell (`BossFight.daze(0)`: he lets it go and goes after him; the row is back a
tell's length later). From the lock nothing moves the blow. The visor flares thick at the real lock (`ServoTrack.locked`).

### 10.2 The burst pivot (`ServoPivot`, `servo.json duel.pivot`)

Between blows close in he turns at 130 deg/s. Once Rivet is 70 degrees or more off his facing but still at his
flank (in the rear 120 degrees his snap blows answer instead, the backhand and the vault: n38 c11), the pad on the
trailing side of the turn fires (its dust wash, `ServoHover.wash`): in 0.25 s he whips round at 720 deg/s on top of
his turn and hops up to 1.2 m in or out to stand 3.2 m from Rivet. A blow can start the moment Rivet is in his cone,
which ends the pivot. Then 2.5 s before the next: he out-turns Rivet once, then has to commit.

### 10.3 No floor drawings without the zones (`ServoDraw.zones`, `ServoGlint`)

With `BossTellView.zones_shown()` false his drop rings, dive lines, the mark's ring, the carpet lane and the bay-hop
ring are not drawn. What stays is what has a body: the drones over their shadows, the slung parcel falling into its
growing shadow, the visor's scan beam to the mark, and on a dive drone a swelling spark and, once its strike locks,
a 1.4 m vermilion sight-beam off its nose (`ServoGlint`).

### 10.4 His openings pay (gap 4: `duel.stutter.reel_s`, `duel.breath.catch_s`)

- **A parry rocks him.** Any parried blow throws the drawn body back on the lean spring (`ServoHover.REEL_M`, bigger
  than any hit), and the n37 choke stays (the parried pad's rows wait 3 s). A sim reel (every row waiting
  `stutter.reel_s` 0.8 s) was built and measured in n38 c3-c6, then set to 0: it made the parrier safer (taken
  129 -> 84) but slower (66 -> 71 s), and it turned his chained quick blows into fresh picks, heavies among them, so
  the human bot died more (6 -> 9 in 3 fights).
- **A choked pad cannot fire the pivot.** After a parry his burst pivot toward that pad's side is gone until the
  rotor clears: the side of the parried pad is his slow side, a flank Rivet can take.
- **A hit in the breath catches him venting.** The breath (0.9 s after each string) runs 0.4 s longer when a hit
  lands in it, once a breath, so a stream of hits never holds him.
- **No-parry blows glow violet.** Through the tell of a blow no parry takes (slam, spin, vault, hop) both pad rims
  glow the duel kit's no-parry violet (`DuelParry.UNPARRYABLE`, `ServoPad.hot`), brighter toward the blow: the
  body's own version of the floor zone's saw edge.
- Tried and reverted (n38 c6): holding his ground through the breath and the reel (no back step out of a hug).
  He stayed in point-blank range for his next string and the duel bot got slower (71 -> 78 s).
- **A parryable blow glints cream.** From the lock of a blow a parry takes, the rim of the pad that leads it (the
  right pad for the swipe and the thrust, the left for the backhand, both for the dash) glints cream, brighter toward
  the blow (`ServoPad.glint`): with the zones off it is the "parry now" beat the zone's lock gave. Violet = do not
  parry (move); cream = parry this pad.

### 10.5 Against a circler (n38 c11, bosses.json answers)

Over every n38 run against the circling bot the swipe landed 0 of 50-97 tries and the thrust 0 of 21-28: both are
told in front and a Rivet circling at 8.5 m is never there. They now get rarer as the `orbit` habit rises
(`answers.orbit` -0.7 each); the vault's weight against it doubles (1 -> 2: it lands about one try in three), and
the led dash's falls (2 -> 0.5: 0-4 of 13-47).

### 10.6 Measured (n38, `node tools/bosses/numbers.mjs`, `--boss-brain=on --duel-kit=on --stance=on`, zones off)

Base = the n37 final (`evidence/bosses/n38-base-servo.json`; its flank rows are the n37 c4 evidence, the same code).
Final = cycle 11 (`evidence/bosses/n38-c11orbit-servo.json`, `n38-c11flank-servo.json`; the duel bots' seed-3 runs
were lost, so their final row is seeds 1-2 and the 3-seed row is cycle 9, which matches cycle 11 on seeds 1-2).
"Still in tell" is `ServoStill`: the share of close-in tell ticks his body did not move.

| bot | base | final |
|---|---|---|
| duel (1-3, c9) | 3/3, 64.3 s, taken 108, 1 death, still in tell 36 % | 3/3, 64.8 s, taken 74, 0 deaths, still in tell 31 % |
| humanduel (1-3, c9) | 3/3, 79.9 s, taken 214, 4 deaths, still in tell 42 % | 3/3, 90.6 s, taken 297, 7 deaths, still in tell 33 % |
| duel / humanduel (1-3, c11; seed 3 rerun alone) | - | 64.7 s, 74, 0 deaths / 89.4 s, 280, 7 deaths |
| humanduel (4-6) | 3/3, 81.4 s, taken 230, 5 deaths | 3/3, 80.5 s, taken 178, 3 deaths |
| orbit (1-6; base 3-6 run at close) | 2/6 at 222 s, 13 deaths in 6 fights | 1/6 at 198 s, 18 deaths in 6 fights |
| hug (1-4) | 4/4 at 203-222 s, 12 deaths in 4 fights | 2/4 at 203-207 s, 19 deaths in 4 fights |
| kite (1-2) | 1/2 at 237 s, 263, 4 deaths | 0/2, 328, 6 deaths |

### 10.7 Three wind-ups a player can tell apart (n38 c12, `ServoStrike`, render only)

At 32 px/m with the zones off the swipe, the thrust and the led dash all read as "one pad drawn out". Now:
- **The swipe and backhand coil.** The body twists away from the leading pad (0.45 rad by the end of the tell) and
  that pad swings wide (1.5 m out); the twist snaps back as the blow lands, which IS the swing.
- **The thrust draws back.** The right pad pulls 1.2 m straight back at his side, in front of the wing (inward it
  vanished under his body), and the body leans back 0.7 m (other tells 0.25).
- **The led dash tucks.** Both pads come 0.9 m in to the body and the body leans 0.35 m into the lane, on top of
  the crouch and the pads' wash.

### 10.8 Where things land, without a floor ring (n38 c13, `ServoGlint`, render only)

- **A hop, the bay hop and the vault are aimed by his visor:** a thin vermilion scan line from him to where he comes
  down, firming through the crouch (the swarm call's own beam). The vault's appears at its lock, when it is placed.
- **A carrying drone's latch** blinks vermilion over the drop point through the last 0.4 s of its hover and holds
  for the last 8 ticks: the parcel falls straight down under the drone, and the latch says when.
