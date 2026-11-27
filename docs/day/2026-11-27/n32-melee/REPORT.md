# n32 melee: REPORT (final, iteration 8, 07:40)

Lane `melee`, branch `n32-melee`, worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, cut from `main` `71ef7a745`.
Gate: PASS on `041b7551d` (see Gate).

## What works

### 1. Enemy rounds you can tell apart, by look and by sound (done)
- What a player now feels: in wave 3 the SWAT line fires long straw tracers with a loud crack, the patrol cops short
  amber slugs with a light thin pop, and the gunner a fat ice-blue bolt with a deep boom, so a player can see and hear
  which gun is shooting at him.
- Before (main): cop and SWAT rounds were the same drawing (16x8 / 15x8 px at 32 px/m) and the same cue; blind judge
  named 4/10 from 2 s clips (cop vs SWAT 0/6).
- After: look, blind judge named 10/10 from rounds-only clips (after2, rev `ad4b002d6`); sound, a sound-only blind judge
  named 10/10 from the clips' audio alone (after3, rev `29ff6aadf`,
  `evidence/n32-melee/01-rounds/blind-sound/verdict_after3.md`, key `evidence/n32-melee/01-rounds/blind-sound/key_after3.json`).
- Rounds at 32 px/m: pistol 24x10 px, rifle 64x4 px, cannon 43x15 px. Cues: pistol pitch 1.4 gain -6, rifle 0.95 / -2,
  cannon 0.6 / 0 (offline proof `evidence/n32-melee/01-rounds/sound_offline.md`, no overlap in length or centroid).
- Commits: `596ab6dd2`, `d256cf28a`, `3558fdbdf`, `ad4b002d6`, `29ff6aadf`.
- Play take: `gtai-masters/n32/melee/01-rounds/play_wave3_b_side.mp4` (30.0 s, 1920x1080, 60 fps, with audio), seed 4 wave 3,
  spawn tick 1859 on both sides, left `71ef7a745` | right `29ff6aadf`. 64 px/m still of the three rounds, main above n32:
  `gtai-masters/n32/melee/01-rounds/rounds_64_main_vs_n32.png`.

### 2. The plasma sword's wide sweep (behind `--plasma-wide`, off)
- Cause (02a): the screen showed the baked strike cell (a still with a painted ~99 deg arc); the swing curve never
  reached the screen (`evidence/n32-melee/02-plasma/before.md`).
- Under the flag the blade itself sweeps +-101 deg about the aim, glowing amber with a white core, hilt in the drawn
  claw; hit arc [-101, 101]; group of 4 in front 4.0 hits/swing (off 2.0). Commits `05f56748e`, `8feb1f642`.
- At play zoom (02h, `82a54255e`): the amber smear keeps the whole cut (up to 210 deg, out to the blade tip),
  tapered toward the trailing edge, and stands 8 frames after the cut, so a ~185 deg amber crescent the size of Rivet
  stands on his sword side from k12 to k18 (`evidence/n32-melee/02-plasma/h/plasma_fan_32ppm_f0_k8_k12_k14_k16_k18_k20.png`,
  64 px/m `evidence/n32-melee/02-plasma/h/plasma_fan_64ppm_f0_k8_k12_k14_k16_k18_k20.png`).
- DPS, 20 seeds, waves 4, bot: kills/swing 1.227 sd 0.132 with the flag vs 1.207 sd 0.146 without (+1.7 %, inside the
  noise band and inside +-15 %); 0 deaths (`evidence/n32-melee/02-plasma/play.md`).
- Play take with the fan (`82a54255e`): `gtai-masters/n32/melee/02-plasma/play_plasma_fan_side.mp4` (seed 7 wave 1, 25 s,
  left the default `--melee-sweep`, right `--melee-sweep,--plasma-wide`; 1280x800 sources side by side) and a 2x crop
  `gtai-masters/n32/melee/02-plasma/play_fan_zoom2x_t19.8-20.2.png`. In play the fan shows as a bright amber sweep
  across Rivet's front over the cops he cuts; in a crowd it reads as a wide flash more than a clean crescent.
- What a player feels, honestly: with the flag on, a plasma swing now throws a wide amber crescent he can see at play
  zoom and cuts the cops on both sides of his aim; with the flag off (the default tonight) nothing changed.

### 3. One reach in every facing: measured and caused, not fixed
- Before numbers at `d1ae69efb` (`evidence/n32-melee/03-reach/before.md`, 5 weapons x 8 facings, 64 px/m, tilt 70): drawn
  reach spread (max/min - 1) katana 86 % (1.82 m at 45 deg, 3.38 m at 0 deg; hit reach + body 2.55 m), electro_baton 86 %,
  plasma_sword 53 %, hands 46 %, chainsaw 28 %. Every weapon exceeds the 15 % line; none is within +-10 % of its hit
  reach in all eight facings (best chainsaw 5/8).
- Cause, from the code: which view draws a facing decides its length. Only octants 0/2/4 show the baked strike cell
  (`RivetSwipe.BLADE_DRAWN`, `project/features/characters/rivet_swipe.gd:11`) with whatever blade its art has; the others
  draw the crescent at `clampf(reach_m, 1.1, reach_max_m)` (`project/features/player/rivet_swipe_view.gd:57`); the hit
  is one disc (`project/features/player/melee_sweep.gd:79`). Not the tilt (the pixel -> ground step undoes it).
