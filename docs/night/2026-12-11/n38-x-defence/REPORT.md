# N38 · Make defence the way to win

**With zones off, duel won 15/15 with no deaths and beat humanduel on every seed.
Humanduel won 15/15 with 14 deaths. Press went from 15/15 wins to 0/15 with 175 deaths.**
All five bosses, [seeds 1–3](SEEDS.md). Every pressure run ended with over half the boss's
health left. This is a strong result for disciplined timing and a warning about how hard
the brace can feel. Keep the experiment opt-in pending a controller test.

## Design note

What did I just win by raising the guard? On base 4b54d4c75 a large star covers the hands
and Torque is almost immediately upright. A bigger damage bonus would leave that question
unanswered. An automatic counter would take the next decision away. I chose a visible break
that buys time to turn, step in and start a swing. I reused the boss's own DOWN pose, existing
finisher and sounds. There are no changes to HP, weapon values or damage multipliers.

**Gap 1 · What to watch.** The closed dark shield compresses when a hit glances off. A
precise answer splits it into two pale halves. The centre spark lights when Rivet faces the
boss within reach or commits to the riposte. The boss folds, the camera pauses briefly
and the halves draw together as time runs out.
A landed riposte removes the mark. The cue sits above the body or beside it near the HUD.
It never paints an attack zone. Servo's existing cream recovery clock still circles his fallen
body. At full speed I can distinguish a blocked flurry from an opening. I would expect a
person to feel the extra time most after a roll. The four-tick guard will be hard to learn
from some poses. Torque can briefly hide a rolling Rivet. These are film judgements, with
no human playtest.

**Gap 2 · What the boss does.** Three contact ticks close the guard, four on Kronk. Further
contacts wear stance slowly, without interrupting or shoving him out of his own telegraphed swing.
A missed attack up close while Rivet refrains from trading, an intact block, a parry, a real
roll contact, an ordinary stance break or 73 quiet ticks can reopen normal attacks. A brace
adds no unannounced blow. The original picker, tracking and locks still govern his answer.
An uninterrupted flurry can now look futile for a long time. On Torque press seed 1 his HP
sits at 377 from the first brace through Rivet's death.

**Gap 4 · What to press.** Meet a live blow in the first four ticks of an armed guard
or the first five invulnerable ticks of a roll (roll ticks 2–6). A parry outside the perfect
window can still protect and cost stance. A later dodge can still avoid the blow. Neither
gets the immediate break. An opening lasts up to 60 ticks on Torque, 66 on King, 72 on
Servo and Krump or 84 on Kronk. Start a fresh swing facing the boss in range or land an
actual fresh blade hit. A buffered swing can do this. After the hit, only the usual recovery
tail remains. No free hit for the defence alone. Duel collected 198 of 203 perfect answers,
humanduel 184 of 198. Human Torque earned 49 perfect parries but no perfect rolls. Human
Torque and Krump were slightly slower than on base. The other three human fights sped up.

## Measurements

Godot 4.7.2, 60 Hz. The comparison uses `--boss-brain=on --duel-kit=on --stance=on --tell-zones=off`,
first with the defence flag absent, then `--defence-pays=on`. Press was added for both sides.
Duel takes the late guard and chooses to roll toward an unparryable blow. Humanduel keeps
the existing fallible read and aim. The comparison measures these policies with the feature.
It does not replay identical inputs. The boss has no access to the bot's style. The final
Krump figures include the bot fix for a jam against the wreck.

Repeat per boss with `node tools/bosses/numbers.mjs`, `--boss=king` (or servo, torque, kronk,
krump), `--bots=duel,humanduel,press --seeds=1-3 --jobs=1 --timeout=900` and a separate
`--game-flag=` prefix on each game setting. Feel summaries are in [evidence/bosses](../../../../evidence/bosses)
under n38-x-defence. The Torque baseline has separate pressure and reader files.

