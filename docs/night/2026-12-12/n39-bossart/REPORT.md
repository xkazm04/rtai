# n39 bossart: the boss's body tells the attack

Branch `n39-bossart`, base a333ec634. Flag `--boss-poses=on` (experiment, default off, sim false;
also on under `--n39=on` unless `--boss-poses=off`). Render only: with the flag on, every filmed
duel ran tick for tick the same as with it off. Journal: `docs/night/2026-12-12/n39-bossart/JOURNAL.md`.

## Design note, in three lines

- I filmed all five duels with the floor zones off and built the n38 outline measure for every
  boss (the body view alone, 8 facings, wind-up tick 9: pixels in only one of two outlines over
  their union). King measured worst by a factor of two: on foot every blow began from one coil.
- So the generated images went to the bodies that are painted cards (King, Krump, the general,
  Kronk's trunk), one pose row per blow with the n38 pipelines, and the rig boss (Servo) got code
  poses. A new card sheet for Servo was weighed and left: it replaces his whole rig in one night.
- Reward body language sits on one small reader of existing state (`BossHurt`: the stance's last
  perfect parry, DOWN), drawn by each boss's own view. No fight logic or timing was touched.

## How it looks now against the base

- **King.** Base: one coil before every blow on foot, one hunch on the throne. Now each blow has
  its own body: the slam stretches up with both arms straight overhead and ends folded double
  with the arms in the floor (held 60 % of the recovery: stuck is the opening); the sweep coils
  both arms to one side and spins as a top with the cape a disc; the charge ducks like a bull;
  the crush spreads a T; the decree swings the megaphone to his face; the coin toss winds one
  arm up; the shrug bursts with both arms wide. On the throne he gestures per car blow (arm up
  for the cannon, the bull before the ram, the T for the shunt, the coil with the spin, the
  megaphone for the gang) and rises into it (the gesture is drawn 18 % bigger from the hem up, so
  it shows over the car). At game zoom the megaphone and the slam are the clearest.
- **Krump.** Base: the jab, the cross and the charge shared the cocked fist; the airstrike and the
  megaphone shared the bellow; the stomp and the charge had no strike cell (he walked through
  them); nothing showed a spent blow. Now: the charge braces low behind a shoulder and then
  sprints, the cross raises a hammer fist, the airstrike points at the mark, the stomp lands in a
  crouch over the planted foot, and a jab, cross, backhand or charge ends bent double with the
  fist in the floor. Any perfect parry staggers the suit for 0.6 s. On foot the general's backhand
  cut winds over the other shoulder and swings wide, and a turned blow or a broken stance knocks
  him back on his heels, cap in the air.
- **Servo.** Base: every tell grew over the whole 0.9 s wind-up, and the dash and the vault both
  just tucked the pads. Now a tell is struck in 0.2 s and held, the vault swings its pads back and
  crouches, and the rack wings (his biggest shape) sweep with the blow: back like a dart for the
  dash, cocked forward for the vault and the slam, a pinwheel for the spin, one wing back with the
  drawn pad. A drone call (swarm, carpet, dive, rack spit) eases both wings back and spreads the
  pads wide: one "the racks are open" look for all four. A perfect parry slaps both wings back.
- **Kronk.** Blows unchanged (his claw, jib and magnet already separate them). New: while his
  stance is broken or a parry has him reeling, his trunk is drawn from a generated broken row
  (listing, lamps out, a plate hanging, steam). It is the clearest hurt read of the five.
- **Torque.** Unchanged (the n38 code poses measure best of all).

## What landed

- f3811f629 King's blows each have their own body (9 generated rows); the pose meter and the
  take strip tool; the flag.
- 358637eb5 Krump braces, hammers and is spent (3 generated poses); Servo's snapped tells, vault
  pose and wing sweeps; a parry shows (`BossHurt`); King's throne gestures and shrug.
- abce4c066 Krump's stomp, charge and airstrike cells (3 poses); the general's backhand and reel
  (3 poses); Servo's wings take a parry; the meter mounts a fresh fight per phase.
- 9e417ac75 Kronk's broken trunk (1 generated row); King's gestures for the cannon's shots and
  the gang's leap; decisions; the per-boss outline reports.
- 099579144 this report and the journal's close.
- b569cbfd3 Servo's drone calls open the racks (`ServoWingPose`, split out of `ServoStrike`).
- c13e2742e on the throne King rises into his gesture.
- 5d18ce274, fcf42fb2c the report's status; the parry looks checked in film.
- 74a58c509 the general's acts sheet in wider cells (the wide cut no longer shifts him).
- The last commit: this report's last status line.

Tried and replaced:
- King's slam wind-up at full scale drew him 1.6 times his standing height: re-packed at 0.88.
- The first Krump acts image pointed the airstrike arm to the picture's right in every facing
  (sideways when he faces the camera or away): regenerated with the arm along his facing; the
  first is in `gtai-masters/n39/bossart/art/` as the reject.
- An automatic scale from the crown's velvet for King's rows (the n38 crown measure breaks when
  arms rise over the crown): unreliable, dropped; each row's scale is set from its crown width
  and checked on the contact sheet against the n38 row.
- Kronk's broken row cut into fixed fifths clipped a plate: cut by connected islands instead.
- The general's wide backhand cell first shifted his body about half a metre (the packer keeps a
  long arm inside a 308 px cell): re-packed in 420 px cells, the cut now stays over his feet.

