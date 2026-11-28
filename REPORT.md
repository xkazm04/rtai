# RTAI n33, lane fight: running report (draft 13, 2026-11-28 07:10, session 16)

## Since draft 12 (session 16)
- **The katana's drawn reach now matches its hit reach in all 8 facings** (02g-e, `89997ebc1`; merge into the head
  in progress). Drawn reach in m, facings 0..315: 2.68/2.71/2.44/2.73/2.73/2.73/2.73/2.64 (target 2.70 +-10 %; before
  this run 2/8, after 02g-c 6/8). At 45 the blade cell is 34 px longer. At 90 the crescent now follows the live lunge
  tip instead of a short arc held from the first cut tick. 90 sits at the edge of the bar (2.44 against 2.43).
  Still at 64 px/m: `n33f-04e-before/evidence/n33-fight/02-reach/02g-e/look_katana_45_90.png`. At 45 it shows one long
  curved katana, and the crescent ends on its tip.
  For a player: the katana now cuts exactly as far as it looks in every direction he swings it.
- **A robot you hit now flinches as itself** (03u-c; on by default from this session; `--machine-jolt=off` is the
  before). Before, the thug, gunner and shield robot swapped to a different drawing for 0.2 s on every hit. That
  drawing faced backwards with an arm raised, and the shield's foot jumped 17 px. Now the robot keeps its own drawing,
  flashes, and tips away along the blow, by weapon class (light, heavy, blast). The helmet moves 13.8 / 11.6 px at
  +2 ticks at 32 px/m (bar 6) and is upright by +15.
  Film: `gtai-masters/n33/fight/03-reaction/machine_jolt_off_on.mp4` (16.5 s, wave 8, the same 17 machine-pistol
  hits off | on). Still: `machine_jolt_64_off_on.png`.
  For a player: shooting a robot now looks like the robot took the round, not like the sprite blinked.
- **Folded into the head** (`00a855fcc`): blades back to guard (04h-b), the katana art (02g), and the per-gun kick (04c).
  `--changed` 4805/0, load_all 0 failed, lint 19/19. One scenario digest moved on purpose: `human_react`, moved by
  03x-a's gun flinch (traced by A/B on its table). It is being re-pinned with a decisions line.
- **The gun kick does not read at 32 px/m yet** (04c-c, a granted-gun take; `gun_kick_32_before_after.mp4`, 24 s). The
  before and after halves look the same. At 64 px/m the hand cannon's lean back is there and settles in about 3
  frames. Cause: peaks of 5.6 px (pistol) and 7.9 px (hand cannon), held at full for only 1-2 ticks. 04c-d (running)
  makes the push 1.5-1.7x larger and holds it 3-5 ticks. Bars: pistol >= 8 px, hand cannon >= 13 px.

## Since draft 11 (session 15)
- **A pistol hit now stays on the cop** (03x-a, `17a0fa02f`, on `n33-fight-03x`, folds into the head in session 16).
  Before, every light gun played one identical flinch, and the cop was back aiming 12 ticks after the hit while his
  body drifted back toward the shooter. Now the drawn knock rides over to the moving body and never reverses, and it
  is weighted per gun. Peak drawn knock at 32 px/m: machine pistol 6.6 px, gatling 7.6, pistol **9.7** (bar 8),
  gloria **13.3** (bar 11). Patrol cop and SWAT reactions score 2 under every light gun (all 16 before cells scored 1).
  Still: `gtai-masters/n33/fight/03-reaction/gun_knock_64.png`. Before, the cop is back aiming at +12. After, he holds
  the clutch at 22 px through +12 and aims at +24.
  For a player: a cop you shoot visibly takes the round and staggers off it instead of snapping straight back to aim.
  The contractor and the rocket trooper still pop back (a foes card-pose line, posted as NEED foes).
- **Blades no longer hang out after the cut** (04h-b, `71be37d0c`, branch `n33-fight-04h-b`). The drawn weapon now
  returns to guard 6 ticks after the last cut, where it used to hold until the clip ended. Ticks held out after the
  last cut: katana 19 -> 6, baton 11 -> 6, plasma sword 21 -> 6, chainsaw (early release) 20 -> 6. The follow-through
  is kept. This is view only.
  For a player: enemies no longer walk into a sword that is still drawn out and does nothing.
- **The matrix crop no longer hides the travel** (03v-a, merged). Re-scored 50 melee cells: the katana slides the
  riot cop 40 px and the claw 43 px at 64 px/m (before 2 and 5), and the claw kills keep body, shield and pool in view.
  23 of 50 cells changed.
