# n45 city-cost: journal

- **Seen first (headless, 20 s of city drive, seed 1):** about 5.2 ms of script a frame, no single giant. `city_view`, the sim's step,
  `character_rigs`, `vehicle_view` and `city_occlusion` lead. Birds, steam and foot-fight views that nobody sees in a car still draw.
- **Worst thing:** the views of a fight on foot work every frame while Rivet drives.
- **What will be different:** the same picture and the same state hashes, with fewer redraws, cut polygons and flag questions a frame.
  One can tell by the counts of `city_frames` (new bench), by equal hashes each second and by equal stills at fixed ticks.
- **Expected before measuring:** in the drive the crowd and car views, in the chase the cruisers' sensing, in the rain the gauntlet's drawing.
