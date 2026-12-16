# After Hours · two-hour studio pass

Measured on 16 December 2026 in the Godot developer build. Open the
[review workflow](studio.md) to reproduce the cuts or the
[subengine index](README.md) to start from a mechanic. The final gallery
lives at `build/studio/hour-02.html`. The first hour and the
[earlier nine-job playtest](../side_mission_results.md) remain separate.
The campaign has no dependency on these scenes.

## What to try by hand

| Scene | Decision to test | What the main run actually did |
| --- | --- | --- |
| [Shift Change](shift.md) | Trade a favour for access, or risk the foreman's collar by broadcasting his signature. Look for an opportunity to walk away with the proof. | Gathered three logs and a witness, proved the forgery, broadcast it and left debt-free. |
| [Relay Run](relay.md) | Deliberately empty the spool. Time the rewind, then compare a normal tag with a doubled one. Follow the moving fingers, the impact and the first part to detach. | Tagged 34 carriers and recovered the relay with a full shell. |
| [Cloudbreak](cloud.md) | Commit to the rescue or cut the collectors. Check whether the irreversible choice is legible before confirming it. | Landed three Links per ally and left Daystar alive at 342 HP. |
| [Last Exit](exit.md) | Take both forks. Enter a curve at speed. Compare coasting, braking and a handbrake slide. Release the stick and watch the car settle after landing. | Took the sidings, drift-boosted 15 times, collected 35 parcels and finished 17 m behind the truck. |
| [Missing Minutes](minutes.md) | Identify a body from a wrist, a receipt and an order. See whether the clock alone is enough to implicate the porter. | Identified the porter in 40 inspections without hints. |
| [Silent Manifest](silent.md) | Try the same noise twice. Break sight and see where a second guard searches. At the relay, release the dash before the press closes to spare a porter. | Took the lift, obtained both records, used the press and escaped without triggering a report. |
| [Switchyard](switchyard.md) | Jump early from a crane, then release on gold. Drop onto a moving train and use a spring to climb out. | Used eight swings and eight springs. Finished with three seals and all three hearts. |
| [Rewire](rewire.md) | Compare a hand before and after the finger trade. Check the reply in the forecast. Try leaving the dealer alive. | Took the trade on tick 2017 and won with 13 HP after seven turns. |
| [Air Mail](mail.md) | Leave the fast line to pick up a fare. Try a roll with a passenger aboard, then retry with a safe delivery. | Centred 24 rings, cleared six gold gates and delivered a passenger for 1,000. |
| [Servo and Kiln](boss.md) | Watch a courier bank and a furnace plant. Identify the next move while both guides are hidden. Compare a moving guard, an early escape and a late counter. | Won both fights. The same pilot hit matching review marks across all four art treatments. |

### Why these checks matter

The primary runs prove that a route can finish. They rarely show a costly
mistake. For a first human session keep the tutorial switches off, record the
first failed decision and ask what the player expected. Retry the same passage
without explanation, then show the aids. A player who still cannot predict
the outcome needs a clearer signal. One who predicts it but cannot make the
input needs a control or timing pass. Keep those observations separate.

- The workshop quiz at `build/field/index.html#read` physically stops the
  seven cue clips at commitment. Count first answers before looping. Check
  if the same movement reads after a skin change in `build/studio/workshop.mp4`.
  Live rehearsal is available from the pause menu.
- The [Cloudbreak tape](../../../tools/dev/field_tapes/03.json) removes
  three collectors in Flare and ends at tick 4,775 with Daystar down.
  The [Rewire tape](../../../tools/dev/field_tapes/09.json) opens three
  locks at tick 2,535 with the dealer still on 63 HP. Both run through
  viewport actions. The second route takes only 42.25 seconds.
- The Rewire rule study had 98 wins from 120 attack cases. The trade saved
  one of the matched attempts and cost three. All 30 vault cases won.
  These deterministic policies expose a potentially easy vault route.
  They cannot estimate a human win rate.

## Boss response compared with the previous build

The study in `node tools/dev/boss3d.mjs study` records the tick at which
each tell begins. In all twelve combinations of opponent and player behaviour,
the opening tell moved from tick 315 to tick 180. At 60 Hz the wait fell
from 5.25 s to 3.00 s. The player can also act during the handoff.
First damage comes later.

| Express Blue pilot | Previous play | Current play | Tells before → now | Mean start-to-start interval before → now |
| --- | ---: | ---: | ---: | ---: |
| Servo | 41.33 s | 33.13 s | 11 → 11 | 3.45 → 2.95 s |
| Kiln | 36.65 s | 30.35 s | 9 → 10 | 3.54 → 2.89 s |

For each interval, subtract the first start tick from the last and divide by
the number of gaps, then by 60. The scripted player finished both fights in both builds
with 100 HP, four returns against Servo and one against Kiln. Interrupts,
hit-stop and the route all affect these figures. They do not measure human
reaction time.

A useful regression check is the second attack against three different
approaches. Kiln followed the opening pulse with a rush against a stationary
Rivet, a clamp against pursuit and a vent against circling. Servo followed
its delivery with a sweep against repeated strikes and a sort against retreat.
The current Servo pilot still produces the same move order as its earlier run.
Try baiting it from the opposite side and changing direction after lock.
Keep a repeatable opening while varying the problem the player must solve.