- **The gun kick take failed as evidence** (04c-b): no seed hands the bot a pistol early. 04c-c grants the gun in
  the take.
- **The katana's drawn reach now matches its hit reach in 6 of 8 facings, up from 2 of 8** (02g-c, `d45b6fae6`, branch
  `n33-fight-02g`). The redrawn blade cells were finally imported. Drawn reach in m, facings 0..315: before
  3.17/2.19/2.44/2.98/3.41/2.99/2.73/1.86, after 2.68/2.19/2.20/2.73/2.73/2.73/2.73/2.64 (target 2.70 +-10 %).
  The lunge at 0 and 180 no longer draws a sword 0.5-0.7 m longer than it cuts, and at 315 the sword no longer
  falls short. Still out: 45 (2.19) needs that blade 34 px longer. 90 (2.20) is the crescent, not the blade: the
  blade still reaches 2.44, but the held crescent is short there (`02-reach/02g-d-cause.md`). Look and take still owed.


## Since draft 10 (sessions 13-14)
- **The claw no longer passes through bodies unanswered: the graze is ON by default** (`8d920b01e`). A body the drawn
  pincer reaches beyond the hit reach (band 2.25 m) flinches or sparks, with no damage and no push. Over 30 waves the
  swings that drew the claw inside a living enemy who got nothing fell **39 -> 8** (bar 12). Swings with no answer
  under the reaction rule: **14** (bar 25). Film: `gtai-masters/n33/fight/04-moves/claw_graze_off_on.mp4` (15 s,
  1080p60). For a player: when the claw visibly touches a cop, the cop twists away; before, he walked on into it.
  Old tapes still replay with the graze off. 68/68 scenarios pass and no digest moved. `--claw-graze=off` is the off
  switch.
- **The black blob round a struck human at 64 px/m is gone** (`840ffc36b`). It was a bug: the outline's 1 px tap
  reached 7 px at 64 px/m. It is now at most 1.4 px median, and 32 px/m frames are identical
  (`gtai-masters/n33/fight/03-reaction/ink_ring_64_before_after.png`).
- **Reaction matrix after-03n:** mean **1.45 -> 1.70** over 140 cells. Hit 1.32 -> 1.87, reaction 1.11 -> 1.16,
  death 1.96 -> 2.07 (`gtai-masters/n33/fight/03-reaction/matrix_{before,after}_sheet_{1,2}.png`). The reaction axis is
  the gap. Its causes are now all read, and each has a fix briefed:
  - **Light guns on humans (20 cells):** every gun plays one identical flinch. The drawn knock comes back while the
    body still drifts, so the cop moves back toward the shooter just as he snaps to aim (`03-matrix/03x-cause.md`).
    Fix 03x-a: a one-way knock with an eased return, weighted per gun (machine pistol 0.7 to gloria 1.4).
  - **Robots:** they pop to another drawing on a hit. 03u-a/b keep the drawing and jolt it (behind `--machine-jolt`).
    The blow-class thresholds were in the wrong units, so every hit read light; that is fixed and pinned, mutate
    84.6 %. Two takes in play were lost to the AVI 2 GB limit. Next: an `.ogv` movie.
  - **Rocket:** the blast card covers the victim for 9 ticks.
  - **Chainsaw:** the bite star sits at chest height, and the grind restarts the reaction before it peaks.
  - **Flamethrower:** flames draw under robot cards.
  - **The matrix itself:** its kill strip ends before the saw split and the char crumble (`03-matrix/03y-cause.md`).
- **The katana crescent holds at blade height** (merged `fb42de350`). On a swing down the screen it stays low because
  the blade is low there (decided: no change). **Plasma glow back, crescent on the grip** (merged `29c8925b1`).
  `--plasma-wide` stays off.

Lane `fight`, branch `n33-fight`, worktree `gtai-wt/n23-street`, base `int-n32` = `e4927ff3c`.
Themes: Rivet's combat animations and how every enemy kind takes every weapon. This is the first running report.
Most of the work so far exists as builder output in worktrees and is not yet committed to `n33-fight`. The state of
each item is given honestly below.

## What works (item, evidence, number)

