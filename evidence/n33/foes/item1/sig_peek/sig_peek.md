- [2026-11-27] DECISION foes n33 item 1: defer the patrol peek balance verdict until the live squad can pass its Fighter to the signature. The ten-seed baseline is 1.26% cover, 75.31% close + back, 0.381 releases/s and 61.69 HP taken in waves 1–4.

Average bot, greedy picks, wheel controls, seeds 1–10, ten-wave limit. Baseline source: `../sig_charge/none/kinds.json` and its matching `runs/*.result.json`.

| Patrol metric | None | Peek (on) | Acceptance | Verdict |
| --- | ---: | ---: | --- | --- |
| Cover, % of living ticks | 1.26 | 3 | ≥35 | MISS |
| Close + back, % of living ticks | 75.31 | 76 (45 + 31) | ≤45 | MISS |
| Releases per living second | 0.381 | 0.31 | ≥0.25 | PASS |
| Mean waves 1–4 damage taken, HP | 61.69 | 72.08 | ≤70.94; flag below 46.27 | MISS (1.1 HP over; +16.8 %) |

On arm: `on/` (`kinds.mjs --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop`, `squad_mind.gd` passing the Fighter, commit `b8274d3bd`). 342 patrol cops, 3026 alive s. Cover is the `cover` class (motion COVER within 0.75 m of its spot), so a peek that spends its time hiding counts there; the peek reached only 3 %.

