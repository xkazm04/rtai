# The four ghosts' attacks: roles, numbers, TTK (lane ghost-powers, night 2026-11-05)

Tuning lives in `project/data/tables/ghost_attacks.json` (one block per ghost, `upgrade_tier` 0) and the
old soul blocks in `powers.json` (`hauler` = Tonnage, `gearbox` = Dent). Victim hp: patrol cop 1, riot cop
2.5 (the pit's armour), robot thug 6, robot gunner 4 (`enemies.json`); a car 100 (`vehicle_handling.json`).
Base Rivet for comparison: pistol / claw, one human per hit, robots in 4-6 hits.

| Ghost | Role | Attack | Damage | Reach | Cadence | Humans | Robots | Cars |
|---|---|---|---|---|---|---|---|---|
| **Tonnage** | the wall: walk into fire, flatten a group | press slam (melee) | 3 (all in radius) | 4 m ring, 2 m crush, 3.4 m car crush, 0.9 m ahead | 0.5 s telegraph, 2.5 s cooldown | a group per slam (flattened inside 2 m, thrown beyond) | thug in 2 slams | wrecked outright |
| | | ram (move > 3 m/s) | 2 | body contact | once per body per activation | 1 per contact (thrown aside) | thug in 3 | 40 hp |
| | | plates | takes 0.3 of every hit | | while on (8 s) | | | |
| **Dent** | the bomber: turn the street's cars into missiles | seize + steer (G) | car hit 2 | lock 3 m round the aim point (9 m ahead), range 22 m | 6 s link, 12 s cooldown | 1 per hit (thrown off the bonnet) | | |
| | | overload blast | 6 | 4.5 m | armed after 0.9 s (arm_k 0.3 x 3 s); on impact / melee / full heat | all in radius (gib) | thug in 1 | the seized car wrecked |
| **Kerf** | the assassin: pick one target out of a group, fast | blink-slice (melee with a target in a 35 deg cone, 9 m, clear line) | 99 human / 4 robot | blink to 0.9 m past the target along a straight teal line | chain of 3, one charge back per 1 s, 0.3 s apart | one-shot (split, teal-white cauterised edge) | thug in 2 | no |
| | | dash (melee with nothing in the cone) | 0 | 4 m blink | spends a charge | | | |
| | | speed | walk x1.5 | | while on (6 s) | | | |
| **Ohm** | the machine killer: stuns a group, burns robots and cars | forked bolt (melee, every 0.5 s) | 0.5 human (+ 1.2 s stun) / 2 x machine_k 3 = 6 robot | 30 deg cone, 11 m, forks to 2 more within 3 m | 0.5 s | a patrol cop in 2 bolts, stunned (cannot shoot) between; electro X-ray kill | thug in 1 | 12 x machine_k 3 = 36 of 100 per bolt: dented, smashed, wrecked on the 3rd bolt (1 s; car nearest the aim when no body is in the cone; was 20 flat, 2026-11-05 it10) |
| | | mass (upgrade_tier 1, data hook only) | as single | arcs to up to 6 bodies within 8 m | | | | |

Per activation (measured, `--bot=ghosts`, arena 32 px/m, windowed, 60 Hz):
- Tonnage: 10 of 10 down (3 + riot + car, far pair, wave 2 of 3 + riot + car), 2 slams, 2 cars crushed,
  1 activation of 8 s, Rivet never under 92 hp (`evidence/ghosts-tonnage-32.json`).
- Dent: 5 of 5 down (2 struck in group A, 2 struck + 1 gibbed in group B), 1 seize, 1 blast, the car stopped on
  the wall line (`evidence/ghosts-dent-32.json`, `scenario_ghost_attacks`).

- Dent rides (iteration 5, `dent.ride` 1): Rivet sits on the seized car's roof for the whole link (>= 30 ticks
  in the scenario beat) and hops 4 m clear as it blows; the blast still hits hostiles only, so riding costs him
  nothing but the tether's reach: he takes the fire aimed at the car's path instead of standing back.
- The robot victim (iteration 5) is drawn on the robot thug's rig and dies the power-down death in oil: Ohm's
  machine_k bolt (1 bolt) and Kerf's robot cut (2 cuts) now land on a visible machine.