1. **The last kill of a wave is seen (item 1, done: `1b3614b3a`, `4b946352e`, `517d1f6d5`, `88dfd8b2a`).** On the
   base the pick cards open and freeze the world **1 tick** after the wave's last death: **0 of 30** last deaths fully
   visible (seeds 1-10, 3 waves each, `evidence/n33-fight/01-last-kill/before.md`). Now the cards wait while the last
   death still plays. The gauntlet watches the live gib pieces and the dying bodies' progress on the sim clock. When
   everything has settled it adds 10 ticks of grace, with at least 36 ticks and at most 150. The world keeps running
   while it waits. Result on the 40-seed probe: **118 of 118** last deaths fully visible, mean hold **69.5 ticks**
   (1.16 s), max 132 (`evidence/n33-fight/01-last-kill/after-01f.md`). In the real take (seed 1, wave 2, five
   Tonnage stomp deaths) the hold went from 37 to 73 ticks: the last pieces settle at 63. Mutate of
   `last_kill_hold.gd`: **18/19 = 94.7 %**. `--pick-hold=0` gives the base, `--pick-hold=N` a fixed hold.
   Films (gauntlet `--pick-view`, wheel controls, bot, 32 px/m, 1080p60, before | after):
   `gtai-masters/n33/fight/01-last-kill/wave_end_blade_seed15_before_after.mp4` (katana split, 16.3 s),
   `wave_end_tonnage_seed1_before_after.mp4` (15.5 s), still `wave_end_blade_seed15_mid_death_64ppm.png`.
   What a player now feels: the wave's last blow lands on screen. He sees the split halves slide and the stomp's
   pieces come down, and only then do the cards rise.
2. **Gun hits move the body (item 3, merged `7f5b59a1a`; play film pending).** The cause on the base: the gauntlet never installed
   the hit push, so `knockback_mps` moved nothing. **43 of 43** first gun contacts in the reaction matrix moved
   0 m with 0 stagger (`evidence/n33-fight/03-matrix/03b-cause.md`). After the change (`after-03c/comparison.md`),
   33 of those 43 push the body along the shot (cosine >= 0.99999) and hold a short stagger:
   - pistol 0.20 m / 6 ticks on a patrol cop
   - gloria 0.32 m / 10 ticks
   - plasma rifle 0.27 m / 10 ticks
   - war machine about a quarter of that

   Humans bleed, machines spray metal, 35 and 35 contacts. Off with `--hit-shove=off`. Being committed now (03d), and
   that shove moves the prologue yard fight 2 ticks (pump shot 5744, 5742 with `--hit-shove=off`): pilot digests re-pinned once with a decisions line; quest 1 and city parity unchanged. Robots heavier, turrets bolted (no push).
   What a player will feel: a cop he shoots rocks back a step instead of standing through the round.
3. **The reaction matrix tool and the scored base (item 3, `1b4d11657`).** `project/dev/fight_n33/matrix/**` +
   `tools/fight_n33/**` capture every gauntlet weapon x enemy kind at 64 px/m: hit frame, reaction, death. The base
   sheet `evidence/n33-fight/03-matrix/before/` is now scored 0-3 per cell (140 cells, 125 complete, 15 deaths not
   judgeable because the crop loses the body; `scores_before.json`, `scores_before_notes.md`; a scorer by my
   rubric, checked by me on cells). Means: hit **1.32**, reaction **1.11**, death **1.96**. Best weapon: claw 6.2/9;
   worst: hand cannon 3.6, assault rifle 3.7; worst kinds: the five robots, 3.9-4.1. What is wrong, in the order I
   fix it: (a) every robot becomes a black-and-white posterised silhouette on the hit frame, and under the
   flamethrower it stays like that for the whole hit; (b) the hand cannon's killing shot leaves a human standing in
   his aim drawing and slides him away upright, while the wounding shot knocks him flat; (c) gun hits on humans
   draw a black halo and blood on the ground, no mark on the body; (d) the riot cop never moves under bullets.

4. **A shot cop keeps his drawing (item 3, `a820ef7b5`, `a581edc6a`, `412b6f7d9`).** On the base the patrol cop
   changed drawing on every hit. In the hit frames he shrank to about 0.75 of his height, and the hit cells were a
   thin, small-headed cop next to the chunky living one. 03e fixed the size: the hit sprite had inherited the
   head's rotation. 03g redrew the patrol cop's shoulder-clutch, gut-fold and death-recoil sheets in the living
   cop's style with Codex edits, one facing per job. At 64 px/m the cap width in hit frames went from
   0.70-0.74 to 1.00-1.03 of the stand frame, shoulders 1.02-1.08, the feet within 1 px, and the ink 0.91 px against
   0.93 standing (`evidence/n33-fight/03-matrix/after-03g/notes.md`, `pistol_64.png`, `gut_64.png`,
   `gauntlet_32.png`). No sim field moved. What a player now feels: the cop he shoots stays the same man.
   He clutches his shoulder or folds over and comes back up, instead of flickering into another drawing.