Waves 1–4 damage sums in seed order, rounded to 0.1 HP: 72.2, 29.4, 26.4, 63.4, 100.9, 69.2, 62.4, 76.9, 83.7, 32.4. 
Paired waves 1-4 damage, none -> peek (HP, diff): s1 72.2 -> 43.6 (-28.6); s2 29.4 -> 46.9 (+17.5); s3 26.4 -> 49.1 (+22.7); s4 63.4 -> 63.9 (+0.5); s5 100.9 -> 132.3 (+31.3); s6 69.2 -> 28.8 (-40.4); s7 62.4 -> 100.3 (+37.9); s8 76.9 -> 78.8 (+1.9); s9 83.7 -> 142.4 (+58.7); s10 32.4 -> 34.7 (+2.3). Mean diff +10.4 HP, sd 29.9 across seeds (paired, n=10): not distinguishable from noise, direction is more damage. Damage did not fall by more than 25 %.
Parity after wiring: `--foe-sig=none` seed 1 `average-1.result.json` byte-identical (cmp) to `base/runs/average-1.result.json`.
Seed 1 explicit none matched the ten-wave base result byte for byte; `parity/average-1.result.json` SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`.
At `2d1fa455b` the five one-box and fallback tests pass with the Fighter supplied by the fixture. The live factory call now supplies the Fighter (`b8274d3bd`).
Mutation score: 8/(8+7) = 53.3%, zero invalid or timed out. All 19 lint checks passed. The changed suite reported 4,696 passed, 1 failed (the existing token-less thug velocity assertion), 2 skipped and 1 flaky audio test.

## Round 2

- [2026-11-27] DECISION foes n33 item 1: MISS. Keep patrol peek opt-in. The ten-seed run passed the release and bot damage bars, but patrol cops spent only 3.21% of living ticks in cover and 76.36% closing or backing away.

| Metric | None | Round 2 | Acceptance | Verdict |
| --- | ---: | ---: | ---: | --- |
| Patrol cover, % of living ticks | 1.26 | 3.21 | ≥25 | MISS |
| Patrol close + back, % of living ticks | 75.31 | 76.36 | ≤55 | MISS |
| Patrol releases per living second | 0.381 | 0.289 | ≥0.25 | PASS |
| Mean bot damage taken in waves 1–4, HP | 61.69 | 67.93 | ≤70.94 | PASS |

Seeds 1–10 used the average bot, greedy picks, wheel controls and a ten-wave limit. All ten runs exited cleanly on the first attempt at `b7ff6eded`. The round 2 arm recorded 371 patrol cops and 198,806 living patrol ticks. The damage row sums damage from all foes in waves 1–4 for each seed and averages the ten sums. Paired round 2 minus none was **+6.24 HP**, with a sample SD of **22.58 HP**. In seed order the differences were −21.60, +14.73, +1.83, +47.26, −10.93, −26.04, +4.98, +3.34, +28.49 and +20.34 HP. [Round 2 runs](on2/runs/) · [None runs](../sig_charge/none/runs/)

### Four-seed cause recount

| Signature state | Before, ticks | Before, % | Round 2, ticks | Round 2, % |
| --- | ---: | ---: | ---: | ---: |
| Walking to site | 5,256 | 9.36 | 6,739 | 13.32 |
| Hiding within 0.3 m | 439 | 0.78 | 263 | 0.52 |
| Peeking | 96 | 0.17 | 36 | 0.07 |
| **Any driven tick** | **5,791** | **10.31** | **7,038** | **13.91** |
| All living patrol ticks | 56,148 | 100 | 50,579 | 100 |

The original cause report gives 10.4% by adding rounded shares. Pooling its raw counts gives 10.31%. The 3.60 percentage point gain came from walking. Hiding plus peeking fell to 0.59%. Driven share stayed below the 30% trigger, so the hide wait remains 1.2 s and the arrival distance remains 0.3 m. [Original recount](cause.md) · [Round 2 counts by seed](on2/recount/)

The patrol now searches 14 m and screens out boxes whose hide spot falls outside the road before ranking cover. A denied search shares the existing budget and retries after half a plan interval plus the agent ID modulo five. The temporary probe replayed the new candidate filter and recognized the staggered retry. The all-hide-spots-outside exit accounted for 0.26% of living patrol ticks and budget denial for 6.16%. The most frequent remaining exits were no sight line from the peek spot (29.22%) and a peek beyond attack range (22.31%). For each of seeds 1–4, the four wave records matched the corresponding ten-wave run exactly.

Cover fell below the 20% recording threshold, so this round has no video take.

### Mutation

The two committed signature test files killed **10 / (10 + 5) = 66.7%** of 15 mutations sampled from 112 at `60ebe3e49`, with zero invalid runs or timeouts. The mutation runner used `--scratch` inside the lane's build directory. [Per-mutant results](on2/mutation.json)

A separate regression case pinned survivor 71, which changed the distance for respecting a teammate's cover claim from 1 m to 0 m. The cop first chooses the only box. A teammate then claims a position 0.5 m from its hide spot. On the next scheduled recheck the original signature yields movement to the normal squad AI. The mutant keeps driving toward the claimed spot. The same focused test passed on the original and failed on the mutant. The 15-mutant sweep finished after the code cutoff, so the follow-up test is supplied as a verified patch in evidence. [Test patch](on2/survivor-71.patch) · [Original result](on2/claim-original.xml) · [Mutant result](on2/claim-mutant-71.xml)

## Round 3

- [2026-11-27] DECISION foes n33 item 1: MISS. Measure the stationary hold-and-fire arm. The corner peek reached 4.71% cover and missed both the movement and release bars.

| Metric | None | Round 3 | Bar | Verdict |
| --- | ---: | ---: | ---: | --- |
| Patrol cover, % of living ticks | 1.26 | 4.71 | ≥15 | MISS |
| Patrol close + back, % of living ticks | 75.31 | 77.25 | ≤60 | MISS |
| Patrol releases per living second | 0.381 | 0.175 | ≥0.25 | MISS |
| Mean bot damage taken in waves 1–4, HP | 61.69 | 56.16 | ≤70.94 | PASS |

Seeds 1–10 ran the average bot with greedy picks, wheel controls and a ten-wave limit. The arm recorded 362 patrol cops and 179,633 living patrol ticks. All ten seeds completed. [Round 3 runs](on3/runs/) · [None runs](../sig_charge/none/runs/)

Per-seed differences in damage taken across waves 1–4 (arm minus none, HP) were -31.30, +1.39, -3.60, +13.61, -34.25, -35.73, +25.39, -41.33, +19.28, +31.20. The paired mean was **-5.54 HP** and the sample SD was **27.93 HP**.

The site search and its recheck accept the patrol pistol's 20 m projectile reach. The pistol row sets this in `project/data/tables/enemies.json:535`, and a released round receives it in `project/features/combat/squad/foe_attacks.gd:44`. The shared squad trigger still requires a visible target within the 14 m attack distance at `project/features/combat/squad/arena_squad.gd:180` and `project/features/combat/ai/enemy_agent.gd:71`. A cop can therefore reserve a site while waiting for Rivet to enter firing range. The hide wait starts within 0.6 m and lasts 36 ticks. The firing settle still requires arrival within 0.3 m. Measured patrol implementation: `05bf78a26`.

## Round 3b

- [2026-11-27] DECISION foes n33 item 1: MISS. Keep the stationary hold as the opt-in patrol row (peek_out_m = 0). It gained 2.34 percentage points of cover over the corner arm and reduced close + back by 1.23 points, but released fewer shots.

| Metric | None | Round 3b | Bar | Verdict |
| --- | ---: | ---: | ---: | --- |
| Patrol cover, % of living ticks | 1.26 | 7.05 | ≥15 | MISS |
| Patrol close + back, % of living ticks | 75.31 | 76.01 | ≤60 | MISS |
| Patrol releases per living second | 0.381 | 0.113 | ≥0.25 | MISS |
| Mean bot damage taken in waves 1–4, HP | 61.69 | 45.29 | ≤70.94 | PASS |

Seeds 1–10 ran the average bot with greedy picks, wheel controls and a ten-wave limit. The arm recorded 366 patrol cops and 169,350 living patrol ticks. All ten seeds completed. [Round 3b runs](on3b/runs/) · [None runs](../sig_charge/none/runs/)

Per-seed differences in damage taken across waves 1–4 (arm minus none, HP) were -45.09, -14.99, +1.66, -27.17, -21.34, -16.83, +18.60, -28.59, -26.73, -3.49. The paired mean was **-16.40 HP** and the sample SD was **18.07 HP**.

The standard rear hide spot lies on a line through the box center (`project/features/combat/ai/enemy_senses.gd:42`). For the zero-step row, the common picker instead tests a stationary hold spot along either side, one body radius behind the edge facing Rivet. The chosen spot has a clear sight line and serves as both the hide and firing position. The test holds there for a release and checks the next plan after the line breaks. The measured implementation is `de31314bb`.

The restored round-2 claim test passed at `05bf78a26`. With only the one-metre claim radius changed to zero in memory, the same test failed because the cop kept walking to a claimed hide. [Original JUnit](on3/claim-original.xml) · [Mutant JUnit](on3/claim-mutant-71.xml)

The damage ceiling passed. Damage fell 26.6% from the paired baseline. Cover remained below the 12% recording threshold, so there is no patrol take or frames manifest entry for this round.

### Mutation

At `de31314bb`, the two signature test files killed **11 / (11 + 4) = 73.3%** of the valid, completed mutations. The runner sampled 15 of 137 changes in `foe_sig_peek.gd` using an isolated snapshot under the lane’s build directory. Invalid runs: 0. Timeouts: 0. [Per-mutant results](on3b/mutation.json)

## Owner-call take (b56)

Question: patrol cops, hide or press? Variant at HEAD (`00389ce75`): the patrol_cop row's signature is `kind: peek`, `hide_s` 0.6, `peek_out_m` 0, so the right arm hides each shooter (step back out of sight, come out to fire), while the left arm (shipped default) keeps the base close-and-fire plan.

Window: seed 3, wave 1 (the brief's fallback; I did not count cops per seed). Command, flags sides run at the HEAD sha at launch:
`node tools/gauntlet/play_takes.mjs --seed=3 --wave=1 --seconds=20 --ppm=32 --follow=patrol_cop --left=flags:--foe-sig=robot_thug+riot_cop+swat+robot_gunner+contractor+shield_robot --right=flags:--foe-sig=robot_thug+riot_cop+swat+robot_gunner+contractor+shield_robot+patrol_cop --name=patrol_call --out=C:/Users/kazda/kiro/gtai-masters/n33/foes`
Spawn ticks (`evidence/n31/foes/takes/patrol_call.json`): wave 1 spawns at tick 238 on both sides, takes start at tick 178. ffprobe `patrol_call_side.mp4`: 1920x1080, 60 fps, 20.000 s, 1200 frames. Tool figures, mean foes alive / that fired per second: press 6.3 / 0.8, hide 5.8 / 0.1.

Frames (`call_frames.jpg`, road band at full size; rows 2, 5, 8, 11, 14, 17 s). The tool draws no marker on the followed cop, so I could not single one out; the table says what the patrol cops in view do. No frame had the cops out of frame on either side.

| t | press (left) | hide (right) |
| --- | --- | --- |
| 2 s | cops enter from the north kerb and right edge, in the open; rounds in flight toward Rivet | same: cops in the open, a cluster at the right edge; rounds in flight |
| 5 s | one cop beside Rivet in the open, one at the right edge; no muzzle flash seen | two cops near Rivet and three at the right edge, all in the open, pistols raised; no flash seen |
| 8 s | about 8 cops in the open around Rivet, several muzzle flashes and rounds visible | about 8 cops in the open, pistols raised, no muzzle flash or round visible |
| 11 s | two cops near Rivet in the open, bodies on the road | two cops near Rivet in the open, bodies on the road |
| 14 s | one cop beside Rivet in the open, aiming | one cop at Rivet in the open |
| 17 s | wave cleared, upgrade cards shown | one cop still beside Rivet, bodies around; wave not cleared |

I saw no cop standing at a box or wall on either side at any of the six times. What a player sees differently: the press side shoots in volleys and the wave is cleared by 17 s, while the hide side shows the same cops standing in the open with raised pistols and almost no fire (0.1 versus 0.8 shooters a second), and the wave is still running at 17 s.
