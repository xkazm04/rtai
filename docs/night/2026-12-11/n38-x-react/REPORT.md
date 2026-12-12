# RTAI · A boss that keeps Rivet in sight

n38 x-react · 12 December 2026 · base 4b54d4c75 · zones off

## Design note

**Keep the last 18 ticks for the player.** Kronk used to pick the first hurl,
look away and keep that bearing while Rivet ran across him. On the base, the
picker already got a chance on every free tick. The fight set the lock to
the entire wind-up. Some scripts committed their own aim early too. The
first measurement found 2,662 of 2,671 observed locks by tick one. The next
attack could be a second away and most recoveries had no footwork.

Shortening waits would take away punish time. Snapping onto Rivet would
make a good flank hard to read. Instead, spend the preparation turning
toward his projected position. At the plant, check the actual reach. If the
blow will fall short, pull the foot across, leave a punish and step back in.
Otherwise keep the aim and origin fixed through impact. Move between blows
and acknowledge the next action even if the body is committed.

**Keep this opt-in for a player test.** On the three requested bosses the
human bot still finished 9/9, with deaths up from 10 to 20. The pursuit
looks much more engaged. Servo and Kronk in particular ask a lot more of
Rivet's defence. The new layer alone leaves room for better attack poses
and more consistent reacquisition.

## Watch these first

The folder C:/Users/kazda/kiro/gtai-masters/n38/x-react/ has five MP4s,
five stills and frames.json. The first three take about 99 seconds at 60 fps.

1. **01-kronk-compare.mp4** · 12 s, kite seed 1. Base left, tracked right.
   Look at the hurl at 2 s and where his feet are at 6 s. The two bots
   react to their fights and the paths diverge. Separate views are
   04-kronk-before.mp4 and 05-kronk-after.mp4.
2. **02-king-human.mp4** · 71 s, humanduel seed 2. Full fight through defeat,
   one Rivet death. Watch the skid, the punish under the bumper, then the
   return to close range on foot. The respawn briefly separates them.
3. **03-servo-rounds.mp4** · 16 s, kite seed 1. See the glint at 1 s. The
   dash misses. He moves 2.5 m along the crates during recovery, ticks
   132–186, and the swipe still starts at 187.

## How it plays

**Gap 1 · Tells.** The turn, plant and change of step are readable on
Kronk. His hurl starts at 49. The old bearing was −125° all the way through
the throw. The new crane turns through −164° and plants near +178°. The
scrap crosses the runner's lane. At close range the two paper glints can
disappear in hit flashes and facing on a sprite can be coarser than aim.
A check can look like an ordinary sidestep. I would give the plant and
pulled swing their own foot contacts. See
`docs/night/2026-12-11/n38-x-react/ART-BRIEF.md`. No new art or floor zones.

**Gap 2 · Attention.** Against kite, mean first movement after a break
improves from 49 to 15 ticks for King, 34 to 15 for Servo and 61 to 27 for
Kronk. Across all five bosses, tracked aim or origin changed after **0 of
2,543 observed locks**. Of 2,517 tracked direct activations, 16 missed
after already being outside at the sample. All were Servo's deliberate
vault over a reachable player. He can still chain from the far side.

The word *never* would overstate it. Rivet can escape a committed blow.
Torque misses both opening spins in the final orbit take, even though his
full-run orbit empty rate fell from 68% to 48%. Guard, counter, skid,
close braking, blocked paths and short turns still contribute stationary
ticks. Servo's human first response worsened from 18 to 31 ticks, with
only 1 of 25 departures answered within three ticks. Kronk answers kite
sooner but returns within three seconds less often (35% → 26%).
His reach often does the work from outside six metres.

**Gap 4 · Defence.** A checked swing keeps the cooldown and takes the
attack's punish multiplier in its punish window. A close recovery arcs
around Rivet at constant radius. A break or daze still buys time. The
boss can register a roll with a glint while its attack stays fixed.
There is no new invulnerability, parry reward, damage, HP, arena obstacle
or hazard. Across five bosses, human victories stayed at 13/13 with
16 → 27 deaths. Kite and orbit together went from 17/26 to 10/26 victories
and 46 → 123 deaths. King and Torque still lose to both ranged styles.
The samples show pressure. They cannot establish the value of a perfect
defence in a human hand.