Images: 14 of 40 (King 9, Krump suit 3, the general 1, Kronk 1); 13 kept, 1 rejected.
Provenance: 13 lines in `steam/ai-provenance/2026-12.jsonl`.

## See it in one command

```
node tools/dev/run.mjs arena --windowed --boss=king --boss-brain=on --duel-kit=on --stance=on --boss-poses=on
```
(`--boss=krump | servo | kronk`; `--phase=2` starts King on foot, `--phase=3` Krump's general.)
Measure: `node tools/bossart/poses.mjs --boss=<id> --out=<dir> [--probe=<take dir>] [-- --boss-poses=on]`.
One sheet or clip per blow from a take: `node tools/bossart/strip.mjs <take dir> --out=<png> | --clip=<attack> --out=<mp4>`.

## Numbers: outline difference between wind-ups (tick 9, 8 facings, 0 = same outline)

Every row of each boss's duel pools, pairs inside one phase, flag off -> on
(`docs/night/2026-12-12/n39-bossart/poses/`: `summary.txt` and one json per boss and side):

| boss | pairs mean | closest pair | wind-up vs idle | pairs under 0.25 |
|---|---|---|---|---|
| King | 0.192 -> 0.303 | 0 -> 0 (cannon shot / shot_b) | 0.335 -> 0.327 | 39 -> 13 of 56 |
| Servo | 0.280 -> 0.406 | 0.056 -> 0.174 | 0.243 -> 0.383 | 13 -> 1 of 35 |
| Krump | 0.329 -> 0.379 | 0 -> 0.165 | 0.432 -> 0.428 | 3 -> 0 of 21 |
| Kronk | 0.463 (no change) | 0.082 | 0.478 | 0 of 21 |
| Torque | 0.592 (no change) | 0.390 | 0.662 | 0 of 18 |

Pairs that were the problem:

| boss | pair | off | on |
|---|---|---|---|
| King | slam / sweep | 0.144 | 0.503 |
| King | slam / crush | 0.127 | 0.427 |
| King | slam / charge | 0.133 | 0.496 |
| King | crush / sweep | 0.167 | 0.351 |
| King | crush / jab | 0.143 | 0.320 |
| King | coin toss / decree | 0.025 | 0.238 |
| King | coin toss / crush | 0.075 | 0.253 |
| King (car) | shunt / ram | 0.118 | 0.169 |
| King (car) | spin / volley | 0.083 | 0.142 |
| Krump | jab / charge | 0.046 | 0.412 |
| Krump | airstrike / megaphone | 0.005 | 0.329 |
| Krump (general) | sabre cut / backhand | 0.008 | 0.338 |
| Servo | led dash / vault | 0.153 | 0.394 |
| Servo | vault / swarm call | 0.151 | 0.361 |
| Servo | slam / led dash | 0.167 | 0.366 |
| Servo | thrust / swipe | 0.237 | 0.382 |

Strike against its own wind-up (mean): Servo 0.388 -> 0.463, Krump 0.506 -> 0.528, King 0.345 ->
0.344. Recovery against strike: Krump 0.382 -> 0.440 (the spent cell).

What the measure is and is not: outlines only, at one tick, the body alone. It cannot see
motion (King's car rocks, the cannon swivels and glows), colour or glints, and Kronk's and
Servo's views include their moving parts. King's first measure was wrong three ways before it
meant anything (his stalled car under him, the 70 degree view with no pose sheet, a rig not yet
built), and a later run leaked Krump's phase 3 into phase 1; the fixes are in the journal.

## Honest ranking: who still cannot be read without zones

1. **King on the throne** (worst). The car is most of the outline; his gesture is about a sixth
   of it. Shunt against ram is 0.17, spin against volley 0.14, and the cannon's three rows are
   one shape. The tells there are motion (rocking, the cannon's swivel and glow) plus the new
   gesture; I would not trust a first-time player to tell a shunt from a ram without the zone.
2. **Servo's drone calls among themselves** (carpet against rack spit 0.235: they share one
   look on purpose). Which call it is you read from the drones and the marks they paint, not from
   him; that a call is coming, and every rotor blow, now reads from him (the nearest call to
   any rotor blow is 0.33).
3. **King on foot.** Good except the jab's two hands (one shape by design) and toss / decree at
   0.24 (an arm up against a megaphone up; the megaphone is big enough at game zoom).
4. **Kronk.** Reads by claw, jib and magnet (nothing under 0.25); one facing of claw jab against
   magnet pull is 0.08. He is 8 m tall: with the camera on his feet his head is under the HUD bar.
5. **Krump**, then **Torque** (best). Nothing under 0.25 on either.

## Shared edits

- `project/data/tables/launch_flags.json`: the `boss_poses` row.
- `docs/decisions.md`: four lines. `steam/ai-provenance/2026-12.jsonl`: 13 lines.
- `tools/debt/accepted.jsonl`: two lines (the pose meter dev scene, 243 lines of dev code).
- New, outside the boss folders: `tools/bossart/` (two tools and their tests),
  `project/dev/boss_poses/` (the meter scene), `project/features/bosses/poses/`
  (`BossPoseFlag`, `BossHurt`).
- No file of `features/bosses/*.gd`, `brain/`, `stance/`, `defence/` or any `*_moves.gd` was edited.

## Digests, lint, unit, scenarios

On c13e2742e, the last tree with a script change. After it only the general's acts sheet was
re-packed in wider cells and its layout test updated (74a58c509): on that last tree
`run_unit.mjs --changed=main` again gave 307 passed, 0 failed (01:14), its hook's staged lint
21 of 21, and the cut was filmed.
- Digests: none moved. `node tools/tests/run_scenarios.mjs --changed=main`: 37 scenarios, 37
  passed (00:57; the same 37 of 37 at 00:33 on 9e417ac75).
- Unit: `node tools/tests/run_unit.mjs --changed=main`: 307 passed, 0 failed (00:47).
  The full suite, `node tools/tests/run_unit.mjs`: 6806 passed, 3 failed, 4 skipped (01:05). The 3
  are the known old-DLL failures and no others: `test_city_cop_fire`
  (`test_told_rounds_are_bit_exact_native_vs_reference`) and two of `test_city_police_run`
  (`test_600_ticks_write_a_valid_file`, `test_the_same_seed_gives_the_same_record`).
- Lint: `node tools/lint/lint.mjs`: all 22 checks pass over 3341 GDScript files (00:50); the 8
  tests of `tools/bossart/` run in its tool-tests.
- Filmed with the flag on and off at the same seed: King (from phase 2), Krump, Servo, the
  general: the same blows, hp and Rivet hp at the last tick on both sides.
- The parry looks were checked in film, not only in tests: Krump, Servo and Kronk against the
  perfect-parry bot (`--bot=duel`, 900 ticks each, 01:08), frames 8 ticks after each blow.
- The machine sat at 94-100 % CPU from 00:17 to 00:44 (ten lanes closing): Godot launches waited
  minutes for the governor, which is why the last two changes were verified by select runs first.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\bossart\`, best first; `frames.json` indexes all 26)

1. `king_foot_before_LEFT_after_RIGHT_slam_sweep_crush_toss_shrug_48ppm.mp4` (13 s).
2. `krump_before_LEFT_after_RIGHT_charge_cross_stomp_48ppm.mp4` (8 s).
3. `servo_before_LEFT_after_RIGHT_dash_vault_spin_swipe_48ppm.mp4` (9 s).
4. `kronk_before_LEFT_after_RIGHT_stance_broken_48ppm.mp4` (3 s) and
   `krump_general_before_LEFT_after_RIGHT_backhand_and_reel_64ppm.mp4` (3 s): the hurt poses;
   and three stills against the perfect-parry bot (`krump|servo|kronk_after_each_blow_vs_perfect_parry_bot.png`):
   where the parry star shows, the suit staggers, Servo's wings are slapped back, Kronk's trunk
   lists and steams.
5. `king_game_zoom_six_windups.png`: what a player sees at 32 px/m.
6. `king_throne_before_LEFT_after_RIGHT_spin_shunt_swat_48ppm.mp4` (7 s): the weakest phase.
7. Contact sheets of every new pose: `king_blow_poses_contact.png`, `krump_suit_tells_contact.png`,
   `krump_suit_acts_contact.png`, `krump_general_acts_contact.png`, `kronk_trunk_broken_contact.png`.
8. Whole duels at game zoom, poses on, zones off: `full_fight_king|krump|servo_poses_on_zones_off_32ppm.mp4`.

## Calls for the owner

1. **King's slam makes him 1.4 times taller for 0.7 s.** It is a cartoon stretch and the
   strongest tell he has. Recommend: keep.
2. **Servo's rack wings now swing like arms.** It makes him read, but it changes what he is (a
   rigid depot rack against a winged thing). Recommend: keep, and drop the "own sheet" follow-up
   unless you want him redrawn at 55 degrees for looks rather than for readability.
3. **King's car phase is still told by motion and zones more than by shape.** Recommend the next
   image money goes to the four gang riders' own tell poses (they stand at the car's corners and
   are the next biggest shapes), not to King.
4. **A parried boss staggers for 0.6 s on every boss now.** Recommend: keep one length for all
   five so the player learns one read.

## What I would do next

- Play the five duels with zones off: no person has yet (the bots time everything).
- The gang riders' tells (call 3); a one-arm jab pair for King so left and right hands differ.
- Torque's three kick rows from the n38 x-tells art brief (his spin still has no shin).
- Kronk: a trunk row per blow family (reach, slam, sweep), now that a second trunk sheet is wired.
- The pose meter in the evidence gate with a floor per boss (0.25 holds for Krump, Kronk, Torque).
