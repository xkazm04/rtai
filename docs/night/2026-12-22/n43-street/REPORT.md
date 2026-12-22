# n43 street: the street has a life of its own

## How it looks against main

- Main: empty pavements in the gauntlet, and in the city only walkers. Now people talk, argue, read, phone and
  sell papers under awnings, lean in doorways and look out of windows; umbrellas open as rain starts.
- When a fight starts they flinch, drop papers and run in; shutters fall. Afterwards a face looks out, the
  shutters lift, and people come back a few at a time and look at where it happened.
- In the city a startled walker no longer shrinks to half size off his own shadow (main does that).

## Prediction, and whether it held

Written before building: 6 to 12 people doing readable things between waves; none, and closed shutters, 2 s after
the first shot; a viewer can point at the frame where shooting starts and where it is safe again.

- People: more than predicted. 14 in view on the upper pavement in the calm frame (29 to 32 out over all live fronts).
- Empty and shut: held in view, the filmed pavement is empty and shut a moment after the shooting. Over the whole
  stretch, further off, 10 stay out (seed 1).
- The clip was not shown to anyone who did not know it. I stepped through frames; I cannot watch motion.

## What landed

| commit | what |
|---|---|
| b49abfb0d | people on the gauntlet's pavements, shutters, papers, faces |
| 8ecb91e90, 1b5e406cb | the city's fronts; the second repairs a cast that did not parse in the first |
| 6e2260760 | groups, passers-by, both sides of the street |
| e326db23f | umbrellas over the city's own crowd too, doorways, pigeons that go up at the first shot |
| 671dba290 | people look back at where the shots were before life goes on |
| 4b72dca18 | the pavement clears before a fight reaches it; nobody within 2.4 m of Rivet |
| 8aeeb7cb0 | the city clip's own times |
| dea23b5b9, 71e24a8ea | people leave by a way that leads away from the gun; startled walkers keep their size |
| 31acf7f40 | a test for the startled walkers; the city scene counts who stands by a gun |
| 2339991e2 | the city's replay proof, which fails when nobody is there; people come back round the corner |

Lost and reverted: people drawn under the page's print (the grain makes a 50 px body unreadable); papers with
two edges (read as broken black letters, reverted); running only at a bang (an officer fought inside the group).

## See it

`node tools/dev/run.mjs project/dev/n43_street/street_city.tscn --windowed -- --n40=on --street-n43=on --seed=1 --roam-take=stand`

The gauntlet block: `project/dev/n43_street/street_fixed.tscn` with `--street-n43=on --street-seed=1 --street-block=0`.
In play: `--street-n43=on`. Takes: `C:/Users/kazda/kiro/gtai-masters/n43/street/`.

## Measured

| what | seed | main or flag off | now |
|---|---|---|---|
| gauntlet, people out / fronts shut: calm, 7 s, in the fight, 31 s | 1 | 0 / 0 | 29/0, 17/4, 10/6, 25/0 |
| city, people and fronts with shutters in 4 chunks | 7 | 0 | 128 and 60 |
| city fight, person-ticks within 2 m of a foe / on the line of fire | 1 | not measured before the fix | 6 / 140, all between 3.0 and 4.5 s |
| startled walker, scale of the card | test | 0.62 | 1.0 wide, 0.86 high |

## Is it draw-only

- Gauntlet: a bot's wave of 1900 ticks recorded with a live StreetLife beside it and without: no divergence (seed 1).
- City, headless test: the real CityView with the life mounted by its own hook against the same world with
  nothing drawn, 600 ticks, police called: equal hashes at all 20 marks (seed 7). 9 people out, 110 ticks of running.
- City, windowed at 2339991e2, with a fight (2 officers killed): 42 of 42 half-second hashes equal, flag on and off (seed 1).
- Both tests fail when no StreetLife was built; for the city I took the mount out once and saw it fail.
- Not proven: the ten lanes together with the street's life on screen. Their code is not in this tree.

**Withdrawn.** Earlier city proofs (49 of 49, 81 of 81, 40 of 40) are void: a headless run builds no city view, so
neither half had any street life. They stand in the journal as committed by 671dba290 and 8aeeb7cb0, now marked
void there; no commit message carries them.

## Shared edits, digests, gates

- One hook each: `features/gauntlet/gauntlet_view.gd`, `features/city/view/city_view.gd`,
  `boot/collect_call/view/collect_call_view.gd`. Three lines behind the flag: `features/combat/react/human_react.gd`.
- Also `tools/debt/accepted.jsonl` (10 lines, own files and the collect_call_view hook) and `docs/decisions.md` (8 lines).
- Digests moved: none; no golden or parity file touched.
- Scenarios `--changed=int-n43` on 2339991e2: 39 passed, 0 failed.
- Unit `--changed=int-n43` on 2339991e2: 2597 passed, 0 failed, 1 skipped.
- Lint: all 23 checks pass (2339991e2 plus this report).

## Calls for the owner

1. In the city people come back and stand beside a dead officer as if he were not there. Recommendation: let them
   keep a few metres off and look at him; a small piece for another night.
2. For about a second and a half after he turns up, an officer still walks among people who are already leaving.
   Recommendation: keep it; clearing sooner would empty the street before the player knows why.

## Still weak

- Somebody shut in between a wall and the line of fire crosses that line, 2.4 m or more from both. That is a
  price, not a ban: with every way out bad, a person takes the least bad one.
- People share few doors, so they still come back in a loose bunch at one front.
- A walker drawn lying down in the rain clip: probably the trip half of the same fault, now covered by the fix
  and its test, but I have not seen that moment again on film.
- Films are one seed each. The gauntlet pair is from 4b72dca18; filmed again at 2339991e2 and
  compared at six moments, the arc is the same but for one person who is indoors a little sooner.