## Measurements

Off → on in a real ArenaSession, same seed and style, zones hidden. King,
Servo and Kronk use seeds 1–3. Krump and Torque use 1–2. 60 ticks/s.
Stop on defeat or the numbers cap (18,000 ticks for King, 14,400 otherwise).
A dash in a table means no sample. Small groups, no confidence claim.
Example for King, with the governor loaded and GODOT_BIN set per the brief.

```sh
node tools/bosses/attention.mjs --boss=king --bots=humanduel,kite,orbit --seeds=1-3 --jobs=1 --game-flag=--boss-track=on --out=build/track/roll/king --label=n38-react-roll
```

The runner supplies brain, duel kit and stance on and tell zones off.
Change track, output and label together for the off runs. The baseline
for Torque used the final binary path with tracking off. The other four
were measured earlier. King, Servo and Kronk were measured on the base
before enabling the new logic. All 39 off-path repeats matched every game
telemetry field and the eight compared attention measures. I excluded
the probe block from the field comparison because the later probe adds
counters. Its additional action counters supply the last table's off
column. Thirteen tracked repeats also matched including the probe.
Against the standard numbers run, nine original King duels agreed except
for an instant trigger expiring after defeat.

- **Duels.** Boss downed / runs, mean seconds to defeat among wins, mean
  damage the boss dealt, total Rivet deaths, pick rate, Shannon entropy in
  bits, mean ticks from latest action to the next pick within 120 ticks.
  Calm counts are <0.5, 0.5–1, 1–2 and ≥2 seconds, excluding dashes and
  delayed threats. Calm can include walking. Check the separate movement
  measures before interpreting the pick delay.
- **Still.** During IDLE, RECOVER or CHECK in any current damaging attack's
  pick band, regardless of cooldown, share of ticks below 0.5 m/s and
  turning less than 1° per tick. Both actors must be alive. Exclude daze,
  transitions and knockdowns. Deliberate holds count.
- **Lost whiff.** Share of direct activations outside coverage at 18 ticks
  remaining (or the row lock if shorter) that finished without contact or
  being met. **Empty** samples coverage at activation, including escapes
  since the plant. Both use a swept lane for charges. **Drift** counts
  attacks with any observed change of aim or origin after lock through
  active, including script placement. It does not measure pose accuracy.
- **Flight.** Rivet crosses out through 6 m while separating faster than
  1 m/s. Answer on the first step inward at ≥0.5 m/s or turn reducing the
  bearing error by ≥1°. Prompt share uses all departures. Return means
  physically back within 6 m by 180 ticks. Times are conditional means.
  Death, transition or a break can cut a sample short. Either actor can
  close the distance. Ongoing movement can answer on tick zero.
- **Commitments.** Checks and active blows are counts. Parentheses give
  vaults among lost whiffs. Hand, roll and shot show same-tick registrations
  over visible eligible cues. Count hand wind or swing edges and accepted
  shots, with roll, hand, shot priority for ties. Steps are commands in
  hand/roll/shot order. A wall can clip a step. Quick / free counts actual
  velocity changes of ≥1.5 m/s on cues following a between-attacks tick.
  These include ordinary acceleration and pushes. The registration count
  cannot establish whether a player noticed the glint.

### Duels