- Gore per ghost (iteration 6): Tonnage's crush and Dent's blast bleed (red is blood); Kerf's cut (`cauterised`)
  and Ohm's bolt (`electrocuted`) are dry kill kinds, so under `--gore=reduced` (no signature kill) their humans
  drop whole with no red pool. scenario_ghost_attacks holds every Kerf/Ohm human kill to a dry kind.

Madness cost and cooldowns are unchanged from powers.json tonight (Tonnage 25 / 20 s, Dent 15 / 12 s).

Kerf per activation (measured, `--bot=ghosts --ghost=kerf`, arena 32 px/m, windowed, 60 Hz): 5 of 5 down
(3 patrol + riot cop split, the robot thug in 2 cuts), 1 dash + 7 slices = 8 blinks, first kill 0.5 s after the
soul goes on, the last human 2.2 s after it, Rivet at 54 hp (the cops and the robot's tazer shot at him: Kerf has
no armour; `evidence/ghosts-kerf-32.json`, `scenario_ghost_attacks`). Iteration 7: until then the robot's two cuts
were dropped (the stand-in boss brain is only `exposed` while its tazer is spent, and CombatArena.damage skips an
unexposed body), so the claw finished it after the form ended; the Kerf beat now holds it exposed like Ohm's, and
the scenario needs the robot to fall to a ghost's own kill kind (`robot_ghost`: Kerf `cauterised`, Ohm
`electrocuted`). Madness 20, cooldown 10 s (powers.json).

Ohm per activation (measured, `--bot=ghosts --ghost=ohm`, arena 32 px/m, windowed, 60 Hz): 5 of 5 down (the robot
stand-in to the first bolt, the three-cop knot in two forked bolts, the riot cop in five), then the cruiser burnt
out in 5 more bolts: 16 bolts, 12 bodies struck, Rivet untouched at 100 hp (the stuns keep the cops from firing;
`evidence/ghosts-ohm-32.json`, `scenario_ghost_attacks`). Madness 20, cooldown 14 s (powers.json).

Iteration 3 (2026-11-05 02:00, GhostPilot drives all four; the attacks wait for the settled form):
- Through the real switch (G selects, Q transforms, attack after enter_s): the four arena beats still 5/5 or
  10/10 (`scenario_ghost_attacks`, `evidence/scenario-ghost-it3.log`). Kerf's walk is now the form row's 12 m/s
  (was speed_k 1.5 x 6.75 = 10.1); its 6 s duration includes the 0.5 s transformation.
- City block (`--arena=city`, after the placement fix): Tonnage 10/10 + 2 cars crushed, Rivet 100 hp; Dent 5/5,
  1 seize, 5 strikes, 1 blast (blown on command in B); Kerf 5/5 (8 blinks); Ohm 5/5 (11 bolts, 3 car bolts).
- Ohm upgrade_tier 1 (mass arc, `--tier=1`): the three-cop knot down at tick 119 (tier 0: 149), 5/5
  (`evidence/ghosts-ohm-mass-32.json`): the tier is worth one bolt on a group of five; a quest reward can also
  raise human_damage if it should feel bigger.

Quest 1 on the city (iteration 11, the four `scenario_quest1_<ghost>` scenarios: the shipped quest session, dock
guards spawned beside Rivet after a 420-tick warm-up, a scripted pad through the bound actions, 60 Hz):

| Ghost | Pad | Outcome (one seed, replayed twice: same counts and state hash) | Planted fault caught |
|---|---|---|---|
| Tonnage | Q; walk to the start-side ghost car; melee every 20 in reach | 1 slam, 3 bodies hit, the car flattened (WRECK), 4 kills | `car_crush_m` 0: the car stands |
| Dent | G; Q; fire every 20 (stick on the nearest guard); melee at 200 | 1 seize, 4 strikes, 4 kills, 1 blast, 131 riding ticks | `ghost_cars` []: 0 seizes, 12 frayed misses |
| Kerf | G G; Q; melee every 20 (stick on the nearest guard) | 6 blinks, 5 slices, 5 kills (all five guards) | `human_damage` 0: 0 kills |
| Ohm | G G G; Q; melee every 20 (guards, then the nearest car) | 9 bolts, 10 struck, 5 kills, 3 car bolts, the car WRECK | `machine_k` 0: the car stands |

