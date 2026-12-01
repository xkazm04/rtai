# RTAI n35, lane armedrun: report (2026-12-01)

Branch `n35-armedrun`, slot `gtai-wt/n35-armedrun`, base `ddb2e38d5`. Builder: Claude sub-agent (Opus); reported about 09:05 (late: its re-take
waited in the machine's run queue from about 01:20 to 09:03). The builder could not write this file; the director saved its message, condensed,
on `int-n35` after the merge (`814500246`). Commits `1daac64e0` (A1 probe, A2 behaviour), `59f0b25c4` (p55 muzzles, take into the road),
`0329fbbaa` (A3 default on; a kept shot draws the aim's own row).

**Summary:** shooting while running keeps the run: legs keep their stride through a shot; the flash and the round's drawn start sit on the muzzle
of the current walk/run frame. Standing still keeps the fire cell. `--armed-run` on by default (`=off` is the before).

## A1 base
Probe `res://dev/armedrun_n35/armed_run_take.tscn`, seed 1, 32 px/m, a circle with sprint held, fire every 12 ticks. Pistol 320 of 1460 fast
frames on a standing one-row cell, 112 drawing swaps, glide 29.0 px per shot; plasma rifle 633 of 1456, glide 29.5; every other gun 27-32 px per
shot. Flash off the drawn gun: pistol 156 of 364 shot frames, plasma rifle 261 of 707.

## A2/A3 after (same seed and ticks; sim identical)
Standing-cell frames while running 0 for every gun with a grid (12 at p70); glide 0; drawing swaps 0; flash off the gun 0. Muzzle-to-origin error
under 0.001 px on all 8 facings (published muzzle vs the drawn frame's own; barrel placement checked by eye on contact sheets). No foot slide.
1468 muzzle points in `project/data/tables/rivet_grid_muzzle.json` (new schema): the 12 p70 gun grids + p55 pistol, plasma rifle, gatling,
flamer; tool `tools/art/rivet_grid_muzzle.py` (`--check`, `--sheet`). No new art (0 of 12 images). Still latched by design: mini nuke, molotov,
blades. Hidden-gun rows keep the old fallback origin. `RivetArmedRun.row` draws the aim's own row during a kept shot (fixes the stride twist
pointing the rifle away from the bolt): unit tested, not filmed.

## Feel (first takes, before the aim-row fix)
Before: every tap froze the legs and swapped to a standing card; at pistol tap rate 3-4 hitches a second, stutter-skating. After: he keeps running
and the flash pops off the gun in his hand; pistol and rifle read as one body in motion; gatling and flamer keep the run.

## Takes
None exist now: the first takes were deleted before a re-take that never ran (one 64 px/m pistol still survives on the director's verdict page).
Re-film at `0329fbbaa`: `node tools/armedrun_n35/take.mjs --gun=<g> --frames=1500 --from=300 --out=<gtai-masters/n35/armedrun>` (pistol,
plasma_rifle; gatling and flamethrower add `--tap=1 --frames=1200`; 64 px/m stills `--ppm=64 --frames=480 --from=240 --crop=900x700`).

## Checks
New `test_rivet_armed_run.gd` (10 tests); `test_rivet_walk.gd` latch asserts check both flag states; `run_unit --changed` 5029 passed with 2
expected fails (fixed), then 36/36 targeted. Lint clean. Not run by the builder: the full unit suite, scenarios, mutation on
`rivet_armed_run.gd` (the director's integration gate covers the first two). No digests moved (view only; the `gun_hand.gd` sim origin is
untouched). DECISION `rivet/armed-run`. Flag `--armed-run` in `launch_args.gd` and `gauntlet.gd` KNOWN_FLAGS, routed by `CastFlags._gun`.

## Call for the owner
Toward-camera and away rows: two-handed guns are drawn across the body, so a shot straight at the camera flashes at his right hip and the round
converges onto the aim over 3 m. Keep that hip-fire look, or switch those two rows to the standing camera fire cell (a stop)?

## Next steps
Re-film the six takes; mutation on `rivet_armed_run.gd`; label the mini nuke grid; measure the remaining p55 grids.
