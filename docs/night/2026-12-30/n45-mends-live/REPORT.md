# n45 mends-live: the mended faults are in the game one starts

## Now and before

- Before: a normal start played day 44; the mended faults were there only with a switch.
- Now a normal start plays six mends: whole-body, armed-body, torque-walls, street-wrecks, walk-in and blade-swing.
- In the katana's cut Rivet has the painted stripes of his bare stand on his neck; the bolted hoop is gone in all sixty cells.

## Expected, and did it hold

- *Expected (brief): many tests and digests go red.* **It did not hold. None did, and nothing was blessed anew.** Two reasons, and the
  second is a gap: the unit suite plays the old comparison profile, where the mends are off, and **no scenario plays a wave
  on the gauntlet street or a Torque duel.** So the green scenarios say that nothing else moved, not that the mends are good.
- What shows that the mends really are on: the arrivals probe and the films below, and the header of a new tape.
- *Expected: the stand's neck can be laid over the hoop as it is.* Did not hold: it sits about four texels higher, and the hoop's
  lower edge and bolts looked out. Its stripes are bent to the hoop's place instead.

## Earlier work used

The promotion of day 44 (`5fef9260e`), the notes of the six lanes, `rivet_armed_bare.py` (the one place that names his bare
sheets), and `together`'s mend for thrown wrecks, merged in from `int-n45` at `2f225eca6` before anything below was counted.

## Landed

- Six rows of `launch_flags.json` are arms, on. `night_umbrella.gd` got one line in `expand`, one small function and one argument.
- They are off with `--n45=off`, `--<id>-n45=off`, any named older night, the comparison profile, and tapes from before.
  **`--n44=on` counts as a named night too:** it plays day 44 as it shipped. Old tapes name it, so it has to.
- `--n45=on` turns on the whole night as before; `HELD` is unchanged.
- `tools/art/rivet_cut_neck.py` with its table of points. No new image. No alpha texel of either sheet changed, and only the
  hoop's own place did (on average 1270 texels a cell at 70 degrees, 690 at 55).
- **When his neck is painted anew:** `python -W ignore tools/art/rivet_cut.py C:/Users/kazda/kiro/gtai-art/n45-blade-swing/out`
  makes both sheets again; the neck is read from the sheets named in `rivet_armed_bare.py`.

Taken back: four tries to find the hoop by its colour. Worn arms and the rusty seams of his helmet are orange too.

## See it

`node tools/dev/run.mjs gauntlet --windowed --seed=1 --bot=average`, and the same with `--n45=off`.

## Measured

Same seeds in both arms: a normal start against `--n45=off`.

| What | `--n45=off` | Normal start |
|---|---|---|
| Men already standing in the picture when they arrive (gauntlet, seeds 1 to 3, waves 1 and 2) | 36 of 94 | 0 of 94 |
| Length of those six waves | 16, 15, 16, 24, 19, 16 s | 18, 18, 25, 27, 17, 20 s |

**Frame time**, first gauntlet wave, median per frame, seven pairs one after the other:

| Pair | Seed | First to run | `--n45=off` | Normal start |
|---|---|---|---|---|
| 1 | 1 | normal | 9.91 ms | 6.72 ms |
| 2 | 1 | normal | 14.43 ms | 7.39 ms |
| 3 | 1 | normal | 9.87 ms | 7.04 ms |
| 4 | 1 | off | 10.02 ms | 7.41 ms |
| 5 | 2 | off | 8.29 ms | 11.86 ms |
| 6 | 2 | normal | 7.31 ms | 7.91 ms |
| 7 | 3 | off | 7.89 ms | 9.19 ms |

- **It goes both ways, so I claim neither a gain nor a cost.** A normal start is faster in all four pairs of seed 1 and slower in all
  three of seeds 2 and 3. The order of the runs does not explain it. The mends change the fight itself, so the two arms do not
  draw the same wave, and other builders were using the machine: pairs 5 and 6 are the same two fights.
- Every median is under the 16.7 ms of 60 frames a second. Frames over 25 ms: 2 in a normal start, 11 with the night off, all pairs together.

**Films** (seed 1, same tick and camera, in `gtai-masters/n45/mends-live/`):

- Gauntlet: before, the wave stands on the street at once; now they run in and are there after about 1.5 s.
- King with the katana: the neck reads as painted stripes at game size, so blade-swing stays on.
- Torque: no leap over a wall happens in the 8 s, so this film does not show his mend.
- City: the same picture in both. None of the six touches driving.

**Fuzz** (normal start, gauntlet boss waves from wave 5): 9 runs, 31753 ticks, **one fault: a rocket trooper stands still for
the rest of the fight** (seed 404, 25 m from Rivet, last shot at tick 582, still there at 2381). The tape replays identically.

- With `--walk-in-n45=off` that tape is quiet, with `--street-wrecks-n45=off` it is not. Six other plays of it did not show it either way.
- The likely cause is older than this run, from reading and not from a tried fix: in `foe_rocket.gd`, `_reposition` stops a trooper
  who finds no firing spot and does not see Rivet. The way out of that (`030ca486c`, 16 Dec) is only for ordinary waves, not boss waves.
- **I could not measure whether walk-in makes it more frequent.** Two tries at the same seeds with and without the mends got
  almost no engine time: 1 run against 2, no fault in either.

## State of the checks

On the merged tree `9375ee901`; only this report was added after it.

- Lint: all 23 checks pass.
- Unit, full suite: 8990 passed, 0 failed, 3 skipped.
- Scenarios, all: 71 passed, 0 failed. No digest moved, no quest file touched.
- Parity: native and GDScript identical over 1200 steps, and the planted mutation was caught.

## Written outside my own folders

- `project/boot/night_umbrella.gd`, `project/tests/support/state_guard.gd`.
- `project/tests/unit/`: `test_night_umbrella.gd`, `test_replay_sim_flags.gd`, new `test_night_umbrella_n45.gd`.
- `project/features/characters/art/view/{p70,p55}/rivet_cut_katana.png`, `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`.
- Outside git: `gtai-art/n45-mends-live/`, and two pictures `mends_*` in `gtai-art/n45-blade-swing/`.

Images used: 0.

## Found, not mine

- The rocket trooper above.
- City: cars stand inside each other near the start of `city_drive`, seed 1. `traffic-n45` and `free-spot-n45` are about that; both are off.
- From `together`'s report: Torque can pin Rivet for 3.8 s (seed 206).

## For the owner

1. **Keep the six mends on?** I recommend yes.
2. **Give the rocket trooper his way out in boss waves too?** I recommend yes, as a small job of its own with tape 404 as its test.
   The tape is kept as `foe_idle_rocket_trooper.json` in `gtai-art/n45-mends-live/`.

## Still weak

- No scenario plays a street wave or a Torque duel, and the unit suite has the mends off unless a test names them. A later change can
  break a mend with everything green. One scenario of each would close that.
- Frame time on seeds 2 and 3 was 8 to 43 % higher in a normal start; a quiet machine and more seeds would settle it.
- Waves last longer in five of six cases, because the men have to run in.
- The painted neck ends where the hoop ended, so it is a little lower and broader than on his stand.
- Reloading with a gun is still not whole (from armed-walk's report).