The arrow goes from baseline to final. Boss down and deaths are totals. The arena respawns
Rivet without resetting boss progress. A loss means the boss survived 240 s (King 300 s).
TTK is mean seconds to defeat using the defeat tick, excluding losses. Taken is mean HP
dealt by the boss over the run. The last column gives each final defeat time or boss health
remaining. The camera's hit-stop can make film time longer.

| Boss | Bot | Boss down /3 | TTK s | Taken | Deaths | Final seeds 1 / 2 / 3 |
|---|---|---:|---:|---:|---:|---|
| king | duel | 3 → 3 | 58.8 → 28.6 | 25.1 → 4.7 | 0 → 0 | 27.6 / 27.6 / 30.7 |
| king | humanduel | 3 → 3 | 61.4 → 52.6 | 143.2 → 133.9 | 3 → 3 | 49.3 / 50.4 / 58.2 |
| king | press | 3 → 0 | 62 → – | 277.3 → 1462.7 | 7 → 41 | 69% / 69% / 81% |
| servo | duel | 3 → 3 | 64.3 → 35.1 | 107.9 → 0 | 1 → 0 | 28.7 / 37.1 / 39.6 |
| servo | humanduel | 3 → 3 | 79.9 → 64.7 | 213.7 → 177.4 | 4 → 4 | 65.5 / 57.9 / 70.7 |
| servo | press | 3 → 0 | 85.1 → – | 475.3 → 1399.3 | 13 → 39 | 57% / 61% / 53% |
| torque | duel | 3 → 3 | 61.6 → 31.3 | 26.8 → 0 | 0 → 0 | 31.9 / 30.5 / 31.6 |
| torque | humanduel | 3 → 3 | 81.1 → 85.3 | 213.1 → 183.1 | 5 → 3 | 100.8 / 81.5 / 73.7 |
| torque | press | 3 → 0 | 69.5 → – | 426.3 → 1515.3 | 11 → 40 | 78% / 78% / 75% |
| kronk | duel | 3 → 3 | 69.8 → 33.1 | 28.7 → 0 | 0 → 0 | 31.7 / 32.7 / 35 |
| kronk | humanduel | 3 → 3 | 74.5 → 58.3 | 168.7 → 124.3 | 3 → 2 | 61.5 / 47.1 / 66.2 |
| kronk | press | 3 → 0 | 77.1 → – | 348.3 → 1111.7 | 9 → 30 | 61% / 58% / 66% |
| krump | duel | 3 → 3 | 65.3 → 29.8 | 18.3 → 0 | 0 → 0 | 29.3 / 28.9 / 31.1 |
| krump | humanduel | 3 → 3 | 54.2 → 56.5 | 168.3 → 135.1 | 3 → 2 | 63.8 / 55.1 / 50.6 |
| krump | press | 3 → 0 | 57.4 → – | 369.7 → 878.7 | 9 → 25 | 62% / 64% / 62% |

### Defence events

Totals over the three final fights. Breaks count ordinary stance breaks. Perfect openings are counted separately.

| Boss | Bot | Perfect guards | Perfect rolls | Ripostes | Braces | Deflected ticks | Breaks |
|---|---|---:|---:|---:|---:|---:|---:|
| king | duel | 17 | 15 | 30 | 15 | 15 | 0 |
| king | humanduel | 17 | 11 | 28 | 30 | 210 | 0 |
| king | press | 0 | 0 | 0 | 44 | 2596 | 3 |
| servo | duel | 24 | 18 | 39 | 31 | 60 | 0 |
| servo | humanduel | 24 | 17 | 38 | 36 | 266 | 0 |
| servo | press | 0 | 0 | 0 | 55 | 2135 | 10 |
| torque | duel | 28 | 17 | 45 | 35 | 81 | 0 |
| torque | humanduel | 49 | 0 | 40 | 67 | 364 | 0 |
| torque | press | 0 | 0 | 0 | 33 | 2720 | 6 |
| kronk | duel | 29 | 16 | 45 | 14 | 23 | 0 |
| kronk | humanduel | 27 | 15 | 40 | 32 | 245 | 1 |
| kronk | press | 0 | 0 | 0 | 50 | 2039 | 9 |
| krump | duel | 30 | 9 | 39 | 33 | 47 | 0 |
| krump | humanduel | 27 | 11 | 38 | 34 | 345 | 0 |
| krump | press | 0 | 0 | 0 | 35 | 2486 | 9 |

