# n40 souls: journal

Lane: the four souls (`features/souls/`, `ghost_*.json`, `docs/ghosts/`). Flag `--souls-n40`
(row `souls_n40`, sim true), also on under `--n40=on`; an explicit `--souls-n40=off` wins.

## Design note

- **What I saw on main under `--n40=on`** (soul log, `soul_take --bot=average --seed=3
  --start-loadout=ghost_dent --pick-filter=ghost --waves=6`, headless, 00:40): the street cars are
  parked (the umbrella implies them), and Dent's car bomb went off once in 10 presses (wave 2, a
  man had walked up to a curb car). On the other nine presses the nearest live car stood 6.3 to
  53 m from Rivet with nobody within the 4.5 m blast of it (`by_car=0` on 9 of 10). n39 round 4
  measured the same over three seeds: 0 car bombs in 44 presses.
- **The worst things a player would notice:**
  1. Dent's drop never uses the cars that are right there at the curb, 6-9 m away. The soul whose
     whole idea is "turn the street's cars into missiles" ignores them unless the player lines
     his 8 m lane up along a parked car with men behind it, which the fight almost never offers.
  2. Nothing tells the player why no car went up.
- **Weighed:**
  - more cars or cars nearer the road (the vehicles lane's table, not mine);
  - men who hold a car as cover (the squad lane);
  - a wider lane reach for the n39 rule (still blows at the curb, where nobody stands);
  - a HUD hint "no car" (a label, not play);
  - **Dent throws the car that is there**: with no car on the lane, the nearest live parked car
    within 10 m of Rivet with no high wall in the way flies off the curb to the lane's end
    through the 15-tick wind-up and blows there as the n39 car bomb (same blast, same damage,
    hostiles only, never a boss). The car moving is its own tell: the player sees which car
    and where it goes, and learns "a car near me = a car bomb".
- **Chose** the throw: it uses what the street already has, needs no table tuning (blast radius
  and damage unchanged; one car per press, and the car is spent, so the street's cars are a
  budget), and reads at normal speed because a whole car crosses the screen. The n39 rule stays
  first (a car on the lane blows where it stands).

## Cycle 1 (00:40-): Dent throws the curb car

- `DentCarFling` (new, `features/souls/dent_car_fling.gd`), `SoulsN40` (flag and
  `ghost_n40.json`), hooks in `TonnageDump` (press, step, cancel), `DentCarBomb.run` (blows the
  thrown car at the lane's end) and `DentAimView` (the tether and brackets follow the flying car).
- The car is soul-hijacked while it flies (the teal plate; `VehicleCover` drops it as cover), its
  place is set each tick on a k-squared ease (it leaves slowly and lands fast), nose along the
  throw, no velocity for the cars' physics to carry on. Rivet dying mid-throw leaves it where it
  is, nobody's.
- Unit: `test_souls_n40_fling.gd` (9 tests) + `test_souls_round2_dent.gd`: 16 passed.
- Bot, seed 3, same run as the design note, `--n40=on`: car bombs 1 -> 2 in 10 presses (the 1st
  and 3rd presses threw a car 6.2 m and 8.0 m away; kills on those presses 2 and 5, against 2
  and 2 before). On the other 8 presses no live car stood within 10 m of Rivet with a clear
  throw (nearest 12.5 to 26 m): the street's cars are sparse, two per segment and none in some.
- Lint (01:00): `layers` failed, my new file named the boot class `CollectCallStage` (ratchet 49
  -> 50). Fixed: `DentCarFling.begin` reads the deploy's `dump.stage_now`, `seek` takes the
  cars and a sight callable. Lint then: all 23 checks pass.
- `GhostDeployView` adds the n39 views also when only `--souls-n40` is on (the thrown car's
  tether and its blast are drawn by `DentAimView` and `DentCarBombView`).
- **Filmed** (Movie Maker, seed 3, `--n40=on`, one tick a frame, 1280x800, the bot's first press
  at tick 238; before = `--souls-n40=off`): before, the ram knocks the two cops at the lane's end
  down and the sedan stays parked beside the barrels. After, on the press teal brackets close on
  the sedan and a dashed tether runs to it from Dent; it starts slowly and slides along the curb
  into the two cops (5 m in 15 ticks), and on the ram tick it goes up in the amber fireball with
  the ink ring. At normal speed it reads: "the car went to them and blew". The ram had already
  killed both cops on this press, so the blast hit corpses (kills 2 either way); the 3rd press
  (wave 2) is where the throw adds kills (2 -> 5). Clip `c1-dent-throw-before-after.mp4` (normal
  speed, then half), stills `c1-dent-throw-stills.png`.
- What does not read yet: the throw here is short and flat (a slide, not a throw); the car's
  cover box stays at the curb after it leaves (the street's props are built once per segment;
  the full-form Dent's driven car already leaves the same invisible box). Noted, not fixed.
- `DentFlingView` (new, view only): while the car flies, three speed lines trail it (ink with a
  teal core, growing with its speed) and a dust ring kicks where it tore off the curb.
- Gates: `run_unit --changed` reached every test (the flag row is read by the `LaunchArgs`
  autoload): 7426 passed, 31 failed. The failures were my own doing: I edited
  `ghost_deploy_view.gd` while the run was loading scripts (GhostDeployView did not compile in
  that run). `run_unit --failed` on the settled tree: 95 passed, 0 failed. The new and touched
  tests (`test_souls_n40_fling`, `test_ghost_deploy_view`, `test_dent_drop_beats`): 18 passed.
  `run_scenarios --changed`, flags off: 71 of 71 ok (no digest moved); the runner then waited on
  the `rig_stress` time budget "under contention" (the machine, not a digest).

Committed `5cae9294c` (01:33).

## Cycle 2 (01:34-): the four souls on film, and the next one that does not read

- Four-soul run, seed 3, `--n40=on`, waves 4 (headless log, then the same run filmed): Tonnage
  dropped 4 times, Kerf 2 (each chained through three), Ohm 2, Dent 2. Dent's two presses had
  the nearest car at 11.0 m and 10.8 m, just past the 10 m reach: no throw. Over the two
  Dent-alone and four-soul runs, the cars Rivet stood near sat at 6.2, 8.0, 10.8, 11.0, 12.5,
  12.6 m. `seek_m` 10 -> 12 (my table) catches the two 11 m ones; the throw is longer and
  reads more as a throw. Checked on film below.
- Stills looked at, at the tick of each beat: **Tonnage** reads at full speed (the teal machine
  drops on the knot, the ink cracks run out, the ring, bodies thrown). **Kerf** reads (the line
  and brackets on the file of three, then three teal blinks with a hit number each).
- **Ohm** reads loud (the ring, the forked bolts, the thread through Rivet, the hit numbers).
- **Dent with seek 12** (same run, frames 1786-1820): the press takes the sedan 11 m away at the
  curb; it turns nose first toward the knot with three teal speed lines behind it, crosses into
  the three men, and on the ram tick it is a burning wreck with the hit stars on them; the amber
  fireball blooms over the next 15 ticks. 3 kills (the plain ram made 2 in the same run at seek
  10). This is a throw now, not a slide. Clip `c2-dent-throw-wave2.mp4`, sheet
  `c2-dent-throw-sheet.png`.
- So none of the four fails to read on film at normal speed; the weakest thing left in Dent's
  power is that the player cannot know before pressing which car (if any) Dent will take. Next:
  show it.

## Cycle 3 (01:45-): show the car before the press

- `DentReadyCarView` (new, view only): while Dent is the selected soul, ready (no cooldown,
  nothing deployed, base form settled) and the street has cars, thin teal corner brackets (alpha
  0.55, 1.5 px over a 4 px ink line, fainter than the wind-up's) sit on the car his press would
  take: the car on the lane along Rivet's facing (n39), else the curb car the throw would pick.
  No car in reach: nothing, and the press is the plain ram. That is the "tell the player" half.
- Unit: `test_souls_n40_fling` + `test_ghost_deploy_view`: 13 passed.
- Filmed (Dent alone, seed 3, frames 90-290): walking up the street the near sedan gets its
  brackets as soon as Rivet is within 12 m, the far one behind him does not; on the press the
  full brackets, the tether and the speed lines replace them. Thin enough not to clutter the
  street; you see it if you look for it. `c3-dent-ready-car.mp4`, `c3-dent-ready-car.png`.

## Cycle 4 (01:50-): numbers over three seeds, and the gap the car leaves

- Dent alone, seeds 3 4 5, six waves, `--n40=on`, before = `--souls-n40=off`:
  car bombs 1 -> 4 in 29 -> 30 presses; kills by Dent's drops 60 -> 57 (21/18/21 -> 18/18/21).
  The four presses that threw a car made 2, 5, 4, 4 kills (3.75 a press); the other presses
  made 1.7 a press. The run total did not rise: one throw changes who is left standing and the
  bot's waves then go their own way (seed 3 lost 3 kills later in the run). Seed 5 never had a
  car within reach (its segments park none near the fights: "car=none" or 12.7-30 m). Of the
  presses with no throw, the nearest car stood at 12.2, 12.5, 12.5, 12.7 m four times, just past
  the 12 m reach; I kept 12: past it the car starts off the screen's short side (12.5 m from
  Rivet to the top edge at 32 px/m), and a car arriving from off screen does not read.
  So the limit now is how many cars the street parks, not Dent.
- The thrown car left its cover box at the curb (the street builds a cover_low box per parked
  car into the stage's walls). `DentCurbGap` (new): on the throw the box at the car's parked
  spot leaves its station and the static walls are rebuilt from the stations, the street's own
  rule. The squad's route map keeps the old box until the street's window moves (they may walk
  round the gap; they cannot hide behind it from a round). Unit: the box stops a round before,
  nothing after, the other car keeps its box. Bot seed 4 with it: same presses, same kills,
  SCRIPT ERROR 0. Unit `test_souls_n40_fling` + `test_souls_round2_dent`: 19 passed.
- Dent leaves a moving car alone (faster than 0.5 m/s: the police's or the city's traffic):
  the throw is for parked cars, and free roam has driven ones. Commit `7a19ce227`.

## Cycle 5 (02:00-): the souls in the roam lane's free-roam fight (brief item 3)

- The roam lane has landed `--roam-fight` (two commits on `n40-roam`). I merged it on a scratch
  branch in my tree (`tmp-souls-roam`, deleted after; nothing of it is on `n40-souls`) and ran
  their probe: `roam_probe --n40=on --roam-take=chase --roam-souls=on --roam-seconds=45`,
  headless then filmed. SCRIPT ERROR 0. Rivet owns Tonnage, Kerf and Ohm there (their story
  locks: `Quest1Session.acts_done`; Dent shows the padlock). In 45 s: 20 kills, 7 by Kerf's
  drop (two chains of three), 6 by Tonnage's dump (5 in one), 7 by the claw. On film the
  Tonnage drop on the pocket reads as in the gauntlet (the teal machine, the cracks, bodies
  thrown); `c5-roam-tonnage.mp4`. Dent's throw is not exercised there (locked); its code needs
  nothing from the street: no stations means no curb box to lift, and moving traffic is left
  alone.

## Cycle 6 (02:15-): the next thing that does not read: Tonnage's answer (brief item 2)

- All four drops read on film (cycle 2), so I filmed the other soul beat a player meets: the
  answer to a perfect defence. Four souls, seed 3, the paid perfect dodge at tick 395 ("answer
  tonnage kills=0" in the log). On film: the teal ring closes on Rivet as he rolls, and that is
  all. No soul appears, nothing is hit. Cause, in the code: Tonnage's answer stamps the small
  ring (2.6 m) round Rivet (`SoulAnswerStrike._tonnage`), the dodged round came from a cop
  8 m away, so the ring held nobody, `answer_to` was empty and `SoulAnswerBody` had nothing to
  pose. The other three souls answer the attacker; Tonnage alone answered the air.
- `TonnageAnswerReach` (new): with the flag on, when Rivet's ring holds no live exposed hostile,
  the stamp is centred on the attacker (same ring, damage 1, shove 1.6 m away from Rivet, hold
  36 ticks), and the soul stands 1.4 m short of him. `SoulAnswerStrike.last_at` and
  `SoulAnswer.answer_at` record the stamp's centre for the view; `SoulAnswerView._far_stamp`
  draws a teal track from Rivet to it and the stamp's ring opening there (with the flag off
  answer_at is always Rivet's spot, so the n39 drawing runs).
- Unit `test_souls_n40_answer` (4) + `test_souls_meet_foes`: 11 passed.
- Filmed, same seed and tick: after, a teal track runs from the rolling Rivet to the knot of
  four shooters, Tonnage stands on them in his slam, four hit numbers, the ring opens there and
  he fades. The paid dodge now reads as "the soul went and hit the man who shot at me".
  `c6-tonnage-answer-before-after.mp4`, `c6-tonnage-answer-stills.png`.
- Measured (four souls, seeds 3 4 5, six waves, `--n40=on`, before = `--souls-n40=off`): paid
  answers are rare either way (2-3 a run on two seeds, 1 on the third). Tonnage's answers:
  before 3 answers, 1 kill (two hit nobody); after 2 answers, 6 kills (4 and 2: each landed on
  a knot of shooters). Ohm's one answer on seed 5 is the same both ways. Scenarios `--changed`,
  flags off, after the answer change: 71 passed, no digest moved.

## Cycle 7 (02:40-): smoke under the umbrella, and the car's heading

- Smoke, headless, `--n40=on`: `arena --bot=ghosts --ghost=dent --arena=city` (quest 1's ghost
  cars; 120 s, the runner's timeout as always for the arena), `survival` and `prologue`
  (3000 frames each): SCRIPT ERROR 0 in all three.
- On the press the thrown car snapped its heading to the throw in one tick (c2's sheet: a 70
  degree turn between two frames). `DentCarFling.heading`: it now swings from its curb heading
  to lie along the throw over the first half of the flight, whichever end is nearer (a car
  thrown backwards flies tail first instead of spinning round). Unit (`test_souls_n40_curb`,
  `test_souls_n40_fling`): 13 passed. Filmed (Dent alone, seed 3, the first press): the sedan
  eases off the curb and turns into the throw; no snap.
- The squad lane (`n40-squad`, 57df30a43) has cops take cover at the parked street cars, read
  from the walls' car boxes. A thrown car's box already left the walls (`DentCurbGap`), but the
  street's route map kept it until the window moved. Now the gauntlet's street builds its walls,
  rest spots and route map again on the throw: one public hook `GauntletStreet.rebuild` (shared
  file, two lines plus its comment, only ever called by a throw under the flag). Bot seed 4: the
  run now goes its own way after the first throw (the squad re-routes), SCRIPT ERROR 0. Unit
  (gauntlet street, cars, n39 street cars, my two files): 29 passed.
- Next to the squad lane (02:45-02:50): `n40-squad` merged on a scratch branch
  (`tmp-souls-squad`, a single merge commit on top of `98bfd9c06`; deleted, never on
  `n40-souls`, which holds only my own commits; nothing of mine calls squad code). Dent alone,
  seeds 3 4 5, `--n40=on`: car bombs 1 -> 5 in 31 -> 34 presses (by seed 1/0/0 -> 3/1/1); kills
  by Dent 63 -> 59 (27/23/13 -> 25/15/19, the bot's waves diverge after a throw). SCRIPT ERROR 0
  in all six. With cops hugging the cars, more presses find one in reach.

## Cycle 8 (02:55-): the full form's seized car leaves its box too (n39's "next" item 2)

- n39's report listed it: in the gauntlet the full form's seized car drives off and leaves its
  cover box at the curb. `DentStage._seize` now calls `DentCurbGap.on_stage` under the flag (one
  guarded call in a souls file). Checked with a temporary log line (removed before the commit):
  Dent alone, seed 4, `--n40=on`: the drop's throw lifted the box at (36.0, 4.9) on tick 358,
  and the bot's full form (it takes Dent's form at tick 2470) lifted the seized car's box at
  (120.0, 4.7) on tick 2556. SCRIPT ERROR 0.
- Final keeper filmed (Dent alone, seed 3, `--n40=on`): the ready brackets and the first throw,
  then wave 2's 8 m throw into a knot of five (the car itself hits four, then the blast):
  `final-dent-two-throws.mp4`, `final-dent-wave2-sheet.png`.
- Docs: the n40 rules and numbers are in `docs/ghosts/ghost-attacks.md`.
- Integration test in the real gauntlet street (`test_souls_n40_street`; n39 asked for a test
  with the flag on): the street's own parked cars, Rivet 2 m along the road from the nearest
  one, a knot 8 m down the road, one Dent press. Flag on: the car leaves the curb (> 3 m), blows
  once, its box no longer stops a line across its road half, the street's route map is a new
  one, and a second run ends in the same world hash. Flag off: the car stays, its box stops the
  line, no blast. 2 passed. (My first probe line ran into the curb's own wall; it now runs
  along the box.)
- A thrown car that the street's gunfire wrecks in the air (car combat) has already blown its
  own blast: the landing no longer blows it a second time. Unit test added; the ready-cue test
  moved to `test_souls_n40_answer` to keep the fling test file under the size cap.

## Gates on `2503dd2a8` (03:13-03:30, run early; re-checked at the close if anything moves)

- `node tools/lint/lint.mjs`: all 23 checks pass.
- `node tools/tests/run_unit.mjs --changed=int-n40`: 1056 passed, 0 failed, 0 skipped.
- `node tools/tests/run_scenarios.mjs --changed=int-n40`, flags off: 39 passed (no digest moved).
- Smoke under `--n40=on`: a boss duel (`arena --boss=torque --boss-brain=on --duel-kit=on
  --stance=on --bot=boss --ghost=kerf`, 150 s, the arena's usual runner timeout): SCRIPT ERROR 0.
- Looked at Kerf's answer too (four souls, seed 6, a paid perfect parry at tick 490, film
  frames 486-507): the closing ring, a teal cut line from Rivet to the cop who swung, Kerf's
  teal body past him and a hit number. It reads; no change. Ohm answers the attacker with a
  bolt, Dent with a shove: both already go to the attacker, so only Tonnage needed the fix.
- Branch state for the director: `n40-souls` holds my own commits only. The two scratch merges
  (`tmp-souls-roam`, `tmp-souls-squad`) were single merge commits on scratch branches, deleted
  right after the measurements; none of my code calls roam or squad code.
- Robustness, four souls, seeds 9 10 11 12, six waves, `--n40=on`: SCRIPT ERROR 0 in all four;
  Dent's car bombs 2, 2, 2, 0 per run (with all four souls he presses 1-3 times a run).
- The ready brackets showed only while Dent was the selected soul. With several souls a player
  deploys by number key whichever soul is selected, so with four souls owned the brackets almost
  never showed. `DentReadyCarView.ready_for` now asks whether Dent is Rivet's (his story lock)
  and ready. Filmed (four souls, seed 3, Tonnage selected, frames 200 and 236): the sedan by the
  barrels wears the thin brackets. Unit (`test_souls_n40_answer`, `test_ghost_deploy_view`): 7
  passed. View only: no digest can move.

## Cycle 9 (04:00-): the first soul press's 52-62 ms frame (director's item from the play-pass)

- Tooling's play-pass: the first soul deploy costs one frame of 52-62 ms in the gauntlet, survival
  and the impact street, the spans naming `ghost_deploy_view.gd`, night on or off (main's).
- Cause, measured with timers in a scratch run (gauntlet seed 1, Tonnage first): in
  `GhostDeployBody.show_strike` the rig build took 3 ms and the rig's first `advance()` 40 ms (its
  sheets load on the first step); the same frame also compiled 3 pipelines (the hitch log: 72 ms,
  cause `pipeline`). Warming only the rig build (first try) changed nothing at the press: the
  cost is the first step at the strike pose, not the build.
- Fix, under `--souls-n40`: `GhostRigCache` keeps each soul's rig once built (one holder per soul
  under the body's mount; the shown one visible and processing, the others hidden and paused),
  and `GhostDeployWarm` shows each soul's strike once through the body's real path on a puppet
  deploy at a trace of alpha, one soul a frame as the fight opens, then puts the body away.
  Flag off: the rig is built per deploy as before.
- Same seed, gauntlet seed 1, `--n40=on`, windowed, 2500 frames, `--hitch-log` and `--spans`
  (before = `--souls-n40=off`):
  - the first deploy (frame ~1532): 72 ms (pipeline; `ghost_deploy_view.gd` 49 ms) -> under
    25 ms (`ghost_deploy_view.gd` at most 1.2 ms in the whole run);
  - the opening frames now carry it: frame 1 78 -> 159 ms, frame 2 -> 77 ms, frame 3 -> 40 ms
    (`ghost_deploy_warm.gd` 37 ms at most), while the street is still loading in;
  - frames over 25 ms in the run: 29 -> 18 (a second after-run gave 30: the count moves by a
    handful between runs on this busy machine; the deploy frame is gone in both).
- Filmed: no trace of the warm-up on screen in frames 2 and 4; Tonnage's first drop and Dent's
  ram after it draw their own rig alone. SCRIPT ERROR 0. Unit: `test_ghost_rig_cache` (2) with
  `test_ghost_deploy_view`, `test_dent_drop_beats`, `test_souls_n40_answer`: 15 passed.