5. **A hit flashes the figure, it no longer blacks it out (item 3, 03i, merged into `n33-fight` this session).**
   The cause, from the code (`evidence/n33-fight/03-matrix/03i-cause.md`): the hit tint went through the shared print
   pass, which snaps any colour darker than about 0.55 luma to solid ink, so a struck robot became a black-and-white
   cut-out for about 5 ticks (the whole flame under the flamethrower), and the ink ring around a struck human was
   sized in screen pixels, so at 32 px/m it swallowed the cop. Now the card's own drawing is lifted toward cream
   (`InkHit.flash_material`) and below 48 px/m there is no black ring. Near-black share of the struck figure at
   32 px/m, ticks 0 to +2: patrol cop 0.84 -> 0.29, riot cop 0.46 -> 0.28-0.32, robot thug 0.84 -> 0.27-0.28
   (standing is about 0.25; bar 1.3x standing, met). At 64 px/m the thug 0.72 -> 0.28. No digest moved.
   Look: `evidence/n33-fight/03-matrix/03i/look_03i.png`. What a player now feels: the robot he shoots blinks pale
   with its armour still drawn, instead of turning into a black hole for four frames. Play film: next (03i-b).

6. **Rivet's moves are measured (item 4, `e56663ac1`, `502e6d198`, `60f105063`).** One press per move at 32 px/m
   (`evidence/n33-fight/04-moves/phases.md`): the katana has **0** ticks of wind-up (the blade is fully out at the
   press) while its hit lands on tick 6, then holds one pose for 23 ticks and jumps to guard; the plasma sword and
   chainsaw hold a single strike drawing (the tip moves 1 px during the follow-through); every gun kicks only
   1.7-2.9 px at 32 px/m and its flash is gone 6 ticks before the kick settles. The claw is the one move with
   wind-up, contact and follow-through. Pass-through (`pass_through.md`, 30 gauntlet waves): of 239 claw swings,
   58 had no hit or block within 3 ticks, and 40 overlapped an enemy that nothing happened to; the deepest overlaps
   are all in the recovery pose (the lowered claw stays out for 19 ticks). Strips: `strip_katana.png`,
   `strip_claw.png`, `strip_pistol.png`. These are the bars item 4 now moves (04b: the katana wind-up).

7. **A hand-cannon kill drops the man (item 3, 03k, `ee73e5f10`).** On the base the killing shot slid the body
   away upright in its aim drawing (death score 0 on all five humans), while the wounding shot knocked him flat. The
   renderer carried the victim's last aim frame through the whole throw (`evidence/n33-fight/03-matrix/03k-cause.md`).
   Now the thrown body swaps to the victim's own fall sheet within 6 ticks: all five human kinds lie down by kill
   +6 and slide 4.9 m along the shot (cosine 0.9997), settled at 102 ticks (`03k/look.md`, cells `03k/*.png`).
   Mutate `kill_blowback.gd` 20/20; reaction and replay digests unchanged. Film (gauntlet, seed 29 wave 3, bot,
   64 px/m, before | after, 20.0 s): `gtai-masters/n33/fight/03-reaction/hand_cannon_kill_before_after.mp4`. What a
   player now feels: the riot cops he kills with the hand cannon go down along the shot instead of standing
   bloodied where they died.

8. **The katana cut winds up and lands on the hit (item 4, 04b, on branch `n33-fight-04b`, not merged yet).** On
   the base the blade was fully out at the press, the hit came 6 ticks later, and one pose then froze for 23 ticks
   before a jump to guard. Now, from existing cells: wind-up 0-4 (blade cocked over the shoulder), the cut 5-7 with
   the crescent on the tip at the hit, follow-through, re-chamber, guard from 23. Anticipation **0 -> 5** ticks, drawn
   contact **0 -> 5** (sim contact 6), longest held cell **23 -> 8**; the other 13 moves unchanged; the sim is not
   touched. Strip `n33f-04b/evidence/n33-fight/04-moves/04b/strip_katana_after.png`; mutate `rivet_thrust.gd`
   75 %. The crescent that rides the cut (04e, `eb3dc7c7d`) now trails on the side the sim cuts in 4 of 4 facings
   (was 2 of 4), 11 frames in an empty street (was 3-4), mutate `rivet_swipe_tip.gd` **18/20 = 90 %**. Play take
   (gauntlet, seed 15, wave 1, bot, katana, before | after, 25 s):
   `gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4`. What a player now sees: a katana cut leaves
   one thick tapered crescent on the side the blade moves toward, where it left an even thin hoop round his feet.
   It still lives only about 2 frames in the fight and sits low (04e-c, cause being read). Merged into `n33-fight`
   this session (Astra 04g step 0). Not yet: the jump from the raised blade to the guard, the left facing's settle
   cell (art).

