# Meter and Relay · Night 41 second pass

Both experiments stay behind Night 41’s existing switches. The runs use scripted or recorded controls. Append `--meter-n41=off` to the cab launch for ordinary roam or `--relay-n41=off` to the street launch for straight cuts. Two questions still need a player’s judgment. Can you choose between 100 and 200 before the first stop? Can you spot the second leg of a turn in time to use it?

## Watch these first

Open the two `frames.json` lists under `build/n41b-masters` in the main checkout. Frames count from zero at 60 fps. Each comparison starts at tick 2 and runs at normal speed.

| Lead | Focus | What to watch |
| --- | --- | --- |
| Meter · compare.mp4 | 227 · 3.78 s | Read **Brake for 100** while the first phone is still ahead. Keep driving and watch the ticket change at the stripe. |
| Relay · compare.mp4 | 125 · 2.08 s | Follow the white elbow through the moving file. Check the second hit against the arrow. |

Meter pairs half-size full views with native ticket and prompt crops. Relay pairs game-scale crops above 2× detail. Both sides use the same pilot and camera. The unlabelled 1280×720 originals have no cuts.

## One more block

```sh
node tools/dev/run.mjs project/dev/meter/meter.tscn --windowed --timeout=600 -- --n41=on --seed=2
```

With the default keys, use W to drive west, S to brake and A or D to steer. With screen steering, use the displayed direction to brake against the nose. Enter the first phone’s 12 m gate. Press 1 to get out with 100, or pass the stripe for a shot at 200. Sprint with Space. Bank the fare by staying within 3 m of the red diamond for 45 ticks. Enter retries from the receipt. The deadline is 35 seconds. A wreck leaves at most eight seconds to salvage the fare.

- The ticket shows both fares immediately. On seed 2 the brake cue appears at tick 222. The bank pilot brakes at 238. Across 104 straight approaches, warning at 12 m missed 72 stops. Warning at 28 m missed 32. Braking distance alone missed 48. Projecting 0.38 seconds of acceleration before a full stop cleared all 104 in that model.
- **NOT BANKED** distinguishes a carried fare from a deposit. The red ring and ticket fill together at the phone. I dropped a third progress strip and two symbols that looked like extra digits at small sizes.
- Watch rescue.mp4 at frame 327. The loose meter rides at Rivet’s waist. The seed 6 wreck occurs in normal traffic and pays 172 at tick 1056. The four additional view checks (55° card and simple rigs, overhead and rain with reduced motion) matched the tick 890 hash `b90f801f1af4`.
- Seed 18 stopped 13.96 m away. Reaching the phone on foot paid nothing. The pointer used to vanish behind the prompt. It now stays visible through all 62 problem frames. In return.mp4 at frame 212 the arrow points back to the taxi. Rivet gets back in at tick 979, exits closer at 1075 and banks 100 at 1263. All 12 recovery attempts paid.
- To keep that pointer clear I tried moving the prompt up and clamping the pointer around square corners. A bevel reduced the largest jump on a 1680×720 screen from 18.9 to 12.8 px per quarter-degree. Across 57,600 synthetic samples at four screen sizes, partial overlaps fell from 14,571 to zero.

### How reliable is the choice?

Each cell gives **full fare / smaller fare / zero** on 24 straight attempts. The traffic target counts civilian cars. Police and other city systems still ran at zero.

| Traffic target | Seeds | Stop for 100 | Risk 200 |
| --- | --- | --- | --- |
| 0 | 1–24 | 24 / 0 / 0 | 24 / 0 / 0 |
| 24 · first pass | 1–24 | 21 / 1 / 2 | 15 / 5 / 4 |
| 24 · revised | 25–48 | 23 / 0 / 1 | 19 / 0 / 5 |
| 60 | 1–24 | 23 / 0 / 1 | 14 / 3 / 7 |
| 120 | 1–24 | 21 / 0 / 3 | 5 / 2 / 17 |

The two rows at 24 use different seeds. They measure reliability across routes. Neither proves a change in difficulty. On seeds 25–36, reacting 15, 28 or 40 ticks after a brake or exit cue gave 11 full stops and nine full doubles at each delay.

