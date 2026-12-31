# n45 his-car: journal

- **02:15 Out into his own car.** Cause: `VehicleService.exit` put him 2 m from the car's middle on the driver's side and never
  asked what stands there. On seed 2, tick 1770, a solid cell stands there; the stage pushes him out of the cell, on the
  other side of it, and that is the middle of the car (0.42 m). Not `--n45=on` itself: that only drives another way.
  Mended without a switch (`VehicleDoorPath.at_once`): a blocked door sends him to the first open side, as the timed doors
  already did. Same seed: 5.0 m from the middle, 0 of 88 ticks on the car.
- **What I see in the pictures of look-whole (28, 30):** five sand sedans, one of them his. **The worst:** the bump. One knock,
  and two sand cars are black; a player reads "wreck" and gets out of a car that still drives.
- **What will be different:** his car can be pointed at in a picture 400 px wide; a car after one bump still has its paint.