Read across: Kerf clears five spread guards fastest and alone (one per press), Tonnage takes a group and a car
in one slam but must walk to it, Dent needs a car on the line, Ohm is the slowest on humans and the only one
that wrecks a car from range.

## Night n39 (2026-12-12): the drops in a real wave, behind `--souls-n39=on`

Tuning lives in `project/data/tables/ghost_n39.json`; the code is `KerfChain`, `SoulDread`,
`DentBowl`, `SoulAnswer` (+ `SoulAnswerStrike`) in `features/souls/`. Nothing in
`ghost_attacks.json` or `powers.json` changed. With the flag off the game is the base.

| Drop | Base | With the flag |
|---|---|---|
| Kerf | one cut on the locked body, 10 s | the cut carries on through up to 2 more live exposed hostiles (no boss) whose body lies within 1.2 m of the line from Kerf's wind-up spot through the first victim, at most 5 m past it, nearest first, one every 7 ticks; the wind-up draws the line and a bracket on each |
| Dent | ram lane 8 m x 2.6 m, 1 damage, 2.6 m side shove, 60 tick stagger | a shoved body hits every live exposed hostile (no boss) within 1.4 m of where it lands: 1 damage once per ram, knocked 1.2 m on, held 45 ticks |
| Ohm | 5 m discharge, 2 damage, machines short out | unchanged |
| Tonnage | 7 m dump, 3 damage | unchanged |

Enemies answer a soul (`dread`): a living human the squad owns (no machine, no boss) enters the
squad's own PANIC for 48 ticks when a soul wounds a body within 3.5 m of him, and from 14 ticks
after Tonnage or Ohm lands with him inside the circle until 6 ticks past the dump.

Defence pays the souls (`answer`): see the five rules in `docs/night/2026-12-12/n39-ghosts/REPORT.md`.

