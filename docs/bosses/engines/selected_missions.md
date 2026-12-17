# Four selected missions

All four missions run on the [side mission host](../../../project/dev/field/host.gd). Start the board with `node tools/dev/field.mjs play`. To start a particular mission, append the numeric ID, including any leading zero. For example, run `node tools/dev/field.mjs play 07` for Switchyard. The host keeps its list of completed jobs while the board stays open. None of the four writes to campaign saves.

| Pick | ID | Play it for | A second way through |
| --- | --- | --- | --- |
| M09 | 01 | [The Sump](shift.md) gives a mob recruiter a case, a ledger and a target. Bring two traces to sign on. | Let a crewmate lead at their station, ask them to sign in the smoke den and bring all three traces to the Don. A flawless solo job changes the offers after the tape goes out. |
| F10 | 07 | [The Witness](switchyard.md) starts at the instant Rivet’s factory blows. Follow the coat through the red doors. | Drop onto the train springs or jump from a gold cable to release workers remotely. Keep holding the hook to clear the gap without a rescue. The last welder can turn off the press. |
| A02 | 10 | [Blackout Overpass](mail.md) starts with interceptors filling the windshield. Survive a minute, make 16 kills and finish the ace before 100 seconds. | Aim independently and reverse an enemy’s predicted lead. A cannon-only approach can win. Staying in one firing lane is lethal. |
| L05 | 04 | [Afterparty](exit.md) sends two rivals after Rivet on a midnight parade route. Beat both to the line. | Collect 24 crowns to pay the judges and cross before the clock runs out. The horn can clear the racing line. Contact costs speed or spins a car. |

## What carries over

- **Keep the consequence in the simulation.** The same signature lets Rivet trade a friend or fight back. The party record owns that decision. Rendering reads it to decide who walks out and which collars fall. The club, server rigs, lamps and score can change without rewriting that choice.
- **Give a rescued character a job.** The final welder changes a collision, a warning light, the pilot’s jump and the ending. All four read the same switch state. A respawn preserves the rescue and the switch. See the [rescue tests](../../../project/tests/unit/test_witness_rescue.gd).
- **Separate intent from execution.** A fighter chooses the line it expects Rivet to fly, shows the line and commits to it. Pilots who lead the target invite a reversal. Test both a moving player without missiles and a straight flight holding both weapons.
- **Make a collision a driving decision.** The parade treats a near miss, a glancing blow and a direct hit as different events. A separate crowd simulation decides who hears the horn, has time to move or is knocked down. See the [parade tests](../../../project/tests/unit/test_exit_parade.gd).

## Recording

The four recordings are automated runs using the playable scenes. The audio and video include a result card after the last gameplay tick. The reel uses 15 seconds per game, at the original rate, ending each take inside gameplay. The first frame corresponds to tick 1. The host checks a normal-speed, uncaptured playthrough separately. The table below reports the actual presentation intervals from those uncaptured runs.

Use the [review builder](../../../tools/dev/pick.mjs) from the repository root with ffmpeg and ffprobe on PATH. The generated review and source movies stay in ignored local output.

1. For a fresh take run `node tools/dev/field.mjs review 07`, `node tools/dev/field.mjs film 07` and `node tools/dev/field.mjs bench 07`, substituting each ID. Set `RTAI_FIELD_TICKS` to the comma-separated positive ticks in the corresponding setup before review. The host also captures the final tick. Keep benchmarks separate from all other rendering.
2. Place the selected concept, previous in-game frame and current capture set under `build/pick/takes/F10/`, substituting the art ID. Use `concept.png`, `previous.png`, the numbered PNGs, `review.json`, `film.json`, `bench.json` and `play.mp4`. Keep the older take until the new review passes. Change editorial marks if the route changes.
3. Run `node tools/dev/pick.mjs --draft` to inspect stills, `node tools/dev/pick.mjs --reel` to cut the minute and `node tools/dev/pick.mjs` to verify all runs and write `build/pick/index.html`. The last step requires identical win ticks, dimensions and mission events, checks the streams and validates the timing data.

## Live results

Measured on 17 December 2026 on the development machine with NVIDIA RTX Spark N1X, Godot 4.7.2 Forward+ and Direct3D 12. The windowed run was capped at 60 fps with VSync off at 1280 × 800. The last column counts frame intervals above 25 ms out of all recorded intervals.

| Mission | Gameplay | Mean fps | 99th percentile | Longest frame | Over 25 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| M09 · Shift Change | 88.70 s | 60.02 | 22.62 ms | 30.05 ms | 4 / 5317 |
| F10 · Switchyard | 66.67 s | 60.02 | 22.77 ms | 26.42 ms | 11 / 3995 |
| A02 · Blackout Overpass | 65.78 s | 60.03 | 20.56 ms | 25.20 ms | 1 / 3942 |
| L05 · Last Exit | 70.95 s | 60.00 | 24.34 ms | 40.30 ms | 30 / 4250 |

### Last Exit impact costs

The first two runs measured 55.728 and 54.443 fps. During a cluster of collisions each victim could trigger dozens of separately triangulated circles. The [impact renderer](../../../project/dev/field/exit/impact.gd) now draws the droplets with a shared radial mask and skips sprays safely outside the viewport. The race still finishes on tick 4257 with the same result. The longest interval fell from 128.701 ms in the first run to 40.305 ms. The gallery keeps both earlier live reports. The movie and its reel excerpt predate this rendering change. The gallery's timing card uses the optimized build.

An automated clear demonstrates reachability. It leaves three important questions for human playtests. Can a new player identify what a signature costs, read a gold cable in time, and steer through a crowd or attack line without looking down at the HUD?
