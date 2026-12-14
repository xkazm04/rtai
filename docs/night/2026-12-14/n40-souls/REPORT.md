# n40 souls: REPORT

Lane: the four souls. Branch `n40-souls` (from `int-n40`), my own commits only (no merge commits).
Flag `--souls-n40` (row `souls_n40`, experiment, default off, sim true), also on under
`--n40=on`; an explicit `--souls-n40=off` wins. Nobody has played this by hand: everything below
is bot runs and film I looked at frame by frame.

## Design note in three lines

- On main under `--n40=on` the street parks its cars at the curbs and the fights happen in the
  road, so Dent's car bomb (n39: a car must lie on his 8 m ram lane) went off 1 time in 10 presses
  here and 0 in 44 in n39, while the nearest car stood 6-12 m away on most presses.
- Chose: Dent's drop takes the car that is there. With no car on the lane, the nearest parked car
  within 12 m of Rivet flies off the curb into the men he aimed at and blows there; thin brackets
  show that car before the press, so the player sees why a car will or will not go.
- Rejected: more cars (the vehicles lane's table), cops holding cars (the squad lane did that
  tonight), a wider lane reach (still a blast at an empty curb), a "no car" HUD label.

**How it plays against main.** Dent is the bomber he was meant to be. Walking up the street, the
car he will take wears thin teal brackets; on the press it swings off the curb, flies down his
lane with teal speed lines and lands in the knot as a fireball. A press that threw a car made
3.75 kills against 1.7 for the plain ram. Second fix (brief item 2): the paid perfect dodge with
Tonnage as the answering soul showed only a ring, because his stamp hit the air round Rivet while
the shooter stood 8 m away; now Tonnage lands on the shooters. Kerf, Ohm and Tonnage's drops
already read at normal speed on film, so I left them alone. Item 3: the souls work in the roam
lane's free-roam fight (scratch merge, film): Tonnage and Kerf kill there; Dent is story-locked.

## What landed

- `5cae9294c` Dent's drop throws the curb car into the men he aimed at (`DentCarFling`,
  `SoulsN40` + `ghost_n40.json`, `DentFlingView`; hooks in `TonnageDump`, `DentCarBomb`,
  `DentAimView`, `GhostDeployView`).
- `5ef71c1d3` reach 10 -> 12 m (two cars in the four-soul run stood at 10.8 and 11 m).
- `0c526e94e` Dent shows the car his next press will take (`DentReadyCarView`).
- `6170eae20` a thrown car takes its curb cover box with it (`DentCurbGap`).
- `7a19ce227` Dent leaves a moving car alone (police, traffic).
- `621fd22b0` a perfect dodge's Tonnage answer stamps the shooter, not the air
  (`TonnageAnswerReach`; `SoulAnswer.answer_at`, `SoulAnswerView._far_stamp`, `SoulAnswerBody`).
- `0f1f5fea0` the thrown car swings into its throw instead of snapping round.
- `98bfd9c06` the street rebuilds its route map when a car leaves the curb, so cops do not crouch
  at the gap (`GauntletStreet.rebuild`).
- `9d9a0337f` the full form's seized car takes its curb box too (n39's "next" item 2).
- `a0b91c503` integration test in the real street: the throw, the gap, the replay, flag off.
- `2503dd2a8` a thrown car shot to a wreck in the air does not blow a second time.
- `7e153caf2` the ready brackets show whenever Dent is Rivet's and ready, not only while he is
  the selected soul (with four souls a player presses his number key with another selected).
