# RTAI · Night 41 second pass

> Historical review. Both passes are now on main. See the [promotion decision](VERDICT.md) for the shipped defaults, switches and next batch.

Local integration on `int-n41b`, based on the completed first pass `9fc5c6a58`. The branch name distinguishes the reviews. Launch both builds with `--n41=on`. The first pass is preserved at `9fc5c6a58`. The three workers and the director split the eight selected experiments across four branches. All play here used scripts or bots. Human decisions from the previous review remain open.

## What to play

From the integration checkout, try the two-stop fare before looking at the scripted solution. Then play the street with both souls. The last two commands demonstrate the wave-six turn with a numbered start and reproduce the full trip to it in the log.

```powershell
node tools/dev/run.mjs project/dev/meter/meter.tscn --windowed --timeout=600 -- --n41=on --seed=2
node tools/dev/run.mjs gauntlet --windowed --timeout=600 -- --seed=3 --n41=on --start-loadout=ghost_ohm,ghost_kerf
node tools/dev/run.mjs project/dev/soul_relay/relay_wave.tscn --windowed --fixed-fps=60 -- --n41=on --seed=19 --case=wave
node tools/dev/run.mjs project/dev/soul_relay/relay_wave.tscn --timeout=150 --fixed-fps=60 -- --n41=on --seed=13 --case=progress
```

- **Cab.** Drive with W and brake with S. Exit with 1 and stand on the diamond. Enter at the receipt restarts. On the second trip drive past the first phone to risk the fare for 200. Watch whether you can judge the first stop by eye and whether the arrow gets you back to a cab parked too far away.
- **Relay.** Place Ohm with 4, step aside, then aim Kerf with 3 through the ring. Try the same approach with a short aim. In a tilted view try aiming slightly above the ground mark. The path forecasts a moving target, so the offer can appear briefly or miss.

## What changed in each branch

| Report | What to look for | Limit |
| --- | --- | --- |
| [Street](n41b-street/REPORT.md) · 1, 2, 3 | Follow Dent’s hands around the wheel, then the tracks across a wet reflection. Compare the two hand recoveries above the ambulance and the curled sheets on adjacent presses. | The surviving officer at a wreck is staged. All six live blasts killed the holder. |
| [Motion](n41b-motion/REPORT.md) · 4, 5 | Watch Rivet’s planted toe against the road through a sprint and a stop. Follow Kronk’s shoulder under the crane through a release. | A fast reversal can still expose a cross-step. Shared-machine timing varied. |
| [Play](n41b-play/REPORT.md) · 7, 8 | Check the first braking cue in traffic, then compare a deliberate crossing with a short aim as the file closes. | A parked cab still allows partial walk-through. Only one of 20 full starts produced the featured late turn. |
| [Throne](n41b-throne/REPORT.md) · 10 | Check both side riders on the steps under lean and the sharpness at 70°. The two guards at the rear run alongside. | The study saves 117 draws versus paint, adds three versus the first mesh and shows no reliable speed advantage. Only `throne_arena` installs it. |

## Checks across branches

- **Street.** Removing a parked car could rebuild the squad route map past the active block. On seed 9 the original build let officer 37 cross at tick 3143. The revised build constrains living squad members at the active boundary with both squad switches on. The fresh pilot clears at 3939 and its replay matches byte for byte. All 30 fresh runs cleared and matched their 72,868 recorded fighter steps on playback. Twenty-one controls were unchanged throughout. On the other nine recordings, including one duplicate, the first difference was at each route’s own crossing. Reusing the old inputs after the encounter changed caused four deaths and four freezes. Seven failures followed the end of the recorded commands. Keep recordings with the build that made them.

- **Relay.** Seed 13 runs from wave one. The pilot hands over at 6380, calls Ohm at 6394 and presses Kerf at 6561. All three variants strike on ticks 6573 and 6580. Only through-aim with Relay enabled turns on hit two. Seed 19 starts at wave six. The same inputs produce three cuts at 365, 372 and 379, or just the first cut with Relay disabled. Each variant matched its own earlier control hash in a combined windowed rehearsal and again headless on integration.
- **Cab.** All twelve saved inputs reproduced their recorded hashes on the first pass and the combined checkout. The challenge owns a fresh event bus per ride. World view listeners now use the caller’s bus. The normal caller still supplies the global bus. The input tap attaches on the first process frame to avoid racing a scene load.
- **Limits.** Offline screening uses matched lane captures, some enlarged or staged. The windowed rehearsal produced shutdown warnings. The cab and the ordinary arena also have existing shutdown issues. Timing samples on a shared machine do not establish a performance win. No change to boss statistics or timings, no promotion of defaults and no edits to the frozen 3D spike.

The main checkout holds the portable page under `build/n41b-review/`, original films under `build/n41b-screening/` and source material under `build/n41b-masters/`. Open either page’s `index.html`. Its `CHECKS.md` links to the local gate results.
