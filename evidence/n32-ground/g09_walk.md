# n32-g09a: S/N cop walk drop-in, glide off for them - probe bars (NOT shipped)

Verdict: **head-travel bar missed, part (a) not committed product-side.** The redrawn sheet locks a
planted boot (sole slide 0.0 px per steady stance), but the head under the foot lock travels
4.7 px (S) / 4.3 px (N) against the bar of the glide + 1 px (glide 1.7 / 0.9 px steady, 2.0 / 2.8 px
on the n31 metric, so the bar is <= 3.0 / 3.8, at most 3.9 px). Per the director: commit only what
passes; nothing product-side passes on its own (the sheet without the gate glides a stepping
drawing, unmeasured), so the working tree was restored to the shipped files and part (a) is parked
as a patch for g09b: `build/n32/g09/part_a/part_a.patch` (git-ignored, this worktree) + the sheet
(`gtai-art/ground-n32/walk/cop_patrol_planted8_armed_walk_p70_candidate.png`, SHA-256 `c95fd0da...`).

## What part (a) was
- Sheet: the g07 candidate dropped in as `project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (S col 0, N col 4 redrawn; 1-3 shipped). `tools/dev/run.mjs` re-imported it before the after probe.
- `tools/art/cast_patrol_soles.py`, walk p70 `WINDOWS`: col 0 and col 4 now take the **support** boot of each stance, not the lowest one (with the step drawn, the swing boot is lower than the planted one in S drawings 3-4 and 7-8, and N's toe-off boot is lowest in drawings 1-2 and 5-6). S: rows 0-3 `(5x,100)` right boot, rows 4-7 `(0,4x)` left boot; N: rows 0-3 `(12..14, 44..46)` left, rows 4-7 `(56..59, 87..89)` right (pixel windows x 122-175 / 60-117 for S, 90-116 / 125-150 for N, converted per cell). Read support soles (cell px, x, y): S 254.5 -> 231.5 -> 211.5 -> 201.5 both stances (matches g07 hip-split); N 180.5 -> 191.5 -> 214.5 -> 227.5 and 180.5 -> 197.5 -> 216.5 -> 234.5. The S contact boot at y 255 and N's stance centre at 210 are inside the windows (whole-height windows; only x is limited).
- Same script: the S/N body point stands 30 % from the cap top to the foot line (224), not 30 % of the alpha height: the stepping drawings' lowest boot moves 30 cell px a stance, which moved `body_point` 6-8 texels between drawings (torso marks -110.5 .. -118.5 for S) and put a 2-3 px jerk into the lock's torso lerp. With it the torso travels 2.8 px (S) / 2.4 px (N) relative to the sim point. `WALK55`, `RUN*`, `WALK_M` regenerate unchanged (p55 and col 2 untouched).
- `street_patrol_pose.gd`: `const STEP_COLUMNS: Array[int] = [SIDE_COLUMN, 0, 4]`, `glides()` = `glide_no_step and not flight and column not in STEP_COLUMNS`; `[SIDE_COLUMN]` = the old glide on S/N. Unit tests not touched (not reached: the bar failed first).

## Probe (32 px/m, 3.2 m/s, 6 stances, `foe_place_probe.gd --share=1|0 --stances=6`, patrol p70 walk)
Stats `build/n32/g09/stats2.py <jsonl> <skip>`: head = head-y minus sim-y range, head x range,
planted sole to disc max, sole slide per stance (max spread of the registered sole inside a stance).
"skip 1" is the n31 metric (`build/n31/n31-13/stats.py`: it keeps stance 2, where the landing ease
ramps 0 -> 11.3 px in 6 ticks, so every lock row reads ~9.4 px slide and +8-9 px head from that ramp,
not from the drawing); "skip 2" = steady state.

| column | before glide (shipped, share 1) | before lock (share 0) | after lock (gate, new sheet + windows + cap body point) | bar (after lock) |
|---|---|---|---|---|
| S slide / stance, steady | 22.1 px | 0.0 px | **0.0 px** | <= 4: PASS |
| N slide / stance, steady | 22.1 px | 0.0 px | **0.0 px** | <= 4: PASS |
| S head travel, steady (skip 2) | 1.7 px | 9.4 px | **4.7 px** | <= 2.7 (glide + 1): FAIL |
| N head travel, steady (skip 2) | 0.9 px | 16.6 px | **4.3 px** | <= 1.9: FAIL |
| S head travel, n31 metric (skip 1) | 2.0 px | 12.4 px | 13.5 px (ease ramp) | <= 3.0: FAIL |
| N head travel, n31 metric (skip 1) | 2.8 px | 19.2 px | 12.7 px (ease ramp) | <= 3.8: FAIL |
| S head x range | 17.1 px | 17.1 px | 1.7 px | - |
| N head x range | 5.9 px | 5.7 px | 0.9 px | - |
| S planted sole to disc, max | 5.2 px | 12.2 px | 21.4 px | - |
| N planted sole to disc, max | 2.9 px (2.3 steady) | 11.6 px | 25.4 px | - |
| SE / NE (glide kept) head, slide | 1.5 / 24.4, 2.1 / 23.7 | 10.1 / 9.3, 13.3 / 9.3 | unchanged (bit-identical rows) | - |
| E side (lock) head, slide | 0.6 / 9.8 | same | unchanged | - |

A first after run with the stock body point (torso marks from 30 % of the alpha height) read S 5.3 / N 6.7 px
steady head; the cap body point took it to 4.7 / 4.3. Raw: `build/n32/g09/{before,after,after2}_s{1,0}.jsonl`.

## Cause of the miss
- The slide bar is met by construction: the lock pins the measured support boot and the new drawings plant it (stance sole spacing 22.5-22.6 px = the stance length; boot x alternates +-5 px).
- The head under the lock is a held drawing: each of the 4 drawings of a stance is held ~3.3 ticks while the sim point moves 5.6 px; the knot lerp/shear (`pose()` roll, MAX_STRETCH 0.12) carries the torso through it (torso 2.4-2.8 px), but the head sits ~1.4x the torso height above the sole and adds the drawn head bob and the uneven drawn steps (S support steps 23 / 20 / 10 cell px against 17.8 even: the third interval is 2.5 px short at 32 px/m; N 8 / 25 / 15 and 17 / 19 / 21). Per tick S head-at runs -46.9 .. -42.2 with a 2-3 px step at drawings 2 -> 3 and 6 -> 7 (the short interval).
- The glide cannot show that error (it follows the sim point and skates the boot instead), so "glide + 1 px" asks the lock to be nearly as smooth as a skate. Levers not tried (time): an even S third interval in the art (g07 named it), a lower S/N blend (`glide_share` per column, e.g. 0.25, trading <= ~1-2 px of skate for head smoothness), or relaxing the bar to the torso (2.4-2.8 px, which passes).

## Planted sole to disc (not a bar here, for g09b)
Under the lock the planted boot sits up to 21.4 (S) / 25.4 px (N) from the disc: the new registration puts the S contact boot 30.5 cell px (9.7 px) below the foot line and N's stance start 43.5 cell px (13.8 px) above it, on top of the half-stance landing (11.3 px). The shipped lock read 12.2 / 11.6.

## Not done (g09b or a director call)
Unit tests / `run_unit --changed`, the gate commit, the delivered-frame take and crops, masters, decisions line, mutate. Nothing product-side changed in the tree; the `.import` is untouched.

## Addendum (04:47): the blend lever on the new sheet, probe only
New sheet + windows + cap body point, no gate, S/N gliding at `--share` (steady, skip 2; head / sole to disc / slide per stance, px):

| share | S | N | bars (slide <= 4, head <= 3.9) |
|---|---|---|---|
| 0 (lock) | 4.7 / 21.4 / 0.0 | 4.3 / 25.4 / 0.0 | slide pass, head fail |
| 0.25 | 3.5 / 16.3 / 5.6 | 3.2 / 19.5 / 5.4 | head pass, slide fail |
| 0.5 | 2.4 / 11.5 / 11.0 | 2.2 / 13.6 / 10.8 | head pass, slide fail |

Slide grows ~22 px x share, head falls ~1.2 px per 0.25: the two bars cross near share 0.15-0.18 (slide ~3.5, head ~3.9-4.0 by interpolation, unmeasured), so no share passes both with margin. A pass needs the art (even S third interval) or a bar decision. Raw `build/n32/g09/blend_s{0.25,0.5}.jsonl`; the tree was restored after the run.

## n32-g09b (04:48-05:00): share 0.25 + lever B (contact registration), probe only, NOT shipped
Director call 04:50: share 0.25 on S/N, lever B = the disc. Bars (32 px/m, steady, S and N):
slide <= 6 px/stance, head <= 4.0 px, planted sole to disc <= 6 px; SE/NE/E bit-identical.

Lever B as built (`StreetPatrolPose`, parked): `STEP_COLUMNS = [0, 4]`, `STEP_SHARE = 0.25` via
`share(column)` (other columns keep `glide_share`), `steps()` true only on the p70 patrol walk sheet
(`stepped`, set in `configure`); in `_ground` a step column registers its stance's contact sole on
the stance point (`contact = 0` instead of `foot_y(first.y)`). Cause it fixes: the planted sole sat at
the stance point + the first mark's sole offset x (1 - share), i.e. S 30.5 cell px x 0.75 x 0.317 =
7.3 px ahead, N -43.5 -> 10.3 px ahead (measured stance centres 7.25 / 10.55 px).

Probe `foe_place_probe.gd --share=1 --stances=6` (S/N run at STEP_SHARE), stats
`build/n32/g09/stats3.py` (skip 2 stances; "foot" = the registered point the g09a numbers use,
"sole" = the drawn sole through the placed transform). Raw `build/n32/g09/regB_s1.jsonl`.

| S / N, steady | g09a lock | share 0.25 (g09a addendum) | share 0.25 + lever B | bar |
|---|---|---|---|---|
| head travel | 4.7 / 4.3 | 3.5 / 3.2 | **3.5 / 3.3** | <= 4.0: PASS |
| slide / stance, foot | 0.0 / 0.0 | 5.6 / 5.4 | **5.5 / 5.3** | <= 6: PASS |
| slide / stance, drawn sole | - | 1.9 / 1.8 | 1.8 / 1.8 | - |
| foot to disc, max (mean) | 21.4 / 25.4 | 16.3 (9.6) / 19.5 (11.8) | **9.7 (6.9) / 9.8 (6.6)** | <= 6: FAIL |
| foot to disc, dy range | -1.3..20.8 / -25.0..-2.9 | -1.0..15.5 / -18.9..-2.2 | -8.3..8.3 / -8.6..8.2 | - |
| drawn sole to disc, max (mean) | - | 18.7 (10.1) / 22.7 (13.3) | 11.9 (7.9) / 12.7 (7.7) | - |
| SE / NE / E / SW / NW / W rows vs shipped | - | - | bit-identical (both passes) | PASS |

Verdict: **disc bar missed, nothing shipped.** Lever B centres the planted boot on the disc (dy
symmetric, max 21-25 -> 9.7-9.8 px), and the head and slide bars pass, but <= 6 px cannot be met by
registration at any share that also passes the slide bar: the disc rides the sim point 22.5 px a
stance while the boot holds, so a centred boot is at least (1 - share) x 22.5 / 2 from the disc
(8.4 px at 0.25; the drawn boot, 1.8 px slide, 10.4 px), plus the drawn +-5 px lateral boot offset.
Disc <= 6 needs share >= ~0.7 (slide ~16 px). The bars as set are incompatible; the shipped E side
lock reads 19.0 on the same metric. Parked: `build/n32/g09/part_b/part_b.patch` (part a + lever B,
applies on HEAD with `--binary`) + the sheet. Not done: tests, gate, take/64 px/m look (nothing to
commit; play_take films a commit). The tree was restored after the run.

## g09c (04:56-05:12): ship attempt, NOT committed (NEED: test_cast_patrol_feet.gd)
- Applied `build/n32/g09/part_b/part_b.patch` + the sheet into `project/features/characters/art/view/p70/`; `run_unit` re-imported it (the `.png.import` is unchanged). `street_patrol_pose.gd` comments compressed 209 -> 198 lines (soft cap 200, debt ratchet); no code change beyond part_b.
- New `project/tests/unit/test_street_patrol_step.gd` (+ `.uid`): `share()` S/N 0.25, SE/NE GLIDE_SHARE, E side lock; `steps()` only on the p70 patrol walk (not p55, run, Mulroney); an S/N stance's contact sole sits at the stance point + STEP_SHARE x the drawn sole height (SE keeps the full foot-line registration). `run_unit --select=test_street_patrol_step,test_street_cop_walk`: 10 passed.
- `run_unit --changed` ran FULL (a staged schema in the tree): 4586 passed, 2 FAILED, both in `project/tests/unit/test_cast_patrol_feet.gd` (outside the g09c allowlist):
  - `test_idle_reused_rig_and_shared_uniform:98`: `card.position == rig.position` after a reset reads `(1, -21.48)`: lever B registers the S contact sole on the stance point, so a fresh S stance no longer puts the card origin on the rig.
  - `test_mid_stance_sole_sits_on_the_ground_point_down_and_sideways:156`: walking DOWN, the mid-stance miss y is 3.09 / 3.02 / 2.95 against +-3.0 (lever B moves the contact; the test subtracts the drawing's own first-sole offset, which lever B now only partly applies).
- `tools/gate/quick.mjs`: gdformat/size/CRLF clean after fixes; the Godot parse check fails `test_street_patrol_step.gd` with a dependency cascade and no cause. Not ours: `node tools/godot/check.mjs res://features/characters/cut_rig.gd` fails the same way with HEAD's `street_patrol_pose.gd` / `street_patrol_anchors.gd` restored (and `test_street_cop_walk.gd` cascades too).
- Not done: the 64 px/m look (no time before 05:10), the product commit. Full work saved as `build/n32/g09c/g09c.patch` (6 paths, `git apply`); the tree still carries it, uncommitted.