- Tool: `blade_volume.mjs --facings=` (`f367fc36c`).
- What a player feels: nothing yet. The katana still looks a third longer to the right than down-right.

## Gate
`node tools/gate/run.mjs --rev=HEAD` on `041b7551d` (06:03-06:29, melee slot, no reels): `gate: PASS;
build/gate/041b7551d002/gate.json` - lint 19 checks over 2433 files, unit 4620 passed / 0 failed / 2 skipped, scenarios 68,
parity bit for bit over 1200 steps (planted mutation caught at step 629), selftest pass, export-audit 1030 loaded / 0 failed.
Later commits are REPORT/JOURNAL and evidence only (inert); no product change after 06:00. Masters films cited above checked present at 07:40.

## What does not
- `--plasma-wide` is OFF by default: the wide sweep (draw and hit) is only seen with the flag. In play at 32 px/m the
  fan reads as a wide amber flash in a crowd rather than a clean crescent; only facing 0 was looked at at 64 px/m.
  Its drawn arc (02e: f0 -124..+36) was never re-measured with the fan against the hit arc +-101 (bar within 10 deg).
- Item 3 is not fixed (see above). Item 4 (amber print patch, `blade_marks.gd` mutate) and item 5 not started.
- Replays do not record sim flags (`--melee-sweep`, `--plasma-wide`): a replay of a flagged run diverges (NEED Director).
- The sound blind test was an analysing sub-agent, not ears; the burst rhythm (foes' cadence) helps it too.
- Mutate owed: `shot_draw.gd` was 40 % before the `ShotDraw.plan` split (`3558fdbdf`) and not re-run;
  `melee_smear_view.gd` (02h) and `rivet_swipe.gd` (02e/02f) not mutated.
- Plasma takes are 1280x800 (play_take's movie window on this machine), not 1080p.

## What blocked or slowed you (minutes each)
- Lane lock contention, session 2: ~25 min (three builders wanted the one lane Godot).
- Snapshot worktree add for a `--rev` render: ~18 min per rev on the busy machine (round_clips ~30 min a run).
- The first blind test after the redraw named 0/10 (the gunner round was smaller than the pistol's): one more round
  (01g) ~50 min.
- The 02b/02c crescent approach for the plasma sword did not read as a sweep: ~30 min spent before the held-blade sweep.

## Calls for the owner
- **Plasma sword wide sweep on by default?** With `--plasma-wide` the blade sweeps +-101 deg (202 deg) about the aim and
  hits that arc (group of 4 in front: 4.0 hits/swing vs 2.0); kills/swing over 20 seeds 1.227 vs 1.207 (+1.7 %, inside
  noise); the amber fan stands ~0.3 s. Clip `gtai-masters/n32/melee/02-plasma/play_plasma_fan_side.mp4`, stills
  `evidence/n32-melee/02-plasma/h/plasma_fan_32ppm_f0_k8_k12_k14_k16_k18_k20.png`. Flip = `MeleeHit.default_plasma_wide`
  (one value); it moves gauntlet digests with plasma runs.
- Item 1 needed no new sound: all three cues are pitch/gain variants of the existing bank.

## Merge notes
- `audio_cues.json` rows `shot_cop_pistol`, `shot_swat_rifle`, `shot_gunner_cannon` are new or changed (melee).
- `--plasma-wide` declared in `KNOWN_FLAGS` (debt accepted); `MeleeHit.plasma_wide` static, off.
- `project/dev/melee_n31/blade_pixels.gd` reads `GTAI_BLADE_FACINGS` (dev only).
- Expect add/add on root `JOURNAL.md` / `REPORT.md`: keep each lane's own.

## Next steps
1. Item 3 fix, smallest lever first: the crescent radius from hit reach + body in every facing (`rivet_swipe_view.gd:57`,
   one line, octants 1/3/5/6/7), then a per-octant scale on the strike cell card for 0/2/4 (`rivet_strike.gd:64`),
   re-run `blade_volume.mjs --facings=0,45,90,135,180,225,270,315` to the +-10 % bar, LOOK, play take.
2. Plasma: re-measure the drawn arc with the fan (all 8 facings) against +-101; consider a fan all round Rivet rather than
   on the grip side; then the owner's flip.
3. Item 4: the amber print patch (`evidence/n31-melee/05-amber/look_d4_item.patch`), `blade_marks.gd` stroke tests to
   mutate > 60 %; mutate `shot_draw.gd` (plan split) and `melee_smear_view.gd`.
4. Record sim flags in the replay header (Director).

## Builder ledger
23 calls. Code/film builders (minutes, verdict): 01a 52 partial, 01b 50, 01c 58 partial, 01d 14, 01e 23, 01f 4, 01g 52,
01h 17, 02a 32 partial, 02b 13, 02c 13, 02d 4, 02e 20 (opus) partial, 02f 33 (opus) partial, 02g 26, 02h 15 (opus),
03b 35, decisions 3. Judges/readers: explore-plasma 1, blind-judge 1, blind-judge-after 1, blind-judge-after2 1,
blind-sound-judge 2. All accepted; none bounced; partials were continued by the next brief.
What I would brief differently: name the bar a player sees (32 px/m in play) in the first plasma brief instead of a
64 px/m lab still (02b-02g passed lab bars and failed at play zoom); give the "heaviest gun throws the biggest round"
rule in the first round brief; run only one Godot builder per lane at a time from the start.
