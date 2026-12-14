# n40 vehicles: report

Flag: `--cars-n40` (default off, `sim: true`). It is also on under `--n40=on`, and an explicit
`--cars-n40=off` wins over the umbrella. With both off the game is the same as n39: no scenario
digest moved. Nobody has played any of this by hand. What I say about feel comes from two seeded test
drivers, scripted takes, and films I watched frame by frame.

## Design note in three lines

- **Cruisers wrecking themselves: the cause, now found.** The city's kerbs are lined with 1 m props
  and 5 m parked cars (`C_PROP` cells). The n39 cruiser never looked for walls straight ahead. It
  checked its swerve lines and its trail shortcut only every 2.5 m, along thin lines. So it drove into
  parked cars at 15 to 22 m/s. Round 4 got worse because the thinned street is faster, not because of
  a new bug.
- **The fix.** The cruiser now checks the full width of its hull every metre, straight ahead too (unless
  it is turning hard). It leaves the trail for Rivet's car only when its hull fits round the corner.
  The flank overtakes only in a lane that is clear.
- **The other two items.** A chase that starts during play now falls to the gfx lane's `city_chase`
  dusk. The worst car moment on film was the car blowing up with Rivet standing inside the flames;
  now the blast throws him clear and knocks him down.

## How it plays and looks against main (`--n40=on` with `--cars-n40=off` is n39)

- **A chase.**
  - n39: the cruisers chased him into the kerb lane and crashed out. Two thirds of their losses were
    their own, so the chase died by itself and new cruisers had to be sent. Most of those crashes
    happened 25 to 35 m behind him, off screen.
  - Now they swerve round parked cars or brake, and stay on him. A cruiser is within 15 m of him
    clearly more often. The police, not the kerb, decide the chase, and they wreck him more (his hp
    lost to cruisers: 32 -> 43 on seeds 1-5, 27 -> 73 on seeds 6-10).
  - Chases end at the same time or a few seconds sooner, for both test drivers (table below).
- **Dusk.**
  - When wanted 2+ finds Rivet at the wheel, the page darkens over 2.5 s.
  - Halfway through, the headlight cones, street lamps and shop windows come on. The cruisers glow
    police blue.
  - 3 s after the heat is gone, the sky rises back to day over 6 s.
  - If the world ends mid-chase (a restart, the menu), the next one still starts by day.
  - An explicit `--sky-n39=day|dusk|rain` still wins.
- **The blow.**
  - n39: when the car he sits in blew, Rivet appeared standing in the wreck's flame and smoke and
    stayed there, untouched.
  - Now the blast throws him 3.4 m clear onto open ground, never into a wall or a car. He slides in the
    knockdown pose, lies 1.2 s and gets up beside the burning wreck. No hp is lost: the free-roam city
    has none for him.
- **Still the same:** the handling, the crash (glass, smoke, the jolt), and the fuse's burn line and
  timing. They read well on film and were left alone. The pin burn timing, the traffic share of 0.4
  and the squad car seat are untouched.

## What landed

