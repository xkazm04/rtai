# n45 krump-call: report

`--krump-call-n45`, off by default, drawing only, for the call and the burst. The two Servo faults are mended **without a switch**.

## How it is now against before
- **Before**, Krump called his shells with a fist before his belly. **Now** he holds a burning flare over his head, smoke climbing from it, until the
  first shell lands; then the arm comes down and points.
- **Before**, a shell went off as a bare cream disc. **Now** it is the game's own blast with stones and smoke, no wider than its shadow; a little dust runs
  out as far as the shell really hits.
- **Before**, a crate was painted over Servo in the air and a "3" stood on the van. **Now** he passes over crate and van, and the numbers lie on the floor.

## Expected, and whether it held
- That POINT might be missing in phase 2: **no**, it is there for the whole wind-up. Seen from the front, where he mostly stands, his outline does not
  change. That is the cause.
- That the crate was one of Servo's: **no**. `PropOcclusion` paints a standing prop again, over everybody, when Rivet is behind it.
- That the number on the van was an oversight: **no**, it was asked for on 7 November ("a van never hides its number"). Your brief takes that back; so did I.

## Earlier work found and used
- n45 boss-krump and `tools/tells`; n39's POINT and raised fist (HAMMER); n43's limb marks (they carry the flare); n38: no zones; the rockets' blast art.
- `docs/decisions.md`, 7 November, view/servo bays and bay number ink: taken back, written into the new decision line.

## Landed, and taken back
- `krump_call.gd` (flare), `krump_shell_burst.gd` (bursts), `servo_over.gd` (Servo in the air), small hooks beside them. The numbers' own layer is gone.
- **Taken back:** the flare in the pointing drawing. From the front it sits before his chest and his outline stays the same (judged by eye, no reader).

## See it
`node tools/dev/run.mjs arena --windowed --boss=krump --phase=2 --rigs --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=6 --krump-look-n45=on --krump-call-n45=on`

The first call comes about half a second in. Takes and pairs: `C:/Users/kazda/kiro/gtai-masters/n45/krump-call/`.

## Measured
**Blind reading**, phase 2, seeds 5, 6 and 7, `--krump-look-n45=on` in both arms, the same 28 ticks, two `Explore` readers an arm, the tool's own question:

| | off | on |
|---|---|---|
| airstrike, 8 stills | 8 and 3 | **8 and 8** |
| his other blows, 12 stills | 9 and 10 | 9 and 8 |
| he does nothing, 8 stills | 8 and 8 | 8 and 8 |

- The twelve other stills are the same pictures off and on, pixel for pixel. 19 against 17 of 24 is the readers' scatter, not the drawing.
- One of the two "off" readers got all eight, but unsure (50 to 62 of 100; "on" 65 to 80 for the first reader, 57 to 68 for the second). So the gain is clear, and
  smaller than the brief's 2 of 8 suggests.
- A first round of four readers is thrown away: my question gave the answer away (16 of 16 in both arms).
- After the reading I changed one thing: he stretches by 5 % slowly instead of in 5 ticks. Filmed in that form, not read again.
- **Same fight:** state hashes equal off and on, seeds 1 to 5: final form 20 s a seed; the form before the tidying 60 s (seeds 1, 2) and 40 s (3 to 5).
- **Servo, before against after, the same ticks:** seed 2 (72 frames) and seed 3 in phase 2 with `--n45=on` (480 frames). At most 591 of 230400 points
  of a frame differ. In the frames I looked at it is the numbers, and Servo over a crate or the van.
- The other bays: 1, 2 and 4 keep their numbers, now also under Servo and Rivet. The depot has one van; no other boss arena has bay numbers.
- Frame time was not measured (the computer is shared and capped tonight).

## Checks
- **Lint:** all 24 checks pass in the commit hook. An earlier full run failed twice: two files over 200 lines (mended), and the tool test "stopOn kills a running
  grandchild", which timed out under the load and passed alone in 1.7 s.
- **Unit:** all Servo files and those beside them, 229 passed; most Krump files with `test_crowd_readback`, 171 passed; none failed. `test_krump_call` is new,
  `test_servo_depot_marks` rewritten (its old rule is gone).
- **Scenarios:** `arena_pit` and `torque_duel` pass. No scenario plays Krump or Servo. The full suites were not run, as told.

## Written outside my own folders
The row in `launch_flags.json` (it did not exist), one line in `docs/decisions.md`, the two test files.

## Found, not mine
- **The shadow of a shell shows only 60 % of what it hits** (3.6 m for the first shell, shadow 2.2 m; `KrumpTells.SHADOW_K`). Rivet can be hurt outside it.
  The dust shows the true edge, but only afterwards. Older than this work; growing the shadow is close to a zone, so I left it.
- `project/dev/krump_look`: from the second seed on, a fight depends on how long the one before it ran in the same engine. Compare only runs with the same command.

## What a player will not notice
The dust's edge, and that Servo goes over the crate: about a dozen ticks a vault. The flare, the burst and the clean van are seen at once.

## For the owner
Turn `--krump-call-n45` on? **I recommend yes**, together with `--krump-look-n45`.

## Still weak
- **When Krump stands at the upper edge of the picture, the boss's bar covers the flare** (seed 5, first call, tick 423): then only his raised arm says it.
- The cross is the same raised fist without a flare. In the thrown-away round, where I also asked which blow it was, both "on" readers took an early cross for the
  start of the signal. They still saw a blow coming, and he throws the cross up close.
- When Servo lands behind the van, his pad goes from over it to behind it from one picture to the next.
- Seen on film and as stills; nobody played it by hand.
