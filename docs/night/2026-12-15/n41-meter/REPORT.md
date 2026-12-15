# One more block

## How it plays now

- Take a yellow cab west. Brake at the first payphone and get out for 100 points, or drive past it and risk everything for 200.
- Stay by the phone on foot for three quarters of a second to bank the fare. Wreck the cab and you have up to eight seconds to deliver the loose meter on foot. Losing a street fight, changing cars or running out of time ends the run with zero.
- A chequered receipt splits the trip into driving, the first stop and time on foot. Restart for a fresh attempt. Points stay in this scene.

## Play it

Run from the meter branch. Use seed 2 for the filmed route. The integration umbrella can replace both switches.

```sh
node tools/dev/run.mjs project/dev/meter/meter.tscn --windowed --timeout=600 -- --n40=on --meter-n41=on --seed=2
```

By default W drives the west-facing cab, S brakes, A and D steer, and 1 enters or exits. On foot use WASD and hold Space to sprint to the red diamond. Press Enter at the receipt to restart. The prompts follow the input bindings. The lane flag defaults off and only this scene installs the trial.

## What landed

- `project/dev/meter/meter.gd` runs the existing World, VehicleService and RoamStage. The trial replaces the cash panel with a ticket. It hides the seated cast rig after the ghost view restores it, and suppresses the extra city door rig that duplicated Rivet on ejection.
- `project/dev/meter/cab_meter.gd` runs after the stage. It reads the actual taxi seat, wreck state and Rivet's survival every tick. Only progress toward the current stop earns points, so backtracking cannot farm them. Driving 12 m west of phone one after reaching it commits the second leg. A wreck keeps the fare already earned. The drop only reads position. It makes no Patch call, wallet change, checkpoint or profile write.
- `project/data/tables/meter.json` sets the 35-second route on District 01, from (825, 202) to the phones at (756.369, 197.3) and (619.792, 197.3). The trial uses a 24-car civilian traffic target. At 120, one straight-line run spent about 20 seconds pushing against a car. The lower number preserves traffic and still allows jams. Police settings, heat and soul locks are unchanged.
- The trial, controls for reproducible takes and HUD are dev-only. The dev line increase is recorded in `tools/debt/accepted.jsonl` for review by 31 December. The launch rows, PO strings and route data live in the regular data tree.

## Evidence

Seed 2, fixed 60 Hz. The counts below are ticks. Choice counts time seated within 12 m of the first phone, including any fuse delay there. Drive counts the rest of the seated time, including the opening 30 ticks at rest. Foot includes waiting and banking.

| Take | Drive | Choice | Foot | End tick | Outcome |
| --- | ---: | ---: | ---: | ---: | --- |
| bank | 267 | 82 | 85 | 434 | 100 banked |
| double | 597 | 47 | 87 | 731 | 200 banked |
| salvage | 264 | 235 | 154 | 653 | 100 salvaged |
| loss | 264 | 235 | 480 | 979 | 0 expired |

The pilot in `project/dev/meter/meter_pilot.gd` supplies normal tick input. Salvage and loss start a damaged cab with a parked van ahead to stage the collision. The fuse, blast, ejection and sprint are the game's. The loss pilot stands still after the blast. The same setup on seed 1 hit a traffic car sooner and saved 45 points. Seed 3 also paid 200 on the double route.

The review takes are silent 1280 × 720, 60 fps, with a hold at the receipt. I inspected play-scale frames. The wreck film joins salvage to the final two live seconds and receipt of loss. For bank, double, salvage and loss respectively the starts and frame counts were 150/388, 220/610, 217/535 and 860/201. Example command follows.

```sh
node tools/film/take.mjs project/dev/meter/meter.tscn --tree=. --out=build/bank.mp4 --unit=tick --from=150 --frames=388 -- --n40=on --meter-n41=on --meter-take=bank --seed=2
node tools/tests/run_unit.mjs --import --select=test_cab_meter,test_payphone_router,test_vehicle_service,test_roam_pocket
```

All 23 lint checks passed on f587dccfb. The 37 passing GUT tests include 10 in `project/tests/unit/test_cab_meter.gd`. They check the two generated payphone props, single payout, fresh attempts, expiry, partial salvage, interrupted drops, death, replacement cars and state bytes. The 434-tick bank recording and the 653-tick salvage recording both replayed identically in this scene. A separate windowed harness pressed the accept action after the 100-point receipt and saw a new scene instance with score, fare, result and drive ticks all zero.

## Still weak

- At full speed the first decision lasts just 47 ticks on the pilot's line. The first brake deserves a hand test. The pilot takes no evasive action in a traffic jam.
- The loose meter is indicated on the ticket and prompt. There is no separate carried prop. The films use scripted inputs and do not test a human under police pressure.
- Free roam logs shutdown leaks. At 434 ticks headless I saw 159 resources left in both modes and 469 ObjectDB instances with the trial off versus 473 after banking. The windowed restart probe also reported a CanvasItem RID on exit. Repeated restart memory use needs checking before promotion.

## Calls for the owner

1. Keep the two-stop trial? I recommend a hand test on seed 2 before adding any more stops. Brake on the first attempt and try passing the phone on the second.
2. Keep the salvage run? I recommend yes. The meter surviving the wreck gives the player a reason to run for the phone.