9. **A riot cop takes a shot on his shield (item 3, 03m `e5d06480b`, 03j `b2b38bf12` `027cdb0bd`).** Our own 03d shove
   had sent every gun contact to the body, so the white sparks off the slab were gone, and a riot cop drawn as a far
   card skipped the block entirely (the foes lane's NEED). Now a frontal round on the shield throws a white spark fan
   off the slab (visible card observer 0/5 -> 5/5 frontal hits, full rigs restored), and he leans back behind the
   shield by **6.6 / 9.3 / 5.8 px** at +2 / +6 / +12 ticks at 32 px/m (was 0), upright by +24; white 26, red 0. The
   `human_react` scenario digest moved once (decisions line `03j`). Film (gauntlet, seed 9, before | after, 15 s):
   `gtai-masters/n33/fight/03-reaction/riot_shield_hit_before_after.mp4`. What a player now feels: shooting a riot
   cop's shield rocks him back behind it with sparks, where before the round vanished into him.
10. **The SWAT stays the same man when shot (item 3, 03n `03fa73c87`).** His hit cells were a thin small-helmeted
   figure holding a rifle he never carries. Redrawn from the living SWAT (5 Codex edits): helmet width in hit frames
   29-31 -> 37-38 px (standing 39) at 64 px/m, the planted boot moves 1 px on contact (was 14). Cells
   `evidence/n33-fight/03-matrix/03n/pistol_swat_{64,32}.png`. His pistol death sheet still draws a different,
   bare-headed man (cause `03o-cause.md`); a redraw passed on file (03p, 6 images) and is imported next.
12. **A flagged take replays (item 6, 06b `63b6e28fc` `088dcc67f` `3c6a4a17d` `e7871f867` `6c6399464`).** On the
   base a take made with `--melee-sweep=off` replayed with the sweep on and diverged at tick 60 (exit 1). The replay
   header now records every sim flag (22, sorted, optional key under `gtai.replay/1`) and playback re-applies them,
   the recorded set winning over the command line; old tapes replay as before. A 600-tick gauntlet take recorded
   with the flag now replays identically without it (exit 0, 10 checkpoints, final hash); city and quest tapes
   unchanged. Mutate of the replay code **12/12**. `evidence/n33-fight/06-hygiene/06b.md`.
13. **Rivet's guns kick (item 4, 04c, on branch `n33-fight-04c`, not merged).** In the gauntlet every gun sent the
   same recoil and the only drawn kick was a 2.7 degree tip: 1.5-2.9 px at 32 px/m on the sides, **0** toward or away
   from the camera (`04c-cause.md`). Now a round throws the drawn figure back along the barrel, weighted per gun,
   boots planted: pistol 2.8 -> **5.6** px (side), 0 -> **4.2** (away); hand cannon 2.6 -> **7.9** / 0 -> **7.5**;
   rocket 1.9 -> **7.1** / 0 -> **8.2**; the gatling a 2.6 px shudder per round; upright again by +9 ticks. Mutate
   `rivet_lean.gd` 86.7 % (both survivors equivalent). Toward the camera the probe still reads 0.5-2.5 px (it tracks
   the painted flash at boot height); the chest moves 5-9 px by code, to be measured. The play take is next (04c-b).

14. **The reaction matrix after (item 3, `c264bc9ff` capture, `7bc7594ee` scores).** The same 140 cells (14 weapons x
   10 kinds at 64 px/m), scored by eye with the same rubric as the base: mean **1.45 -> 1.70** (hit **1.32 -> 1.87**,
   reaction **1.11 -> 1.16**, death **1.96 -> 2.07**); cells with any score under 2: **128 -> 115** (hit 109 -> 36,
   death 15 -> 8). Fixed: the hand cannon now kills humans (death 0 -> 2 on all five), katana and plasma sword split
   humans inside the frame, robots flash pale instead of a black smudge, the flamethrower shoves three robot kinds.
   Sheets for the owner: `gtai-masters/n33/fight/03-reaction/matrix_{before,after}_sheet_{1,2}.png`; notes
   `evidence/n33-fight/03-matrix/scores_after-03n_notes.md`. The gain is on the hit frame; the reaction is the gap (below).
15. **The katana crescent holds (item 4, 04e-c, branch `n33-fight-04e-c`, not merged).** The cut's longest arc is kept
   through the linger and lifted to the blade's height: frames of arc >= 60 px per swing (probe, 32 px/m, facings
   0/90/180/270) **4/1/4/3 -> 10/10/10/10**; in the gauntlet take about 3 -> 11 frames a swing. Film:
   `gtai-masters/n33/fight/04-moves/katana_crescent_hold_before_after.mp4` (25 s, seed 15 wave 1, before | after).
   What a player now feels: the katana's cut stays on screen as one long white arc for about a fifth of a second
   after the hit, and a sideways cut sits at the blade, where before it flicked for 3 frames round his feet.

