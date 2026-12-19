# n41 Throne · Keep the painted car for play

## How it looks now

- At 55° the wheel arches turn under the gold trim and the front bumper separates from the grille. The near rider has a board under his boots. The painted King still leads the silhouette.
- At 70° the roof fills most of the car. The narrower steps and rounded corners make the shape cleaner at a stop. During the turn the eye still goes to the same crown and cape.
- The mesh takes about 120 draw calls out of this fight. Its timing result changed direction between pitches and it used more video memory.

## Design note

The isolated study replaces the walls and roof through one instance callback on the King's body view. The ordinary arena never sets it. No flag, sim, timing, input, stats or replay change. The car is generated from triangles. It has a raised deck, chamfered corners, four open arches, flared mudguards, running boards, bumpers and four independently mounted wheels sharing one mesh. A spatial shader applies the existing p55 panel cuts, ink edges, stepped lighting and local grain. The existing rigs, seat, shadow, heading and spring motion remain in the arena.

The square 640 px transparent SubViewport uses an orthographic camera. XZ match the street. The cast measures distance at 48 px/m and ViewMode lifts at 32 px/m. A first pass missed the roof by 16.24 cast pixels at 55°. Scaling vertical travel by 32/48 fixed this. Tests project both roof anchors at four headings, three leans and both pitches to within 0.001 cast pixels. The wheel centres follow the game's tyre marks. Suspension uses the original shear, with no physics bodies. Authoring and checks took about a quarter hour of agent wall time including import and capture. The art already existed. There is no comparable time log here for the original stack.

## Run it

From this checkout, remove --bot=boss to take control. Substitute --view=tilt70 for 70°. Use project/dev/arena/arena.tscn for the control.

```sh
node tools/dev/run.mjs throne_arena --windowed --boss=king --bot=boss --seed=2 --rigs --view=tilt --boss-cam --n40=on --ppm=32
node tools/film/take.mjs throne_arena --out=build/throne.mp4 --unit=tick --from=760 --frames=336 -- --boss=king --bot=boss --seed=2 --rigs --view=tilt --boss-cam --n40=on --ppm=32
node tools/tests/run_unit.mjs --select=test_throne_model,test_king_car_walls,test_king_car_drive,test_king_car_lean,test_king_car_shunt,test_king_car_slew,test_king_car_tells,test_king_beats
```

## Evidence

- 40 focused GUT tests passed in eight scripts. The new checks in `project/tests/unit/test_throne_model.gd` cover geometry, wheel contact, paint, projection and isolation. The windowed combo smoke reached tick 130 with the mesh attached.
- Two 60 fps pairs at 1280 × 720 from the same seed. The masters show the central 360 rows of each fight at native pixel scale with the stack above the mesh. The car starts braced, launches around tick 810, brakes near 900 and faces back by 1000. The comparison still enlarges tick 846. For the per-tick comparison, add --film-dir=<absolute-directory> after the game flags on each film command. All 1,096 film probe rows and recorded events matched between renderers at each angle. This checks probe data only. No human play or replay hash comparison.
- A separate pair per pitch used the arena frame recorder with --frames=<absolute-json> --frames-ticks=1100, D3D12, 1280 × 720, fixed 60, vsync off, dummy audio, 1,111 logged frames per run. Order was stack then mesh at 55°, reversed at 70°. Wall times use the recorder's settled summary. Draw calls use the median after frame 100. Measurements include other work on the machine.

| View | Body | Median ms | p99 ms | Median draws | End video MiB |
| --- | --- | ---: | ---: | ---: | ---: |
| 55° | Stack | 15.56 | 25.78 | 610 | 905.9 |
| 55° | Mesh | 15.25 | 21.86 | 490 | 930.5 |
| 70° | Stack | 17.01 | 26.50 | 651 | 969.1 |
| 70° | Mesh | 17.42 | 29.45 | 531 | 987.5 |

## Still weak

- At 70° most wheel detail disappears. The original has a stronger black outline. In successive turn frames the mesh roof lines looked steadier, but the fine gold edges still sparkle. This is a visual read.
- The board sits under the near rider in the comparison. As the body leans hard the feet can drift against its edge. The riders still use the existing painted depth order.
- Both renderer runs reported one orphan, one CanvasItem leak and 260 resources still in use at shutdown. The mesh added seven live nodes and 18–25 MiB at the end of these runs. A quiet repeat is needed for a performance claim.

## Calls for the owner

- Replace the painted car? I recommend keeping the stack in normal play. The biggest gain is the 55° wheel profile in close-up. The current view keeps the stronger silhouette at both angles.
