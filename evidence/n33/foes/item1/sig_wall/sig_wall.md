- [2026-11-27] DECISION foes n33 riot wall: Keep the wall opt-in at the shipped 0.20 front multiplier. In ten paired seeds, wall share was 78.0%, close 58.3%, damage/min 11.16 (+53.7%), median life 9.93 s (+88.4%) and waves 1–4 damage 92.02 HP. 2 of 5 acceptance bars passed.

## Ten paired seeds

Average bot, greedy picks, wheel controls and up to ten waves. The none arm uses base seeds 1–10. Each behavior percentage pools living riot ticks. Damage/min uses the riot cops’ total time alive. Median lifetime includes deaths. The paired arms spawned 94 and 77 riot cops, with 93 and 66 recorded deaths. [None](../sig_charge/none/kinds.md) · [Wall](on/kinds.md)

| Riot metric | None | Wall | Bar | Result |
|---|---:|---:|---|---|
| Within 1.0 m of assigned slot | No slots | 77.97% (31,954/40,983) | ≥50% | PASS |
| Close | 82.83% | 58.27% | ≤70% | PASS |
| Damage/min | 7.261 | 11.160 (+53.7%) | ±25% | MISS |
| Median life | 5.27 s | 9.93 s (+88.4%) | ≤8.43 s | MISS |
| Mean waves 1–4 damage to Rivet | 61.69 | 92.02 HP | ≤71.2 HP | MISS |
| Side or rear among claw deaths | No impact bearings recorded | 7/48 (14.6%) | Report | — |

The observer counted living riot cops after each tick when at least two were alive. It excluded an active baton windup and its release tick. Each remaining member counted once. Missing assignments counted as misses (229 member-ticks). The comparison uses the real slot assigned before movement and the fighter’s position after movement. Each observed replay reproduced the standard result byte for byte. [Counter](count_wall.gd) · [Replay and byte comparison](count_wall.mjs) · [Per-seed counts](counts/)

At claw contact, 41 kills came from the front, 3 from the side, 4 from the rear and 0 from coincident centres. Side/rear claw kills accounted for 7/66 (10.6%) of all riot deaths. The observer uses the bearing to Rivet at the kill. Front covers ±60° and rear covers the 90° sector centred behind the cop.

## Waves 1–4 damage to Rivet

The paired difference is wall minus none. Mean difference +30.33 HP, sample SD 35.44 HP (n=10). Differences use unrounded per-wave damage. [Guard rail](../base/rail.md)

| Seed | None HP | Wall HP | Difference HP |
|---:|---:|---:|---:|
| 1 | 72.20 | 80.55 | +8.36 |
| 2 | 29.39 | 35.44 | +6.05 |
| 3 | 26.40 | 74.20 | +47.80 |
| 4 | 63.40 | 84.12 | +20.73 |
| 5 | 100.95 | 109.16 | +8.21 |
| 6 | 69.17 | 108.20 | +39.02 |
| 7 | 62.40 | 127.47 | +65.07 |
| 8 | 76.93 | 73.74 | -3.19 |
| 9 | 83.67 | 86.10 | +2.43 |
| 10 | 32.40 | 141.20 | +108.80 |

## Why the walking step matters

The first implementation placed the line one physics tick (0.047 m) ahead of the farthest member. When three cops stood abreast at 5.5 m, the outer members’ extra radial distance exceeded that step. All three backed up 0.63 m over 20 ticks. Across ten seeds this version spent 44.1% of riot ticks backing up and its median life was 11.38 s. The corrected version sets target depth to maximum member distance minus one walking step (2.8 m/s × 0.35 s reaction time = 0.98 m). The motor still limits speed, acceleration and turn rate each tick. Its back share was 22.4%. The regression exercises movement through the arena with three already aligned cops. [First run](pilot/kinds.md)

The plate-only control kept the same riot row and enabled its armor. It used the factory from plate commit `46aff235b` so the squad drove ordinary movement. Median life 6.75 s (+28.1%, PASS), waves 1–4 mean 87.07 HP (MISS), close 75.5%, damage/min 13.442. [Plate-only results](plate/kinds.md)