## What does not (yet)

- **The owner's own complaint is still measurable (item 4).** 40 of 239 claw swings (16.7 %, 30 gauntlet waves) drew
  the claw inside a living enemy who got nothing. 04g (`e7bdb3e31`, `08907c4d4`) made the drawing follow the sim: the
  claw retracts after its last cut (guard by r12, where it held the reach pose to r23: `04-moves/04g/strip_64.png`)
  and its crescent sweeps the side the sim cuts. That cut the overlap ticks **190 -> 112** but not the swings:
  **40 -> 39** (bar 12), because most are cut ticks where the painted pincer (about 2 m) reaches a body beyond the hit
  reach (1.4 m + body). 04g-b (`423bd0bcd`, behind `--claw-graze`, off) makes a body the drawn claw brushes flinch
  (humans) or spark (metal) with no damage and no sim push: untouched swings **39 -> 18**, no event within 3 ticks
  **55 -> 39**, 29 grazes, damage hits unchanged (`04-moves/04g-b.md`). Bars 12 / 25 still missed; the cause of the
  18 left is being read (04g-c). Film of 04g: `gtai-masters/n33/fight/04-moves/claw_pass_through_before_after.mp4`.
- ~~The other blades hold the drawn weapon after the cut~~: fixed by 04h-b (held 19/11/21/20 -> 6 ticks, merged).
  Its take in play is still owed.