On seeds 1, 10 and 18, reversing for 45, 75 or 105 ticks and steering south of the jam paid in nine of nine attempts, including two salvages. Going north paid once. I repeated that southward escape on those three seeds with 15, 28 and 40 ticks of reaction delay, using analog steering and key-like turns in eight-tick steps. All 54 paid. Of those, 12 were salvages (including scores of 88 and 92), 18 needed multiple maneuvers and nine still crossed the parked cab footprint. Holding forward paid on one of the three. In checks/reverse.mp4 the inputs match until tick 301, 28 ticks after the jam cue. Watch the escape at frame 351. Key-like steering and a 75-tick reverse banked 100 at tick 801. The straight control is still caught in traffic at the end of the clip. The full trial expired at 2100.

**Try a moving exit.** Leaving 22 ticks inside the gate gave the same points as cautious driving on all 48 fresh runs. It saved a median 69 ticks on successful stops and 72 on doubles. In checks/deadline.mp4 at frame 137, a delay of 48 ticks still wins 100. One tick later commits the cab to phone two. Six early exits before either gate never paid.

The old pilot can run through the parked cab footprint for 26–29 ticks. I kept its tapes intact. The featured route goes around the bumper instead. The game still allows that overlap. The trial makes no Patch call, changes no campaign wallet and writes no profile.

### Retry and replay

- Across 107 stress replays, holding the distance hint near the phone reduced very brief prompts (six ticks or less, excluding exit and foot) from 195 to three. Speed and direction thresholds left 13 and 14. All 170 jam cues, all brake and exit timings and all outcomes matched. In the 246-frame seed 11 queue the prompt changed once instead of 108 times.
- At frame 510 of twelve complete bank-and-retry cycles, live objects grew from 9,922 to 13,915 before the fix. After it they stayed at 9,927. No prior stage, service, arena, heat, pilot, live input, camera or clock survived. No orphan nodes. Three simultaneous confirmations now queue one retry. A 152-object engine warning remains at process exit. The earlier 189 resource errors disappeared.
- `e04500834` installs the input device observer after threaded startup. Meter, ordinary roam and Meter-off roam now all switch hints on an injected pad press.
- `4ffd21f36` uses the existing injected bus for camera and hit cues in `project/boot/world.gd`. `298e854a3` releases the retiring camera listener. `482571159` scopes the bus and closes the ride after recording in `project/dev/meter/meter.gd`. Ordinary starts retain Events.
- `92e85e335`, `c2debc456`, `199d03d6a`, `c249c0717` and `8c6af15f2` cover the ticket, carried meter, prompts, device hints and pointer. The rules in `project/dev/meter/cab_meter.gd` and `project/data/tables/meter.json` are unchanged.

From an initialized checkout, verify the input files and replay them through the standard scene. All ten tapes replayed identically on `257983721`, including the two partial runs. All seven filmed control pairs also had byte-identical complete replay files. The featured bumper walk banked 200 at tick 784 with 65 input changes and 13 checkpoint hashes. I checked the two additional seed 10 traffic tapes separately, including the 892-tick partial control. Both replayed identically.

```powershell
node C:/Users/kazda/kiro/gtai/build/n41b-masters/meter/verification/recheck.mjs
node C:/Users/kazda/kiro/gtai/build/n41b-masters/meter/verification/recovery.mjs
```

Seed 2's canonical bank, double, salvage and loss still end at 434, 731, 653 and 979 ticks for 100, 200, 100 and 0 points. Only the last two start with a damaged cab and staged van. Keep the seed 10 jam and seed 18 wrong-exit tapes as partial runs.

## Relay

```sh
node tools/dev/run.mjs gauntlet --windowed --timeout=600 --seed=3 --n41=on --start-loadout=ghost_ohm,ghost_kerf
```

This gives you both cards before wave one on a normal street. Press 4 for Ohm, sidestep and aim through the teal contact. **White predicts an available outgoing target if you press 3 with that aim.** It does not lock a second victim. An aim change, dodge or death can spoil the turn. The dashed line ends at the encoded cursor on a near miss. A straight cut can still hit several enemies.

In these setups the first legal follow-up is 66 ticks after Ohm. A reserved contact survives the 12-tick wind-up. An accepted straight cast also spends it. A refusal leaves it intact. The moving line spans seven ticks between cuts and stays still with reduced motion.

