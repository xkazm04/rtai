# n45 city-cost: journal

- **Seen first (headless, 20 s of city drive, seed 1):** about 5.2 ms of script a frame, no single giant. `city_view`, the sim's step,
  `character_rigs`, `vehicle_view` and `city_occlusion` lead. Birds, steam and foot-fight views that nobody sees in a car still draw.
- **Worst thing:** the views of a fight on foot work every frame while Rivet drives.
- **What will be different:** the same picture and the same state hashes, with fewer redraws, cut polygons and flag questions a frame.
  One can tell by the counts of `city_frames` (new bench), by equal hashes each second and by equal stills at fixed ticks.
- **Expected before measuring:** in the drive the crowd and car views, in the chase the cruisers' sensing, in the rain the gauntlet's drawing.
- **Named (seed 1, windowed, 1080p):** no giant, a long tail. See the table in `REPORT.md`.
- **Tried, kept:** questions by area in place of walks over everybody; kerb cars asked a block at a time; the King's strips worked out once a folder;
  flags read once a sim step; crash glass and exhaust redrawn only while they move; shop fronts planned a building a frame, ahead of time;
  umbrellas carried, not redrawn.
- **Fooled three times, all by my own tools:** (1) a spike every 30 frames was `NodeSpans` looking for new nodes, so slow frames are counted in
  runs without it (`--bare`); (2) my batch script ran the new build under the name "old" (an unset variable); those runs are now the measure of
  the noise (4.06 against 4.12 ms, 4.89 against 5.45 ms) and the pairs were run again; (3) `street_ab.mjs compare` called two drives equal when they
  part at tick 0. Mended with a test; every pair in the report was compared byte for byte as well.
- **Not a cost of the game:** a 28 ms frame of `city_view` at tick 133 in the first windowed run did not come back in the next ones (cold disk).
- **Pictures told what hashes could not:** the umbrellas (taken back) and one car in 4 to 5 chase stills (open, see the report).