| Boss and bot | Downed | TTK s | Taken | Deaths | Picks/min | Bits | React t | Calm buckets |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| king humanduel | 3/3 → 3/3 | 61.4 → 68.1 | 143.2 → 231.1 | 3 → 5 | 28.8 → 27.4 | 3.134 → 3.094 | 7.7 → 7.1 | 66/13/30/4 → 58/22/30/8 |
| king kite | 3/3 → 3/3 | 140.5 → 154.6 | 150 → 294.7 | 1 → 7 | 20.7 → 21.3 | 3.409 → 3.64 | 65.5 → 63.8 | 83/33/76/3 → 85/35/83/13 |
| king orbit | 3/3 → 3/3 | 144.3 → 170.8 | 90 → 401.3 | 1 → 9 | 22.9 → 22.2 | 3.532 → 3.574 | 66.8 → 66.3 | 73/46/85/3 → 80/45/92/16 |
| servo humanduel | 3/3 → 3/3 | 79.9 → 101.8 | 213.7 → 365.3 | 4 → 9 | 32.8 → 33 | 2.997 → 3.119 | 15.9 → 21 | 70/47/26/1 → 74/48/49/1 |
| servo kite | 1/3 → 0/3 | 237.1 → – | 248 → 356 | 6 → 8 | 28.7 → 26 | 3.149 → 3.278 | 70.9 → 70.5 | 170/191/68/5 → 140/109/121/20 |
| servo orbit | 1/3 → 0/3 | 223.5 → – | 305.7 → 486.3 | 7 → 13 | 31.2 → 32.6 | 2.968 → 3.172 | 69.8 → 67.3 | 139/194/92/2 → 152/145/118/4 |
| kronk humanduel | 3/3 → 3/3 | 74.5 → 77.6 | 168.7 → 268.7 | 3 → 6 | 29.9 → 29.4 | 2.737 → 2.574 | 10.4 → 8.5 | 41/78/0/3 → 54/66/4/5 |
| kronk kite | 2/3 → 0/3 | 227.2 → – | 252.3 → 606.7 | 6 → 16 | 22.6 → 22 | 2.6 → 2.652 | 80.6 → 77.2 | 46/229/8/4 → 47/219/7/19 |
| kronk orbit | 3/3 → 0/3 | 201.5 → – | 204 → 685.3 | 2 → 19 | 24.3 → 23.4 | 2.566 → 2.799 | 82.5 → 75.6 | 34/229/2/1 → 62/232/8/16 |
| krump humanduel | 2/2 → 2/2 | 55.5 → 55.5 | 168.9 → 175.7 | 2 → 2 | 32.5 → 35.2 | 2.808 → 2.796 | 6.4 → 8.1 | 23/20/21/0 → 24/21/17/1 |
| krump kite | 0/2 → 0/2 | – → – | 380.5 → 976 | 12 → 24 | 18.8 → 21.2 | 2.233 → 2.619 | 89.4 → 75.1 | 61/39/84/13 → 54/35/77/17 |
| krump orbit | 0/2 → 0/2 | – → – | 310.5 → 1067 | 11 → 26 | 18.8 → 19.4 | 2.069 → 2.362 | 78.8 → 86 | 58/37/77/30 → 38/30/76/30 |
| torque humanduel | 2/2 → 2/2 | 84 → 111.5 | 250.7 → 286.4 | 4 → 5 | 37.3 → 39.4 | 2.513 → 2.489 | 12 → 14.3 | 59/19/27/5 → 91/21/27/10 |
| torque kite | 2/2 → 2/2 | 207.4 → 198.6 | 65 → 85 | 0 → 0 | 34.6 → 39.3 | 2.705 → 2.657 | 61.1 → 52.1 | 139/77/43/5 → 137/77/34/18 |
| torque orbit | 2/2 → 2/2 | 189.2 → 192.3 | 85 → 126 | 0 → 1 | 37.4 → 42.6 | 2.649 → 2.665 | 57.9 → 52.7 | 160/66/31/4 → 143/88/38/7 |

### Attention

