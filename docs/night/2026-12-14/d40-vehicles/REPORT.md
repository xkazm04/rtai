# d40 vehicles: report (day run, 2026-12-14)

Flag: everything sits behind the existing `--cars-n40` (on under `--n40=on`; an explicit
`--cars-n40=off` wins), off by default. With it off the game is main: no row, rule or digest
moves. Nobody held a stick; what is said about play comes from the chase probe's escape driver,
the gauntlet's average bot (souls and squad gauges) and takes I looked at frame by frame.

## Design note in three lines

- **The box** never happened in n39/n40 (0.0 s in every chase): the flank had to pass a sedan at
  its top speed. Now the second cruiser comes in from a side street ahead of him and pulls into
  his lane before he reaches the junction; cruisers are no faster, MAX_CARS and damage unchanged.
- **More street cars**: the gauntlet parked 6 cars in 3 of 8 segments; Dent and the squad said the
  street was their limit. Now every segment parks 1-4 (12 added), none on a zebra, a landmark floor
  or just past a block gate. The city curb is left as baked (a DECISION line says why).
- **Next worst in the chase**: with two cruisers on his line more often they ran into each other;
  a headway rule halves that.

## What landed

| commit | what the player gets |
|---|---|
| `ee90de39f` | every gauntlet segment parks more cars under the n40 cars (`street_cars_n40` rows added after each segment's own; `VehicleCombatRules.street_rows`, one hook line in `GauntletCars`) |
| `f5f651006` | the flank comes in from a side street ahead of him and runs the box (`VehiclePursuitHeadIn`, `VehicleHeadInSpot`; hooks in `VehiclePursuit._send`/`track`, `VehiclePursuitDrive._aim`); `chase_probe --chase-head-in=off` is the A/B |
| `68590e688` | the side-street cruiser starts its turn early enough to land in his lane (round 1 swung into the far kerb) |
| `37b6725f0` | dev: the chase probe writes when each box began (`box_at_s`) and the head-in cruisers' ids |
| `77ca6d1b4` | a hunting cruiser keeps 7 m + 0.7 s of headway behind another in its lane (`VehiclePursuitGap`) |
| `137e00858` | the added street cars stay off the landmark floors (a van stood in the market stalls, two cars on the kiosk square, seen on film) and out of a segment's first 8 m past the gate |

**Tried and changed:** the head-in's first turn (4 m from his centre line at 8 m/s) put cruisers in
the far kerb: own losses 44 -> 98 hp a chase; round 2 (10 m right turn, 6 m left, 7 m/s) kept.
Junctions read from the sim's 8 m tiles needed a 21st public method on `VehicleWorld` (gdlint
refused it); they are read from the 1 m cells now. Street rows: 18 -> 15 -> 12 (see numbers).
**Reverted:** a lift on Dent's thrown car (the souls lane's ask): the card drawn up to 1.4 m over
an ink shadow. On film the van leaves the kerb and lands within about 6 frames, so the lift never
reads; not better, reverted (the throw's duration is the souls lane's value).
A gentler right turn for the side-street cruiser (8 m out, aim 18 m on) shortened the box
(0.48 -> 0.31 s on the ten seeds): reverted.

## See it in one command

```
node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed -- --seed=3 --chase-heat=2 --n40=on [--chase-head-in=off]
node tools/dev/run.mjs soul_take --windowed -- --seed=4 --bot=average --start-loadout=ghost_dent --pick-filter=ghost --n40=on [--cars-n40=off]
```

In the game: `--drive-start=toner_room --n40=on`, a chase at wanted 2-3; the gauntlet with `--n40=on`.

## Numbers

**The box** (chase probe, escape driver, `--n40=on`, 60 s; before = `--chase-head-in=off`, n40's
trail spawn; pairs back to back on a shared machine):

| per chase | before | final |
|---|---|---|
| wanted 3, seeds 1-10: box held | 0.00 s, 0 of 10 chases | 0.48 s, 4 of 10 |
| wanted 2, seeds 1-5: box held | 0.00 s, 0 of 5 | 1.06 s, 2 of 5 (4.0 s, 1.3 s) |
| wanted 3: pressure (a cruiser within 15 m) | 0.35 | 0.34 |
| wanted 3: his hp to cruisers | 57.7 | 41.1 |
| wanted 3: cruisers' own losses | 32.7 | 60.3 |
| wanted 3: of it into another cruiser | 4.1 | 12.4 (25.3 before the headway rule) |
| wanted 2: pressure / his hp / own losses | 0.28 / 15.7 / 63.1 | 0.32 / 23.5 / 73.9 |
| wanted 3, careful driver (BotHand `average`), seeds 1-5: box held | 0.00 s, 0 of 5 | 0.62 s, 4 of 5 |
| careful driver: pressure / his hp / own losses | 0.37 / 55.7 / 82.4 | 0.36 / 63.0 / 50.3 |

The second cruiser now always comes (the trail spawn often never found 44 m of trail), so more
cruisers are in a chase (2.6 -> 4.2 sent at wanted 3) and their own losses rise with them; per
cruiser sent it is 12.6 -> 14.4. Where the box fails: he turns off before the junction (the cruiser
is taken back out of view, 4 of 14 in round 2), or a cruiser hits traffic in the side street.

**Street cars** (gauntlet, `--n40=on`, average bot, three seeds each; before = `--cars-n40=off`):

| | before (6 cars) | final (+12) |
|---|---|---|
| Dent's car bombs / presses (soul_take, Dent alone, seeds 3 4 5, six waves) | 8 / 32 | 14 / 25 |
| presses with a car within 12 m | 8 / 32 | 17 / 25 |
| squad car takes, five waves (squad gauge, seeds 39 7 2026, mean) | 6.0 | 18.3 |
| ticks to clear five waves (mean) | 6122 | 7176 (+17 %) |
| Rivet hp lost, five waves (mean) | 127 | 124 |
| draw calls, gauntlet seed 39 (windowed, mean / max) | 443 / 647 | 473 / 691 |
| frame p99, two pairs, shared machine | 21.4, 27.0 ms | 27.5, 21.3 ms |