### Pace with zones off

Dead time counts gaps below 0.5 s, 0.5–1 s, 1–2 s and at least 2 s, in that order. Reaction time is in simulation ticks.

| Boss | Bot | Picks/min | Entropy bits | React | Dead time |
|---|---|---:|---:|---:|---|
| king | duel | 31.6 → 25.1 | 3.245 → 2.928 | 7 → 10.2 | 65/19/29/2 → 57/4/4/0 |
| king | humanduel | 28.8 → 25.6 | 3.134 → 3.158 | 7.7 → 7.4 | 66/13/30/4 → 66/14/15/5 |
| king | press | 24.1 → 27.7 | 3.302 → 2.528 | 9 → 5.7 | 54/6/32/6 → 184/48/190/37 |
| servo | duel | 34.1 → 31.3 | 2.77 → 2.811 | 14.5 → 7.5 | 57/45/22/0 → 57/22/1/1 |
| servo | humanduel | 32.8 → 32.8 | 2.997 → 3.006 | 15.9 → 15 | 70/47/26/1 → 81/37/15/1 |
| servo | press | 32.8 → 33.2 | 2.683 → 2.797 | 11.7 → 11.4 | 64/48/36/0 → 165/103/139/0 |
| torque | duel | 34.7 → 32.5 | 2.261 → 2.137 | 9.5 → 10.3 | 67/28/27/8 → 68/5/11/0 |
| torque | humanduel | 37.5 → 36 | 2.42 → 2.146 | 11 → 11.1 | 89/29/34/9 → 143/14/36/8 |
| torque | press | 42.8 → 42.8 | 2.201 → 2.028 | 9.7 → 9.3 | 94/47/13/1 → 322/46/109/14 |
| kronk | duel | 34.1 → 31.4 | 2.377 → 2.245 | 12.2 → 8.2 | 49/77/0/0 → 77/5/0/0 |
| kronk | humanduel | 29.9 → 30.9 | 2.737 → 2.449 | 10.4 → 9.1 | 41/78/0/3 → 96/29/0/2 |
| kronk | press | 28.3 → 29.4 | 2.695 → 2.633 | 8 → 9.9 | 41/69/2/3 → 115/219/13/3 |
| krump | duel | 30 → 26.9 | 2.891 → 2.533 | 8.2 → 5.8 | 34/39/29/9 → 54/12/5/1 |
| krump | humanduel | 32.7 → 25.8 | 2.813 → 2.577 | 7 → 11.2 | 36/27/30/1 → 54/33/5/14 |
| krump | press | 32.3 → 16.9 | 2.757 → 1.901 | 7.7 → 7.1 | 53/29/21/0 → 53/70/11/95 |

## What landed

| Cycle | Commit | Result |
|---|---|---|
| 1 | a9cfd3cb6 | Measure continuous movement and attack with the press bot. |
| 2 | 1836ea66c | Introduce the opt-in table, brace, perfect timing, collapse, riposte and feedback. |
| 3 | bbd70481e | Give an ordinary block, quiet gap or close miss a way out of the brace. |
| 4 | 786c89f84 | Count a fresh blade contact after the initial aim check and retain a press across recovery. |
| 5 | 9a3cc165a | Route a pinned test bot round cover. Krump seed 3 went from 215 seconds stuck to a 31.1 s win. |
| 6 | 65cc347bd | Move the guard to the FX band so a van cannot hide it. |
| 7 | 5b8cd19bd | Make deflections compress the dark shield and reserve the bright split for an opening. |
| 8 | d5ed40021 | Light the centre when the counter is in reach. |
| 9 | 6de45a3c3 | Exercise release and attack through the pilot and add the [playtest card](PLAYTEST.md). |
| Audit | 33dbd12e2 | Check the 90 runs against the summaries and retain paired results by seed. |

