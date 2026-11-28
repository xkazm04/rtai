# RTAI n33, lane fight: report (FINAL, 2026-11-28 10:10, session 18; final gate PASS on `775504c6d`)

Lane `fight`, branch `n33-fight`, worktree `gtai-wt/n23-street`, base `int-n32` = `e4927ff3c` (236 commits on top).
Themes: Rivet's combat animations, and how every enemy kind takes every weapon. Films for the owner:
`C:\Users\kazda\kiro\gtai-masters\n33\fight\` (`frames.json` lists them, best first; every one is real play in the
gauntlet `--pick-view` with the wheel controls, the default, at 32 px/m, unless it says lab or 64 px/m).

**In one paragraph for a player:** the wave's last kill now plays out before the cards rise. A cop you shoot staggers
off the round and stays the same man in the same drawing. A robot you shoot flinches as itself, not as a blinking
other sprite. A riot cop's shield throws sparks and rocks him back. A hand-cannon kill drops the man along the shot.
The katana winds up, cuts as far as it looks in every direction, leaves one long arc, and goes back to guard instead of
hanging in the air. The claw no longer passes through a cop who does nothing. Still weak: the gun kick on Rivet
(built and measured, but weak in play), the other blades' reach by facing, and the reaction axis of the matrix
(86 of 140 cells still under 2).

## What works (item, evidence, number)

### Item 1. The last kill of a wave is seen (done)
- On the base the pick cards froze the world 1 tick after the wave's last death: **0 of 30** last deaths fully seen
  (seeds 1-10, 3 waves each, `evidence/n33-fight/01-last-kill/before.md`).
- Now the cards wait until the last death has settled (live gib pieces and dying bodies tracked on the sim clock),
  plus 10 ticks of grace, at least 36 and at most 150 ticks, with the world running. 40-seed probe: **118 of 118**
  last deaths fully seen, mean hold **69.5 ticks (1.16 s)**, max 132 (`evidence/n33-fight/01-last-kill/after-01f.md`).
  Mutate `last_kill_hold.gd` **94.7 %** (18/19). `--pick-hold=0` is the base, `--pick-hold=N` a fixed hold.
- Films: `01-last-kill/wave_end_blade_seed15_before_after.mp4` (katana split, 16.3 s),
  `wave_end_tonnage_seed1_before_after.mp4` (Tonnage stomp, 15.5 s; hold 37 -> 73 ticks, pieces settle at 63),
  still `wave_end_blade_seed15_mid_death_64ppm.png`.
- **A player now feels:** the wave's last blow lands on screen; he sees the halves slide and the pieces come down,
  and only then do the cards rise.

### Item 2. One reach in every facing (katana done; four blades open)
- The swoosh is a thin crescent that leaves the drawn blade tip (02c/02e; area 2-40 % of the old band, at most 0.14 m
  past the tip). That moved the reach question onto the art.
- **Katana drawn reach 8 of 8 facings within +-10 % of its hit reach** (was 2 of 8). Metres, facings 0..315:
  before 3.17/2.19/2.44/2.98/3.41/2.99/2.73/1.86, now **2.68/2.71/2.44/2.73/2.73/2.73/2.73/2.64** (target 2.70;
  `evidence/n33-fight/02-reach/02g-c.md`, `02g-e.md`). The blade cells were redrawn by Codex edits (2 images) and
  lengthened 34 px at 45; at 90 the crescent now follows the live lunge tip (`89997ebc1`, merged `48db29acc`). Facing
  90 sits on the edge of the bar (2.44 against 2.43). Look: `02-reach/02g-e/look_katana_45_90.png` (64 px/m).
- Take in play (02g-f, gauntlet seed 15, katana primary, bot, wheel controls; before `bf0d3acd9` | after the head
  `d6cd5ddd7`, tick-matched): `02-reach/katana_reach_32_aligned_before_after.mp4` (1080p60, 12.3 s) and the same swing
  at 64 px/m `02-reach/katana_reach_64_before_after.png`. Before, the crescent ends about 1.4 m short of the cop the
  blade hits; after, crescent and blade run to his shoulder. The faster return to guard (04h-b) is not cleanly seen
  in this take (chained swings hide it); it rests on the tick table.
- **A player now feels:** the katana cuts exactly as far as it looks, in every direction he swings it.

### Item 3. The reaction matrix (tool done; raised from 1.45 to 1.70 mean, reaction still the gap)
- Tool and sheets: `project/dev/fight_n33/matrix/**`, `tools/fight_n33/react_matrix.mjs`, 14 gauntlet weapons x 10
  enemy kinds at 64 px/m, hit / reaction / death each scored 0-3. Sheets for the owner:
  `gtai-masters/n33/fight/03-reaction/matrix_{before,after}_sheet_{1,2}.png`.
- Scores, 140 cells: base mean **1.45** (hit 1.32, reaction 1.11, death 1.96) -> after-03v **1.70** (hit **1.83**,
  reaction **1.26**, death **2.01**; `evidence/n33-fight/03-matrix/scores_after-03v.json`). 03x-a then lifted 11
  gun-on-human reaction cells from 1 to 2 (`03x-a.md`); robot cells under the jolt are not re-scored yet. Cells with a
  reaction under 2: **97 -> 86** of 140 with 03x-a.
- What changed, each in play:
  - **Gun hits push the body** (03b-d). On the base the gauntlet never installed the hit push: 43 of 43 first gun
    contacts moved 0 m. Now 33 of 43 push along the shot with a short stagger (pistol 0.20 m / 6 ticks, gloria
    0.32 m / 10, plasma rifle 0.27 m / 10, war machine about a quarter). Metal sprays, flesh bleeds.
  - **A shot cop keeps his drawing** (03e, 03g, 03n): the hit cells were a thinner, smaller-headed man; redrawn from
    the living cop and SWAT (Codex edits). Cap width in hit frames 0.70-0.74 -> 1.00-1.03 of standing; SWAT helmet
    29-31 -> 37-38 px (standing 39) at 64 px/m.
  - **A pistol hit stays on him** (03x-a): the knock now holds and eases out, weighted per gun. Peak drawn knock at
    32 px/m: pistol **9.7 px**, gloria **13.3**, machine pistol 6.6, gatling 7.6. Still
    `03-reaction/gun_knock_64.png`: before, the knock falls back 20 -> 11 px by +12 (he slides back toward the shooter
    as he aims again); after it holds 22.4 px through +12, so the step off the round stays.
  - **A hit flashes the figure, no longer blacks it out** (03i, 03q-b): near-black share of a struck robot at
    32 px/m 0.84 -> 0.28 (standing 0.25); the 7 px black ring round a struck human at 64 px/m was a shader bug, now
    at most 1.4 px (`03-reaction/ink_ring_64_before_after.png`).
  - **A robot flinches as itself** (03u, on by default from `751165e5c`; `--machine-jolt=off` is the before): before,
    thug, gunner and shield robot swapped to a back-turned drawing for 0.2 s per hit. Helmet moves 13.8 / 11.6 px at
    +2 ticks at 32 px/m (bar 6), upright by +15. Film `03-reaction/machine_jolt_off_on.mp4` (16.5 s, wave 8, the
    same 17 hits), still `machine_jolt_64_off_on.png`.
  - **A riot cop takes a round on his shield** (03j, 03m): white sparks off the slab (0/5 -> 5/5 frontal hits) and he
    leans back 6.6 / 9.3 / 5.8 px at +2 / +6 / +12. Film `03-reaction/riot_shield_hit_before_after.mp4` (15 s).
  - **A hand-cannon kill drops the man** (03k): before, the body slid away upright in its aim drawing (death 0 on all
    five humans); now all five lie down by +6 and slide 4.9 m along the shot. Mutate `kill_blowback.gd` 20/20. Film
    `03-reaction/hand_cannon_kill_before_after.mp4` (20 s).
  - **The matrix crop shows the travel** (03v-a): katana slides the riot cop 40 px, claw 43 px (were 2 and 5).
  - **A rocket victim is seen being thrown** (03y-a, `d6cd5ddd7`): the blast card used to cover the victim for about
    9 ticks. Now the core is small and the body is drawn over the smoke: victim at least 60 % visible on **400 of 400**
    measured frames at 64 px/m (was 283 of 400; worst 94.1 %). Burning machines carry amber fire over their own card.
    Matrix means rocket hit/reaction/death 1.00/0.90/2.40 -> **2.40/1.40/2.40**, flamethrower 1.90/1.80/1.90 ->
    2.60/1.80/1.90. Still `03-reaction/rocket_blast_64.png`. **In play it is only partly better**: the take
    (`03-reaction/rocket_32_before_after.mp4`, seed 1, granted rocket launcher, tick-matched, 1080p60, 12 s; strip
    `rocket_32_strip.png`) shows the small core and the dark crater, but the white spike ring and grey shards are as
    large as before and still hide most of a cluster of cops for about 6 frames; the thrown bodies show from about +9.
    Next: shrink the spike ring and shards too, or draw the bodies over them.
- **A player now feels:** what he shoots rocks back off the round and stays itself; a robot he shoots takes it like a
  machine (pale flash, tip, sparks), a riot cop hides behind sparks, a heavy kill drops the man; a rocket's core no
  longer blanks its victim on the matrix cell, though in play its spike ring still hides a crowd for about 6 frames.

### Item 4. Rivet's combat animations (measured; katana, claw and blades fixed; gun kick measured, take pending)
- Measured first (`evidence/n33-fight/04-moves/phases.md`): on the base the katana had **0** ticks of wind-up (blade
  fully out at the press, hit on tick 6, one pose held 23 ticks, jump to guard); every gun kicked 1.7-2.9 px at
  32 px/m; of 239 claw swings, **40** drew the claw inside a living enemy who got nothing (`pass_through.md`).
- **Katana wind-up and contact** (04b): anticipation 0 -> **5** ticks, drawn contact on the sim contact, longest held
  cell 23 -> 8. **Its crescent holds** (04e, 04e-c): frames of a readable arc per swing 4/1/4/3 -> **10/10/10/10**.
  Films `04-moves/katana_swing_32_before_after.mp4`, `katana_crescent_hold_before_after.mp4` (25 s).
- **Blades go back to guard** (04h-b): ticks held out after the last cut katana 19 -> **6**, baton 11 -> 6, plasma 21
  -> 6, chainsaw 20 -> 6 (bar 6). Mutate `rivet_windup.gd` 70 %, survivors pinned (`8e4ca33f6`, 10/10 sampled).
- **The claw answers what it touches** (04g, 04g-b..e; graze ON, `--claw-graze=off` is the before): a body the drawn
  pincer reaches beyond the hit reach flinches or sparks with no damage. Swings drawing the claw inside an untouched
  living enemy, 30 waves: **40 -> 8** (bar 12). Film `04-moves/claw_graze_off_on.mp4` (15 s).
- **Gun kick** (04c, 04c-d, 04c-e): every gun sent the same 2.7 degree tip, 0 px toward or away from the camera. Now
  the figure is thrown back along the barrel, weighted per gun, boots planted. Peaks at 32 px/m: pistol **8.2** px,
  shotgun 10.5, hand cannon **13.3 / 14.4** (bars 8 / 13), feet 0.35 px; it eases out by tick 9 (largest one-frame
  drop 9.1 -> 2.7 px, no pop back; `f74d210d5`; mutate `rivet_lean.gd` 83.3 %, one survivor equivalent). Take in play (04c-f, seed 1, a granted gun, wave 1 ticks 300-900,
  no cards, before `GTAI_TAKE_NO_SNAP=1` left | after right, centre crops on Rivet, 1080p60, 20 s):
  `04-moves/gun_kick_32_before_after.mp4`. My read of its frames: on a hand-cannon shot the after half shifts Rivet
  back a little; at play speed it reads as a slightly heavier shot, not a throw, and the pistol halves look the same.
  So the gun kick is measured and built, but **it does not yet read in play** (What does not).
- **A player now feels:** the katana is cocked, then cuts; enemies no longer walk into a sword left hanging in the
  air or a claw that does nothing.

### Item 5. The plasma sword (measured; stays off)
- Under `--plasma-wide` the drawn crescent now matches the hit arc +-101 deg in 8 of 8 facings, sits on the blade tip
  with the amber glow back (05b, 05c). Mutate `melee_smear_view.gd` 29 -> 57 %, `plasma_crescent.gd` 93 %.
- In play it is a thin amber arc gone in about 8 frames, while the flag-off swoosh reads as the heavier cut
  (`05-plasma/plasma_wide_off_on_32_05c.mp4`, 15 s, off | on, the same ticks). **It stays off** (call below).

### Item 6. Hygiene
- **A flagged take replays** (06b): the replay header records every sim flag (22, sorted, optional key under
  `gtai.replay/1`); a `--melee-sweep=off` take that diverged at tick 60 now replays identically. Mutate 12/12.
- Not done: the amber print patch, `blade_marks.gd` / `shot_draw.gd` / `rivet_swipe.gd` mutate (Next steps).

## What does not (yet)
- **The gun kick on Rivet does not read in play.** The probe bars are met (pistol 8.2 px, hand cannon 13.3 px at
  32 px/m), but in the 04c-f take the hand cannon only looks slightly heavier and the pistol looks unchanged. A body
  shift of a quarter of his height for 2 ticks is lost in the muzzle flash and his walk. Next: a drawn recoil on the
  arms and weapon (the gun rising, the arms folding) rather than a larger body push.
- **Reach by facing for the other blades** (02e table, drawn vs hit, within +-10 %): baton 2/8, plasma sword 3/8,
  claw 4/8, chainsaw 7/8. Each needs the katana's treatment (Codex edits of the strike cells).
- **Reaction axis of the matrix: 86 of 140 cells under 2.** Open causes, all read: the riot cop's block has one
  fixed 0.3 m slide for every weapon (03v-b, weight by weapon); the chainsaw bite sits at chest height and the grind
  restarts the reaction before it peaks (03y-b); the assault rifle never reaches the shove (its hit path is in
  `arena_projectiles.gd`, not a fight file: NEED director); robot cells not re-scored since the jolt.
- **The rocket in play**: its spike ring and shards still hide a cluster of victims for about 6 frames at 32 px/m
  (03y-c take); only the core was shrunk.
- The contractor and rocket trooper still pop back to aim after a gun hit (their card pose is the foes lane's; NEED
  foes posted with the lines).
- The katana crescent on a swing down the screen sits low round his feet (decided: it follows the blade's height).
- The hit flash at 64 px/m: a struck riot cop keeps his old hit cells (patrol cop and SWAT redrawn).
- Replays: arena readers of `--shard-pop` / `--enemy-brain` and the raw OS argument readers (`HitFeel`, cast flags)
  are not restored from a tape (NEED director, low).
- Open NEED fight from the foes lane, not served (code frozen): `project/features/combat/react/react_link.gd:95` lets a
  visible riot cop outside the full-rig pool skip the blocked reaction (a frontal plate hit with no feedback); a thin
  dark-red ring (~0.9 m) beside Rivet in a foes take and the gunner/rocket dashed red aim line (red is blood only:
  vermilion if it is a danger marker) are still to be traced to their drawing file.
- Mutate still owed: `rivet_swipe_view.gd` 40 %, `human_react.gd` 20 %, `blade_marks.gd` 5 %, `shot_draw.gd` after its
  split, `rivet_swipe.gd`, `ink_hit.gd`.

## What blocked or slowed me (minutes)
- Shared tree and the pre-commit hook: about 150. Builders edited paths the director was committing, stale
  `index.lock`, machine-load timing tests. From session 4 every builder had its own worktree and branch.
- The lane's two-Godot limit: builder calls starved for a slot, about 70.
- The take tools: the AVI 2 GB limit lost two robot takes (fixed with an `.ogv` path, 03u-c), a relative
  `--scratch` threw (fixed `efcf119ad`), no seed gave the bot an early pistol (fixed with `--gun=<id>`, 04c-c): about 90.
- Astra: asked permission once (4), refused a brief naming another worktree (4), works only in the lane tree, which
  put the lane tree on a side branch for an hour (10); one bounce from my own edit of its tracked brief (1).
- Disk: C: fell to 9 GB free; merged builder worktrees removed (10).
- `mem-budget: waiting`: none seen by me or my builders (0 FRICTION lines).

## Gates
- **FINAL `775504c6d`** (code head `e8797fd01`: 03y-a, 04c-d/e/f merged): `gate: PASS`,
  `build/gate/775504c6dd90/gate.json`. Lint 19/19, unit 4832 passed / 0 failed, 68 scenarios, parity bit for bit
  (planted fault caught at 629), look goldens 11/11 (worst 2.06), block goldens 5/5, release-compile 1045/0.
- `6bd05fd65`: `gate: PASS`, `build/gate/6bd05fd655ce/gate.json`. Unit 4789 / 0 failed, 68 scenarios, parity bit for
  bit (planted fault caught at 629), look goldens 11/11, release-compile 1041/0.
- `6c6399464`: PASS (`build/gate/6c63994641ef/gate.json`). `9421f0ec5`: FAIL on one dev probe in `load_all` (fixed
  in 06b). `7234bea71`, `e0e08dd4a`: PASS.

## Calls for the owner
1. **The pick-card hold:** by death (36-150 ticks, mean 1.16 s; what ships) against a fixed 1.6 s (`--pick-hold=96`).
   Clips: `01-last-kill/wave_end_*_before_after.mp4`.
2. **The plasma sword's wide sweep** (`--plasma-wide`, off): the drawn arc now matches its hit arc in 8/8 facings, but
   the flag-off swoosh reads as the bigger cut. Clip `05-plasma/plasma_wide_off_on_32_05c.mp4`. On is one flag.
3. **The claw that touches beyond its reach:** I ship a no-damage graze (on). The alternative is one value: the
   claw's hit reach 1.4 -> about 1.85 m, which raises claw DPS by more than 15 %, so it is yours.
   Clip `04-moves/claw_graze_off_on.mp4`.
4. **The plasma sword through a riot shield:** it kills on the first frontal hit (table rule "through") where the katana
   is blocked. I keep it; the alternative is one value.
- No weapon's reach or DPS moved more than 15 % (the katana's hit reach is unchanged; its drawing moved to it).

## Merge notes
- `project/boot/launch_args.gd` KNOWN_FLAGS and `docs/decisions.md`: append-only lines from both lanes; keep both.
- `tools/debt/baseline.json`: `node tools/debt/merge_baseline.mjs`, then `--update`.
- Digests moved on purpose, each with a dated decisions line: `test_prologue_pump_tell.gd` 5742 -> 5744 and the
  prologue pilot digests (03d gun shove); `human_react` scenario POSE_DIGEST (03j, then 03x-a gun flinch,
  `f91d54b18`). Quest 1's script, the city sim and its parity digest did not move.
- Root `JOURNAL.md` / `REPORT.md`: keep the lane's own on an add/add conflict.
- Defaults that changed: `--claw-graze` on, `--machine-jolt` on, `--hit-shove` on, pick hold by death. Each has an
  `=off` (or `--pick-hold=0`) for the before.

## Next steps
1. The baton, plasma sword and claw reach by facing, the katana way (Codex edits of the strike cells, one row per
   job; measure 8 facings with `tools/melee/blade_volume.mjs`).
2. 03v-b riot block by weapon weight; 03y-b chainsaw bite; re-score the robot cells under the jolt.
3. The assault rifle shove (NEED director, `arena_projectiles.gd`).
4. Mutate hygiene (list above) and the amber print patch decision.
5. The foes lane's NEED fight lines (riot block on the non-rig path, the red rings and aim line).
6. Rivet's armed walk and run (item 4's last part; the arms and weapon over his cells).

## Builder ledger
- Claude sub-agents: 68 logged call lines (JOURNAL grep, incl. re-logs), about 64 distinct calls, about 1490 minutes; 59 accepted (many partial), 4 bounced, 1 abandoned.
- Astra (GPT-6.2): 32 logged call lines, 33 calls with 03y-a, about 1020 minutes; 27 accepted, 3 bounced, 1 abandoned.
- Images: 28 of 120.
- Best value: short single-point calls (6-35 min), the read-only cause calls (opus, no Godot, 4-6 min), and Astra on
  self-contained packages (folds, matrix captures, a tool with tests).
- What I would brief differently: name every test that pins an old default before a flip; say "camera-centred crop,
  no pick cards, 1920x1080" in every take brief; never name another worktree in an Astra brief; never edit a tracked
  brief while its builder checks a clean tree; give mutate its own call with a test subset.
- Per-call lines: `JOURNAL.md` (`BUILDER` / `ASTRA`).