The intermediate sets: +18 gave 17/24 bombs, +19 % ticks, +24 % hp lost; +15 gave 15/23, +9 %,
+7 %. The pace cost scatters with three seeds a column; the hp lost is back at the before.

## Shared edits

- `project/features/gauntlet/gauntlet_cars.gd`: one line (`_rows` from `street_rows(CarsN40.on())`).
- `project/dev/n39_vehicles/chase_probe.gd` (n39 vehicles dev, this lane's): `--chase-head-in`,
  `head_in`, `head_in_ids`, `box_at_s`; `launch_flags.json` `chase_probe` row note.
- `project/data/tables/vehicle_combat.json` + schema: the `street_cars_n40` block.
- `docs/decisions.md`: three DECISION lines. `tools/debt/accepted.jsonl`: seven lines
  (`vehicle_pursuit.gd` 197 -> 212, `vehicle_pursuit_drive.gd` 203 -> 208, the probe's dev lines;
  the `city_vehicle_world.gd` line from the dropped `tile()` try is unused: that file is untouched).

## Digests and checks at the end

Run at `137e00858` (code final; later commits are docs only):

- **Lint:** `node tools/lint/lint.mjs` passes all 23 checks over 3735 GDScript files; the
  debt-ratchet is green with the seven accepted lines.
- **Unit:** `node tools/tests/run_unit.mjs --changed=main`: 365 passed, 0 failed, 0 skipped
  (26 leaking scripts, all on the allowlist). New tests: `test_cars_d40_head_in` (6),
  `test_cars_d40_gap` (4), `test_street_cars_n40` (4).
- **Scenarios:** `node tools/tests/run_scenarios.mjs --changed=main`: 38 of 38 passed, headless; no
  digest moved (everything sits behind `--cars-n40`, off by default). No budget was marked
  CONTENDED.
- **Smoke:** `node tools/night/smoke.mjs --only=game,gauntlet,survival,city_drive,range,quest1
  --arms=on` (headless, `--n40=on`): 6 runs, 0 failed, no SCRIPT ERROR, no frame-time outlier.
- Nothing of mine is left running.

## Takes worth the owner's two minutes (`C:\Users\kazda\kiro\gtai-masters\d40\vehicles\`, `frames.json`)

1. `box_after_s3_w2.mp4` | `box_before_s3_w2.mp4` (and the `_sheet.png` stills): chase seed 3,
   wanted 2, 17-27 s. A cruiser comes up the side street, turns into his lane ahead of him at the
   junction and he ends up on its bumper; before, open road ahead the whole time.
   `box_after_s2_w3.mp4` (+ sheet): the same at wanted 3; he turns after the cruiser and drives on
   its bumper down the side street.
2. `street_dent_after_s4.mp4` | `street_dent_before_s4.mp4`: gauntlet seed 4, the same Dent drop at
   tick 1365. After: the barricade segment parks four cars, the van wears the brackets and flies
   into five cops, four die in the fireball. Before: bare kerbs, a ground blast.

## Calls for the owner

1. **The box, by hand.** It now happens in 10 of 20 bot chases (0 of 20 before; 4 of 5 for the
   careful driver), short (0.1-4 s); pressure held, his hp to cruisers moved both ways (escape
   driver 57.7 -> 41.1, careful driver 55.7 -> 63.0). *Recommendation:*
   play three chases at wanted 2-3 with `--n40=on`; if a cruiser pulling in ahead reads as unfair,
   `chase_probe --chase-head-in=off` shows the before, and the lead time (`VehicleHeadInSpot.LEAD_S`)
   is the one value to move, not speed or damage.
2. **The street is slower with cars.** Fights take about a sixth longer (cops at a car fire over it,
   Rivet's rounds stop at it: the squad's n40 rule) for nearly twice Dent's throws and three times the
   cover at cars. *Recommendation:* play one gauntlet run with `--n40=on`; if it drags, the lever is
   the squad's car rule (who may fire over a car), not fewer cars (a lighter set cost the same pace).
3. **A wave can run to its 90 s timeout at a block gate** (found here, not caused by cars):
   with the claw-only Dent bot, a ranged robot stood 8-13 m past the gate where Rivet cannot go.
   *Recommendation:* the gauntlet or squad lane keeps foes inside the block (the pit's bounds) while
   a wave is on; play Dent alone once to see if a person hits it.

## Still weak

- The box is short and needs a junction 40-120 m ahead with the right timing; a driver who turns
  every block rarely meets one.
- Cruisers still lose 60 hp a chase on their own (walls 22, traffic 21); the head-in adds cruisers,
  so more of them crash than in n40.
- The side-street cruiser can cut the pavement corner on its way in (seed 2's wanted-3 take): the
  sidewalk is open ground to the cars: a right turn begun 10 m out aims straight at a point 12 m
  into his lane, a line that crosses the inner corner. Tried at the end: begin at 8 m and aim 18 m
  on; the box got shorter (0.48 -> 0.31 s, same ten seeds), reverted. Next: keep the turn and make
  the corner's pavement count for the cruiser's line (a kerb cost in `VehiclePursuitSense`).
- The city curb parks as baked (1.5 cars a 30 m kerb); Dent in free roam is not helped by this lane.
- Street pace: +9 to +19 % per three seeds; the stalls at the block gate above.
- Added cars use the card art index by count (`parked.size() % 8`), so a "sedan" row can draw as a
  van; the row `kind` sets the handling only.