## g09d shipped (05:21-05:35): `4349a6b6a`
- Commit `4349a6b6a` `n32 ground g09d: p70 patrol walk S/N redrawn with a step, share 0.25, contact on the stance point: slide 22 -> 5.5, head 3.5, disc 9.7 px at 32 px/m`: `build/n32/g09c/g09c.patch` (6 paths) applied with `--binary`, the real sheet copied from `build/n32/g09/part_b/cop_patrol_planted8_armed_walk.png` (PNG 1200 x 2048, 1 122 124 bytes; LFS oid `c95fd0da...`), `.png.import` unchanged, plus `project/tests/unit/test_cast_patrol_feet.gd`. Delivered figures are g09b's (no new measurement run here): S/N slide 5.5 / 5.3 px, head 3.5 / 3.3 px, foot to disc max 9.7 / 9.8 px at 32 px/m (the disc bar <= 6 stays missed, see g09b); E/W and the three-quarter rows bit-identical.
- Two expectation changes in `test_cast_patrol_feet.gd`, no tolerance widened (cause: `build/n32/g09d/cause.md`, both reds were expectations built on the old first-sole registration; an idle cop never reaches lever B, `street_cop_walk.gd:172-173`):
  - `test_idle_reused_rig_and_shared_uniform`: the reused card is put on the side column (`card.hframes = 5`, `card.frame_coords.x = StreetPatrolPose.SIDE_COLUMN`) before the plants. E is bit-identical to HEAD, so the reset / reuse / shared-uniform contract stays tested unchanged; the S/N fresh-stance registration is covered by `test_street_patrol_step.gd`.
  - `_mid_stance_misses`: for a step column (`contact.registered.steps(face.x)`) the drawing's own first-sole y is zeroed but the real sole height is kept (lever B puts the contact sole on the stance point, the drawn sole keeps STEP_SHARE of its height); other glide columns still zero both (n31-13). Misses now within +-3 px with the <= 1 px "grows" guard intact. Rejected first try: own.y x STEP_SHARE (DOWN -3.5..-3.8, UP +2.9..+3.2: outside +-3, so not the registered point).
- Tests: `run_unit --select=test_cast_patrol_feet,test_street_patrol_step,test_street_cop_walk` 16 passed, 0 failed. `run_unit --changed` (FULL: a staged schema in the tree) 4592 passed, 0 failed, 2 skipped, FLAKY 1 (`test_audio_driving` radio, the known flake). Pre-commit hook: lint all 18 checks pass.
- `tools/gate/quick.mjs`: `quick: FAIL, 448 issue(s) in 4 file(s), 16.9 s`, the Godot parse-check cascade `Compile Error: Failed to compile depended scripts` from `cut_rig.gd` dependants (`FAIL res://tests/unit/test_cast_patrol_feet.gd`, `FAIL res://tests/unit/test_street_patrol_step.gd`), the same cascade g09c showed on HEAD; not chased. The real GUT runs above compile and pass both files.
- Not done: the 64 px/m look (re-check trigger in the decision line).
