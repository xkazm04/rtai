# d40 vehicles: journal (2026-12-14, day run)

## Design note

- Read: VERDICT (vehicles call 2 "the box", shared call 4 "more parked cars"), the n40 vehicles,
  souls and squad REPORTs, and the code: `VehiclePursuit` (`_send` spawns every cruiser 44 m back
  on his trail), `VehiclePursuitDrive._box` (the flank must pass him from behind: it cannot outpace
  a sedan at top speed, so `box_s` was 0.0 in every n39/n40 run), `CityRoadblock.find` (the sim
  already finds the first junction ahead of him by tile kind), `GauntletCars` + `vehicle_combat.json`
  `street_cars` (6 cars in 3 of the 8 gauntlet segments; 5 segments park none: crosswalk,
  barricade_line, alley_neck, underpass, market_stalls), and `KerbDresser` (the city curb parks a
  car on 40 % of kerb tiles, baked into the GTCH chunks with a golden hash).
- Worst things, in order: (1) the box never happens, so the flank is a second tail; (2) Dent's
  throw and the squad's car cover have no car in reach in most of the street (5 of 8 segments
  empty); (3) the city curb is baked and already parks 1.5 cars / 30 m, and the cruisers' own
  crashes come from those kerb cars.
- Chosen: (1) under `--cars-n40` the SECOND cruiser is dispatched into a side street at the first
  junction 45-110 m ahead of him, timed to pull into his street just before he reaches it, then it
  runs the existing box (`_box`); when no junction fits within a few seconds it falls back to the
  trail spawn (n39/n40). No cruiser gets faster, MAX_CARS and damage stay. (2) a `street_cars_n40`
  table (per segment, read only under `CarsN40.on()`) adds cars to every segment, each checked by a
  unit test against the segment's props, spawns, the zebra crossing and a clear middle lane.
  (3) the city curb stays as baked (see the decision): more kerb cars there would be more for the
  cruisers to hit and would move the golden bake; the souls/squad limits were measured in the
  gauntlet.

## Cycle 1 (09:10-09:50): the rows and the head-in, built and unit-tested

- `ee90de39f` street cars: `street_cars_n40` (18 cars) added after each segment's own rows under
  the n40 cars, `VehicleCombatRules.street_rows(more)`, one hook line in `GauntletCars`. The
  geometry test checks only the added rows: a w07 row (loading_bay's pickup at x 24) already sits
  1.2 m from a foe spawn, and it stays as it was.
- Head-in: `VehiclePursuitHeadIn` (send, aim, step) + `VehicleHeadInSpot` (where). First try read
  junctions from the sim's 8 m tiles through a new `VehicleWorld.tile()`; the commit hook refused
  it (gdlint max-public-methods 20 on `VehicleWorld`). Now the junction is read from the 1 m cells
  `surface()` already gives: asphalt 7 m beside his street's centre line. The unit drive test (a
  grid street, him at 18 m/s) shows the cruiser start 30 m down the side street, turn in ahead of
  him and hold the box.
- The machine was at 85-100 % CPU from 09:10; the first baseline chase sat in the memory gate and
  was stopped (it would have run the new code anyway). The A/B is now one binary:
  `chase_probe --chase-head-in=off` is n40's trail spawn.

## Cycle 2 (10:00-): the box measured, round 1

