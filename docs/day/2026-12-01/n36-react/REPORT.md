# n36 REACT | Answering a surviving hit

## H1 | Control

At native 64 px/m, 83 of 168 first-contact strips on int-n36 had a hit or reaction below 2. In 69 of those cells the fighter survived, including 55 gun contacts. The upper strip shows the first landed contact at +0, +2, +6, +12 and +24 ticks. A surviving cell has positive HP immediately after that contact. The lower strip follows a lethal contact through +90 and has a separate death score.

The matrix used seed 1, tilt 70, front contacts and all 12 register kinds. Scores follow the n34/n35 visual rubric. A 2 requires a legible on-body mark, a readable flinch or shove, or a fall that settles. A 3 also identifies the weapon or its weight. An absent tell scores 0. An ambiguous mark, pose pop or generic death scores 1. A cell counts once if either upper score is below 2. The count includes first-contact executions. The native strips and score sheets are archived in the masters. The row-level scores and diagnosis are in [scores_base.json](../../../../evidence/n36/react/scores_base.json) and [base_gaps.json](../../../../evidence/n36/react/base_gaps.json).

| Primary reason for a weak control strip | Cells |
|---|---:|
| Plate flashes or the whole card slides while the chassis keeps its silhouette | 22 |
| Metal contact appears at the feet or on the attacking tool | 20 |
| Human entry mark appears at the boots or saw teeth | 16 |
| Immediate execution holds the victim upright through the opening strip | 14 |
| Rocket flash covers the target | 7 |
| Electric arcs surround a stationary chassis | 3 |
| Human card returns to aim too early | 1 |

## H2 | View changes

- The five mechanical kinds now kick back around their feet or turret mount. A resisted hit rings back briefly in the opposite direction. An effective hit that triggers TypeStagger keeps the chassis compressed for the fighter's actual hold and releases over eight ticks. Repeated fire restarts the contact mark. The baton also answers its silent overload once per new lock. See [robot_hit_answer.gd](../../../../project/features/combat/react/robot_hit_answer.gd) and [plate_recoil.gdshader](../../../../project/features/combat/react/plate_recoil.gdshader).
- The metal stamp preserves the ink outline. On the first three ticks a typed spark follows the drawn plate after its shove. Then the chips travel away. A thin slash disappeared against the pale robot arm in the first rifle comparison. The final stamp has two tapered cream edges and a dark rim. This fixed a first pass in which the large saw spark stayed on Rivet when the target moved. See [type_sparks.gd](../../../../project/features/combat/hit_feel/type_sparks.gd) and [spark_body.gd](../../../../project/features/combat/hit_feel/spark_body.gd).
- Sergeant Mulroney and the appliance warden use their own hit sheets, torso entry points and plasma scorch. A light hit holds for 15 ticks and a heavy hit for 23, followed by six recovery ticks. Fire panic and heavy knockdowns keep their established poses. The opening rocket flash prints the current surviving target through its first two ticks. The five human kinds covered by react2 retain their existing handling. See [human_card_flinch.gd](../../../../project/features/combat/react/human_card_flinch.gd) and [human_card_impact.gd](../../../../project/features/combat/react/human_card_impact.gd).
- All drawings reuse the shipped art. The new material affects individual robot sprites. The same wound, AI, weapon and damage code runs in both arms. This used zero image generations.

## H3 | Scoring and register handoff

The full matrix went from **83 to 14 weak cells**. Weak hit marks went from 45 to zero and weak reactions from 58 to 14. Surviving contacts went from **69 of 144 weak to zero**. All **108 surviving gun contacts pass**, up from 53. Each of the 168 lower death strips scores at least 2. The before and after measurements match in all 25 fields listed in the [audit](../../../../evidence/n36/react/audit.json), including damage, HP, contact and death ticks, block, knockback vectors, stagger ticks and panic travel. Wall-clock capture time and crop extents are excluded. [Final scores](../../../../evidence/n36/react/scores.json).

| Enemy | Weak before | Weak after | Surviving weak before | Surviving weak after |
|---|---:|---:|---:|---:|
| patrol_cop | 2 | 2 | 0 | 0 |
| riot_cop | 1 | 1 | 0 | 0 |
| swat | 2 | 2 | 0 | 0 |
| robot_thug | 9 | 1 | 8 | 0 |
| robot_gunner | 9 | 1 | 8 | 0 |
| contractor | 2 | 2 | 0 | 0 |
| rocket_trooper | 3 | 3 | 0 | 0 |
| sentry_turret | 13 | 0 | 13 | 0 |
| shield_robot | 10 | 0 | 10 | 0 |
| war_machine | 11 | 0 | 11 | 0 |
| sergeant_mulroney | 10 | 0 | 10 | 0 |
| appliance_warden | 11 | 2 | 9 | 0 |

**Retire hit_react** for sentry_turret, shield_robot, war_machine and sergeant_mulroney using the final score file. All 14 weapons pass on each of those four. The eight other kinds retain at least one weak first-contact execution. Eleven are blades (five katana, six plasma sword) and three are baton locks (robot thug, robot gunner, rocket trooper). The opening strip holds the upright silhouette long enough to score 1 for reaction. Their lethal strips settle later. The row-by-row list is in the audit.