| Boss and bot | Still % | Lost whiff % | Empty % | Answer ≤3t % | Answer t | Return % | Return t | Drift |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| king humanduel | 57.16 → 18.82 | 9.52 → 0 | 21.43 → 3.49 | 42.86 → 70 | 2 → 5.1 | 100 → 100 | 42.43 → 29.2 | 0 → 0 |
| king kite | 53.24 → 7.92 | 16.2 → 0 | 61.97 → 24.11 | 11.48 → 33.8 | 49.36 → 15.24 | 57.38 → 70.42 | 62.97 → 63.44 | 0 → 0 |
| king orbit | 58.48 → 13.26 | 16.98 → 0 | 74.21 → 32.34 | 12.77 → 39.24 | 49.06 → 15.15 | 71.28 → 65.82 | 68.24 → 60.12 | 0 → 0 |
| servo humanduel | 49.54 → 3.66 | 5.71 → 0.74 | 19.05 → 10.37 | 12.5 → 4 | 17.57 → 31.13 | 100 → 88 | 45.83 → 64.73 | 69 → 0 |
| servo kite | 59.73 → 13.96 | 16.12 → 3.24 | 45.07 → 23.61 | 12.92 → 26.92 | 33.73 → 14.95 | 83.71 → 93.27 | 69.29 → 62.51 | 174 → 0 |
| servo orbit | 61.3 → 8.44 | 17.88 → 2.63 | 39.39 → 20.72 | 8.28 → 25.4 | 34.5 → 14.29 | 89.94 → 91.27 | 62.26 → 55.29 | 213 → 0 |
| kronk humanduel | 81.71 → 5.35 | 16.98 → 0 | 33.02 → 0.96 | 0 → 25 | 50 → 5.71 | 90.91 → 87.5 | 60.8 → 30.14 | 35 → 0 |
| kronk kite | 72.87 → 13.72 | 33.46 → 0 | 53.94 → 7.3 | 17.95 → 30.26 | 61.33 → 26.96 | 34.62 → 26.32 | 62.89 → 51.65 | 70 → 0 |
| kronk orbit | 85.62 → 14.4 | 41 → 0 | 64.44 → 8.75 | 1.72 → 33.33 | 80.9 → 24.42 | 46.55 → 44.09 | 80.19 → 58.39 | 91 → 0 |
| krump humanduel | 35.07 → 6.51 | 3.51 → 0 | 1.75 → 5.36 | 0 → 20 | – → 10.8 | 100 → 100 | 37.33 → 37.2 | 0 → 0 |
| krump kite | 65.99 → 11.27 | 22.07 → 0 | 73.79 → 7.86 | 13.16 → 38.75 | 52.17 → 18.51 | 43.42 → 57.5 | 88.97 → 71 | 39 → 0 |
| krump orbit | 64 → 12.38 | 22.22 → 0 | 77.08 → 9.09 | 15.48 → 34.09 | 48.01 → 16.44 | 35.71 → 56.82 | 93.97 → 58.6 | 41 → 0 |
| torque humanduel | 44.29 → 21.31 | 4.12 → 0 | 12.37 → 6.82 | – → – | – → – | – → – | – → – | 0 → 0 |
| torque kite | 58.72 → 2.39 | 25.11 → 0 | 69.26 → 45 | 5.69 → 30.43 | 35.88 → 14.56 | 95.93 → 98.55 | 52.74 → 33.57 | 0 → 0 |
| torque orbit | 65.97 → 3.33 | 22.67 → 0 | 68 → 47.6 | 7.14 → 50 | 32.51 → 12.13 | 99.11 → 100 | 39.96 → 24.06 | 0 → 0 |

### Commitments and action ticks with tracking

| Boss and bot | Checks / active | Losses (vaults) | Hand | Roll | Shot | Physical steps | Quick / free |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| king humanduel | 1 / 86 | 0 (0) | 483/483 | 21/21 | 26/26 | 168/1/8 | 123/288 |
| king kite | 16 / 141 | 0 (0) | 0/0 | 116/116 | 851/851 | 0/0/220 | 218/465 |
| king orbit | 12 / 167 | 0 (0) | 0/0 | 146/146 | 841/841 | 0/0/232 | 227/457 |
| servo humanduel | 4 / 135 | 1 (1) | 458/458 | 14/14 | 9/9 | 258/0/1 | 218/260 |
| servo kite | 25 / 216 | 7 (7) | 0/0 | 163/163 | 847/847 | 0/0/441 | 434/486 |
| servo orbit | 34 / 304 | 8 (8) | 0/0 | 193/193 | 908/908 | 0/0/492 | 482/508 |
| kronk humanduel | 4 / 104 | 0 (0) | 572/572 | 30/30 | 24/24 | 285/4/3 | 275/302 |
| kronk kite | 21 / 233 | 0 (0) | 0/0 | 210/210 | 1139/1139 | 0/0/420 | 433/612 |
| kronk orbit | 7 / 263 | 0 (0) | 0/0 | 260/260 | 1146/1146 | 0/2/506 | 513/573 |
| krump humanduel | 0 / 56 | 0 (0) | 365/365 | 8/8 | 3/3 | 193/0/1 | 175/218 |
| krump kite | 19 / 140 | 0 (0) | 0/0 | 110/110 | 872/872 | 0/0/417 | 410/515 |
| krump orbit | 12 / 132 | 0 (0) | 0/0 | 115/115 | 816/816 | 0/0/446 | 428/490 |
| torque humanduel | 4 / 132 | 0 (0) | 518/518 | 3/3 | 7/7 | 181/0/1 | 109/271 |
| torque kite | 46 / 200 | 0 (0) | 0/0 | 187/187 | 774/774 | 0/0/349 | 369/439 |
| torque orbit | 41 / 208 | 0 (0) | 0/0 | 191/191 | 728/728 | 0/0/328 | 342/395 |