**Changed course.** I dropped the brace that followed Rivet through a retreat and the bright
flash on each blocked hit. I moved a low marker off Torque's face and reduced the old star's
reach to 45% of base. I also rejected a swing-start-only test when the blade visibly
connected with Kronk at an aim dot of 0.19. The fallback needs an actual fresh blade hit.
[Journal](JOURNAL.md) records the intermediate takes and the limits of each fix.

**Flag check.** With only brain and defence enabled in a boss arena, the encounter supplies a
stance book. Wheel controls give the live guard. No global setting is rewritten. With the
duel kit on, the seed 1 Torque MP4 had the same SHA-256 with global stance on and off.
Leaving both global stance and the faster kit off gave Torque duel 39.7 s (3/3),
humanduel 92.7 s (3/3 with four deaths) and press 0/3 (42 deaths, 88–92% boss HP left).
This extra check is outside the headline numbers. Preset legacy controls lack a live
guard. On wheel defaults release right mouse before pressing F to counter.


## Verification

- Closing lint passed 22/22 over 3,238 GDScript files.
- The full headless scenario suite passed **71/71**. No digests moved.
- The full unit and integration runner reported **6,541 passed, 3 failed, 2 skipped**.
  The three failures are the known older native DLL cases. One is in
  `project/tests/unit/test_city_cop_fire.gd` and two in
  `project/tests/unit/test_city_police_run.gd`. All read past index 5 in a native result.
  Triage found no changed dependency. The runner retried those cases internally.
  The two skips are missing tilt card strips. GUT also marked one parked-car case risky
  because it made no assertion, accounting for the difference from its own 6,540 passes.

- Changed GUT passed 2,439 tests after the last input test. Changed scenarios passed 45/45
  after the last bot change. Later edits were render, test and documentation only.
  The debt check passed with the baseline unchanged.
- A 240-tick headless arena start with the playtest flags and no bot exited 0 with no
  script error or unknown flag. In the 470-frame humanduel comparison with the brain off,
  both the MP4 and the probe were byte identical with defence on and off.
- All 90 main comparison logs and raw results were checked against their summaries. All
  were marked contended. Times use simulation ticks. All 90
  logged the same headless shader compiler condition from `project/features/combat/kills/kill_char_fx.gd`,
  including the baseline. No SCRIPT ERROR appeared. Godot also logged resource and object
  warnings at shutdown. These remain unresolved.
- The seven masters decoded with video and audio. Captures used the repository take scene,
  the second monitor, governor and a local wrapper to keep game sound and limit encoding
  to one thread. Raw movies were removed. The index lists all seven clips and five stills.
- In cycle 5 an interrupted lint run marked many Node test files failed without assertions.
  The unchanged retry passed all 22 checks.


## Shared edits

All gameplay changes require enrolment with the boss brain and defence flag together. The
new style can be selected independently to measure pressure on the baseline. The detour
around solid cover and the duellists' timing changes are gated for the experiment.