Measured (average bot, gauntlet seeds 3 4 5, six waves, one soul owned, headless; kills by the
soul's drops per press):

| Soul | flag off | flag on |
|---|---|---|
| Kerf (bot presses on any body) | 16 / 16 = 1.0 | 32 / 20 = 1.6 |
| Kerf (bot waits for a file of three) | never pressed on plain cops | 35 / 14 = 2.5 |
| Dent | 50 / 21 = 2.4 | 63 / 25 = 2.5 (17 bodies bowled) |
| Ohm (any body) | 71 / 19 = 3.7 | 74 / 19 = 3.9 |
| Tonnage | 101 / 21 = 4.8 | 95 / 23 = 4.1 (the rim runs clear) |

The log behind these numbers: `node tools/dev/run.mjs soul_take --bot=average --seed=3
--start-loadout=ghost_kerf --pick-filter=ghost --waves=6 [--soul-eager] [--souls-n39=on]`
(one `soul-take:` line per press and release, one `soul-n39:` line per perfect defence and answer).

### Round 2 of night n39 (2026-12-13), the same flag, the same table

| Soul | Rule (class, `ghost_n39.json` block) | What it reads |
|---|---|---|
| Ohm (drop) | `OhmCircuit`, `ohm_circuit`: on the discharge the current also runs along the straight line from Ohm through Rivet and as far again behind him, and takes every live exposed hostile (no boss) within half_m 0.9 of it that the ring does not hold, as the ring takes its own. Read from where Rivet stands on the discharge tick | `OhmCircuitView`: through the charge a teal dashed ring at the reach, the thread through Rivet, brackets on its bodies; then the bolt |
| Tonnage (drop) | `TonnagePin`, `tonnage_pin`: a squad body (no boss) that lives through the dump with its centre inside the tonnage block's crush_m of the landing spot is held hold_ticks 90 and its attack ended | `TonnagePinView`: heavy brackets in the charge on a body the dump will not kill, a clamp while it is held |
| Dent (drop) | `DentCarBomb`, `dent_car`: the live car nearest his ram lane with its centre within reach_m 2.8 of it goes up on the ram tick: the dent block's blast_radius_m and blast_damage at the car, hostiles only, never a boss; the car is a wreck. Needs a stage with cars (the gauntlet: `--street-cars=on`) | `DentAimView`: brackets on the car in the wind-up; `DentCarBombView`: the blast |
| Dent (full form) | `DentFuse`, `dent_fuse`: an armed car ploughs through bodies and blows on a wall, on the melee command or at full heat; the blast is min_k 0.6 of blast_radius_m when it arms and max_k 1.5 at full heat | `DentAimView`: brackets on the car a seize would take, the lane of the next lane_ticks 50; `DentFuseView`: the full-size ring, the arm flash, the bonnet pulse; the held car bucks (`DentFuse.buck`) |
| all, in a boss fight | `SoulDuel`, `duel`: a paid perfect parry of the boss's own blow stands his recovery clock hold_ticks 24 longer inside the punish window, after his own hold; no strike, no hp | `SoulDuelView`: a teal streak from Rivet, a chain of links round the boss |
| all | `SoulRideView`: a teal mote circles Rivet while a soul would answer a perfect defence | - |
| all | `SoulFoes`: a soul that holds a pouncer, winch or lobber ends its attack on that tick; a roll through a pounce or a canister's landing is a blow that crossed Rivet (a perfect dodge when the roll is timed) | - |
| all (full forms) | `SoulDread` also answers a full form's strike: humans beside a body it wounds run from Rivet | - |

A perfect parry or dodge is the night's single definition (`Perfect`, `perfect.json`); the
souls' `window_ticks` and `rearm_ticks` in `ghost_n39.json` are no longer read by the
detection.

Staged takes (`node tools/dev/run.mjs soul_stage --case=ohm|tonnage|dent [--street-cars=on]`,
flag off -> on): Ohm between two groups 5 -> 7 kills; Dent beside a parked sedan with three men
behind it 2 -> 5 kills; Tonnage on a winch: 5 kills both ways, the winch pinned. The wave bot
finds none of the three situations by itself (0 line hits in 26 presses, 1 car in 21, 1 to 3
pins in 6 to 10 once it values a pin).

## Night n40 (2026-12-14): Dent finds the car, Tonnage's answer finds the shooter, behind `--souls-n40=on`

Also on under `--n40=on`; an explicit `--souls-n40=off` wins. Tuning in
`project/data/tables/ghost_n40.json`; nothing in `ghost_attacks.json`, `powers.json` or
`ghost_n39.json` changed. With the flag off the game is the base (scenario digests unchanged).

| Rule (class) | What it does | What it reads |
|---|---|---|
| Dent's drop throws a car (`DentCarFling`, `dent_fling`) | With no car on the ram lane (the n39 `dent_car` rule still comes first), the nearest live parked car within seek_m 12 of Rivet, with no high wall between it and the lane's end, flies off the curb to the lane's end through the 15-tick wind-up (k-squared ease, swinging from its curb heading to lie along the throw) and blows there on the ram tick as the n39 car bomb (blast_radius_m 4.5, blast_damage 6, hostiles only, never a boss). Moving cars, seized cars and Rivet's seat are left alone | `DentAimView`: brackets and Dent's tether follow the flying car; `DentFlingView`: speed lines (ink, teal core) and a dust kick at the curb; `DentCarBombView`: the blast |
| The car leaves a gap (`DentCurbGap`) | The thrown car's cover_low box leaves its station and the walls are rebuilt; in the gauntlet the street rebuilds its route map too (`GauntletStreet.rebuild`) | rounds and cover stop where the car was |
| Dent shows the car before the press (`DentReadyCarView`) | - | thin teal corner brackets on the car his next press would blow (on the lane along Rivet's facing) or throw, while Dent is selected and ready |
| Tonnage's answer reaches the attacker (`TonnageAnswerReach`) | When a paid perfect defence is answered by Tonnage and his stamp ring (answer ring_m 2.6) round Rivet holds no hostile, the stamp lands on the attacker instead: the same ring, damage, shove (away from Rivet) and hold | `SoulAnswerView._far_stamp`: a teal track from Rivet and the ring opening on the attacker; `SoulAnswerBody`: Tonnage stands 1.4 m short of him |

Measured (average bot, gauntlet, `--n40=on`, six waves, flag off -> on): Dent alone, seeds 3 4 5:
car bombs 1 -> 4 in 29 -> 30 presses (a press that threw a car made 3.75 kills, the others 1.7);
with the squad lane's cover at cars merged: 1 -> 5. Four souls, seeds 3 4 5: Tonnage's answers
1 kill in 3 -> 6 kills in 2. The limit on Dent's car bomb is now how many cars the street parks.