- **Reactions in the matrix are still weak (item 3): 109 of 140 cells score under 2 on the reaction.** Causes read
  this session: (a) robots (thug, gunner, shield) pop to a different drawing for 0.2 s on every hit (a back view, a
  thinner robot; the shield's foot jumps 17 px at 64 px/m) and never flinch, because the shove moves a hidden rig
  (`03-matrix/03u-cause.md`); the fix is in build (03u-a: the robot keeps its own drawing and leans back along the
  blow, behind `--machine-jolt` until its take). (b) The riot cop's block has no drawing and a fixed 0.3 m slide for
  every weapon, and since 03h the matrix crop re-centres melee cells on the victim, hiding his travel and the claw
  kills' blood pool (`03-matrix/03v-cause.md`): the claw's death 3 -> 2 on four humans is that crop, not a game
  change. (c) Light guns on humans: a black ink ring for 2 frames at 64 px/m (03q-b, in build) and a pose that pops
  back. (d) Same-weapon inconsistencies: the assault rifle draws no electric bolts on the war machine where the other
  guns do; the plasma sword kills through the riot shield with no block (a table rule); rocket, chainsaw and
  flamethrower kills are unchanged.
- **The katana crescent on a swing down the screen still sits low** round his feet (04e-c take, swing B), though it
  now reads as a cut, not a hoop.
- **The plasma sword under `--plasma-wide` stays off (item 5).** 05b drew the fan as a crescent over -102..+102 deg in
  all 8 facings (hit arc +-101); 05c gave the blade its amber glow back (`39c550a74`) and put the crescent on the
  blade tip (`a271a7838`: it had been drawn about Rivet's feet at 1.35 blade lengths, a separate floor ring), with
  pins (`melee_smear_view.gd` mutate 29 -> **57 %**, the split-out `plasma_crescent.gd` 93 %). In play at 32 px/m
  (`gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32_05c.mp4`, 15 s, seed 1, off | on at the same ticks) the
  flag-on cut is now one amber arc leaving the glowing blade, but thin and gone in about 8 frames, while the flag-off
  cream swoosh is a big half-ring that reads as the heavier swing (`n33f-03i/evidence/n33-fight/05-plasma/05c/take_k5.png`).
  So it stays off. On branch `n33-fight-05c`, not merged yet.
- **Replay limits** (06b): arena readers of `--shard-pop` / `--enemy-brain` and every reader of the raw OS arguments
  (`HitFeel --feel/--wound-hold`, cast flags) are not restored from a tape (NEED director, low).
- **Reach by facing (item 2): the katana is fixed (8/8, see draft 13); the baton (2/8), plasma sword (3/8) and claw
  (4/8) are not.** The history follows. Since 02c (merged) the swoosh is now a thin crescent that leaves
  the drawn blade tip and curves back along the cut (02e, `0623c39af`; area 2-40 % of the old band, at most 0.14 m
  past the tip): the paper flag and the fan are gone in all five facings I looked at
  (`n33f-02c/evidence/n33-fight/02-reach/look_02e_katana.png`). That moved the reach question onto the ART: the
  katana's drawn blade is 3.2-3.4 m at facings 0 and 180 (thrust cells) and 1.9-2.4 m at 45, 90 and 315, against
  one hit reach. Katana 2/8 within +-10 %, baton 2/8, plasma 3/8, chainsaw 7/8, claw 4/8. The fix is a Codex edit
  of the katana strike cells, blade length only: drawn and packed (02g-a/b, 2 images), the import and its 8-facing
  measure (02g-c) are queued for session 16.
- **The hit flash at 64 px/m.** 03i fixed 32 px/m and the robots; at 64 px/m a struck cop still wears a thick dark
  ring on the hit tick and the next. The patrol cop's and SWAT's hit cells are redrawn (03g, 03n); the riot cop keeps his.
- **The assault rifle has no push, and the light-gun shove barely reads in play.** The rifle's hit path in
  `arena_projectiles.gd` (not a fight file) never reaches the shove: NEED director (JOURNAL 19:01). The play take
  of the light guns, shove off beside on (`gtai-masters/n33/fight/03-reaction/light_guns_shove_off_on.mp4`, 16.6 s,
  seed 38, machine pistol), shows the riot cop's step along the shot, but side by side at 32 px/m it is hard to
  see. I cannot honestly say a player feels it yet: the next step is a drawn-step bar (about 6 px at 32 px/m).
- Mutate scores still to raise:
  `rivet_swipe_view.gd` 40 % (on 02c), `human_react.gd` 20 %, `ink_hit.gd` not yet mutated, `fight_shove.gd` 3/4 scored.

## What blocked or slowed me (minutes)
- Shared tree and the pre-commit hook: about 150 min. Builders edited paths while the director committed them, a
  stale index.lock was left behind, and `tools/merge/morning_run*.test.mjs` timing tests fail under machine load
  (they pass alone). From session 4 each builder works in its own worktree and branch.
- One-slot lane Godot lock: two builder calls starved, about 70 min.
- Astra asked permission and stopped: 4 min. Astra refused a brief that named its own worktree (its wrapper allows only this tree): 4 min; Astra now works in this tree with path commits.
- Disk: C: fell to 9 GB free (shared machine); merged builder worktrees removed, about 10 min.

## Gates
- `6bd05fd65` (claw graze on, 03q-b ink ring, 04e-c + 05c merges): `gate: PASS`, `build/gate/6bd05fd655ce/gate.json`.
  Unit 4789 passed / 0 failed, 68 scenarios, parity bit for bit (planted fault caught at 629), look goldens 11/11,
  release-compile 1041/0.
- `6c6399464` (06b replay flags, 05b plasma, 03n-b SWAT, the load_all fix): `gate: PASS`,
  `build/gate/6c63994641ef/gate.json`. Lint 19/19, unit 4734 passed / 0 failed, 68 scenarios, parity bit for bit
  (planted fault caught at 629), look goldens 11/11, release-compile 1038/0.
- `9421f0ec5` (03i flash, 03k cannon kill, 03m card block, 03j shield): `gate: FAIL`, `build/gate/9421f0ec5d99/gate.json`.
  Unit 4725 passed / 0 failed, but `load_all` failed one dev probe: `dev/fight_n33/flash/flash_take.gd:61` names
  `HIT_FRAMING`, which the 03i/03h merge left in `MatrixCrop`. Release-compile 1037/0 (a release export is unaffected),
  68 scenarios pass (city_chase, corpse_horde, rig_stress budgets CONTENDED with 7 other runs), parity bit for bit
  (planted fault caught at 629), look goldens 11/11. The one-line fix is queued first in 06b; the gate re-runs at 00:40.
- `7234bea71` (items 1, 3 shove + size, 03g cop hit art): `gate: PASS`, `build/gate/7234bea71346/gate.json`.
  Lint 19/19, unit 4712 passed / 0 failed, 68 scenarios (rig_stress p50 1.044 ms CONTENDED with 7 other runs),
  parity bit for bit with the planted fault caught at 629, look goldens 11/11, release-compile 1035/0.
- `e0e08dd4a` (item 1 fixed hold, item 3 shove and hit size): `gate: PASS`, `build/gate/e0e08dd4ac78/gate.json`.
  Lint 19/19, unit 4711 passed / 0 failed, 68 scenarios (rig_stress p50 marked CONTENDED with 9 other runs on the
  machine), parity bit for bit with the planted fault caught, release-compile 1035/0.

## Calls for the owner
- The pick-card hold length: by death (36-150 ticks, usually about 1.1 s), against a fixed 1.6 s. A clip follows with
  the films.
- The plasma sword's wide sweep (`--plasma-wide`): I keep it off. Under the flag the hit arc is +-101 deg and the
  drawn crescent matches it in 8 of 8 facings, but the flag-off swoosh reads as the bigger cut. Clip:
  `gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32_05c.mp4` (15 s, off | on, the same ticks).
- The claw that passes through a body beyond its reach: I chose a no-damage graze (04g-b; ON by default since 04g-e). The
  alternative is one value: raise the claw's hit reach from 1.4 m to the drawn ~1.85 m. That raises claw DPS, so the
  call is yours if it moves more than 15 %.
- The plasma sword kills a riot cop through his shield on the first frontal hit (`melee_weapons.json` "through"),
  while the katana is blocked. I keep the mechanic and will draw a burn-through on the shield; the alternative is one
  value (its first frontal hit a block). A still pair follows with that change.

## Merge notes
- `project/boot/launch_args.gd` KNOWN_FLAGS: fight appends `--hit-shove`; n33-foes appends its own flags at the same
  place. The conflict is append-only, so keep both lines.
- The gun-hit shove re-pins `test_prologue_pump_tell.gd` (5742 -> 5744) and `scenario_prologue_pilot.gd` digests. This
  is deliberate; see the decisions line `DECISION fight n33 03d`.
- Lane branches `n33-fight-<tag>` are merged into `n33-fight` with `--no-ff`. Baseline conflicts go through
  `tools/debt/merge_baseline.mjs`.

## Next steps
Draft 13 order: (1) 03y-a: the rocket blast stops hiding its victim, flames draw over burning robots, the matrix
kill columns at +70/+90 (Astra, running). (2) 04c-d: the gun kick reads at 32 px/m (running). (3) The final gate on
the head by 08:50. (4) After the freeze: the baton, plasma sword and claw reach by facing (art edits, like the
katana); 03v-b riot block by weight; 03y-b chainsaw bite; the 04h-b take; mutate `rivet_swipe_view.gd` after 02g-e.

Draft 11 order, done items struck in draft 13: 1-4 and 8 done or running; 5-7, 9 (re-take in 04c-d), 10 open.
In order (draft 11):
1. 03v-a matrix crop that shows travel, plus a melee re-score (Astra, from 04:36).
2. 03x-a gun knock on humans (Astra, chained).
3. 03u-c robot jolt take through `.ogv`, then `--machine-jolt` on and merge 03u.
4. 03y-a matrix kill columns, rocket blast core, flames over robots.
5. 03v-b riot block by weight.
6. 03y-b chainsaw bite.
7. 03w-a rifle shove (patch for the director).
8. 04h blades back to guard.
9. 04c-b gun-kick take.
10. Mutate hygiene, plus trimming `replay_log.gd`.

The gate runs at 04:40 on the head.

## Other notes
- The foes lane asked about a dark-red ring in its contractor take: it is the war machine's vermilion stomp warning
  (`foe_walker_view.gd:66-70`, foes' file), lawful; its ink under-stroke darkens it at 32 px/m
  (`evidence/n33-fight/07-colour/07a-cause.md`).

## Builder ledger
See JOURNAL `BUILDER` / `ASTRA` lines. Sessions 1-3 ended partial on shared-tree contention. Session 4 uses one
worktree per builder.