### Movement on the action tick

| Boss and bot | Free cue ticks off → on | Velocity change ≥1.5 m/s off → on |
| --- | ---: | ---: |
| king humanduel | 286 → 288 | 5.2% → 42.7% |
| king kite | 473 → 465 | 1.1% → 46.9% |
| king orbit | 464 → 457 | 1.7% → 49.7% |
| servo humanduel | 306 → 260 | 1.0% → 83.8% |
| servo kite | 580 → 486 | 5.3% → 89.3% |
| servo orbit | 508 → 508 | 5.3% → 94.9% |
| kronk humanduel | 343 → 302 | 0.0% → 91.1% |
| kronk kite | 652 → 612 | 3.8% → 70.8% |
| kronk orbit | 581 → 573 | 0.2% → 89.5% |
| krump humanduel | 222 → 218 | 11.7% → 80.3% |
| krump kite | 489 → 515 | 4.5% → 79.6% |
| krump orbit | 516 → 490 | 5.6% → 87.3% |
| torque humanduel | 211 → 271 | 8.1% → 40.2% |
| torque kite | 404 → 439 | 7.4% → 84.1% |
| torque orbit | 358 → 395 | 8.9% → 86.6% |

## What changed each cycle

Full observations and failed trials are in
`docs/night/2026-12-11/n38-x-react/JOURNAL.md`.

| Commit | Outcome |
| --- | --- |
| be2813c93 | Measured the early freeze, added per-boss turn and prediction, planted the tell late. |
| aa94c0656 | Checked a lost swing before it could fire, chain or trigger a scripted effect. |
| 18177dd89 | Filtered unreachable picks, cut across a runner and routed around a blocked line of sight. |
| b4a697867 | Spent recovery closing or circling at punish distance. |
| a9849117a | Added action-tick body glints and steps. Replaced an incorrectly scaled glint. |
| abde312a8 | Rounded cover during recovery and limited the correction to one step. |
| 4fdcec090 | Kept King rolling after the skid when there is forward room. |
| b943e1880 | Reverted a 24-tick crane plant and a shorter 0.12 s lead trial. Kept the film and three-seed evidence. |
| 00472518b | Raised Torque's lead from 0.12 to 0.20 s. Orbit empty openings fell 120 → 99 of 208. Kite checks rose 33 → 46. |
| 9804f6834 | Checked step changes against matching off runs and repeated the final duels. |

The first checked build exposed a Krump standoff behind the wreck. The
new pursuit changed the ejection site and the human seed finished. A
static-target test exercises the blocked route independently. Kronk's
earlier plant helped some runners but slowed his answers and left human
deaths at six. Cutting his prediction instead cost the human two more
deaths. His final lead stays 0.23 s. No tell durations changed.

## Shared edits

**Flags.** `project/data/tables/launch_flags.json` registers
`--boss-track=on` as a simulation experiment, default off. It requires
`--boss-brain=on`. The films also use `--duel-kit=on --stance=on --tell-zones=off`.
Embedded fights without explicit enrolment keep their own setup.
`project/data/tables/boss_track.json` and
`project/data/schemas/boss_track.schema.json` hold rates and timings for
the five bosses. No boss rows, individual boss scripts or native code changed.

| Existing shared file | Reason |
| --- | --- |
| `project/features/bosses/boss_fight.gd` | Read the plant, delegate one moves tick, append CHECK, apply its punish and write extra state only when enrolled. |
| `project/features/bosses/boss_view.gd` | Attach the render-only glint to tracked fights. |
| `project/features/bosses/brain/boss_brain.gd` | Enrol, observe walls and accepted fire, guide movement after the authored step. |
| `project/features/bosses/brain/boss_turn.gd` | Route the initial aim and same-tick script calls through a single turn budget. |
| `project/features/bosses/brain/boss_picker.gd` | Filter impossible direct picks before scoring. |
| `project/features/bosses/brain/boss_reactions.gd` | Apply that reach check to queued reactions too. |
| `project/features/bosses/brain/boss_meter.gd` | Include checked recovery in calm time. |
| `tools/debt/accepted.jsonl` | Record the new dev probe and its extended action counters, 168 then 205 dev lines. |
| `docs/decisions.md` | Record design choices and rejected alternatives. |