### Did the preview tell the truth?

Of 2,880 generated layouts, 1,495 cleared the wall and body checks. I used the first 1,152 across 185 seeds. Four foes, street AI, wheel commands and normal costs. The prediction is sampled one tick before pressing. A turn counts only when the live chain bends.

| Sample | Turns | True / white | True / turns | Exact victim order |
| --- | ---: | ---: | ---: | ---: |
| First pass | 151 | 136 / 587 | 136 / 151 | 95 |
| Revised | 151 | 139 / 147 | 139 / 151 | 136 |
| First pass · 649 lateral sweeps | 98 | 87 / 346 | 87 / 98 | 60 |
| Revised · same sweeps | 98 | 90 / 95 | 90 / 98 | 88 |

Precision rose from 23% to 95%. A seed-grouped bootstrap puts the 95% interval for the gain at 66–76 percentage points. The recall change remains uncertain at −4 to +8 points. Every turn included a victim that moved at least 0.15 m during wind-up. Only 67 offers lasted at least 12 ticks before the press. Of these, 66 led to turns. On the first pass only 67 of 339 sustained offers were correct.

In the Relay checks folder, compare empty.mp4 at frame 143 (the old warning promised a turn to empty pavement) and earlier.mp4 at 87 (32 ticks of advance notice). The revised view gave eight false warnings and missed twelve turns. See false.mp4 at 112, missed.mp4 at 118 and flash.mp4 at 96. In both sweep examples the last tick changed the encoded heading by one step. Holding the previous heading reversed both outcomes. Compare frames 113 and 119 of small-change.mp4 and second-change.mp4 respectively. In held-silent.mp4 the long white offer disappears at frame 106, yet the third cut still turns at tick 172.

- Holding the exact previous aim through the press and afterward on all 1,152 layouts produced 141 true offers out of 147. There were 150 actual turns. All six false whites lasted only one or two ticks. In checks/pulse.mp4 at frame 96, an immediate press after the one-frame offer hits once and stays straight. All 134 offers lasting at least three ticks led to a turn. A three-tick display delay would also hide seven viable short opportunities. These held inputs are a separate test from the matched control replays.
- Of the 1,152 layouts, 346 showed white at least once by the planned press. I retested those 346 with presses 200 ms and 300 ms after the first cue, following the original aim path until the tick before pressing. The chain bent 272 and 235 times. Where white was still visible on that last tick, 265 of 267 and 235 of 238 bent. Check that the line is still white when you press.
- A random aim change of up to 30° at the press gave 50 turns. Aiming 1.8 m short gave zero. Among the 1,051 layouts where all three commands launched, the totals were 144, 50 and zero. Turning away over 1–24 ticks in another 240 pairs, including 71 enemy overlaps, gave no lingering offer and no turn.
- Brief flashes or gaps of up to three ticks increased from 38 to 45 layouts, including 16 to 23 in lateral sweeps. On 206 extra presses at or beside all 60 brief intervals, delaying both edges by one tick increased errors from 35 to 74. Longer velocity windows and smoothing left 45–46 affected layouts with no accuracy gain. I kept the two-tick estimate.
- **Try aiming slightly above the contact.** The mouse measures heading from a point one metre above Rivet’s feet and range from the ground. I injected both actions through LiveInput. On the same 192 layouts, aiming at the ground contact gave 24 turns at 70° and 20 at 55°. Each view had one false offer and one missed turn. Aiming higher by the projected height (11 and 18 px respectively at 32 px/m) recovered all 29 reference turns at both pitches, with one false offer each.
- All 1,152 first-pass and revised pairs had identical commands, hit times, victims, HP, cooldowns and state hashes. The 1,143 successful casts hit one to three distinct targets. Eight aimed presses were refused and one missed. Costs, 480 and 600 tick cooldowns, refunds and damage stayed unchanged.

### Test a miss, a numbered start and the full route

