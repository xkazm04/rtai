# n45 roof-driver: report

**Now against before**
- At the wheel Rivet sits in his car. Before, he stood whole on its roof for the entire drive.
- He walks to the door and is gone behind it; getting out, one Rivet stands there. Before, there were two of him for about ten ticks each way.
- The food stall is as it was: not built, see below.

## What I expected, and whether it held
I expected to rest the second print (`RivetSeen`), as the brief says. **The cause lay elsewhere.** `ArenaCarSeat.show_rivet` hid his figure at the wheel, and `GhostFormView._hide_rivet` showed it again later in the same frame. He always stood under his car; the print of n44 only made it visible.
I also expected the stall to be the same fault. It is not.

## Earlier work found and used
look-whole (numbers 2 and 12), crowd-upright (saw it twice), n44 seen (the print's rule and why its fill is 70 %), wk 05 GA-21 (the seat that hides him), the door walk (`VehicleDoorView`), `HideTuck` (the hide spot, which already had to work round the same ghost view).

## What landed (no switch, a plain fault)
- The seat leaves its word on his rig and the ghost view keeps to it. Figure, held gun, shadow and print go and come together.
- The print rests while he walks through the car door.
- His walk out of the car is not drawn when the stage draws him already.
- His figure for the walk in is there at once, not up to three ticks late.
- `project/dev/roof_driver/roof_probe.tscn`: ten drives, five ways out, and what is drawn of him each tick.

**Taken back:** nothing. **Not built:** the stall and its switch `--roof-driver-n45`; there is no such row in the flag table. In the city only buildings cover a body (`CityOccluders`), so everybody behind the stall is drawn on it, with the print off too (`stall_print_off.mp4`; officers there. For Rivet himself I read it in the code, he does not stand behind it in that take). An outline print would lie on his own full body. `n45-stall-roof` has the order "who stands behind is behind". Once that holds, his print still lies over the stall at 70 %: then the outline is worth trying.

## See it
`node tools/dev/run.mjs project/dev/bench/city_frames.tscn --windowed -- --drive=chase --drive-heat=3 --drive-seconds=40 --seed=4`

## Measured
`roof_probe`, ten drives, each way out twice: the key standing, the key at speed, blown up, pulled out, car taken away. The hand leaves the car between two ticks; "pulled out" and "taken away" are called by the probe, not by police.

| Ticks, seed 1, normal start | before | now |
|---|---|---|
| at the wheel | 1793 | 1799 |
| of these, printed on his car | 1793 | **0** |
| printed on the car just after getting out | 10 | 0 |
| two of him | 204 | 10 (one tick a drive, both in one spot: not seen) |
| state hashes, all of them together | 569aeff5... | the same |

- Seed 2, normal start: 0 of 1792.
- Seed 2, `--n45=on`: 0 at the wheel, but 88 ticks on the car after one way out: see "Found, not mine".
- The totals at the wheel differ by a few because the probe misses a tick when a frame is slow.
- For one tick as he gets out nothing of him is drawn. In the blown-up car, looked at frame by frame, that is one empty frame.

## State
- **Lint:** all 24 checks passed on the commit of the game code.
- **Unit:** 85 passed in 13 files, `test_crowd_readback` among them. Three new tests; all three fail on the old code.
- **Scenarios:** 14 of 14 passed: `vehicle_doors`, `vehicle_drive`, `car_knocks_rivet`, `city_replay`, `quest_collect_call`, `quest_selftest` and eight of `quest1_*`. The full suites were not run.
- After these runs only the probe's log line changed.

## Written outside my own folders
The brief gave me `rivet_seen.gd`; the cause was not there. `project/features/souls/ghost_form_view.gd`, `project/features/arena/arena_car_seat.gd`, `project/features/vehicles/vehicle_door_view.gd`, `project/features/characters/character_rigs.gd`, `project/boot/city_characters.gd`: a few lines each. Three accepted debt lines (the probe's folder twice, `character_rigs.gd` at 233 lines).

## Found, not mine
- **He gets out into his own car.** `roof_probe -- --seed=2 --n45=on`, tick 1772: he stands on foot 0.4 m from the car's centre until he gets in again, and there the print shows him on it. That is his place in the sim, not the drawing. Without `--n45=on` the same seed does not do it. Not traced further; I would look at `VehicleService.exit`, which without `--car-doors` does not ask whether the door's side is free.
- Thrown out of a blown-up car he stands upright for about five frames before he is drawn falling (`sheet_blown.jpg`).
- After the mend his car is hard to tell from the other sedans (look-whole, number 30). Only the teal soul marks it.

## For the owner
Nothing to decide.

## Still weak
- Motorcycles: Rivet cannot drive one today (the bike is drawing only), so there was nothing to look at.
- A ghost's body standing in for him while he drives was not looked at.
- The mend of the doubled figure is ten ticks long; most players will not notice it. The empty roof they will.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/roof-driver/`.
