- [2026-11-27] DECISION foes n33 SWAT pair, round 2. Keep the pair opt-in. Three of five bars passed. Seeds 1–4 recorded 849 → 890 pair moments (1.05×). Across ten seeds, flank reached 17.38% and close + back reached 44.57%. SWAT damage changed +5.54% against none. Early bot damage averaged 64.98 HP.

- [2026-11-27] DECISION foes n33 swat pair: keep the pair opt-in. Flank rose from 0.49% to 17.03% (goal ≥20%), and close + back fell from 82.80% to 55.35% (goal ≤50%). Hold + fire + cover reached 26.10%, releases reached 0.617/s, damage rose 4.1%, and median life fell 5.2%. Waves 1–4 damage rose 1.25 HP per seed (sample SD 12.26), inside the +15% guard rail.

# SWAT pair, ten paired seeds

The average bot played seeds 1–10 with greedy picks, wheel controls and a ten-wave cap. The comparison uses 82 SWAT members and 768.1 living seconds for none, and 86 members and 848.9 living seconds for pair. The percentages pool raw class counts across living ticks, including solo members and fallback ticks. All ten pair runs exited successfully. [None aggregate](../sig_charge/none/kinds.md) · [Pair aggregate](on/kinds.md) · [Per-seed runs](on/runs/)

| SWAT measure | None | Pair | Acceptance | Result |
| --- | ---: | ---: | --- | --- |
| Flank | 0.49% | 17.03% | ≥20% | MISS |
| Hold + fire + cover | 15.78% | 26.10% | ≥25% | PASS |
| Close + back | 82.80% | 55.35% | ≤50% | MISS |
| Releases per living second | 0.674 | 0.617 | ≥0.40 | PASS |
| Damage per living minute | 10.652 | 11.084 | 7.989–13.315 | PASS |
| Median life, s | 9.25 | 8.77 | 6.475–12.025 | PASS |
| Mean bot damage taken in waves 1–4, HP | 61.69 | 62.94 | ≤70.94 | PASS |

## Damage taken by the bot

Each row sums `waves[0..3].damage_taken` in the two result files for that seed. Differences use the unrounded sums. The mean difference was +1.25 HP (+2.02% of the none mean), with a paired sample SD of 12.26 HP.

| Seed | None, HP | Pair, HP | Pair − none, HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 64.20 | −8.00 |
| 2 | 29.39 | 41.91 | +12.52 |
| 3 | 26.40 | 26.87 | +0.47 |
| 4 | 63.40 | 85.26 | +21.87 |
| 5 | 100.95 | 83.56 | −17.39 |
| 6 | 69.17 | 57.66 | −11.51 |
| 7 | 62.40 | 67.20 | +4.80 |
| 8 | 76.93 | 72.11 | −4.83 |
| 9 | 83.67 | 84.52 | +0.84 |
| 10 | 32.40 | 46.10 | +13.70 |

## Reproduction and checks