New scripts in the shared brain, with UIDs, divide the work as follows.

- `project/features/bosses/brain/boss_track.gd` owns the tick and lock.
  `project/features/bosses/brain/boss_track_row.gd` reads tuning.
- `project/features/bosses/brain/boss_track_spot.gd` reads the existing
  geometry for special moves. `project/features/bosses/brain/boss_track_check.gd`
  tests reach and takes the recovery step.
- `project/features/bosses/brain/boss_track_walk.gd` and
  `project/features/bosses/brain/boss_track_route.gd` guide the chase,
  car, recovery and local detours.
- `project/features/bosses/brain/boss_track_reflex.gd` reads visible
  action edges. It consumes the union of hand fire and stage shot counts
  once locally, including bots. Check this overlap when merging core's
  shot work. `project/features/bosses/brain/boss_track_glint.gd` draws
  two paper highlights on the body for up to ten ticks.

**Measurement and tests.** `project/dev/boss_attention/attention.gd`,
`project/dev/boss_attention/attention.tscn`,
`project/dev/boss_attention/dev.json` and
`project/dev/boss_attention/attention_meter.gd` run and sample the duel.
`tools/bosses/attention.mjs` and `tools/bosses/attention.test.mjs`
aggregate and test the counts. Live-script tests cover the lock, reach,
route, movement and cues in
`project/tests/unit/test_boss_track.gd` and
`project/tests/unit/test_boss_track_{reflex,route,walk}.gd`.

The summaries are
`evidence/bosses/n38-react-off-{king,servo,kronk,krump,torque}.json` and
`evidence/bosses/n38-react-roll-{king,servo,kronk,krump}.json` with
`evidence/bosses/n38-react-ahead-torque.json` for final Torque.
`evidence/bosses/n38-react-roll-torque.json` is the earlier 0.12 s trial.

## Calls for the owner

- **Can you see the commitment without the floor?** I would keep the
  18-tick plant and test a heel-down pose or suspension dip before
  considering default-on. Try changing direction once as the arm rises
  and once when it stops turning.
- **How often should movement alone save Rivet?** I would preserve a clean
  roll after commitment. Test Servo's close recovery and Kronk's first
  hurl with the merged defence work before asking for more pursuit.
  The deaths and the long calm stretches both deserve attention.

## Next

Review the human departures at Servo's crates. Separate a retreat to a
safe respawn from an on-floor player he could actually follow. Then check
the vault's first landing and next attack as a pair. Keep the deliberate
cross-up only if the player can read the turn back. In the merged build
repeat the five matchups and compare the action counts for duplicate shots.

## Checks and limitations

- 30 focused GUT cases and two Node meter tests passed. The final change
  passed 2,286 affected unit tests and 44 affected scenarios.
- Full closing lint passed all 22 checks over 3,241 GDScript files.
- All reported duel groups completed with zero script errors. The movie
  runner exited successfully but logged cleanup errors, including leaked
  objects and resources still in use, on both base and tracked takes.
  The MP4s and probes were readable. Raw AVIs were removed.
- The off comparison checks telemetry. Scenario digests are the separate
  regression check. The combat results are from this lane before merge.
- The full unit suite ran once with automatic reruns disabled. **6,550 passed,
  3 failed, 2 skipped.** The failures were the native/reference round test
  in `project/tests/unit/test_city_cop_fire.gd` and the file and same-seed
  tests in `project/tests/unit/test_city_police_run.gd`. All three match
  the older native DLL failures listed in the common brief. Triage reported
  no changed dependency for any of them. Left the native code and DLLs
  alone. The pending ghost-card cases lacked Tonnage and Ohm strips.
- All **71/71 full scenarios passed** at 09:42. No golden or scenario
  digest files changed. The tick-180 mismatch logged by the movement
  replay is its expected negative control, which deliberately turns off
  cover and vault for the second playback. No boss test failures.
