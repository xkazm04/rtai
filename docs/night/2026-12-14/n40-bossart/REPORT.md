# n40 bossart: the brace is on the boss's body, and Kronk's legs tell the duel

Branch `n40-bossart`. Flag `--bossart-n40` (experiment, default off, sim false; also on under `--n40=on`
unless `--bossart-n40=off`; it turns `--boss-poses` on unless that is off). Render only: every take filmed
with the flag on ran tick for tick like the same take with it off (checked on the probe rows, e.g. 522 of
522 on the Kronk duel take). Journal: `docs/night/2026-12-14/n40-bossart/JOURNAL.md`. Nobody has played this
by hand: every read below is from filmed bot duels (humanduel, human, duel, press) and stills I looked at.

## Design note, in three lines

- Item 1 (attack poses on every sheet) was already done by n39's four rounds; an audit by name of every attack
  id against the view files found one real hole: Kronk's delayed slam (the duel's extra row) had no pose.
- Worst on film: unify's brace was up for a third of a duel (Torque 319 of 1334 ticks, King 215, Servo 199;
  Kronk 951 of 1200 against the pressing bot) and showed only as a 20 px ink shield badge; and Kronk, whose legs
  are a third of an 8 m body, stood on walking legs through every slam, stomp, reel and broken stance.
- Chosen: the brace as the body's own colour (dull iron on the nodes that draw his body, a pale-steel ring as it
  comes up and at every glance), one node per boss, working on all five structures; and generated pose rows for
  Kronk's own legs (10 images, two sets of four poses in all five views), picked from the duel's state.

## How it looks now against main (`--n40=on --bossart-n40=off` | `--n40=on`)

- **A braced boss is iron.** Before, only the shield badge over his head said "your hits will glance". Now
  his whole body goes dull iron while the brace is up (never over a window Rivet earned: staggered, down), it
  flashes pale steel the tick it comes up and at every hit that glances off, then settles to iron. On film:
  Torque is dark iron with a flash per glance under a stream (the stream visibly bouncing off); Servo's cream
  racks go gunmetal; Kronk's body goes dark while the scrap on the street, his boom and the magnet keep their
  rust; Krump dark olive; King's car, cape and riders dull to brass. The brace stays up in long runs (one or
  two per take), so the iron is a state, not a flicker.