| commit | what the player gets |
|---|---|
| `5c43679ec` | Cruisers see the kerb's parked cars and props at their hull's width (`VehiclePursuitSense`, wired into `VehiclePursuitAvoid` and the trail's shortcut). A chase that starts in play falls to dusk (`VehicleChaseSky`). Adds the flag, the dev cruiser trace and tests. |
| `bd061b0a3` | A cruiser leaves the trail for his car only when its hull clears the corner (`open_to`). |
| `2b3961b16` | The blast throws Rivet clear, knocked down (`VehicleBlastExit`, world hook `fling_driver`, `CityChase.fling`). |
| `c32f66a70` | The flank overtakes only in an open lane. Otherwise it shadows him 11 m back (`VehiclePursuitBox`). |
| `f7113ae93` | A chase's dusk never outlives its world. |
| `63e13cecc` | Dev: `chase_probe --chase-calm=<s>` drops the heat at a set second, to film the dusk rising. |
| `974799160` | `features/vehicles/README.md` lists the n40 files. |
| `5c91110e5`, `e7eee72a6`, `95ec370bb`, `e73c39b77`, `b32fb6de4` | Journal and report: the reverted tries, the check on fresh seeds, the close, a correction. |

**Tried and reverted.** A, B and C were measured on the same five seeds:
- **A**: walk the straight-ahead check along the arc the steering makes.
- **B**: keep the straight-ahead check on at every steer.
- **C**: a stickier on/off threshold on that check.

Each aimed at the last big cruiser crashes. In those, the trail steers at about the threshold, so the
check switches on and off every tick and the swerve cancels itself. Each variant was worse on the
cruisers' own losses per minute (gate 73, A 106, B 142, C 112).

A fourth try after the close, **D** (hold a swerve 0.5 s), was worse on ten seeds: 49 -> 179 a minute.

I also traced why the box never holds: the flank cannot outpace a car at its top speed. That is a
design call (below), not a fix, so I did not build it.

## See it in one command

```
node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed -- --seed=2 --n40=on [--cars-n40=off]
node tools/dev/run.mjs project/dev/n39_vehicles/car_reel.tscn --windowed -- --car-reel=crash --n40=on
node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed -- --seed=3 --n40=on --chase-calm=9 --chase-seconds=24
```

In the game: `--drive-start=toner_room --n40=on`. Key 1 gets in; a chase starts at wanted 2.

## Numbers (`chase_probe`, the escape driver, `--n40=on`, wanted 3, 60 s; baseline `--cars-n40=off` = n39)

| per chase | n39 (seeds 1-5) | final (seeds 1-5) | n39 (fresh seeds 6-10) | final (fresh seeds 6-10) |
|---|---|---|---|---|
| hp the cruisers lost on their own | 217.7 | 44.3 | 146.2 | 21.1 |
| of it on walls, props and parked cars (first 16 hits) | 140.7 | 11.8 | 104.7 | 5.8 |
| a cruiser within 15 m of him (share of the time) | 0.17 | 0.27 | 0.36 | 0.42 |
| Rivet's hp to cruisers | 32.4 | 42.7 | 26.6 | 72.7 |
| seconds until it ends (the ended ones) | 39.7 (4 of 5 ended) | 34.8 (5 of 5) | 28.4 | 29.5 |

- On seeds 6-10, which I did not build on, the cruisers lost less per minute on every seed: 105 -> 0,
  139 -> 21, 308 -> 6, 361 -> 0, 428 -> 100.
- By step (seeds 1-5, their own losses a chase): n39 217.7, kerb sense 99.9, `open_to` 74.2, flank
  lane 44.3.
- Careful driver (BotHand `average`), n39 -> n40:

  | | seeds 1-5 | seeds 6-10 |
  |---|---|---|
  | the cruisers' own losses | 178.7 -> 104.3 | 85.5 -> 46.8 |
  | pressure | 0.33 -> 0.36 | 0.41 -> 0.50 |
  | his hp to cruisers | 21.9 -> 41.0 | 56.8 -> 31.0 |
  | seconds to the end (the ended ones) | 39.1 -> 31.5 | 26.1 -> 24.0 |
  | how chases end | 2 caught, 3 wrecked -> 4 wrecked, 1 running | 5 wrecked -> 3 wrecked, 1 caught, 1 running |

- Correction: my journal's first careful-driver line gave 25.0 s. That figure averaged in a chase
  that never ended. Here only chases that ended are averaged.
- The box: 0.0 s in every run, before and after, in traffic and on open road.
- **Cost (measured):** the cruisers' road sense costs about 150 µs per cruiser per tick, against 22 µs
  in n39. That is 465 cell lookups instead of 44, timed against a counting stand-in world. With two
  cruisers it adds about 0.3 ms per sim tick while a chase is on.
- The n39 baseline (`--cars-n40=off`) reproduces n39's round-4 tally exactly (218 / 141), so this
  probe measures the same thing n39 measured.

## Shared edits

- `project/boot/city_vehicle_world.gd`: one line in `make_view` mounts `VehicleChaseSky`. The world
  hook `fling_driver` passes to `CityChase.fling`. Debt accepted, 211 -> 216.
- `project/boot/city_chase.gd` (this lane's own glue from n39): `fling`, which sets the city body's
  existing car-hit knockdown fields. `features/bodies/rivet_body.gd` itself is not touched.
- `project/data/tables/launch_flags.json`: the `cars_n40` row; the `chase_probe` row's note gains
  `--chase-calm`.
- `docs/decisions.md`: three DECISION lines.
- `tools/debt/accepted.jsonl`: five lines (the boot hooks, the dev trace and probe,
  `vehicle_pursuit_drive.gd` 200 -> 203).

## Digests and checks at the end

Run at `974799160` plus this report:

- **Lint:** `node tools/lint/lint.mjs` passes all 23 checks over 3648 GDScript files. The
  debt-ratchet is green after five accepted lines.
- **Unit:** `node tools/tests/run_unit.mjs --changed=int-n40` gives 1147 passed, 0 failed, 0 skipped
  (14 leaking scripts, all on the allowlist). The earlier full-suite run at `5c43679ec` (forced by the
  flag table) gave 7457 passed, 0 failed, 3 skipped.
- **Scenarios:** `node tools/tests/run_scenarios.mjs --changed=int-n40` ran 52 of 52 and no digest
  moved. One time budget, `city_chase.nav_max_us`, was 8525 against a 2000 limit while 7 other runs
  were going. It was marked CONTENDED and not judged, because the machine never went quiet for
  5 minutes. That scenario is the sim's own n18 chase, and my code does not run with the flags off.
  The same suite at `c32f66a70` passed 52 of 52 with every budget judged.
- **New tests:** `test_cars_n40_kerb` (7), `test_cars_n40_box` (4), `test_cars_n40_blast_exit` (3),
  `test_cars_n40_chase_sky` (4).
- Nothing of mine is left running.

## Takes worth the owner's two minutes (`C:\Users\kazda\kiro\gtai-masters\n40\vehicles\`, `frames.json` has the order)

1. `r1_chase_before_after.mp4`: the chase on seed 2, n39 | n40, side by side. Broad day and cruisers
   left behind | dusk falling, cruisers glowing blue beside him. Still: `r1_chase_day_vs_dusk_8s.png`.
2. `r2_blast_before_after.mp4`: the car blows with him in it. n39 stands him in the flames; n40 throws
   him onto the road, down, and up. Frame by frame: `r2_blast_after_seq.png`, `r2_blast_before_seq.png`.
3. `r3_pin_dusk_blow_fling.mp4`: a whole chase under `--n40=on`. Dusk, the PIT into the kerb, the pin,
   the crew's rounds light the fuse, the blow, Rivet thrown out among the cruisers.
4. `r4_chase_dusk_falls_and_rises.mp4` (and `.png`): dusk by 3.5 s; the heat let go at 10 s; day again
   by about 19-21 s.

## Calls for the owner

1. **The chase presses harder now, through the police's own driving.** Cruisers that no longer
   crash out stay on him. Pressure rises for both test drivers on both seed sets (0.17 -> 0.27,
   0.36 -> 0.42, 0.33 -> 0.36, 0.41 -> 0.50), and chases end at the same time or a few seconds sooner.
   His hp lost to cruisers rises for the careless driver (32 -> 43, 27 -> 73). For the careful driver
   it is mixed (22 -> 41, 57 -> 31). *Recommendation:* play three chases at wanted 2-3 before
   touching anything. If it is too much, cap the pack, not the damage: `MAX_CARS` 2 -> 1 at wanted 2.
2. **Should the box be a real move?** The flank is designed to overtake and pull in front, but it
   cannot outpace a sedan at top speed, so the box has never once happened, in n39 or now.
   *Recommendation:* let the flank come in from ahead instead (a cruiser dispatched into his street
   from a side road, the squad lane's cordon style), rather than giving cruisers more speed.
3. **The headlight cones at dusk are big, flat grey wedges** (the gfx lane's `headlight` light in
   `lights.json`; the cruisers use the same kind). In the chase takes they cover a car's length of
   road ahead of every car. *Recommendation:* the gfx lane looks at them in `r1_chase_day_vs_dusk_8s.png`;
   a shorter, softer cone would read as light, not paper.
4. **A chase starts dusk mid-play in every city mode, quest 1 included.** *Recommendation:* keep it
   (it is the place's own sky, and day comes back 3 s after the heat goes). If a quest beat must stay
   in daylight, that beat names `--sky-n39=day`.

## Still weak (what a player would still notice) and what I would do next

- **Cruisers still crash into each other and into traffic.** They still lose 21 to 104 hp a chase on
  their own, depending on the driver and the seeds (n39: 86 to 218). The worst remaining cases,
  traced:
  - The trail steers right at the straight-ahead check's on/off threshold, so the swerve switches on
    and off every tick and cancels itself.
  - At a corner, a full-lock cruiser's wheel lags and it runs on straight into a crossing car.
  - The three fixes I tried were worse (see "Tried and reverted"). After the close I tried a fourth,
    holding a swerve for 0.5 s. On ten seeds it was clearly worse (their own losses 32.7 -> 106.7 hp a
    chase, pressure 0.35 -> 0.26), so I reverted it. The flicker acts as a soft brake.
  - Next: plan the corner as a whole instead of patching the swerve. The trail should hand the cruiser
    a lane to take through the junction, and the avoid should only brake.
- **The box never holds** (call 2).
- **Crews still pop out by the sim's rule**: they don't open the door or drag him out. That is the
  roam and squad lanes' fight on foot.
- **The siren is still one sound bed** following the nearest cruiser, not a positioned sound per cruiser.
- **The cruisers' road sense costs about 0.3 ms per tick during a chase.** If it shows in the Steam
  Deck numbers, check only as far ahead as the cruiser needs to brake.
- Nobody has held the stick on any of this.
