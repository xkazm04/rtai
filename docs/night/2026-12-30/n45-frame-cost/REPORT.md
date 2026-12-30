# n45 frame-cost: street fights without hiccups

## Now against before
- The opening four seconds of wave 2, the worst stretch: 29.4 -> 20.3, 31.2 -> 19.7 and 14.2 -> 12.6 ms a frame
  (seeds 7, 1, 3). Frames over 25 ms in waves 1 and 2: 278 -> 74, 314 -> 77, 25 -> 10.
- The street's people, papers, steam, birds, walls and all rig shadows together: 3.6 -> 1.3, 3.6 -> 1.1, 2.9 -> 1.1 ms a frame.
- The picture is the same, the fight is the same. It is **not** free of slow frames yet: 74 and 77 remain on this shared machine.

**Expected, and whether it held.** Written first: most of it is redrawing, not logic. It held. Not expected: the log.

## The three dearest things (gauntlet, seed 7, average bot, waves 1 to 3, share of script time in a drawn frame)
1. `street_cast` drawing the bystanders: 14 %. 2. `street_air` drawing papers, steam and pigeons: 14 %. 3. `rig_cast_shadows`,
the contact shadows: 11 %. Then `character_rigs` 9 %. The sim's own step is outside that probe: about 2 ms a frame, more in wave 2.

The cause of all three: polygons cut into triangles and sent to the graphics card anew every tick. One contact shadow was eight of them.

## Earlier work used
c146d19aa (the same answers, faster: its walls are mended further here); `docs/perf/LEDGER.md` (steady work beats clever work, A/B in turn);
`docs/night/2026-12-22/n43-street/REPORT.md`; 3b7759c4d (an awning far out must be cut near its own corner: kept).

## What landed
- a35b29c2c: a contact shadow is one shape cut once (`contact_print.gd`; rigs, bystanders, foe cards). Awnings, walls and
  standing pigeons are drawn again only when they change, and not off the screen; a plume's puffs share one disc; faces at
  windows are loaded ahead.
- 5e65c8493: a body or a round passes over walls clear of it without a call. A fight's start lists the art folder once, not 16 times
  (0.87 s under the script profiler; not timed without it). Rivet's beat and dust log lines are kept in memory, written under `--verbose` only.
- c231e6f01: the measuring tool; a wall keeps what it last showed (see Pictures).

Taken back: nothing committed. Rejected before building: one mesh for the shadow rings (its colours are 8 bit, so another picture).

## See it, measure it
`node tools/perf/street_ab.mjs run --out=build/ab --arm=now --seeds=7`, the same with another `--arm` in another tree or with
game flags after `--`, then `node tools/perf/street_ab.mjs compare --out=build/ab <armA> <armB>`. `--shots=15` compares stills instead.
The table below comes from throwaway scripts that launch the same scene. The tool itself was run headless (`--street-n43=on` against `off`,
wave 1) and compared my stills; its windowed run has not been started. Headless it shows no redraw time and no draw calls.

## Measured (windowed, 1080p, one pair a seed; CPU of the whole machine 44 to 66 %, 3 to 5 other engines)

| seed (order) | frame, median ms | wave 2 opens, ms | its redraws, ms | its draw calls | frames over 25 ms |
|---|---|---|---|---|---|
| 7 (old first) | 13.1 -> 11.1 | 29.4 -> 20.3 | 14.3 -> 6.7 | 980 -> 739 | 278 -> 74 |
| 1 (new first) | 15.2 -> 11.0 | 31.2 -> 19.7 | 14.7 -> 7.3 | 1004 -> 836 | 314 -> 77 |
| 3 (old first) | 12.2 -> 10.6 | 14.2 -> 12.6 | 6.1 -> 3.9 | 685 -> 558 | 25 -> 10 |

Seed 7 was measured on the first commit's drawing only, seed 1 with the walls too, seed 3 with the log as well; the wall fix of
c231e6f01 came after all three. One pair a seed is few: trust the draw calls and the named rows before the milliseconds.
- Rivet's beat script, seed 3: 0.147 -> 0.028 ms a frame. Before that change it held single frames of 12 to 118 ms, at its log lines.
- The wall checks are **not** shown to save time: the sim's step reads the same within the noise (1.9 -> 2.0, 2.1 -> 1.9, 2.0 -> 2.0 ms).

## Same behaviour, same picture
- State hashes: equal at all 182 checkpoints and at the end, seeds 7, 1 and 3, waves 1 to 3. Wall answers: 12,800 random cases a question, equal.
- Pictures: seed 3, final code, 178 stills at 1280x720 through waves 1 and 2: 0 differ. Seed 7, first commit: 65 stills, 0 differ.
- An earlier try on seed 3 had 23 of 178 different: a shutter hung a pixel straighter than before. Mended, and run again.
- In a close film of one block (first commit, 175 frames) 3 frames differed by one dot at a pigeon. I had no old-against-old film
  there, so I cannot say whether that is noise. Rain and the city were not compared by picture.

## Checks
- Lint: all 23 pass at c231e6f01. In one full run before it `tools/night/night_merge.test.mjs` failed once; the commit's full run passed.
- Unit, `--changed=int-n45`: it ran the whole suite, because the log is in every test: 8754 passed, 3 skipped, 1 failed
  (`test_rig_cast_shadows`, which counted eight separate draws). That test now checks the rings inside the one shape; it and its neighbours pass
  (26). The whole suite was not run again after that.
- Scenarios: 25 chosen by hand (arena, enemies, cars, bodies, moves, guns, ghosts, crowd), 25 passed. `--changed=int-n45` was **not** run:
  no time left. No quest, prologue or city scenario was run.

## Outside my folders
`project/features/characters/` (`contact_print.gd` new, `rig_cast_shadows.gd`, `card_contact_shadow.gd`), `project/features/arena/arena_walls.gd`,
`project/features/gauntlet/gauntlet_rest.gd`, `project/features/combat/kills/fight_warm.gd`, `project/features/player/rivet_beats_view.gd`,
`rivet_dust.gd`, `project/core/log/log.gd`, `tools/README.md`, `tools/debt/accepted.jsonl`, `docs/decisions.md`, tests.

## Found, not mine
- Shutters stay about a pixel beside their housing after they shake, until something else on that wall changes. Kept, as nothing may look different.
- `VehicleTuning.active` asks for its launch flag about 33 times a tick (5 % of the sim's time under the profiler). Vehicles are taken; asking once a tick would do.
- The ghost strip (`ghost_form_hud`) redraws every frame for about 0.5 ms: now among the dearest single drawings. The hud is taken.
- First-use loads still cost a frame: `arena_robot_rigs` 7 to 11 ms when a robot kind first appears, `rivet_blows.png` 2.5 ms.

## For the owner
Nothing to decide. For whoever films: a beat's tick stands in the log only with the engine's `--verbose` now.

## For bystander-steps
What must stay: nothing in `StreetCast._draw` that cuts a polygon for every person every tick; standing things as items of their own.

## Still weak
- Wave 2 still opens at about 20 ms under load. Next: birds on the wing (each redrawn every tick), steam (0.2 to 0.5 ms), `character_rigs` (0.8 ms), the sim's step.
- Nobody has timed it on a quiet machine, and the city's street was not measured.