Code commit `89cbb58f9`. The ten none-arm result files match the original base files byte for byte. A fresh ten-wave run with explicit `--foe-sig=none` also matched base seed 1, all 10,193 bytes, SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`. [Fresh seed 1 result](parity/average-1.result.json) · [Base seed 1](../base/runs/average-1.result.json)

```text
node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on --seeds=10 --waves=10 --game-flag=--foe-sig=swat
```

Godot checked all six changed scripts. Full lint passed all 19 checks. The changed suite passed 4,703 tests with zero failures and two skips. The audio-driving radio test passed on its isolated rerun and was marked flaky.

Mutation testing sampled 15 of 86 faults in `foe_sig_pair.gd` against `test_foe_sig_pair,test_foe_sig`, using an isolated `--scratch` snapshot under this worktree. The initial score was 7/(7+8), or 46.7%. Test commit `5d659b1d1` caught three former survivors: skipping the solo mover’s replan after a death, scheduling the next handoff in the past, and dropping the pair’s only firing token. Both signature test files passed all 12 tests after the additions. The identical mutation sample then scored **10/(10+5), or 66.7%**, with zero invalid mutants and zero timeouts. Five faults survived, involving the strafe flag, pair index and flank-side selection. [Initial sample](mutation.json) · [Final sample](mutation_pins.json)

## Seed 7, wave 3 take

Both arms spawned five SWAT at tick 2254. Each camera follows SWAT from tick 2194, one second before the wave. Three matched frame pairs show the position changes against the same parked cars and curb.

| Time | Left, none | Right, pair |
| ---: | --- | --- |
| 2.0 s | Three helmeted riflemen form a short diagonal in the lower lane. | One rifleman is already nearer the lower curb, while another stands at the parked car. |
| 4.5 s | Three riflemen bunch in the lower lane. Another now stands in the street below the parking row. | A rifleman still holds the parked-car end. Two others have reached the lower curb. |
| 7.0 s | Two riflemen have converged by the same fallen body. | The riflemen occupy the curb, middle of the street and parking row, with visible fire through the middle. |

The frames show the difference in spacing. The arena tests verify which member can release a round and when roles swap. Scene flag commit `2720c897d` admits both named arms. The capture used the repo's play-take scout, windowed capture and encoder with a shared HEAD snapshot under `build/`. ffprobe verified the left, right and side-by-side files at 1920×1080, 60 fps, 20.00 s and 1,200 frames each. Masters stem `gtai-masters/n33/foes/sig_pair_swat`. [Take metadata](take.json)

## Round 2 — covering fire and the street crossing

The holder keeps the firing token while its partner runs. The mover reads the actual shot if its holder has already stepped. When the holder steps later, the mover anticipates the release from the rifle windup and burst gap. A clear passing point lets the mover round Rivet on the way to a goal across his x-coordinate. A member with sight can take over if the holder loses the lane. The n31 travel cap for SWAT is **3.4 m/s**, the same numerical speed the earlier pair requested. The fighting walk is **1.53 m/s**. The visible speed change occurs on the opening stride. [Gait cap](../../../../../project/features/combat/squad/foe_gait.gd#L45) · [SWAT row](../../../../../project/data/tables/enemies.json#L94)

| Measure | Reference | Round 2 | Acceptance | Result |
| --- | ---: | ---: | --- | --- |
| Pair moments, seeds 1–4 | 849 (old pair) | 890 (1.05×) | ≥1,698 | **MISS** |
| Flank, living SWAT ticks | 17.03% (old pair) | 17.38% | ≥20% | **MISS** |
| Close + back, living SWAT ticks | 55.35% (old pair) | 44.57% | ≤55% | **PASS** |
| SWAT damage per living minute | 10.652 (none) | 11.242 (+5.54%) | 7.989–13.315 | **PASS** |
| Mean bot damage, waves 1–4 | 61.69 HP (none) | 64.98 HP | ≤70.94 HP | **PASS** |

### Pair moments and actual crossings

Each living, reciprocal SWAT pair counts at most once per simulation tick. At least one member must have released a real shot during that tick or the preceding 29 ticks. Its partner must have moved more than 2.5/60 metres since the previous tick. This includes the pair’s ordinary fallback movement. Sampling ran after every simulation step at 60 Hz. The four baseline gameplay results matched the previously committed [round-one results](on/runs/) byte for byte. The four observed round-two results also matched the corresponding uninstrumented results byte for byte. [Counter](measure_moments.mjs) · [Baseline runs](base2/runs/) · [Round-two counts and launch records](moments2/runs/)

| Seed | Old pair moments | Round 2 | Difference |
| ---: | ---: | ---: | ---: |
| 1 | 148 | 260 | +112 |
| 2 | 109 | 194 | +85 |
| 3 | 149 | 245 | +96 |
| 4 | 443 | 191 | -252 |

Across those four seeds, 24/26 recorded launches coincided with the holder’s actual shot tick. Both misses involved a higher-ID holder who stepped after the mover, at tick 2853 on seed 1 and tick 3636 on seed 4. The smallest measured holder–Rivet–goal angle at launch was 93.85°. On 5 distinct legs, the live mover and holder occupied opposite sides of Rivet’s x-coordinate with an angle of at least 60° at Rivet.

### Early-wave damage

The ten paired differences averaged **+3.29 HP** with a **sample SD of 20.74 HP**. The rail tests the round-two mean. [None aggregate and raw runs](../sig_charge/none/kinds.md) · [Round-two aggregate](on2/kinds.md) · [Round-two raw runs](on2/runs/)

| Seed | None, HP | Round 2, HP | Paired difference, HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 41.85 | -30.34 |
| 2 | 29.39 | 49.78 | +20.38 |
| 3 | 26.40 | 28.80 | +2.40 |
| 4 | 63.40 | 107.42 | +44.02 |
| 5 | 100.95 | 85.34 | -15.61 |
| 6 | 69.17 | 85.48 | +16.31 |
| 7 | 62.40 | 64.78 | +2.38 |
| 8 | 76.93 | 64.59 | -12.35 |
| 9 | 83.67 | 89.40 | +5.73 |
| 10 | 32.40 | 32.40 | +0.00 |

### Reproduction

Gameplay and tests landed in `62ff58c3c` and `cec0cc571`. The observer checks out each named revision under `build/`, then adds read-only counters to that snapshot. The ordinary ten-seed arm uses the shipped kinds runner. The extra tracks identify candidates for the visual review.

```text
node evidence/n33/foes/item1/sig_pair/measure_moments.mjs --rev=bf08b196f1df3db0262bf1daba58e98b2ed410aa --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/base2
node evidence/n33/foes/item1/sig_pair/measure_moments.mjs --rev=cec0cc57102842da30705220a37b85d2a5b60126 --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/moments2
node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=swat --tracks-seeds=3,4,7,8,9,10
```

### Round 2 take and verification

Zero of the 66 waves reached by both arms spawned at least three SWAT and at most three other enemies. Seed 7, wave 3 was the closest composition, tied with seed 8, wave 4 at five SWAT and seven others. Seed 7 repeats the director's original scene. Both arms spawned at tick 2254, one second into the recording.

At 2.12 s on the right, a helmeted rifleman runs out from the parked cars while another fires down the lane stripe. The left-side riflemen stay bunched. The movement is easier to see than in the first take. A full crossing around Rivet is hard to pick out in these four frames. The comparison uses the decoded side-by-side frames at 1.85, 2.12, 4.43 and 5.02 s. [Four matched frames](take2_frames.jpg) · [Take settings and stream metadata](take2.json)

The index in the masters folder now points to `sig_pair_swat2_side.mp4`. The stock play-take scout, capture and encoder used a shared revision snapshot under this worktree's `build/`. The index update followed frame review. ffprobe verified all three masters at 1920×1080, 60 fps, 20.000 s and 1,200 frames each.

The final focused GUT run passed all 31 tests across the pair, signature, gait and own-gun suites. Both gameplay commit hooks passed all 18 applicable lint checks.

## Round 3 — the mover runs at 5.44 m/s

**Four of five bars passed.** The same ten seeds produced 1,898 run-pair moments above 4.0 m/s, up from zero in round 2. At the original 2.5 m/s threshold, moments were nearly level across ten seeds. Flank fell to 11.23% of living SWAT ticks. The signature remains opt-in.

| Measure, seeds 1–10 | None | Round 2 | Round 3 | Bar | Result |
| --- | ---: | ---: | ---: | --- | --- |
| Pair moments above 2.5 m/s | — | 2,457 | 2,439 | Historical comparison | — |
| Run-pair moments above 4.0 m/s | — | 0 | 1,898 | ≥300 | PASS |
| Flank | 0.49% | 17.38% | 11.23% | ≥20% | MISS |
| Close + back | 82.80% | 44.57% | 51.67% | ≤55% | PASS |
| SWAT damage per living minute | 10.652 | 11.242 | 11.445 (+7.45% vs none) | ±25% of none | PASS |
| Mean bot damage, waves 1–4 | 61.69 HP | 64.98 HP | 67.05 HP | ≤70.94 HP | PASS |

The counter uses actual per-tick displacement. Each living, reciprocally linked pair counts once per tick and threshold if its partner released a round within the last 30 ticks. As in round 2, fallback movement qualifies. On the original four seeds the 2.5 m/s count rose from 890 to 1,036 and the 4.0 m/s count rose from 0 to 770. All 20 instrumented result files matched their uninstrumented rounds and seeds byte for byte. [Round 2 remeasurement](moments2_run/runs/) · [Round 3 measurement and tick windows](moments3/runs/) · [Round 3 ordinary runs and tracks](on3/runs/) · [Counter](measure_moments.mjs)

| Seed | R2 >2.5 | R3 >2.5 | R2 >4.0 | R3 >4.0 | None early HP | R3 early HP | Paired Δ HP |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 260 | 379 | 0 | 287 | 72.20 | 62.45 | −9.74 |
| 2 | 194 | 174 | 0 | 152 | 29.39 | 46.18 | +16.78 |
| 3 | 245 | 225 | 0 | 150 | 26.40 | 25.20 | −1.20 |
| 4 | 191 | 258 | 0 | 181 | 63.40 | 74.38 | +10.99 |
| 5 | 95 | 218 | 0 | 170 | 100.95 | 141.30 | +40.35 |
| 6 | 88 | 121 | 0 | 55 | 69.17 | 88.62 | +19.44 |
| 7 | 473 | 208 | 0 | 166 | 62.40 | 58.80 | −3.60 |
| 8 | 159 | 261 | 0 | 259 | 76.93 | 61.62 | −15.31 |
| 9 | 454 | 399 | 0 | 329 | 83.67 | 71.83 | −11.84 |
| 10 | 298 | 196 | 0 | 149 | 32.40 | 40.13 | +7.73 |

Early damage sums waves 1–4 per seed before rounding. The paired round-3 minus none difference averaged **+5.36 HP**, with a sample SD of **17.21 HP**. [None results](../sig_charge/none/runs/) · [Round 3 aggregate](on3/kinds.md)

### Gameplay, animation and verification

Gameplay commit `0c51d6065` gives the live mover its row factor of 1.6 and clears the factor to 1.0 when the leg ends. Either member can clear the shared leg when the squad drops a dead partner. The holder stays at 1.0 and panic keeps its existing speed. [Run start, line 95](../../../../../project/features/combat/squad/foe_sig_pair_gait.gd#L95) · [Run reset, line 107](../../../../../project/features/combat/squad/foe_sig_pair_gait.gd#L107) · [Motor cap, line 26](../../../../../project/features/combat/ai/enemy_motor.gd#L26)

The cop walk renderer passes the rig's measured speed to the SWAT card selector. Above 4.0 m/s it selects the eight-drawing `swat_planted8_run.png` strip. The p55 and p70 views use their own boot anchors and advance one drawing per 0.472 m of ground travel. [Renderer](../../../../../project/features/characters/street_cop_walk.gd#L192) · [Run selection](../../../../../project/features/characters/cast_card_kinds.gd#L134) · [Run stride](../../../../../project/features/characters/cast_swat_anchors.gd#L182)

The seed-1 ten-wave result with explicit `--foe-sig=none` matched before (`24d92860c`) and after, all 10,193 bytes. The plain gauntlet accepts the roster's default `none` and produced the same SHA-256, `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`. The final changed suite passed 4,726 tests, with zero failures and two skips. The audio-driving radio test passed its isolated rerun. All 19 commit-hook checks passed. [Before](parity3/before/runs/average-1.result.json) · [After](parity3/after/runs/average-1.result.json) · [Plain gauntlet](parity3/plain-default.result.json)

With the roster's shipped `none` default, the arena squad, enemy pit and 60-second replay scenarios passed at both revisions. The complete squad and pit evidence files were byte-identical across revisions. The replay matched its pinned final hash over 3,600 ticks and 60 checkpoints. [Baseline scenario results](parity3/before/scenarios.txt) · [Round 3 scenario results](parity3/after/scenarios.txt) · [Squad evidence](parity3/after/arena-squad.json) · [Pit evidence](parity3/after/enemy-pit.json)

### Reproduce the ten-seed comparison

```powershell
$env:APPDATA = 'C:/Users/kazda/kiro/gtai-n33/appdata/foes'
$env:GODOT_BIN = 'C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
$dir = 'evidence/n33/foes/item1/sig_pair'
node tools/gauntlet/kinds.mjs --out=$dir/on3 --seeds=10 --waves=10 --game-flag=--foe-sig=swat --tracks-seeds=1-10
$r2 = git rev-parse cec0cc571
$r3 = git rev-parse 0c51d6065
node "$dir/measure_moments.mjs" --rev=$r2 --out=$dir/moments2_run --seeds=10 --waves=10 --game-flag=--foe-sig=swat
node "$dir/measure_moments.mjs" --rev=$r3 --out=$dir/moments3 --seeds=10 --waves=10 --game-flag=--foe-sig=swat
```

### Round 3 take

Among the 66 waves reached by both arms, wave 5 on seeds 7 and 9 tied at the highest SWAT share, two of four enemies. Seed 9 kept both partners within the comparison crop. Its wave spawned at tick 5,330 on the right. The holder (53) stood at (175.57, 3.10) while the mover (54) ran left along the car. From track ticks 5,484 to 5,490 the mover covered 0.48 m in 0.10 s. The exact counter records the continuous >4.0 m/s window from **5,483 through 5,494**. [Ordinary track](on3/runs/average-9.tracks.json) · [Pair windows and releases](moments3/runs/average-9.json)

The 20-second take opens 153 ticks into wave 5 in both arms, at tick 5,739 on the left and 5,483 on the right. Both sides use the average bot, greedy picks, wheel controls and the SWAT-follow camera at 32 px/m. The play-take runner used one revision snapshot inside the lane's build directory at `a1e22382c`, with the same project files as `0c51d6065`. The capture passed each scout's spawn tick + 152 to `--take-tick` so the next tick became the first frame. ffprobe verified all three masters at 1920×1080, 60 fps, 20.000 s and 1,200 frames each. [Take settings and stream metadata](take3.json)

At 0, 50, 117 and 183 ms, the right-hand rifleman crosses the car roofline toward his stationary partner while the left-hand riflemen stay on opposite sides of the car. The turquoise war machine and expanding shockwave obscure the pair's feet and firing lane. Round 2 shows the roles more clearly, so the masters index retains `sig_pair_swat2_side.mp4`. The new comparison is available as `sig_pair_swat3_side.mp4`. [Four matched frames](take3_frames.jpg) · [Round 2 frames](take2_frames.jpg)

### Round 3 take 4

Take 3 was hidden by Tonnage's teal stomp, so the longest run-pair windows were re-read from the ten round-3 results with the wave's own `bond.tonnage` and `form_seconds`. The windows are capped at 44 ticks by the counter, and the ten longest candidates in waves without Tonnage were: seed 9 wave 4 (mover 47, holder 46) ticks 4,059-4,102 and 4,260-4,303; seed 9 wave 4 (mover 45, holder 40) ticks 3,923-3,966; seed 4 wave 3 (mover 33, holder 30) ticks 3,120-3,163; seed 5 wave 3 (mover 29, holder 28) ticks 2,927-2,970. Seed 9 wave 4 has three such windows in one wave (Rivet form only, no Tonnage), so it was filmed. [Windows](moments3/runs/average-9.json) · [Tracks](on3/runs/average-9.tracks.json)

Wave 4 spawns at tick 3,889 in the ordinary run, with four SWAT among 12 foes (46 and 47 are one pair). `play_takes.mjs` has no offset flag, so the take opens at the spawn tick (`--lead=0`, 64 px/m, SWAT-follow camera, 20 s) and the 4,059-4,102 window falls at frames 170 to 213 (2.8 to 3.5 s). The first run's encode was cut short by my own timeout after all 2,400 frames were written; the three masters were re-encoded from those frames with the tool's own `encodeArgs`, and ffprobe reports 1920x1080, 60 fps, 20.000 s, 1,200 frames for each. The masters are `sig_pair_swat4_left/right/side.mp4`; the take summary json was lost with the timeout, so the tick-level per-second summary is not kept. The frames.json row is placed first among the SWAT rows.

Frames 172, 185, 200 and 210 on the right side (2.87, 3.08, 3.33 and 3.50 s) are in [take4_frames.jpg](take4_frames.jpg). Across all four a single rifleman is out front on the left, near the barrels where Rivet (rolling ball) sits, in a run stride with his rifle up and moving left between frames; the clump to the right keeps a SWAT standing and firing, with a muzzle flash in each of frames 172, 185 and 200 and rounds in flight toward Rivet. The unit ids are not drawn, and 46/47 stand in a clump of four SWAT, so which figure is 47 is inferred from the window, not read off the frame.

What a player sees: on the right a rifleman breaks away from the clump toward Rivet while the others keep shooting; on the left (frames of the same ticks) the squad is a single clump around the same corpse with no one out front, though the two arms had already drifted apart, so this is not a clean A/B of the same moment. This is a fair view of the pair behaviour, not a decisive one.

## Round 4

The 75° trial missed the adoption bars. The shipped SWAT row keeps `signature.flank_deg = 0`. [Cause and every original leg](round4_cause.md) · [Trial tracks and results](on4/runs/) · [Trial legs](on4/legs.json)

| Measure | Six-signature default | 75° trial | Bar | Result |
| --- | ---: | ---: | --- | --- |
| Flank, share of living SWAT ticks | 10.21% | 1.43% | ≥20% | MISS |
| Median mover leg | 0.750 s | 0.250 s | ≥1.2 s | MISS |
| Median bearing gained around Rivet at launch | 7.3° | 9.3° | ≥45° | MISS |
| SWAT damage per living minute | 7.970 HP | 10.091 HP (+26.61%) | 5.978–9.963 HP | MISS |
| Mean bot damage in waves 1–4 | 67.46 HP | 60.90 HP | ≤71.18 HP | PASS |

In the trial tracks the holder stops while its partner cuts across the street, but across ten runs this starts only 14 times, down from 89. On seed 2, wave 4, mover 44 covers 2.54 m in 0.47 s and gains 25.2° while paired with holder 43 (launch tick 3196).

The switch rotates the mover’s bearing about Rivet by the row angle and requires at least that separation from the holder. It tries the 12 m preferred radius, then 8.5 m and 5 m, testing both sides against the street bounds, the mover’s path and its sight line back to Rivet. If neither side is clear, ordinary squad movement resumes. A zero or absent field selects the original street-offset goal and corner. The opening shot and handoff conditions are shared by both modes.

Average profile, seeds 1–10, greedy picks, wheel controls, ten-wave cap. The baseline reuses seeds 1–10 of [flip/on6](../flip/on6/runs/). Revisions `7b9285e7f`, `9706a7b11` and the cause-run HEAD `208e3ab20` have the same project tree (`92eac236d`), and all ten cause-run result files matched the reused files byte for byte. The trial runs at `988f578f0` used the same flags with tracks enabled. All ten observer gameplay results matched the ordinary trial results byte for byte. Flank totals were 5,108/50,017 and 672/46,836 ticks. The leg medians include every mover launch, including interrupted legs.

Trial minus baseline early damage averaged **-6.56 HP**, paired sample SD **26.09 HP**. The trial mean was 10.28 HP below the bar, outside the 5 HP extension band.

| Seed | Default HP | Trial HP | Paired difference (HP) | Trial legs |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 27.48 | 31.11 | +3.62 | 1 |
| 2 | 66.71 | 36.36 | -30.35 | 1 |
| 3 | 39.91 | 60.86 | +20.95 | 1 |
| 4 | 57.65 | 60.75 | +3.10 | 1 |
| 5 | 100.44 | 133.09 | +32.65 | 1 |
| 6 | 85.83 | 38.40 | -47.43 | 5 |
| 7 | 71.02 | 58.03 | -12.98 | 0 |
| 8 | 59.40 | 54.54 | -4.86 | 1 |
| 9 | 69.31 | 78.72 | +9.41 | 0 |
| 10 | 96.88 | 57.14 | -39.74 | 3 |

The seed-1 zero-field-value control produced the same 7,827 bytes as the six-signature baseline (SHA-256 `b51c2840e097599810186940f8e9954bee882a50f72dfe851ec45fd0acf23a68`). [Control result](zero4/average-1.result.json)

Two further controls reached wave 10. With only the three new pair/row scripts and the zero field applied to the original round-3 revision `0c51d6065`, SWAT-only seed 3 reproduced all 10,905 bytes of its archived result. At `988f578f0` with the field set to zero, seed 5 completed all ten waves and reproduced the six-signature baseline's 11,819 bytes. [Round-3 seed 3](zero4/round3-seed3.result.json) and [six-signature seed 5](zero4/average-5.result.json)

Seven of the 14 trial legs lasted at most two ticks. Only one arrived, on seed 3, wave 7, after 1.68 s and a 64.2-degree change in bearing.

The revision runner uses a private snapshot under `build/`. Add `--observe-legs` for the 60 Hz leg records or `--zero` for the old-value control. [Revision runner and leg calculation](measure_round4.mjs)

```powershell
$rev = '988f578f0b0701f8c24a25c19b881e51a4c7a171'
$pair = 'evidence/n33/foes/item1/sig_pair'
node "$pair/measure_round4.mjs" --rev=$rev --out=build/b44/repeat --waves=10 --seeds=10 --tracks-seeds=1-10
node "$pair/measure_round4.mjs" --rev=$rev --observe-legs --out=build/b44/repeat-legs --waves=10 --seeds=10
```

### Round 4 mutation check

At the restored-default commit `59d4d0b11`, the changed lines (14, 50-54, 143-144 and 168-195) offered 38 faults. The two signature suites killed **9/(9+6), or 60.0%**, in the deterministic 15-fault sample. All 15 produced a verdict, with zero timeouts and zero invalid mutants. The run used `--scratch --max=15 --tests=test_foe_sig_pair,test_foe_sig` and verified the requested revision against the report. [Per-fault results](round4_mutation.json)