`chase_probe`, escape driver, `--n40=on`, wanted 3, 60 s, seeds 1-5, pairs back to back
(off = `--chase-head-in=off`, n40's trail spawn), machine at 50-100 % (other lanes):

| per chase | off | head-in r1 |
|---|---|---|
| box held (s) | 0.0 in 5 of 5 | 0.4 mean; 2 of 5 chases (0.4, 1.6 s) |
| head-in sent / turned in / taken back | - | 11 / 6 / 2 |
| pressure (a cruiser within 15 m) | 0.27 | 0.33 |
| his hp to cruisers | 42.7 | 66.2 |
| cruisers' own losses (hp) | 44.3 | 97.7 |

The box happens now, but the cruisers lose twice as much on their own. Read of seed 1's trace:
the turn began 4 m from his centre line, so a car at 8-10 m/s swung out into the far kerb strip.
Round 2: the turn starts 10 m out on a right turn and 6 m on a left one, at 7 m/s, aimed 12 m into
his near lane; the probe now writes `head_in_ids` so a head-in cruiser's own losses are counted
apart.

Round 2 (same seeds, same machine state class):

| per chase | off | r1 | r2 (kept) |
|---|---|---|---|
| box held (s) | 0.0 | 0.40 (2 of 5) | 0.70 (2 of 5: 2.7, 0.8 s) |
| head-in sent / turned in / taken back (5 chases) | - | 11 / 6 / 2 | 14 / 7 / 4 |
| pressure | 0.27 | 0.33 | 0.33 |
| his hp to cruisers | 42.7 | 66.2 | 33.6 |
| cruisers' own losses | 44.3 | 97.7 | 86.1 (57 of it head-in cruisers) |
| cruisers sent | 2.6 | 3.4 | 4.4 |

Own losses per cruiser sent: off 17, r2 20. The rise is mostly more cruisers in the chase: the
second cruiser now always comes (n40's trail spawn often never found its 44 m of trail). Traced:
the head-in cruisers' losses after the turn are the n40 kind (kerb props and traffic at 13-20 m/s
on the trail); "near" losses are his rams into a boxing cruiser. Kept r2.

## Cycle 3 (10:30-): what the street cars buy, and cost

Gauntlet, `--n40=on`, average bot; off = `--cars-n40=off` (n40's 6 street cars), on = +18 rows.
Souls: `soul_take` Dent alone, seeds 3 4 5, six waves (the souls lane's measure). Squad:
`squad_gauge`, seeds 39 7 2026, five waves. Headless, pairs back to back.

| | off | on (+18) |
|---|---|---|
| Dent's car bombs / presses | 8 / 32 | 17 / 24 |
| presses with a car within 12 m | 8 / 32 | 20 / 24 (median nearest car 17.2 -> 7.5 m) |
| squad car takes (3 runs) | 3, 3, 12 | 22, 24, 27 |
| rounds fired over a car | 0, 0, 14 | 6, 11, 27 |
| ticks to clear five waves (squad) | 6334, 5655, 6378 (mean 6122) | 7637, 6461, 7803 (mean 7300, +19 %) |
| Rivet hp lost (squad, five waves) | 168, 106, 107 (127) | 150, 125, 196 (157, +24 %) |
| foes on both sides (surround share) | 0.108, 0.094, 0.223 | 0.183, 0.074, 0.255 |
| souls runs reaching wave 6 by the bot's end | 3 of 3 | 1 of 3 (seed 3's wave 4 ran 70 s) |

What it buys is what was asked (Dent's throw twice as often, cover at cars 4x); what it costs is
pace: the street fights last a fifth longer and hurt more, because a cop at a car fires over it
while Rivet's rounds stop at it (the squad's n40 rule). Traced seed 2026 wave 1: with the cars the
bot backs off 18 m while ten cops hold 13-20 m ahead; without them it walks in and clears the wave
in half the time. No hp or damage value moved. Trying a lighter row set (+8, one a segment) to see
how much of the gain stays for less of the cost.

Lighter set tried (+8, one car more a segment), same seeds:

| | off (6 cars) | light (+8) | full (+18, kept) |
|---|---|---|---|
| Dent's car bombs / presses | 8 / 32 | 12 / 23 | 17 / 24 |
| squad car takes (3 runs, mean) | 6.0 | 16.3 | 24.3 |
| ticks to clear five waves (mean) | 6122 | 7397 (+21 %) | 7300 (+19 %) |
| Rivet hp lost, five waves (mean) | 127 | 174 | 157 |

The lighter set costs the same pace for half the gain: the slower street comes from cars being
there at all (a cop at a car fires over it, Rivet's rounds stop at it), not from how many. Kept
the full set. The souls stalls (seed 3 wave 4, light seed 5 wave 3: 70-90 s, ended by the wave
timeout) traced on seed 5 with the squad gauge's trace: Rivet held at the block's forward limit
(x 127) by `GauntletStreet.forward_limit` while the last foe ('ro', ranged) stood 8-13 m past it,
and the Dent bot has only the claw. A melee-only bot artefact with a squad/gauntlet cause; noted
for the owner, not touched (shared code, not this lane's).

## Cycle 4 (10:50-): the box on fresh seeds, then cruiser into cruiser

Fresh seeds 6-10 (not built on), r2 code: the box held in 2 of 5 again (0.1 s, 1.2 s). All ten
seeds, wanted 3, escape driver:

| per chase (10 chases) | off (n40 trail spawn) | head-in (r2) |
|---|---|---|
| box held | 0.00 s, 0 of 10 | 0.48 s, 4 of 10 |
| pressure | 0.35 | 0.36 |
| his hp to cruisers | 57.7 | 43.5 |
| cruisers' own losses | 32.7 | 70.8 |
| of it into another cruiser | 4.1 | 25.3 |
| into walls / traffic | 8.8 / 15.8 | 18.1 / 23.3 |

The single biggest rise is cruiser into cruiser: seed 10 at 49 s, two cruisers 75 m behind him on
the trail, the one behind at 27 m/s ran into the one ahead braking at 18 (the avoid swerved, both
spun). With the head-in the pack is two cruisers on one line more often. Next: `VehiclePursuitGap`
(a cruiser keeps 7 m + 0.7 s of headway behind another hunting cruiser in its lane and nearer
than Rivet: lift inside it, brake inside half). Wanted-2 A/B was stopped half-way (its later runs
would have loaded the new rule mid-batch); it reruns on the final code.

Gap rule, the same ten seeds:

| per chase (10 chases) | head-in | head-in + gap (kept) |
|---|---|---|
| box held | 0.48 s, 4 of 10 | 0.48 s, 4 of 10 |
| pressure | 0.36 | 0.34 |
| his hp to cruisers | 43.5 | 41.1 |
| cruisers' own losses | 70.8 | 60.3 |
| of it into another cruiser | 25.3 | 12.4 |
| into walls / traffic | 18.1 / 23.3 | 22.3 / 20.9 |

Cruiser into cruiser halves; the box and the pressure hold. Walls move by about one hit a chase
either way (scatter). Kept.

## Cycle 5 (11:20-11:50): the takes, the frame cost, and two placement faults found on film

Takes in `C:\Users\kazda\kiro\gtai-masters\d40\vehicles\` (box before | after on chase seed 3,
wanted 2, 17-27 s; the street with Dent before | after on gauntlet seed 5, ticks 380-860). On the
street take a van stood inside the market's stall paving, and two added cars stood on the kiosk
square (GauntletLandmarks draws those floors; the props test did not know them). Dropped those
three rows; the test now checks the landmark floor prints (square, market strips, bus bay, dock
hatch).

The stalls, traced again on the 15-car set (seed 3): a patrol cop stood still 75 s at the far end
of a parked car 3-8 m past the block gate, where Rivet cannot go until the wave ends and his
rounds stop at the car. So no added car stands in a segment's first 8 m now (12 added cars). On the
12-car set seeds 3 and 4 ran clean; seed 5 still ran two waves to the 90 s timeout, traced: Rivet at
the gate (x 127) chasing a ranged robot 8-13 m past it while three foes stood 6-10 m behind him.
No car is involved in that one (the robot roams the open middle); it is the gauntlet gate and the
claw-only bot. Noted for the owner, not this lane's code.

| gauntlet, three seeds each | off (6 cars) | +18 | +15 | +12 (kept) |
|---|---|---|---|---|
| Dent's car bombs / presses | 8 / 32 | 17 / 24 | 15 / 23 | 14 / 25 |
| presses with a car within 12 m | 8 / 32 | 20 / 24 | 16 / 23 | 17 / 25 |
| squad car takes (mean of 3) | 6.0 | 24.3 | 19.3 | 18.3 |
| ticks to clear five waves (mean) | 6122 | 7300 | 6697 | 7176 |
| Rivet hp lost, five waves (mean) | 127 | 157 | 136 | 124 |

The pace cost scatters between +9 and +19 % with the row set (three seeds a column); Rivet's hp
lost is back at the before on the kept set.

Frame cost (windowed, 1280x720, fixed 60 fps with vsync, gauntlet seed 39, the bot, 2400 ticks,
two pairs back to back, the machine shared): draw calls 443 -> 473 mean (max 647 -> 691); frame
p99 21.4 / 27.0 ms off vs 27.5 / 21.3 ms on; render CPU mean 0.88 / 1.04 vs 1.34 / 0.85 ms. The
+30 draw calls are the cards; the frame times sit inside the pair-to-pair scatter.

## Close gates (11:55-12:07)

Lint 23/23; `run_unit --changed=main` 365 passed; `run_scenarios --changed=main` 38/38, no digest
moved. Street takes re-filmed on the 12-car set (seed 4, the same drop at tick 1365 throws the van
after, a ground blast before). Then a careful-driver box A/B (BotHand `average`), no code change.

Careful driver (BotHand `average`, 20 m/s), wanted 3, seeds 1-5, final code: box held 4 of 5
chases (0.3, 1.4, 0.3, 1.1 s; before 0 of 5), pressure 0.37 -> 0.36, his hp to cruisers 55.7 ->
63.0, cruisers' own losses 82.4 -> 50.3 (walls 41 -> 21, parked 16 -> 0; into a cruiser 2.5 ->
12.2). In all (wanted 3 escape x10, wanted 2 escape x5, careful x5): the box held in 10 of 20 bot chases, 0 of 20 before.

## Tried and reverted (12:15-12:20): a lift on Dent's thrown car

The souls lane asked for a lift on the thrown car (n40 souls "next" 2). Built it view-only: the
flying card drawn up to 1.4 m up the screen over its own card tinted ink at 45 % as a shadow
(`VehicleBody.lift_m`, set in `DentCarFling.step`). Filmed the seed 4 throw (tick 1355, 2 s): the
van leaves the kerb and lands in the knot within about 6 frames there, so the lift never reads.
Not better at play speed; reverted. The throw's duration (souls tuning) decides whether a lift can
show; that is the souls lane's value.

Smoke (12:20, headless, `--n40=on`): game, quest1, gauntlet, survival, range, city_drive: 6 runs,
0 failed, no SCRIPT ERROR, no frame-time outlier.

## Tried and reverted (12:21-12:30): a gentler right turn for the side-street cruiser

To stop it cutting the pavement corner (seed 2's wanted-3 take): begin the right turn 8 m out
(was 10) and aim 18 m on (was 12). Same ten seeds, wanted 3: box held 0.48 -> 0.31 s (4 of 10
either way), his hp to cruisers 41.1 -> 52.7, own losses 60.3 -> 48.1, pressure 0.34 -> 0.37;
head-ins sent / turned in 23 / 11 -> 16 / 7. The box, the point of it, got shorter: reverted.