## Damage and player feedback

- An ordinary frontal hit uses 0.20 of incoming damage before the fighter’s damage bonus. A full-HP-equivalent pistol hit left 80% HP in the test. The side multiplier is 1.0. The shipped rear multiplier is also 1.0. Explicit none leaves the ordinary armor multiplier at 1.0 on all bearings.
- The shipped human claw tests shield contact before damage. A first frontal claw blocks, deals zero and opens the shield for 40 ticks. Inside that window a second frontal claw can finish the cop. A first side or rear claw also finishes in one. The finisher deals current HP and bypasses armor and damage bonuses. This contact rule already operates with the signature off. [Contact outcomes](../../../../../project/features/player/melee_contact.gd) · [Damage scale](../../../../../project/features/player/melee_lethal.gd) · [Executable checks](../../../../../project/tests/unit/test_foe_sig_plate.gd)
- Rockets, detonations classified as `blown`, and directionless hits bypass directional armor. The area system classifies rockets and splash radii ≥6 m as `blown`. Smaller splash classified as `shot` or `burned` can still hit the riot plate directionally. [Area hits](../../../../../project/features/combat/weapons/fight_areas.gd) · [Armor](../../../../../project/features/combat/squad/foe_armor.gd)
- In the windowed gauntlet the full riot rig wears the shield variant. A nonlethal frontal round reaches ReactLink through the struck signal. ReactLink plays the shield family, emits blocked, and ShieldSparks projects sparks off the face. A blocked claw emits the melee shield-block wound and holds the shield pose. The render reaction uses the frontal half-plane, wider than the sim’s 120° plate. Headless runs have no renderer. [Riot look](../../../../../project/features/arena/arena_squad_looks.gd) · [Reaction](../../../../../project/features/combat/react/react_link.gd) · [Sparks](../../../../../project/features/combat/react/shield_sparks.gd)

NEED fight: project/features/combat/react/react_link.gd:95 a visible riot cop outside the full-rig pool skips the blocked reaction. Provide frontal plate-hit feedback on that render path.

## Verification

The standard measurement was `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/on --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop`. Reproduce the slot and kill counts with `node evidence/n33/foes/item1/sig_wall/count_wall.mjs`.

