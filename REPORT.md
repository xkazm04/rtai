# n32 melee: REPORT (DRAFT, session 4; finalised at 07:40)

Lane `melee`, branch `n32-melee`, worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, cut from `main` `71ef7a745`.
Gate: (pending, melee slot).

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

### 3. One reach in every facing: not started (measurement brief `evidence/briefs/n32-melee-03a-reach-facings.md`).

## What does not
- (to fill)

## What blocked or slowed you (minutes each)
- lane lock contention, session 2: ~25 min; snapshot worktree add ~18 min per rev on the busy machine.

## Calls for the owner
- The plasma sword's new arc (+-101 deg) and what it does to DPS: (02g numbers + clip).

## Merge notes
- `audio_cues.json` rows `shot_cop_pistol`, `shot_swat_rifle`, `shot_gunner_cannon` are new or changed (melee).
- `--plasma-wide` declared in `KNOWN_FLAGS`; replays do not record sim flags (NEED Director, only matters if it ships on).

## Next steps
- (to fill)

## Builder ledger
- (to fill from JOURNAL `BUILDER` lines)