| File | Reason |
|---|---|
| `project/data/tables/launch_flags.json` | Register `--defence-pays=on`, default off and sim true. Admit press in the style enum. |
| `project/data/tables/boss_defence.json` and `project/data/schemas/boss_defence.schema.json` | New per-boss timing, contact count and stance wear data. |
| `project/features/bosses/boss_blow.gd` | Recognise first real invulnerable contact in an attack. |
| `project/features/bosses/boss_fight.gd` | Allow one recovery tick for the boss's own parry response and refuse daze while braced. |
| `project/features/bosses/boss_view.gd` | Mount feedback once the body has its layer and scale. |
| `project/features/bosses/brain/boss_brain.gd` | Own defence, read roll timing and include its state when hashing. |
| `project/features/bosses/brain/boss_finish.gd` | Recognise a new follow-up, protect a late wind-up and signal payoff. |
| `project/features/bosses/brain/boss_guard.gd` | Drop armour on an intact block. |
| `project/features/bosses/stance/boss_stance.gd` | Enrol the main fight, charge wear, settle a parry and expose counters. |
| `project/features/bosses/stance/boss_parry_flash.gd` | Shrink the star to 45% so the hand reads. |
| `project/features/combat/duel/duel.gd` | Let the enrolled boss refuse the damage transaction. |
| `project/features/combat/duel/parry_timing.gd` | Query the first ticks of an armed raise. |
| `project/features/player/melee_contact.gd` | Stop a braced hit before melee shove or stun. |
| `project/features/bosses/boss_bot.gd` | Dispatch press, the through-roll and the route around a jam. |
| `project/features/bosses/boss_bot_style.gd` | Name the new style. |
| `project/features/bosses/boss_bot_press.gd` | New attacker who always moves and never reads a tell, guards or rolls. |
| `project/features/bosses/boss_bot_duel.gd` | Time the late guard and commit the perfect reader to parry or roll. |
| `tools/bosses/numbers.mjs` | Let the numbers runner select press. |
| `docs/decisions.md` | Record the design choices and alternatives. |

New lane files in `project/features/bosses/defence/` hold BossDefence, BossDefenceTable,
BossDefenceView, BossBotRiposte and BossBotDetour. Coverage lives in the five unit scripts
for boss_defence, boss_defence_table, boss_defence_view, boss_bot_press and boss_riposte.
I removed a temporary facing probe in `project/dev/n37_torque/torque_take.gd` after diagnosis.
I left the shared boss rows, PlayerMelee, hit_link, native code and digests alone.

## Takes

In C:/Users/kazda/kiro/gtai-masters/n38/x-defence/ with frames.json and five stills.
The first three clips run about 85 seconds together, zones off at normal speed.

1. **torque-split.mp4** · Seed 1. Watch the right at 1.8 s for the spin roll and 5.5 s
   for the jab parry. Left is the control. Sound follows the right. The decisions diverge,
   so the two sides show the same elapsed time and seed. Attacks differ.
2. **press-loss.mp4** · The closed shield stays dark. The spin puts Rivet down at 15.8 s.
   This ends before the respawn. The full loss is in the numbers.
3. **kronk-human.mp4** · Seed 2, the entire fight at normal camera scale. The bot takes hits,
   pays off nine guards and five rolls, then finishes on 26.6 HP. This is a deathless example.
4. **kronk-reach.mp4** · Seed 3, the missed opening and the next one taken. Watch the centre
   of the split shield go from empty to lit as Rivet closes.
5. **press-control.mp4** · Seed 1 with defence off. The spin gets Rivet sooner at t766,
   but Torque has already lost 75.5 HP. With defence on, Rivet survives until t948 and
   takes just 3 HP off Torque. The penalty for constant pressure is lost progress.
6. **torque-before.mp4** and **torque-after.mp4** · Original framing and separate game audio.
   The control probe matches the recording made on the base.

## Calls for the owner

- **Can you see when to attack without taking your eyes off the boss?** I would keep the
  split shield for the first playtest and add a real braced pose before turning it on by default.
- **Should a patient player win without perfect timing?** I would keep the ordinary block,
  close miss and pause as ways through. If a newcomer spends a whole life bouncing off a
  guard, improve how the boss shows the release before changing damage.

## Next

Try Torque by hand first, with the zones hidden. Check whether a player can read the spin,
roll into it and consciously choose to turn and cut. Repeat the three styles on the merged
boss poses, tracking, push and respawn changes. None of those parallel changes are in these
measurements. The bot ordering is a property of this worktree and these seeds.