- Code commits `46aff235b` (plate), `e37cebdb6` (formation) and `401a2a031` (walking step). Full lint passed all 19 checks over 2,491 GDScript files.
- The plate tests and the turret, walker, Tonnage and Ohm regressions passed 33/33. The initial changed suite passed 4,719 tests with two skips. The audio-driving radio test passed on its isolated rerun. After the walking-step change, all 14 tests in the wall, plate and signature files passed together in a worktree-local build snapshot.
- A fresh ten-wave seed 1 run with explicit `--foe-sig=none` matched the archived result byte for byte. Both were 10,193 bytes, SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`. All ten stored none results match their original base files, and waves 1–2 of every final wall run also match the corresponding none waves. [Fresh result](parity/average-1.result.json) · [Original](../base/runs/average-1.result.json)
- On the final code, `node tools/tests/run_unit.mjs --changed` passed 4,721 tests with zero failures and two skips. The same audio-driving radio test passed on its isolated rerun.
- Godot’s standalone checker passed six of the seven scripts directly. The direct `foe_armor.gd` check hit a null implicit initializer in `melee_table.gd:117` and `melee_lethal.gd:14`. Restoring the armor and factory from before the plate commit reproduced the same diagnostics. A scene preloading all seven final scripts passed the repository checker with exit 0. The armor entry points also executed in the passing plate and regression tests.
- Mutation testing sampled 15 of 70 faults using `test_foe_sig_wall,test_foe_sig` in a worktree-local `--scratch` snapshot. Score **12/(12+3) = 80.0%**. No faults timed out or failed to parse. The three survivors changed the initial in-line flag, widened the behind-target sight suppression to non-token holders, or marked formation walking as strafing. [Mutation results](mutation.json)

## Seed 9, wave 3 take

Five of the eleven enemies were riot cops. Both captures follow a riot cop and open one second before the wave spawns at tick 2822. The left arm uses explicit none and the right arm enables riot_cop. Both use the project tree from `3646f845c`. [Take metadata and video probes](take.json)

| Time | None (left) | Wall (right) |
|---|---|---|
| 2 s | Three shields are near the upper crosswalk and two are farther down the road. | The same three-plus-two split is visible around the planter as the wall forms. |
| 5 s | Two cops reach the crossing ahead of the others. Blast smoke obscures the trailing group. | The shields draw into a shallow diagonal alongside the planter, above and to the right of the smoke. |
| 8 s | Two cops sit at the crossing and three are staggered farther right. | The five shields span one shallow rank just right of the crossing. |

All three masters are in `C:/Users/kazda/kiro/gtai-masters/n33/foes/`. The side-by-side file is `sig_wall_riot_side.mp4`.
All three master files passed ffprobe at 1920 × 1080, 60 fps, 20.00 s and 1,200 frames each.

## Round 2

- [2026-11-27] DECISION foes n33 riot wall round 2: Keep `plate_front_mult = 1.0`. The wall held its slots on 75.63% of eligible ticks and passed all five bars. At 0.5 it passed three, with longer riot lifetimes and higher early damage to Rivet. Explicit spawns retain the row's 0.20 frontal multiplier.

| Riot metric | Bar | 1.0 (k100) | 0.5 (k050) |
|---|---|---:|---:|
| Within 1 m of assigned slot | ≥50% | 75.63% (23,185/30,656) PASS | 75.67% (27,401/36,213) PASS |
| Close | ≤70% | 65.65% PASS | 58.38% PASS |
| Damage/min | 7.261 ±25% | 6.892 (−5.1%) PASS | 8.647 (+19.1%) PASS |
| Median life | ≤8.43 s | 6.75 s PASS | 8.47 s MISS |
| Mean waves 1–4 damage to Rivet | ≤71.2 HP | 59.86 HP PASS | 88.17 HP MISS |
| Paired damage difference vs none (sample SD) | Report, HP | −1.83 (7.85) | +26.48 (37.09) |
| Side or rear among claw kills | Report | 5/38 (13.16%) | 4/33 (12.12%) |

Each arm used the average bot on seeds 1–10, greedy picks, wheel controls and up to ten waves. The archived none mean was 61.69 HP. Each paired difference subtracts that seed’s unrounded waves 1–4 damage in none. All 20 slot-observer replays reproduced the corresponding gauntlet result byte for byte. [None runs](../sig_charge/none/runs/) · [1.0 results](k100/kinds.md) · [0.5 results](k050/kinds.md) · [1.0 slot counts](k100/counts/) · [0.5 slot counts](k050/counts/)

To reproduce either arm, set the riot signature multiplier to its value, run the command in its results file, then run `node evidence/n33/foes/item1/sig_wall/count_wall.mjs --arm=k100` or `--arm=k050` with that same value.

### Seed 2, wave 5 take

None of the ten none-arm runs had a wave with at least three riot cops and at most three others. Seed 2, wave 5 had the highest riot share in waves 2–8, with two riot cops, one patrol cop and one war machine. Both cameras follow a riot cop and start one second before the wave spawns. The spawn ticks are 3441 on the left (none) and 4032 on the right (wall).

At 1.5 s both pairs are spread across the road, at 3 s the right-hand shields have drawn into a short diagonal beside the cracked pavement, and at 4.5 s both are still upright while the two more widely spaced cops on the left are down.

The take uses the project from `a4b4c3ed3`. All three masters passed ffprobe at 1920 × 1080, 60 fps, 20.00 s and 1,200 frames. The side-by-side master is `C:/Users/kazda/kiro/gtai-masters/n33/foes/round2/sig_wall_riot_side.mp4`. Its entry in the foes frame index sits alongside the round 1 take.

## Final-default retake (b48)

The first seed 9, wave 3 clip was lost in a frames.json prune. It was re-filmed with:

`node tools/gauntlet/play_takes.mjs --seed=9 --wave=3 --seconds=20 --ppm=32 --follow=riot_cop --left=rev:e4927ff3c --right=rev:677458adb --name=sig_wall_riot --out=C:/Users/kazda/kiro/gtai-masters/n33/foes`

Left is `e4927ff3c` (label e4927ff3c), right is `677458adb` (label HEAD). Wave 3 spawns at tick 2822 on both sides (take starts at tick 2762, 1,200 frames each; summary in `evidence/n31/foes/takes/sig_wall_riot.json`). ffprobe of `sig_wall_riot_side.mp4`: 1920x1080, 60/1 fps, 20.000000 s, 1,200 frames. Frames are in `retake_frames.jpg` (columns 2 s, 5 s, 8 s, 11 s, 14 s, 17 s, each a left and right pair, at about half size, so counts are approximate).

| Time | Left (e4927ff3c) | Right (HEAD) |
|---|---|---|
| 2 s | Loose cluster of riot cops right of the crossing, a few more scattered below it. No rank. | Tighter cluster near the manhole, upper middle. No rank across the street. |
| 5 s | A small group near the top of the road and a few at the right. Loose. | A tight group beside the player's character. No rank. |
| 8 s | Mostly fallen figures and blood at the centre. Few cops upright. | A small group by the player's character, with a few farther away. |
| 11 s | Crater at the crossing, two or three cops by it, the rest scattered. | Crater, with a cluster of blue figures just upper right of it. |
| 14 s | A cluster around the player's character in melee. | A cluster at the crossing around the player's character. |
| 17 s | Upgrade screen ("Wave 3 cleared"): the wave is over. | Still fighting, a cluster around the player's character at the crossing. |

Not seen at any of the six sampled times on either side: a rank spanning the street. The right side clears later than the left (upgrade screen on the left at 17 s, none on the right).

## Wall-only retake (b49)

Command (flags sides run at the HEAD sha at launch, `7c6a0b0135daf5c7f02a50737938b0b157bf082f`, both sides):
`node tools/gauntlet/play_takes.mjs --seed=9 --wave=3 --seconds=20 --ppm=32 --follow=riot_cop --left=flags:--foe-sig=none --right=flags:--foe-sig=riot_cop --name=sig_wall_riot_iso --out=C:/Users/kazda/kiro/gtai-masters/n33/foes`

Spawn ticks (`evidence/n31/foes/takes/sig_wall_riot_iso.json`): first tick 2762, wave 3 spawns at tick 2822 on both sides, 1200 frames each.
ffprobe `sig_wall_riot_iso_side.mp4`: 1920x1080, 60 fps, 20.000000 s, 1200 frames (left half `--foe-sig=none`, right half `--foe-sig=riot_cop`).

Frames: `iso_frames.jpg`, rows 2, 5, 8, 11, 14, 17 s, each half cropped to the road band at full size (960x500 per side, not shrunk). Counts are shields I could see.

| t | none (left) | riot_cop only (right) |
|---|---|---|
| 2 s | about 5 shields: 2 together beside the crosswalk, 1 apart, 2 at the bottom edge; loose, no line | about 5 shields in two small clumps (3 and 2) at the top of the road beside the kerb, a loose cluster |
| 5 s | 2 shields visible beside the crosswalk, the rest hidden by the rocket crater | about 5 shields clumped at the top kerb (3 and 2); a cluster, not a rank across the street |
| 8 s | 5 shields in a loose clump by the crosswalk (3 + 2) | 5 shields in one diagonal line along the crosswalk edge, running from the top kerb down the road, plus one unshielded cop at its head; a single rank, shields in step |
| 11 s | about 4 shields: 2 near the player, 2 below; loose | 6 shields in two groups, 3 side by side in a short horizontal row and 3 at the top kerb |
| 14 s | 2 shields standing at the bottom; others down | no shield standing; dropped shields and downed cops on the road, 1 cop standing |
| 17 s | upgrade menu covers the frame; no cops readable | no shield standing; downed cops and dropped shields only |

Read: with the wall signature alone (and it only), the five shields form one rank at 8 s, the same as the lost round-1 clip; at 2, 5 and 11 s they are clumps near the kerb, not a rank across the street. With none, they stay a loose clump. The rank is one moment (8 s), not a held formation. I did not compare against the b48 six-signature take frame by frame.