```sh
node tools/dev/run.mjs project/dev/soul_relay/relay_take.tscn --windowed --fixed-fps=60 -- --n41=on --seed=3 --case=file
node tools/dev/run.mjs project/dev/soul_relay/relay_take.tscn --windowed --fixed-fps=60 -- --n41=on --seed=3 --case=file-short
node tools/dev/run.mjs project/dev/soul_relay/relay_wave.tscn --windowed --fixed-fps=60 -- --n41=on --seed=19 --case=wave
node tools/dev/run.mjs project/dev/soul_relay/relay_wave.tscn --timeout=150 --fixed-fps=60 -- --n41=on --seed=13 --case=progress
```

Append `--relay-n41=off` to any line to disable the turn. Add `--windowed` before the separator on the last line to see the entire approach.

- The staged file starts with two robots and two emplacements. Aim through for hits on 148, 155 and 162. Aim short or switch Relay off for a straight pair on 148 and 155. In aim.mp4 compare the tips of the lines at frame 127.
- The numbered start skips waves one to five. Seed 19 uses normal wave-six spawns and two cards. Ohm 205, Kerf 353, cuts 365, 372 and 379. `--case=short` loses the final turn. Across 48 numbered starts on each of waves six and nine, eight turned in each set. In a separate first-wave test none of 24 turned. A contact alone rarely suffices.
- Full progression used the expert pilot, greedy picks and four initial ghosts (Tonnage, Dent, Ohm and Kerf). Of 20 starts, 11 reached wave six. Ten found an opening. One turned. The driver fixes the timing and never reads the white cue. In checks/expert.mp4 the arrow appears at frame 203. Compare the second hit at frame 235. The through, short and disabled cases hit twice at the same times. Only the through case bends. The numbered start above better demonstrates an extra hit.
- For the integration recheck, open the log named by the last command. Look for the handoff at 6380, Ohm at 6394, Kerf at 6561, bend 2 and hits at 6573 and 6580. The expected hash after the turn starts `c84fce06adc7`. The control digest ends at tick 6638 and starts `175e188a4fb5`. Any earlier difference in pilot decisions can change this approach. Keep the numbered start as an independent control.

`1d7a3733e` checks the outgoing target. `dae5ec6f6` follows motion. `cf252c3be` reuses legal body placement for a likely lethal hit without applying damage. `77489a79f` and `5f0bf29c4` draw the miss and turn. `1c7e55865` and `b36ef8fe3` add test drivers. Boss rules stay unchanged.

`257983721` closes only the test scenes’ own view references. Four old Relay arenas survived by the fifth run. After releasing arena signals and street lighting callbacks, ten retries retained no prior street, stage, clock, fighter, camera or pilot. Live objects stayed at 8,282 on attempts two through ten after discarding the probe references. Shutdown resource errors fell from 119 to eight to zero. A 162-object engine warning remains.

## Evidence and limits

Run audit.mjs in either local verification folder to recompute the central counts from raw rows. Run inspect.mjs to check clip hashes and timings. The additional steering.mjs in Meter checks the 54 escape runs. The timing.mjs in Relay checks held inputs and the 692 delayed presses. All four checks require only Node. The first-pass comparisons restored feature files from `9fc5c6a58` for the control. Each clip records the actual checkout and modified files. In the center crops, all 573 driving frames sampled (34–606) and 121 Relay frames sampled (53–173) matched the aligned frame better than either adjacent frame by absolute luma difference. These 60 fps recordings on a shared machine do not measure real-time performance.

```sh
node tools/tests/run_unit.mjs --select=test_cab_meter,test_meter_guide,test_meter_restart,test_world_context,test_input_device,test_camera_rig,test_meter_pin,test_ohm_relay,test_relay_sight,test_soul_relay,test_kerf_chain,test_kerf_chain_plan,test_kerf_drop*,test_ohm_drop,test_gauntlet_rest,test_relay_lead,test_relay_moving
node C:/Users/kazda/kiro/gtai/build/n41b-masters/relay/verification/routes.mjs --strict --controls
node tools/evidence/cites.mjs docs/night/2026-12-16/n41b-play/REPORT.md
```

On `257983721` the focused suite passed 122 tests across 19 scripts. The runner reports one existing InputMap allowance for `test_gauntlet_rest.gd`. GUT also printed engine shutdown warnings including 120 resources still in use. The nine standalone Relay commands matched their expected cuts, handoffs and state digests. The director owns the combined gate.