The default is on. Use `--hit-answer=off` for the comparison or `--hit-answer=on` to force the release presentation. Across three kinds, six pistol hit and death strips with the explicit off flag matched the clean control byte for byte. The six default strips matched the opt-in capture byte for byte. The decision is recorded under combat/hit-answer in [decisions.md](../../../decisions.md).

## Survival yard at 32 px/m

The matched seed-9 take runs for 16 seconds at 1920 × 1080 and 60 fps. A deterministic wheel-input driver fires the pistol, picks up the contractor rifle at tick 457, switches grips, then strafes under return fire. Two extra standard squad spawns put a sentry and a shield robot in the first wave. Their targeting, health, blocking and movement run normally. The two logs match on all 28 surviving robot contacts, including fighter id, tick, weapon and remaining HP. Two pistol rounds hit the sentry, ten hit the shield robot and sixteen rifle rounds hit the shield robot.

The first pistol contact at frame 42 shows the sentry hood dip while the hazard-striped mounting plate stays put. At frame 320 the shield robot catches a round through its raised forearm. The rifle burst near frames 513–525 makes the shield pump between the tracer flashes. Later in the take a patrol officer crosses in front of the metalwork and the recoil is harder to isolate. The 64 px/m strips let the viewer follow a particular plate to rest.

Masters are under **C:/Users/kazda/kiro/gtai-masters/n36/react/**. Open **on_32.mp4**, then **off_32.mp4**. **frames.json** lists the selected native stills and both matrices. **contacts.json** gives frame numbers and HP for both weapons. The full sets of 168 combined hit/death strips and nine scored sheets are under **base64** and **answer64**. Source for the take is in **source**. To reproduce it, copy film.mjs and survival.gd from there into build/n36-react in this slot, set GODOT_BIN to the project engine, then run node build/n36-react/film.mjs off and node build/n36-react/film.mjs on. The driver encodes each take and removes its raw AVI.

The committed native comparisons show the [robot thug taking a pistol round](../../../../evidence/n36/react/pistol_robot_thug_64.png), [TypeStagger on the sentry](../../../../evidence/n36/react/plasma_rifle_sentry_turret_64.png) and [Mulroney breaking aim](../../../../evidence/n36/react/pistol_sergeant_mulroney_64.png).

## Reproduction

The control was captured on the clean starting revision 28ab137b1. The final opt-in matrix was captured at 158b26288. Use a fresh output directory for each arm.

```powershell
$kinds = ((Get-Content -Raw project/data/tables/enemy_register.json | ConvertFrom-Json).kinds.id -join ',')
node tools/fight_n33/react_matrix.mjs --label=base --rev=28ab137b1 --ppm=64 "--kinds=$kinds" --out=build/n36-react/replay/base
node tools/fight_n33/react_matrix.mjs --label=answer --ppm=64 "--kinds=$kinds" --game-flags=--hit-answer=on --out=build/n36-react/replay/answer
```

## Verification

- The final 39 focused reaction, torso mark and typed spark tests passed. The added coverage checks recoil and release at exact ticks, repeat hits during a stagger, lock deduplication, atlas grid and mirror direction, mounting height, spark travel, both prologue kinds and all three flag states.
- `node tools/tests/run_unit.mjs --changed=28ab137b1` selected the broad suite because LaunchArgs is an autoload. GUT reported 5,240 passes, zero failures and two skips. The radio-station test in test_audio_driving failed once and passed alone on the runner's retry.
- `node tools/lint/lint.mjs` passed all 20 checks across 2,665 GDScript files. The 168-cell control and acceptance captures exited 0 with zero script errors. The matrix teardown still prints its existing object/resource cleanup diagnostics. For the claw pass both arms report 2,490 objects and 58 resources at exit.
- The six off and six shipping-default native pistol strips were verified against their references. Both 960-frame movies were probed for native resolution, duration and frame rate. The contact logs are byte-identical.
- All 68 headless scenarios passed. The 3,600-tick replay produced 184 events, 60 matching checkpoints and final digest cbeb734ff9b97c41. No digest required a new pin.
- The committed recoil implementation was mutation-tested in a private scratch copy at 45e8bf5cb. Its dedicated tests killed **20 / (20 killed + 0 survived)** of the 20 sampled faults drawn from 83 candidates. There were zero timeouts and zero invalid mutations. The first run exposed a missing assertion for render order and stopped before JUnit on a missing-card fault. The strengthened tests catch both and check the final held tick, mirrored recoil and shader writes. [Mutation results](../../../../evidence/n36/react/mutation.json).

## NEED director

- At register sync, use the four passing hit_react rows above. The blade opening for 11 cells belongs to death styling in `project/features/combat/kills/kill_split_halves.gd:30`. The standing baton lock affects three more cells. The human opening uses `project/features/combat/kills/kill_shock_fx.gd:74`. Re-score their upper strips when the death lane changes those poses.
- During integration, retain each lane's flag at `project/boot/launch_args.gd:183`, `project/dev/gauntlet/gauntlet.gd:41`, `project/dev/gauntlet/gauntlet.gd:55`, `project/dev/survival/survival.gd:24` and `project/dev/fight_n33/matrix/react_matrix.gd:15`. The pre-commit merge preview flagged shared lists on the other n36 branches.

## Calls for the owner

None. The 14 execution openings are the remaining register work.

Elapsed time was approximately 96 minutes, including captures, the broad test suite, scenarios and both mutation runs.