- **Kronk's legs.** Before: the walk cycle under everything. Now:
  - he walks through a slam's tell, and on the magnet's hitch (n38's "move now") both feet stamp into a wide
    straddle (dust under each foot, a step cue, the footfall kick, the trunk drops onto them) and stay planted
    through the drop and his standing recovery;
  - the stomp's tell lifts a striped stamp foot under his hip; the jab and the hurl lunge; the sweep and the
    backhand are swung from planted feet;
  - what Rivet's defence did reads apart: a parry's reel stumbles back, a perfect parry throws him onto his
    heels (soles up) for 14 ticks, the counter-strike folds one knee, a broken stance kneels on both, a glance
    off his brace crouches him behind his thigh plates;
  - the lurch gathers in a low crouch and lands on spread feet;
  - a planted pose yields to the walk above 0.6 m/s, so his feet never skate.
- **Kronk's delayed slam** rears up, plants and squats over the drop like the slam it delays; before, his plain
  trunk on walking legs for its whole 1.6 s tell.
- **Torque in a clinch.** While he tells or strikes with Rivet a step in front of him (0-1.8 m nearer the camera,
  within 1.2 m aside), his card is drawn over Rivet, so the punch's lunge and gun arm read instead of Rivet's
  back. A depth cheat on 33 of 230 tell ticks in a humanduel take (a call below).

## The King's opening stutter (the director's ask, from the tooling lane's play-pass)

Cause, traced with timers inside his view: his textures were loaded with `load()` on the frame a pose first
asked for them, and his four big bust sheets (1800 x 3780 and alike, imported Lossless) took 50-70 ms each to
decode; frame 0 is building his five cutout rigs (King 15 ms, riders 13 ms). Fix: those four sheets import as
VRAM Uncompressed (same pixels, no decode; about 55 MB more in the pack; NOT behind a flag, an import setting
cannot be), and under `--bossart-n40` `KingWarm` requests all his art on the loader's threads when his view first
runs. His view's `_process`, dev arena, 900 frames, `--spans`:

| | max | frame 0 | frame 31 | frame 34 | frame 145 | mean | p99 |
|---|---|---|---|---|---|---|---|
| before | 66.4 | 66.4 | 52.4 | 55.5 | 51.6 | 2.16 | 5.5 |
| import only (flag off) | 77.8 | 77.8 | 31.9 | 14.9 | - | 1.81 | 5.26 |
| import + `--bossart-n40` | 30.7 | 8.3 | 30.7 | 2.1 | - | 1.70 | 3.7 |

Still there: about 30 ms at frame 31 (the rigs' first full pose with the car's first blow: shared rig building,
`character_rigs.gd`), and other nodes' spikes in the same frames (`arena_floor_view`, `prop_occlusion`). Tried and
dropped: one synchronous load per frame (68 and 51 ms frames).

## What landed

- ce5d4048c Kronk's legs plant, stomp, buckle and lunge (5 images); a braced boss turns iron and rings
  (`BossBraceSkin`, `KronkLegPose`, `BossArtN40`, the flag row).
- 120fe4a86 the brace's iron sits on the boss's body only (per-boss body nodes), the ring cool steel, not amber.
- 45bdf7d70 Kronk stays spent on his blow's legs until he walks on.
- b667313aa Kronk stamps both feet into the straddle on the magnet's hitch (`KronkBeats._plant`).
- 0bb0cdae0 the second leg set: stumble, heels, kneel, crouch (5 images).
- 079ccb5ff the brace flashes as it comes up.
- 62612a339 Kronk's delayed slam gets the slam's trunk and legs.
- ebe99ea6d the sweep and the backhand from planted feet.
- 7e3160746 the flag's note.
- ae39a6eda Torque's tell and blow drawn over a Rivet in front of him (`TorqueTellFront`).
- 84e0c6100 braced King: the car and cape go iron with the riders.
- 8cd2f1f91 the lurch's crouch and landing on the existing poses.
- 8f7c73b88 an explicit `--n39=off` or `--boss-poses=off` keeps the n39 poses off under this flag.
- 5a4f89b7b the King's opening stutter: `KingWarm` and the four bust sheets' import.
- 508f2b190 and the close commit: journal, report.

Tried and reverted:
- **Torque's outline drawn over Rivet** (`BossClinchGhost`, an ink-line-and-rim shader on a copy of his card).
  Two shader bugs fixed on film first (no outer line: a canvas fragment's COLOR comes multiplied by the texel's
  alpha; sub-pixel lines: widths divided by the card's canvas scale). Then it only scribbled a few ink strokes
  across Rivet's helmet. Code and a still in `gtai-masters/n40/bossart/reverted/`. Replaced by the z swap.
- **The same z rule on Krump's general**: filmed off | on, the frames were the same (he already draws over Rivet
  there). Not committed.
- The whole view's tint (cycle 1): darkened Kronk's scrap, boom and magnet with him; and a 2.2x warm ring that
  turned rust and olive amber (amber is fire). Both replaced in cycle 2.
- A bluer glance ring for Krump only: his grey stone parts went lavender (the police's blue). Reverted.
- CHECKED (a pulled blow) has no pose: every boss row in `boss_duel.json` owns its check, so the shared CHECK
  state is never entered under the stack; there is no word to pose.

## See it in one command

```
node tools/dev/run.mjs arena --windowed --boss=kronk --n40=on
```
(`--boss=torque | king | servo | krump`; `--bossart-n40=off` beside `--n40=on` is the before.) Press a stream
of hits into a boss until the shield badge comes up: he goes iron and flashes at each glance. Parry Kronk late
(he stumbles back), perfectly (thrown onto his heels), and break his stance (both knees).

## Numbers (render only; no fight number moved)

- Brace up, humanduel seed 1, 1300-1400 ticks: Torque 319, King 215, Servo 199, Krump 3, Kronk 0; against the
  pressing bot Krump 557 of 1000, Kronk 951 of 1200. Toggles per take: 1-3, no run under 12 ticks.
- Kronk's outline meter (n39's `poses.mjs`, 8 facings, the body alone, flag off -> on): pairs mean by best
  wind-up tick 0.550 -> 0.571; floor (least pair) 0.369 -> 0.455; closest facing at tick 9 0.214 -> 0.310; the
  pull's strike vs its wind-up 0.492 -> 0.413 (both planted now). No pair under 0.25 either way.
- Torque, Rivet in front of a tell or blow: 33 of 230 ticks (humanduel seed 1, 830 ticks).
- Kronk, PLANTED ticks moving: 20 % at about 1 m/s (why a planted leg pose yields to the walk above 0.6 m/s).
- Leg fit: one scale 0.37 for all views (the lift pose's standing leg 0.39-0.41 of the walk's height in all five
  views, the side view's feet 0.33); the hazard-stripe foot measure gave 0.30-0.68 and was dropped.
- Images: 10 of 14 (Kronk's legs, two sets of 5, all kept at first try). Provenance: 10 lines in
  `steam/ai-provenance/2026-12.jsonl`.

## Shared edits

- `project/features/bosses/boss_view.gd` (duel lane's): one line in `attach`, `BossBraceSkin.mount(body)`; the
  mount does nothing with the flag off.
- `project/data/tables/launch_flags.json`: the `bossart_n40` row.
- `docs/decisions.md`: six lines. `king/art/p55/king_bust_{blows,blows_b,poses,reel}.png.import`:
  compress mode 3 (unflagged by nature; the pixels are the same). `steam/ai-provenance/2026-12.jsonl`: ten lines.
- Boss view files of this lane (hook lines): `kronk_body_view.gd` (one line, header rewrapped, still 200
  lines), `kronk_trunk.gd` (the leg pose hand-off, the delayed slam's row), `kronk_beats.gd` (the plant stamp),
  `torque_body_view.gd` (the z line, still 200), `king_body_view.gd` (one line, header rewrapped, still 235),
  `poses/boss_pose_flag.gd` (the n40 flag turns the n39 poses on).
- New: `poses/boss_art_n40.gd`, `poses/boss_brace_skin.gd`, `kronk/kronk_leg_pose.gd`,
  `torque/torque_tell_front.gd`, `king/king_warm.gd`, eight `kronk/art/kronk_legs_*.png`, four test files. No fight logic, timing,
  brain, stance or defence file was touched; no debt line added.

## Digests, lint, unit, scenarios

At the close (5a4f89b7b plus the report), under the governor env:
- `node tools/lint/lint.mjs`: all 23 checks pass.
- `node tools/tests/run_unit.mjs --changed=int-n40`: 548 passed, 0 failed, 0 skipped (one allowlisted leak).
- `node tools/tests/run_scenarios.mjs --changed=int-n40`: 37 passed. No digest moved: everything is render
  only behind the flag (`sim: false`), and every flag-off | on pair of takes ran on the same probe rows. The one
  unflagged change, the King sheets' import, changes load time only.
- No debt line added (`kronk_body_view.gd`, `torque_body_view.gd` stay at 200 lines, `king_body_view.gd` at 235).

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n40\bossart\`, `frames.json` best first)

1. `final_brace_on_all_five_flag_off_LEFT_on_RIGHT.png`: the five bodies at a braced tick, off | on.
1b. `final_torque_brace_iron_and_glance_ring_before_LEFT_after_RIGHT_normal_speed.mp4`: the brace on Torque moving.
2. `final_kronk_legs_same_ticks_before_LEFT_after_RIGHT.png`: four moments of Kronk's legs, same ticks.
3. `c7_kronk_delayed_slam_gets_the_slams_body_before_LEFT_after_RIGHT.png`: the delayed slam had no body.
4. `c9_torque_punch_tell_over_rivet_TOP_before_BOTTOM_after.png` and its half-speed clip: the clinch tell.
5. `c11_king_throne_braced_car_and_cape_go_iron_before_LEFT_after_RIGHT.png`.
6. `final_kronk_legs_broken_kneel_slam_stamp_wide_before_LEFT_after_RIGHT_half_speed.mp4`,
   `c5_kronk_perfect_parry_heels_then_knees_and_counter_knee_before_LEFT_after_RIGHT_third_speed.mp4`.

## Calls for the owner

1. **A braced boss goes dark iron for as long as the brace is up** (often several seconds). It says "stop
   streaming" on the body, but a boss that is dark for long stretches loses some of his paint. Recommend: keep;
   if it reads as gloomy in the hand, take the iron from 0.85 to 0.6 and keep the glance flashes.
2. **Torque drawn over Rivet while he tells in a clinch.** It shows his tell and hides Rivet's head for those
   ticks (a depth cheat). Recommend: keep; the tell is the information the player needs at that moment.
3. **Kronk stamps both feet into his slam stance on the hitch** (a step cue and a footfall kick). One more beat on
   the "move now". Recommend: keep.

## Still weak (what a player would still notice)

1. **Krump's glance flash is yellow-green**: a multiply cannot whiten a saturated olive; only a shader could,
   and a shader per body was ruled out (five structures, King's print material). Small.
2. **Kronk's pose legs are a shade lighter and their toe claws bigger** than the walk legs in two views (the
   generator's drawing; colour-matched per channel, the claws not touched). Visible on the cut from walk to pose.
3. **The pose cuts are hard cuts** (walk frame to straddle). The stamp covers the slam's; the lunge and the
   recovery's return to the walk pop.
4. Nobody has played the brace or the leg reads by hand.

What I would do next: play the five duels by hand under `--n40=on` with a stream and a parry each; if the iron
reads well, give the brace a body sound (a dull clank on each glance) with the impact lane; an airborne
leg pose for the bound itself (it still uses the walk's widest frame in the air).
