# RTAI · Night 41 integration

> Historical review. Both passes are now on main. See the [promotion decision](../2026-12-16/VERDICT.md) for the shipped defaults, switches and next batch.

This is a local trial on `int-n41` from `520f14771`. The eight selected briefs are 1, 2, 3, 4, 5, 7, 8 and 10. Nothing here changes the owner's verdicts. There was no hand play.

## Start here

Use PowerShell from the integration checkout. The first command is the two-stop challenge. The second opens the ordinary street with both souls. The third follows a bot waiting for an officer to take a post, without staging any spawns.

```powershell
node tools/dev/run.mjs project/dev/meter/meter.tscn --windowed --timeout=600 -- --n41=on --seed=2
node tools/dev/run.mjs gauntlet --windowed --timeout=600 -- --seed=3 --n41=on --start-loadout=ghost_ohm,ghost_kerf
node tools/dev/run.mjs project/dev/n41_street/night_street.tscn --windowed --fixed-fps=60 -- --bot=average --waves=1 --seed=11 --start-loadout=ghost_dent --pick-filter=ghost --sky-n39=rain --n41=on
```

Replace `--n41=on` with `--n40=on` for the street control. A single lane can be disabled explicitly, for example `--n41=on --squad-n41=off`. The cab needs its own scene. Only the separate throne arena installs the mesh. Keep the painted car for play. Neither the frozen spike nor boss tuning was part of the change.

## What to check on the page

| Brief | Evidence | Hand check |
| --- | --- | --- |
| 1 · Dent | Seed 11 enters the loading bay at 238. The pilot presses at 686. Both builds confirm the defended taxi is in flight at 688. Seed 12 confirms a second occupied throw at tick 744 on the crosswalk. | Can you still locate the bay after impact? In the staged two-sedan clip, changing aim moves the driver and choosing Ohm cancels the opportunity. |
| 2 · Printworks | At tick 15147 seed 4 reached wave eight, block 7. The HUD-free film starts at 15248 with greedy picks, zero pick hold and a health floor. | Watch the collar against the reflection. The railing hides some of the light. |
| 3 · Squad | Each integrated staged loss produced two exits, zero blocked and no stale posts at tick 300. The intact pair held two distinct positions. The wreck control deliberately isolates the loss from the blast. | Compare the side-by-side reactions with the live taxi claim. |
| 4 · Rivet | At 70° profile travel in a held walk dropped from 8.16 to 1.37 px. Both 55° runs raised guard at 389. | Check sprinting at normal zoom. Slide remains between drawings. |
| 5 · Kronk | The two jab runs matched all 1,090 sampled states and health tracks. The silhouette montage is a reconstruction. | Check whether the first returning step still reads on the rear view. |
| 7 · Relay | The merged sweep reproduced nine aimed turns and three with varied aim across ten layouts. | Deploy Ohm with 4, sidestep and aim 3 through the ring within the three-second window. Try a short aim against moving targets. |
| 8 · Meter | The four merged trips banked 100 and 200, salvaged 100 or expired at zero. The first choice lasted 47 ticks on the faster line. | Brake with S, exit with 1 and stand at the diamond. Drive through on the next attempt. The trial uses 24 civilian cars and the wreck pilot starts damaged. |
| 10 · Throne | Both pitches matched 1,096 samples each. The mesh saved 120 median draws and used 18–25 MiB more video memory. Frame time changed in opposite directions between pitches. | Compare the wheels at 55° with the outline from 70°. |

## Integration corrections

The street kept a drawing of low cover under a car after it left. Under Dent's switch only, the furniture and shadow passes now skip vehicle footprints. Its physical cover still follows the game rules. The press position now uses the same frontage scale as its dimensions. The mounted position is tested in pixels.

The first GUT pass retried the King's warm-up check. Threaded loading may have cached all the bust sheets by the time the test asks for the queue. The revised test checks that busts exist, every one is cached or queued, and every pending bust precedes other art. No game loader changed.

The local page lives in the main checkout under `build/n41-review/index.html`. Masters live under `build/n41-masters/`. The page uses the final integration films for Dent's street, normal bot, overhead view and all three squad cases. Its other studies isolate their lane. Measurements come from a shared machine and the films use fixed ticks. The cab and arena still log resource warnings at shutdown.
