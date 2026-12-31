# n45 his-car: report

**Now against before** (the first two with `--his-car-n45=on`, the third always)
- The car Rivet drives wears the thin paper line he wears himself. Before, it was one sand sedan among five.
- One bump leaves dents at the nose, and more damage more dents. Before, both cars were near black after one bump. A burning car keeps its dents.
- When something solid stands at the driver's door he gets out at another side. Before, he could stand in the middle of his own car.

## What I expected, and whether it held
- The way out: held. `VehicleService.exit` chose the spot without looking. `--n45=on` is not the cause, it only drives another way there.
- The clean burning car: only half. The first state is drawn on purpose, as the brief says. But its dents were missing too. The burn's step and the damage share one number, and I believe the engine rounds it (half floats, whole only up to 2048). The stills fit that; I did not prove it in the engine. With the switch on the two travel apart.

## Earlier work found and used
look-whole (28, 30), roof-driver (the way out), n39 keyline (the owner approved the paper line as a try), n39 burn line, n44 seen, `VehicleDoorPath.clear_side`.

## What landed
- **Without a switch, own commit (`bef75a227`):** `VehicleDoorPath.at_once`.
- **`--his-car-n45`, off, drawing only (`584dd99ec`):** `his_car.gd`, the card shader, a few lines in the view. The line fades once he is 9 m away from the car he left.
- `project/dev/his_car/his_car_stills.tscn`: stops a full street and draws the switch off and on.

**Tried and dropped:** a rust tint (easiest to find, but it is the pickup's paint, recolours a taxi he takes and comes near the danger red); lit lamps (gone at a slant, and at dusk every car has them).

## See it
`node tools/dev/run.mjs project/dev/bench/city_frames.tscn --windowed -- --drive=ride --drive-seconds=70 --seed=6 --his-car-n45=on` (the bump comes at about 35 s, the fire at about 41 s)

## Measured
| | before / off | now / on |
|---|---|---|
| `roof_probe`, seed 2, `--n45=on`, six drives: ticks on his own car after getting out | 88 | 0 |
| his distance from the car's middle at tick 1772 | 0.4 m | 5.0 m |
| `roof_probe`, seed 1, normal start, five ways out: the same ticks | not run again | 0 |
| state hashes, seed 6, `--drive=ride`, 45 s (bump and fire in it), 46 lines | bf7051db | the same |
| one blind reader, rain, 400 px: how sure which car is his | 6 of 10 | 9 of 10 |

The reader saw both pictures one after the other, the one without the line first, so the second answer is not independent. Frame time was not measured.

## State
- **Lint:** all 24 checks passed on the commit of the game code.
- **Unit:** 54 passed in 8 files, `test_crowd_readback` among them; 7 of them are new.
- **Scenarios:** 16 of 16: `vehicle_doors`, `vehicle_drive`, `vehicle_carnage`, `vehicle_yield`, `car_knocks_rivet`, `city_replay`, `quest_collect_call`, `quest_selftest` and all eight `quest1_*`. Full suites not run.

## Written outside my own files
`vehicle_door_path.gd`, `vehicle_service.gd` (the way out), `vehicle_view.gd`, `vehicle_cards.gd`, `vehicle_cards.gdshader`, `docs/decisions.md`, one flag row, two accepted debt lines (the probe's folder). `vehicle_damage.gd` was mine to change and is untouched: what the sim counts stays.

## What a player will not notice
The mended way out, unless they stop with the door at a wall or a post. The step from 12 to 35 lost is small.

## For the owner
Switch it on? I recommend yes.

## Still weak
- On the cream pavement the line is hardly seen; there only the ink outline and the teal dot help. In rain it is faint at 400 px.
- The reader called the line "a bit sticker-like" on the dark street.
- A bump from behind also dents the nose: the card does not know where it was hit.
- That the line goes when he walks away is tested, not filmed.
- The arena and the quest stages draw their cars elsewhere (`vehicle_stage_cards.gd`) and keep the old look.
- With something at the door he can come out up to 5 m from the car's middle, at its nose or tail, in one step.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/his-car/`.