## Frame delivery

Godot 4.7.2, Forward+, D3D12, NVIDIA RTX Spark N1X, windowed 1280 × 800,
60 FPS cap. Each row describes a live timed run with a scripted player.
Runtime is simulation ticks divided by 60. The boss timing sample covers
combat after the three-second handoff. The recording holds the ending on
screen for longer. The fixed-rate videos, images and live samples come from
separate passes. Intervals below are in milliseconds.

| Run | Play (s) | Mean FPS | 95th | 99th | Peak | ≥25 ms / samples |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 01 Shift Change | 74.62 | 59.991 | 19.420 | 22.583 | 68.492 | 5 / 4469 |
| 02 Relay Run | 68.75 | 59.985 | 18.973 | 22.402 | 79.422 | 8 / 4117 |
| 03 Cloudbreak | 62.35 | 60.015 | 19.246 | 22.764 | 43.443 | 18 / 3734 |
| 04 Last Exit | 64.57 | 59.950 | 19.227 | 23.462 | 50.804 | 26 / 3863 |
| 05 Missing Minutes | 75.60 | 60.002 | 19.366 | 24.414 | 64.846 | 37 / 4530 |
| 06 Silent Manifest | 65.13 | 59.986 | 19.522 | 21.881 | 75.464 | 4 / 3899 |
| 07 Switchyard | 65.65 | 60.011 | 19.441 | 23.257 | 63.607 | 13 / 3934 |
| 09 Rewire | 66.55 | 60.004 | 19.133 | 25.409 | 39.250 | 42 / 3986 |
| 10 Air Mail | 67.58 | 60.023 | 19.228 | 22.529 | 43.807 | 6 / 4049 |
| Servo · Express Blue | 33.13 | 60.006 | 19.482 | 20.713 | 23.729 | 0 / 1808 |
| Servo · Last Edition | 33.13 | 60.006 | 19.853 | 21.893 | 27.810 | 4 / 1808 |
| Servo · Carbon Sunset | 33.13 | 60.011 | 18.331 | 20.400 | 21.608 | 0 / 1808 |
| Servo · Night Dispatch | 33.13 | 59.934 | 17.716 | 19.129 | 32.927 | 6 / 1808 |
| Kiln · Express Blue | 30.35 | 60.001 | 19.139 | 20.580 | 21.959 | 0 / 1641 |
| Kiln · Last Edition | 30.35 | 60.001 | 19.200 | 21.587 | 23.967 | 0 / 1641 |
| Kiln · Carbon Sunset | 30.35 | 60.000 | 18.753 | 20.504 | 22.323 | 0 / 1641 |
| Kiln · Night Dispatch | 30.35 | 59.988 | 19.434 | 21.379 | 23.417 | 0 / 1641 |

### Variance

The following passes are in addition to the runs above. The first passes
are the original first-hour measurements. Board starts spend 270 rendered
frames on the side mission board before launching the job in the same process.
The table reports gameplay after that wait. The three board starts ran
sequentially with the movies, other benchmarks and test suite stopped.
Treat the changes as variation between runs. Launch path and machine load
both changed.

| Run | Play (s) | Mean FPS | 95th | 99th | Peak | ≥25 ms / samples |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Shift Change · First pass | 74.62 | 59.982 | 19.650 | 23.637 | 54.395 | 29 / 4468 |
| Shift Change · Board start | 74.62 | 60.027 | 18.922 | 22.204 | 32.773 | 1 / 4474 |
| Missing Minutes · First pass | 75.60 | 59.935 | 20.082 | 27.643 | 56.555 | 69 / 4523 |
| Missing Minutes · Board start | 75.60 | 60.022 | 19.085 | 21.728 | 30.406 | 14 / 4532 |
| Rewire · Board start | 66.55 | 60.009 | 19.307 | 23.389 | 49.972 | 24 / 3987 |

On Missing Minutes the number of long intervals fell from 69 to 37 to
14. Rewire recorded 42 on direct launch and 24 from the board. Its worst
interval nevertheless rose from 39.25 to 49.97 ms. Check both the frequency
and the severity of spikes. The averages approach the target. Individual
frames still miss it.
Some earlier passes shared the machine with development and other CPU
work. One interrupted audio-device run was discarded and repeated.
Inspect the longest frames in the gallery before drawing conclusions from a
mean. A timing spike in a live run does not establish a defect in the
corresponding movie frame.

## Handoff to a quest author

Bring the situation, the decision Rivet is allowed to make and the world
state that should survive the scene. The attempt already supplies a terminal
outcome and facts. For example, an escape and a dead witness are independent
facts. Route each fact deliberately. Treat an abandoned attempt separately
from a defeat. Decide whether retrying can undo the consequence before
wiring a save. These scenes intentionally leave the campaign consequences open.

The board's language switch only changes the dialogue variant. It does not
remove the physical consequences on screen. The new portrait and evidence
art are recorded in the [art manifest](../../../art_src/studio_rivet.manifest.json).
Review them and the edit for the intended audience before public use.