- `4815b587e` the first soul press no longer stalls a frame (the director's play-pass item):
  `GhostRigCache` keeps every soul rig once built, `GhostDeployWarm` shows each soul's strike once
  at a trace of alpha as the fight opens. Cause, timed: the rig's first step loads its sheets
  (40 ms for Tonnage) plus 3 pipeline compiles, inside `ghost_deploy_view.gd`'s `_process`.
- Docs and journal: `5d484f885`, `1cc1fdaa8`, `95972c8a1`, `56042b90b`, `46deb4fb7`, later ones.

**Tried and changed, nothing reverted:** the first ease snapped the car's heading round in one
tick (now it swings). A 10 m reach missed cars at 10.8 and 11 m (now 12). I did not go to 14:
past 12.5 m the car starts off the short side of the screen, and a car arriving from off screen
does not read.

## Flag and one command

`--souls-n40=on`, or `--n40=on` (the owner's line).
- Dent alone in the gauntlet, the bot and the soul log: `node tools/dev/run.mjs soul_take
  --windowed --pick-view --bot=average --seed=3 --start-loadout=ghost_dent --pick-filter=ghost
  --n40=on` (the press at tick 238 throws the sedan; wave 2's at tick 1380 throws into a knot of
  five).
- All four souls (the Tonnage answer at tick 395): the same with
  `--start-loadout=ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage`.
- To play: the gauntlet with `--n40=on`, pick Dent, walk up to a parked car until it wears the
  thin brackets, aim at the men and press.

## Numbers (average bot, gauntlet, six waves, `--n40=on`; before = `--souls-n40=off`)

| | before | after |
|---|---|---|
| Dent's car bombs, Dent alone, seeds 3 4 5 | 1 in 29 presses | 4 in 30 |
| kills on a press that threw a car | - | 3.75 (2, 5, 4, 4) |
| kills on the other presses | 1.7 | 1.7 |
| Dent's drop kills over the three runs | 60 | 57 (noise: a throw changes the run after it) |
| the same, `n40-squad` merged on a scratch branch (cops at the cars) | 1 in 31 | 5 in 34 |
| Tonnage's answers, four souls, seeds 3 4 5 | 3 answers, 1 kill | 2 answers, 6 kills |
| `--souls-n40=on` alone (no n39), Dent, seed 3, three waves | - | 3 car bombs in 5 presses |
| first soul press, gauntlet seed 1, windowed (hitch log + spans) | 72 ms frame (`ghost_deploy_view.gd` 49 ms) | under 25 ms (that node at most 1.2 ms all run) |
| opening frames 1 / 2 / 3, same runs | 78 / - / - ms | 159 / 77 / 40 ms (the warm-up, while the street loads in) |
| frames over 25 ms in that run | 29 | 18 (a second after-run: 30; the count moves by a handful run to run) |
| roam lane merged on a scratch branch, `roam_probe` chase 45 s with souls | - | 20 kills: Kerf 7, Tonnage 6, claw 7; SCRIPT ERROR 0 |

## Shared edits

- `project/features/gauntlet/gauntlet_street.gd`: a public `rebuild(stage)` that calls the
  street's own `_install` (5 lines with its comment); only a throw or a seize under the flag
  calls it (from `DentCurbGap`).
- `project/data/tables/launch_flags.json`: the `souls_n40` row.
- `tools/debt/accepted.jsonl`: two lines: `dent_stage.gd` 257 -> 258 lines (the seize hook) and
  `ghost_deploy_body.gd` 200 -> 208 lines (the rig cache hooks in `_rig`).
- `docs/decisions.md`: three DECISION lines (the throw; Tonnage's answer; the warm-up).
- Everything else is in `features/souls/`, `ghost_n40.json` and its schema, `docs/ghosts/`, my
  tests.

## Digests and gates

- On `64120437c` (after the warm-up commit), 04:17-04:24:
  `node tools/tests/run_unit.mjs --changed=int-n40`: 1058 passed, 0 failed, 0 skipped;
  `node tools/tests/run_scenarios.mjs --changed=int-n40`, flags off: 39 passed, no digest moved.
- `node tools/lint/lint.mjs`: all 23 checks pass (the warm-up commit ran the full lint).
- Earlier on `2503dd2a8`: unit 1056 passed, scenarios 39 passed; two full `--changed` runs in the
  night: 71 of 71.
- Smoke under `--n40=on`, headless: survival, prologue, arena city with Dent, a boss duel with
  Kerf: SCRIPT ERROR 0 (the arena runs end on the runner's timeout, as always).

## Takes in `C:\Users\kazda\kiro\gtai-masters\n40\souls\` (best first, `frames.json`)

1. `final-dent-two-throws.mp4`: the ready brackets, the first throw, and wave 2's throw into a
   knot of five (the car hits four, then the blast).
2. `c1-dent-throw-before-after.mp4`: main | n40, same seed and tick (normal speed, then half).
3. `c6-tonnage-answer-before-after.mp4`, `c6-tonnage-answer-stills.png`: the perfect dodge, a ring
   and nothing | Tonnage on the four shooters.
4. `c9-first-press-hitch.txt`: the first-press frame before | after.
5. `c2-dent-throw-wave2.mp4`, `c3-dent-ready-car.mp4`, `c5-roam-tonnage.mp4` (free roam).

## Calls for the owner

1. **Dent throws a parked car from up to 12 m.** Recommend yes as is. The alternative is the n39
   rule alone (the car must lie on his lane), which a fight almost never offers.
2. **Tonnage's answer reaches the attacker** (a paid perfect dodge against a shooter now hits what
   stands round the shooter: four cops in the filmed take). Recommend yes: defence must pay, and
   the other three souls already answer the attacker. If it plays too strong, the fallback is a
   stamp that holds (stagger) but does not hurt at range.
3. **One more parked car per street segment** (the vehicles lane's `street_cars`): Dent's limit is
   now the street (seed 5 never had a car in reach). Recommend it for the vehicles lane.

## Still weak

- Seed 5 never had a car in reach: Dent's car bomb depends on where the street parks cars.
- The thrown car is flat in top view: it reads as a fast swing-and-slide with speed lines, not a
  lift. A shadow or a little scale during the flight needs the vehicles lane's car drawing.
- The squad's route map is rebuilt only in the gauntlet; on other stages a thrown car's walls
  update but no route map is rebuilt (quest 1's ghost cars have no curb box, so nothing changes).
- The first-press stall moved into the fight's opening frames (frame 1 159 ms, frame 2 77 ms):
  felt as a slightly longer load, not mid-fight. A loading screen that ran the warm-up would hide
  it entirely.
- Paid answers are rare (2-3 a run): the 4-tick perfect window is the approved definition.
- Not played by hand.

## What I would do next

1. Play Dent for ten minutes and judge the 12 m reach and the brackets' strength by hand.
2. With the vehicles lane: a lift on the thrown car (shadow, a little scale) during the flight.
3. With the squad lane merged: film a throw at cops crouched behind another car, and check the
   n39 rule (blow the car they hide behind) against the throw in play.
