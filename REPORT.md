# REPORT lane foes, run n33 (final, 2026-11-28 10:07)

Branch `n33-foes`, worktree `gtai-wt/n23-prologue`, base `int-n32` = `e4927ff3c`. Owner's themes for this lane:
enemy design and animations, AI of different enemies. Final report; the last code commit `17cbe4b6b` is under the final gate on `00389ce75`.
Gate-1: PASS on `89cbb58f9` (17:25): lint 19/19, unit 4719/0, scenarios 68, parity bit-exact, selftest goldens 11/11 +
5/5, export-audit 1043/0; `build/gate/89cbb58f9560/gate.json`. Gate-2: PASS on `eb87df907` (23:39): lint 19/19, unit 4751/0 (2 skipped), scenarios 68, parity bit-exact, selftest, export-audit 1045/0; `build/gate/eb87df907bac/gate.json`. Gate-3: PASS on `b83e1bb1d` (05:17, rocket k=0.65 + shield screen in the default): lint 19/19, unit 4776/0 (2 skipped), scenarios 68, parity bit-exact, selftest goldens 11/11 + 5/5, export-audit 1047/0; `build/gate/b83e1bb1d357/gate.json`. Gate-4: PASS on `9189484bb` (08:11, + stomp ring width and the ranged retreat lever, off): lint 19/19, unit 4790/0 (2 skipped), scenarios 68, parity bit-exact (planted mutation caught at step 629), selftest goldens 11/11 + 5/5, export-audit 1047/0; `build/gate/9189484bb778/gate.json`. **Final gate: PASS on `00389ce75`** (08:38; the last code commit is `17cbe4b6b`, every later commit touches evidence, JOURNAL or REPORT only): lint 19/19 over 2508 files, unit 4790/0 (2 skipped), scenarios 68, parity bit-exact (planted mutation caught at step 629), selftest goldens 11/11 + 5/5, export-audit 1047/0; `build/gate/00389ce7594e/gate.json`.

Every kind signature has an arm `--foe-sig=<kind>|all|none` (`none` = byte-identical to the base). Since `a8114c6f7` the
gauntlet's default is thug + riot + SWAT + gunner + contractor, and since `7b9285e7f` the shield robot's screen as the
sixth (the prologue and quest 1 keep the base rules). Round 2
fixed a wave that never ended (seed 14, `2169754dc`); round 3 found why rocket troopers hit more under the flip: play, not a fault (longer fights give them more volleys).

## In short: what a player now feels (gauntlet, wheel controls, 32 px/m)

- A pack of robot thugs charges straight in and stays on top of Rivet; each thug rears its claw before it hits, and a
  sidestep when the claw comes up keeps him clean about 9 times in 10 (riot baton the same).
- Riot cops come at him as one shield rank while he keeps his distance; robot gunners stop, aim for a second and pour a
  long burst down one line he can step out of; contractors fire, then run to a new angle; in the late waves the
  contractors hide behind a shield robot; one SWAT rifleman sprints out to his side while the rest keep firing.
- Cops walk with planted boots in every direction instead of skating (small at play zoom, clear close up).
- The war machine's stomp warning is a bold vermilion ring (was a 2 px hairline), so it can be seen and stepped out of.
- Rockets hit a third softer, so with all of the above the first four waves cost the average player what they did on
  the base (+4 HP, inside noise); a novice takes 18 HP less.
- Not done: SWAT flanking is weak (the street is too narrow for a flank point), patrol cops do not hide (hiding cost
  their shots), and the shield rank breaks into a crowd once Rivet wades in. Shooters still spend about a third of
  their clear-shot time not shooting; a shorter retreat after losses is built, off, and is a call below with its clip.

## What works

- **Item 1, measuring what is wrong (done).** I read each kind's behaviour from the sim's own state on every tick a foe
  is alive. That is 20 seeds with the average bot in gauntlet waves 1-10 (`evidence/n33/foes/item1/base/kinds.md`).
  - **What it says:** every kind spends most of its life walking toward or away from Rivet (thug 76+9 %, riot 82+6 %).
    Nobody flanks (0 %), nobody uses cover (<= 4 %) and the gunner never telegraphs.
  - **Blind test (base):** from 4 s dot clips, a fresh judge named 4 of 18 clips, and 0 of 9 kinds on both of their clips
    (`evidence/n33/foes/blind/base/score.md`).
  - **Guard rail:** the average bot's damage taken in waves 1-4 has a mean of 61.9 and an sd of 22.9, so the rail is
    <= 71.2.
- **Robot thug: charge and pressure (accepted).** `d62be8ac7`, `bda2b6bcf`, `0c6238745`;
  `evidence/n33/foes/item1/sig_charge/sig_charge.md`, 10 paired seeds.
  - **Behaviour:** the thug charges straight at a Rivet it can see. A thug waiting for its turn to attack circles him
    at claw range instead of standing still.
  - **Numbers:** hold 9 -> 2 %, close+side 86 %, it fights at 4.3 m instead of 6.3 m, damage per minute unchanged, the
    bot's damage -11.7 HP (noise).
  - **What a player feels:** a pack of thugs stays on top of him and circles, so standing next to one is never safe.
- **Thug claw tell, now drawn in play.** `b56bb4c2b` and `dfe90e885`; `evidence/n33/foes/item2/tells/claw_tell.md`.
  - **Cause:** the thug card only drew its walk cell, because the claw wind-up is counted in `swing_left` and a melee
    strike never set `shot_tick`.
  - **Now:** it draws draw-back, then lock, then thrust, then recovery.
  - **Take:** `gtai-masters/n33/foes/claw_tell64_side.mp4` (64 px/m, seed 8 wave 6, main | HEAD, 15 s 1080p60).
  - **What a player feels:** a thug now winds up and rears its claw before it hits, so the hit can be seen coming and
    stepped out of.
- **Thug claw width.** The thug's claw was redrawn as a narrow forward thrust (`c03ac0335`), and its hit now matches the
  drawing (`claw.hit_half_width_m` 0.57 -> 0.25, `5657701dd`).
  - **Lab:** no unfair hits. A walk-speed sidestep started 0.25 s or more before the strike always clears it, the same
    window as the riot baton.
- **Riot cops: shield wall (accepted).** `46aff235b`, `e37cebdb6`, `401a2a031`, `4a8bfa7cd`, `a4b4c3ed3`;
  `evidence/n33/foes/item1/sig_wall/sig_wall.md`.
  - **Behaviour:** riot cops take slots in one rank across Rivet's line, 1.1 m apart, and walk forward together.
  - **Round 2 (10 paired seeds, front plate off under the signature):** in slot 75.6 % of their life, close 83 -> 66 %,
    damage per minute -5 %, life 6.75 s, the bot's waves 1-4 damage 59.9 (paired -1.8, sd 7.9). 5 of 5 bars.
  - **Take:** `gtai-masters/n33/foes/sig_wall_riot_side.mp4` (seed 9 wave 3, base | the final default, re-filmed
    `b6da44385` after a prune deleted the round-1 clip): in the full default the riot cops bunch round Rivet at the
    crossing once he closes in; no rank shows at 32 px/m at any of six times read. The rank showed in round 1 with the
    wall as the only signature; re-made at HEAD with only the wall on (`5517d8a3e`,
    `gtai-masters/n33/foes/sig_wall_riot_iso_side.mp4`, `--foe-sig=none` | `--foe-sig=riot_cop`): at 8 s five shields
    stand in one diagonal rank along the crossing and at 11 s three in a row, where the left side is a loose clump.
  - **What a player feels:** riot cops come at him as one wall instead of one at a time while he keeps his distance; once
    he wades in, the wall breaks into a crowd round him, as before.
- **Cops walking toward or away from the camera step instead of gliding (item 3, S/N).** `816add609`, `ed1888036`;
  `evidence/n33/foes/item3/cop_sn_film.md`.
  - **Film:** `gtai-masters/n33/foes/cop_sn_walk{32,64}.mp4` (1080p60, 16.8 s, before | after, the camera follows the cop).
    I looked at 4 s (S) and 12 s (N): the cop is whole and centred on both sides. The after side steps, with its sole
    marks evenly spaced (about 0.9 m a step); the before side glides.
  - **Number:** the drawn-boot slide per stance, read at 64 px/m and halved to 32 px/m, is S median 2.5 px (worst 4.0)
    and N median 2.0 px (worst 3.6), against a bar of 4. PASS. I checked the tracker crop myself: it sits on the boots.
  - **What a player feels:** a cop coming straight down the screen now walks with planted boots instead of sliding.
- **SWAT pairs (accepted for the default flip).** `89cbb58f9`, `62ff58c3c`, `cec0cc571`, `0c51d6065`, `a1e22382c`,
  `e0e90570e`; `evidence/n33/foes/item1/sig_pair/sig_pair.md`.
  - **Behaviour:** SWAT pair up. One holds and fires; the other launches on its partner's shot and runs (5.4 m/s, the
    SWAT run sheet) to a flank past Rivet, then they swap.
  - **Numbers (round 3, 10 paired seeds):** run-pair moments 0 -> 1898, close+back 51.7 %, damage per minute +7.5 %, the
    bot's waves 1-4 damage 67.05 (paired +5.4, sd 17.2): 4 of 5 bars; flank 11 % misses its 20 % bar.
  - **Take:** `gtai-masters/n33/foes/sig_pair_swat4_side.mp4` (seed 9 wave 4, 64 px/m). I read 2.7-3.3 s: on the right one
    rifleman runs out ahead round the barrels while the group behind keeps firing; on the left one clump. The mover's id
    is not drawn, and the two sides have drifted apart by then (not the same moment).
  - **What a player feels:** SWAT no longer stand in one clump: one of them sprints out to his side while the rest keep
    him under fire.
- **Robot gunner plant (accepted for the default flip, round 2).** `e4c7c2d88`, `90e119705`, `6748dedc3`, `1a830ab6b`,
  `49918ee21`, `eb87df907`, `09beef857`; `evidence/n33/foes/item1/sig_plant/sig_plant.md`.
  - **Behaviour:** the gunner stops, aims for 0.9 s, fires a five-round stream that turns at 50 deg/s, then sidesteps.
    Round 2 found that 83 % of its walking happened while it had no sight of Rivet; it now holds its last firing line
    for 0.9 s after losing sight, and each round of the burst hits 1.45x harder.
  - **Numbers (10 paired seeds):** tell 0.4 -> 16 % of its life, hold+tell+fire 14 -> 52 %, walking 86 -> 48 %, shots
    0.23 -> 0.57 a second, life 9.3 -> 11.7 s; damage per minute 8.72 -> 4.68 (the stream is outrun sideways); the bot's
    damage +4.3 HP (sd 57, noise). Mutate 12/14.
  - **Take:** `gtai-masters/n33/foes/sig_plant_gunner2_side.mp4` (seed 3 wave 6). I read 4 s: on the right the gunners
    stand planted beside the shelter with their aim lines on Rivet; on the left they mill about in the clump.
  - **What a player feels:** a gunner stops, aims for a second and pours a long burst down one line that he can step out
    of, instead of walking about.
- **Contractor: fire, then shift (accepted for the default flip).** `a3c455fc2`, `ed3516ce4`, `4974c3be9`, `ced3b8593`;
  `evidence/n33/foes/item1/sig_shift/sig_shift.md`.
  - **Behaviour:** after each burst the contractor stops firing, runs about 40 degrees round Rivet at its preferred range
    (2.4 m/s) and fires again from the new angle.
  - **Numbers (10 paired seeds):** strafe+flank 11.9 -> 29.3 % (bar 30, missed by 0.7 points, per-seed sd about 8),
    close+back 83 -> 51 %, shots 0.60 -> 0.67 a second, damage per minute 11.1 -> 10.9, life 7.1 -> 7.6 s, the bot's
    waves 1-4 damage 66.3 (paired +4.6, sd 20.0): 5 of 6 bars. Mutate `foe_sig_shift.gd` 12/15.
  - **Take:** `gtai-masters/n33/foes/sig_shift_contractor_side.mp4` (seed 4 wave 5, 24 s). I read the right side: it
    fires from the top of a zebra crossing at 13.2 s, crosses it and stands at the far end by 16.8 s. A burst from the new
    spot is not clear in my stills (the track records the next release).
  - **What a player feels:** a contractor fires, then runs to a new angle, so cover against him from one side does not
    last.
- **Shield robots screen the shooters (sixth signature, in the default since `7b9285e7f`).** `393408b94`, `84f5e0ac6`,
  `7b9285e7f`, `208e3ab20`; `evidence/n33/foes/item1/sig_screen/sig_screen.md`, `evidence/n33/foes/item1/flip/flip.md`
  ("Six signatures").
  - **Behaviour:** a shield robot stands between Rivet and a ranged ally (contractor, gunner) instead of walking at him.
  - **Numbers:** in front of a ranged ally 39 -> 67 % of its life; screened allies live 13.4 s instead of 9.1 s; its own
    damage a minute halves (77 -> 38), because it stands in front instead of attacking. Over 47 paired seeds the bot takes
    8 % less a late wave (waves 9-14, paired -6.8 HP, sd 34.9: inside noise, under the +15 % bar).
  - **Six-signature default, 20 seeds (average bot):** median wave 8, waves 1-4 65.85 HP (rail 71.18: PASS; shields spawn
    from wave 9, so waves 1-4 are byte-identical to the five-signature run), waves 9-10 60.69 HP a wave, 20 of 20 runs end.
    Unit 4760/0, scenarios 68, parity bit-exact, quest 1 replay identical, no digest re-pinned.
  - **Take:** `gtai-masters/n33/foes/sig_screen_shield2_side.mp4` (seed 3 wave 9): the shield stands at a stall corner with
    two rifle contractors firing from behind it for 12 s.
  - **What a player feels:** in the late waves the contractors hide behind a shield robot, so he has to get round the shield
    to reach the guns.
- **The flip back inside the difficulty rail through the rocket's damage.** `ad60bf394`, `89c482dcb`, `e8498b132`,
  `4f153cf63`; `evidence/n33/foes/item1/flip/flip.md` ("Rail with rocket damage k").
  - **Cause (round 3):** under the flip, rocket troopers live longer (8.7 -> 12.3 s) and fire more; no fault.
  - **Change:** `weapons.rocket` damage 32 -> 21, splash 20 -> 13; cadence unchanged (the owner wants less waiting).
    Rockets spawn only in the gauntlet (wave 3 on); quest 1, the prologue and the city do not move; parity bit-exact.
  - **Numbers (20 seeds, waves 1-4, average bot):** 75.50 -> 65.85 HP (base 61.89, rail 71.18: PASS); k 0.75 gave 72.62.
    Rocket hit share 38.5 % (34.97 % at full damage; 62 hits of 161, inside noise).
  - **What a player feels:** the five new enemy behaviours stay, and a rocket that lands takes about a third less, so the
    first four waves cost about what they did before the flip.
- **Item 5: the n32 mutate survivors are pinned, `enemy_weapon.gd` mutated.** `899b4cc79`, `c9ace6246`,
  `evidence/n33/foes/item5/pins.md`: `squad_fire_flags.gd:22` 6/6 and `squad_cover_hold.gd:27` 1/1 killed;
  `enemy_weapon.gd` 7/20 -> 12/20 after five pins (the 8 left are member initializers that `read()` always overwrites).
- **Item 4: every kind is named at a glance with colour removed (base, no drawing change).** The lineup draws all
  13 figures (`7c86dc5fd`; colour sheet `gtai-masters/n33/foes/lineup12_64.png`). From the 32 px/m grey sheet, with
  colour removed and the robots' contact shadows hidden, three fresh judges each named **12 of 12** (bar 10;
  `evidence/n33/foes/item4/base3/results.md`, `eaf139bde`). Their least sure calls were patrol cop, Sergeant Mulroney and
  SWAT (capped or helmeted humans with a gun, 0.45-0.6), and gunner against war machine. Sizes at 64 px/m: Rivet 154 px,
  humans 94-106, thug 166, war machine 171, so no kind outgrows Rivet except the thug and war machine by about 10 %.
  - **What a player feels:** nothing new: the kinds already read apart by shape and gear; the work here was proving it.
- **Item 5: shooters come from a wider arc at share 0.9.** `10a4df8dd`, `evidence/n33/foes/item5/novice_bearing.md`
  (10 seeds, waves 1-6, from the kind tracks at the base `e4927ff3c`): the arc the shooters fire from in a 1 s window is
  50.5 deg at share 0.75 and 62.2 deg at 0.9 (x1.23; bar >= 0.8x: PASS), and moments with two or more shooters firing
  nearly double (358 -> 657).
  - **What a player feels:** at 0.9 the shots come from an arc about a quarter wider, with twice as many guns at once:
    heavier pressure, not more one-sided.
- **Item 5: quest 1 checked.** Quest 1's Dock 9 waves are spawned by `CombatArena.spawn_guard`
  (`project/boot/collect_call/collect_call_stage.gd:213`): plain guards with a rifle and a pursuit path, no squad brain, no
  cover, no shooter share. The n32 "arena squads" with legacy cover were the prologue's pit, not quest 1. Quest 1 stays as
  it is; one call below.
- **Seed 14's endless wave fixed.** Under the flip, three riot cops who lost sight of Rivet behind a planter kept walking
  to wall slots inside the planter, and wave 3 never ended. They now walk round to Rivet (`2169754dc`, a test that fails
  on the old code); seed 14 clears wave 3 in 9 s (`evidence/n33/foes/item1/flip/flip.md`, Round 2).

- **A sidestep out of a raised claw or baton is safe in play (item 2, owner's n31 verdict).** `ee1349d60`, `85edf1c4b`,
  `2da80db16`, `ca2d5a4a4`, `f6b77ffbd`; `evidence/n33/foes/item2/takes.md` ("b10d dodge table").
  - **Numbers (flipped default, 3 seeds a kind, the dodge pilot sidesteps when the followed foe's swing is drawn):** after a
    dodge the thug hits 0 of 11 (plain bot 3 of 12), the riot cop 3 of 28 (plain 4 of 6); all 57 strikes land on the tick
    the drawn swing ends.
  - **Takes:** `gtai-masters/n33/foes/sidestep_thug64b_side.mp4` (seed 11 wave 6) and `sidestep_riot64b_side.mp4` (seed 18
    wave 3), 64 px/m, main plain | HEAD dodge, 20 s 1080p60. I read 4 frames of each: on the left Rivet stays in the clump
    and is hit; on the right he steps out past the thug, and away from the riot cops.
  - **What a player feels:** stepping sideways when a claw or baton comes up keeps Rivet clean about 9 times in 10.
- **Item 3, diagonals redrawn with real steps (adoption in game running).** `e71482fc0`, `3d00d8a09`;
  `evidence/n33/foes/item3/b33_cop_diag_lever3.md`, contact sheets `b33_contact.png` (SE), `b33_contact_ne.png` (NE).
  - **How:** one Codex edit per drawing (16 drawings, 19 images), each with the two boot targets marked on the shipped
    cell; the model redraws the whole figure (no leg pasting, which left seams in the earlier offline try).
  - **Number (sheet, continuity boot tracker):** planted-boot slide SE 2.1 / 2.5 px, NE 0.4 / 1.8 px a stance at 32 px/m
    (bar 4; shipped about 24); steps even. The older hip-split finder cannot read a diagonal step (it reads 25 px on a
    synthetic perfect plant), so the bar is read on delivered frames next.
  - **Look:** I read both sheets: the shipped SE legs stay together, the new ones stride and alternate; planted boots stay
    in their rings on the world track; same cop (cap, navy, pistol, badge).
  - In game since `3d00d8a09` (`STEP_COLUMNS` 0, 1, 3, 4 at share 0.25; share 0 broke the disc and NE head limits).
  - **Delivered frames (`d19e795cc`, `evidence/n33/foes/item3/cop_diag_film.md`):** 64 px/m frames halved to 32, all 72
    stances <= 4 px: worst boot slide SE 14.73 -> 2.98 px, NE 17.75 -> 3.91 px (bar 4). Head bob SE 2.1 -> 3.1 px, NE
    2.0 -> 2.8 px. Films `gtai-masters/n33/foes/cop_diag_walk{32,64}_side.mp4` (glide | steps, 15.9 s 1080p60). I read 16
    consecutive frames: legs alternate contact / passing / other leg forward, no size or colour pop between drawings.
  - **Play take (`bc35076d1`, `evidence/n33/foes/item3/play_take.md`):** gauntlet seed 6 wave 1, following patrol cop 11,
    `cop_diag_play32_side.mp4` and `cop_diag_play64_side.mp4` (20 s 1080p60; left = the parent of the redraw, because the
    base `e4927ff3c` cannot run the probe scene). In my 8-frame strip HEAD's lead boot is planted and wider; the
    difference is small at play zoom, because the camera follows Rivet and the cop is in a crowd for most of the take.
  - Mutate `street_patrol_pose.gd` 15/19 -> 17/19 after four pins (`2734a6498`); the stance-shift block 6/9 after
    three more (`a907cca8d`, `evidence/n33/foes/item3/cop_diag_film.md` "Mutate (b47)").
  - **What a player feels:** a cop closing in on a diagonal plants its boots instead of skating; it is a small change at
    32 px/m, clear in the lab films, faint in the crowded play take.
- **The war machine's stomp ring reads vermilion.** `c40d3886d`; `evidence/n33/foes/item2/ring/ring.md`. Fight found the
  ring's 7 px ink under-stroke pulled it toward blood red at 32 px/m; now 5 px. Mean colour of the core at 32 px/m
  (blurred): distance to vermilion 59 -> 51, to blood red 68 -> 79. Measured on a standalone render of the real draw call.
  The ring's strokes are now a pure function pinned by a test (`b934bc164`).
  - **In play (`b5c66eefb`, `evidence/n33/foes/item2/ring/ring.md` "In-game still (b50)"):** gauntlet seed 1 wave 5, the
    war machine winds up 7 stomps in 20 s (47 ticks each, 3.5 m ring, `ring_ticks.json`). In
    `ring_ingame_32_right_crop2x.png` the ring circles the machine with Rivet (Tonnage) inside it one frame before the
    blast. I looked at it: the ring is right, but only about 2 px wide on screen and plain red, no dark rim: easy to miss
    in a crowd.
  - **Widened (`c61763667`, `4bc486bbc`, `ring.md` "Width (b52)"):** core 3.5 -> 7 and rim 5 -> 11 world px (zoom 0.5 at
    32 px/m). Same seed, tick and frame both sides, measured on the delivered mp4 at four angles: core 1.5-2.0 -> 4.25-5.0
    px, RGB distance to vermilion 44-94 -> 39-45 (to blood about 101), dark rim darker than the asphalt on 8 of 8 sides
    (none at two angles before). Take `gtai-masters/n33/foes/stomp_ring_width_side.mp4` (seed 1 wave 5, 20 s 1080p60,
    before | after); crops `width_32_{before,after}_crop2x.png`. I looked at both crops: a red hairline before, a
    vermilion band with a dark edge after, plainly not the blood beside it.
  - **What a player feels:** the war machine's stomp now shows a bold orange-red ring on the ground he can see from the
    edge of a crowd and step out of before the blast.

- **Owner films of the final default (six signatures, rocket k=0.65), base | final, real gauntlet play.**
  `3f520316f` lets play takes run at the base rev; `43289f1ce`, `677458adb`;
  `evidence/n33/foes/item1/final/takes.md`.
  - `gtai-masters/n33/foes/final_shield_wave9_side.mp4` (seed 3, wave 9, 30 s): foes alive 3.6 -> 4.6 on average, shots
    fired a second 0.23 -> 0.70. The camera follows Rivet; the shield robot cannot be picked out at 32 px/m in it (the
    shield's own clip is `sig_screen_shield2_side.mp4` at 64 px/m).
  - `gtai-masters/n33/foes/final_rocket_wave4_side.mp4` (seed 3, wave 4, five rocket troopers): rockets fly and burst on
    both sides at the same rate (0.67 -> 0.70 shots a second); the change is the damage a hit costs.
  - **What a player feels:** in a late wave three times as many shots come at him a second, from more foes standing at
    once; a rocket wave looks the same and costs about a third less per hit.

## What does not

- **The SWAT pair reads only once in four takes.** Takes 1-3 showed a clump (take 3 covered by Tonnage's stomp); take 4
  shows a runner, not two partners named on screen. Round 4 (`bd38870b0`, `988f578f0`, `59d4d0b11`;
  `evidence/n33/foes/item1/sig_pair/round4_cause.md`, `sig_pair.md` "Round 4") found the cause: a mover leg is a 3.4 m,
  0.75 s dash that gains 7 degrees round Rivet, because its fixed street-offset goal lies on his approach line. A goal on
  a ring 75 degrees round Rivet, checked against the street, missed every bar on 10 seeds (flank 10.2 -> 1.4 %, legs
  started 89 -> 14): the gauntlet street is too narrow to hold a clear flank point 5-12 m from Rivet most of the time.
  Round 3 stays the default; the ring goal is one field (`swat.signature.flank_deg`, 0 = off). This is the weakest of
  the six signatures.
- **The riot rank breaks once Rivet wades in.** With the wall the only signature, five shields hold one diagonal rank
  across the crossing at 8 s (`gtai-masters/n33/foes/sig_wall_riot_iso_side.mp4`, `5517d8a3e`). In the full six-signature
  default at the same seed and wave (`b6da44385`) no rank shows at any of six sampled times: the bot charges in, the
  other kinds crowd the crossing, and the riot cops fall into melee round him.
- **Shooters still wait too long.** At the final default, ranged foes idle 34.5 % of the time they have a clear shot
  in range (average bot). The causes are measured, and the one lever built (a shorter ranged retreat) missed its own
  bar, so it is off (see Calls for the owner).
- **The patrol cop's hide-and-peek is parked.** Four rounds: the corner peek on Rivet's side reached cover 4.7 % and the
  hold at a visible box edge 7.1 % (bar 15). Every variant cut the cop's shots from 0.38 to 0.11-0.18 a second, so a
  hiding patrol cop fires less, which is the owner's "AI is waiting to shoot too much" again
  (`evidence/n33/foes/item1/sig_peek/sig_peek.md`, rounds 3 and 3b). Cause: the cop lives about 7 s against the bot,
  and the gauntlet street has few boxes inside pistol reach (`cause.md`). Patrol cops keep the base close-and-fire plan;
  `--foe-sig=patrol_cop` stays an off arm.
- **The thug circling never shows on film.** Three takes failed to show it: normal play twice (the bot kills a thug within
  about 1.5 s of contact) and a scripted Rivet who never attacks (take 3, `sig_charge/take2.md`: the thugs sometimes stop
  2-3 m short in a line, 2 of 7 frames, but never circle). The circling stays in the code (hold 9 -> 2 %). For the owner,
  the thug's film is the straight charge (take 1) and the claw tell take. No gauntlet wave has a majority of any one kind:
  thugs top out at 4 of 12.
- **Item 3: no trustworthy direct 32 px/m boot reading.** At 32 px/m the boots are 4 px wide and overlap, so the tracker
  throws 10-14 px outliers. The pass below is the 64 px/m reading, halved.
- **The rocket trooper's signature stays off: the base already punishes a Rivet who stands.** With a scripted Rivet
  who stalks the nearest trooper and stands in front of it (`7006976a9`, `862e5c449`, 10 seeds; `sig_still.md` round 3),
  the signature is live: from aim start to launch at a still Rivet 0.80 -> 0.35 s. But the base trooper already hits a
  standing Rivet 84 % of the time (signature 97 %, x1.15 against a 1.5 bar whose ceiling here is x1.19), and every stalker
  dies in wave 3 (still releases 32 / 33, bar 40). It would remove the one warning a player gets, from the kind that
  already pushed the waves 1-4 rail over, so it stays an off arm.
- **Blind test: the flipped default does not read better as dots; it reads worse (bar 8 of 10 kinds, MISS).** Protocol
  j3 (`d2013d217`, `evidence/n33/foes/blind/j3_score.md`): 8 s clips, same-kind partners drawn in a second colour, three
  fresh judges a pack. Base: judges 7, 8, 6 of 18, kinds named by 2 of 3: **7 of 9**. Flip: judges 4, 7, 2 of 18, **3 of
  9** (riot cop, war machine, turret). The thug and the gunner were never named in either pack. The judges matched the
  base's plain kind lines better than the flip's signature lines (wall, pair, shift, plant): the signatures move the
  per-kind numbers and show in the takes, but not in a dot's path. Per-judge spread 2-8 of 18: a weak proxy; I stopped
  investing in it after four protocols and 12 judges.
- **No signature for the warden and Mulroney.** The warden and
  Sergeant Mulroney get no signature: both are excluded from the gauntlet roster and fight only in the prologue, which is
  not this run's (decision line `e6cc0dfce`). Item 1's blind bar counts the 10 kinds the gauntlet spawns.
- **Item 4, the silhouettes are flat-black-weak for the capped humans.** In the strict form (flat black, no grey
  inside), three judges named 6, 7 and 7 of 12, and only 6 kinds passed 2 of 3: SWAT 0 of 3 (its rifle stays inside
  the body's outline), the riot cop 1 of 3 (the shield merges into the body), and the gunner, shield robot and war machine
  swap among themselves (`evidence/n33/foes/item4/base3/score_3judges.md`). Two earlier packs carried artefacts (the
  robots' contact shadows, then the war machine's rings), and pack tooling cost about 35 minutes.
## What blocked or slowed you (minutes)

- **Pre-commit hook on a loaded machine: ~145.** The b1 commit was killed at 20 min with a stale index lock. a2's 70-minute
  call landed nothing because of a timing flake in `tools/merge/morning_run.break.test.mjs:134`.
- **Briefs: ~60.** My allowlists missed callers (b7) and missed film framing (b20a, 31 min).
- **Gauntlet waves are mixed crowds: ~50.** The rule "film a wave where one kind is the majority" cannot be met, so two
  takes did not show their kind.
- **Side worktree: ~12.** Astra's working directory is fixed, so one call was abandoned.
- **frames.json prunes deleted cited clips: ~25.** Two riot wall clips were deleted by a row prune and re-filmed (b48,
  b49). Rule since 06:07: a prune drops rows, never files.
- **A take tool that could not run at the base rev: ~10.** b42 bounced because `rev_tree` did not copy two probe deps
  into the base tree (fixed in `3f520316f`).

## Calls for the owner

- **Riot wall front plate.** Under the wall signature, does the shield block frontal bullets?
  - At 1.0 (shipped under the signature: the shield does not cut frontal ranged damage): bot damage in waves 1-4 is 59.9,
    the cops live 6.75 s.
  - At 0.5 (half damage from the front): bot damage 88.2 (+26 HP, over the rail of 71.2), the cops live 8.5 s.
  - Clip: `gtai-masters/n33/foes/sig_wall_riot_iso_side.mp4` (wall only, the rank shows) and
    `gtai-masters/n33/foes/sig_wall_riot_side.mp4` (full default).
- **Patrol cops: hide or press?** The brief's patrol signature ("hold cover and pop out to fire") cost shots in every
  form tried. Corner peek: cover 4.7 %, 0.18 shots/s, bot damage 56.2 (paired -5.5, sd 27.9). Hold at cover: 7.1 %, 0.11
  shots/s, 45.3 (paired -16.4, sd 18.1). Base: 1.3 %, 0.38 shots/s, 61.7. My pick: patrol cops keep pressing and firing
  (base), because the owner said the AI waits to shoot too much. A hiding cop is one flag away (`--foe-sig=patrol_cop`).
  Clip: `gtai-masters/n33/foes/patrol_call_side.mp4` (`737b92541`, `evidence/n33/foes/item1/sig_peek/sig_peek.md`
  "Owner-call take (b56)"; seed 3 wave 1, 20 s 1080p60, left press | right hide). Left, the cops fire in volleys
  (0.8 foes firing a second) and the wave is cleared by 17 s; right, the same cops stand in the open with pistols up and
  hardly fire (0.1 a second), and at 17 s one is still on Rivet. Neither side puts a cop behind a box: the hide variant
  costs shots without showing a hiding cop. I looked at `call_frames.jpg`: that is what it shows.
- **Robot gunner damage.** Under the plant signature a gunner deals 4.68 damage a minute instead of 8.72 (-46 %), because
  its long stream can be outrun sideways; the bot's total damage does not change within noise (+4.3 HP, sd 57). My pick:
  ship it (it reads and it fires twice as often). If gunners should hurt as much as before, it is one value (the burst
  damage k on the row, 1.45 -> about 2.7 by a linear estimate, unmeasured). Clip: `gtai-masters/n33/foes/sig_plant_gunner2_side.mp4`.
- **Rocket damage, a third lower (decided, one value).** To keep the five signatures inside the brief's +15 % rail, the
  rocket's direct hit is 21 instead of 32 and its splash 13 instead of 20 (`e8498b132`); troopers fire as often as before.
  Waves 1-4 for the average bot: 65.85 HP against 61.89 at base (paired +3.96, sd 27.9; full damage gave 75.50). If
  rockets should keep their old bite, it is one value pair in `enemies.json` `weapons.rocket`, and the flip is then
  about 14 HP (+22 %) harder in waves 1-4.
- **Difficulty of the final default (six signatures + rocket k=0.65) against the base, 20 paired seeds a profile**
  (`7c6a0b013`, `evidence/n33/foes/item5/final/waiting.md`). Novice waves 1-4: 89.1 -> 71.1 HP (paired -18.0, sd 36.2);
  average: 61.9 -> 65.9 (paired +4.0, sd 27.9). Shooters' idle share 35.1 -> 38.7 % (novice) and 33.7 -> 34.5 %
  (average); first shot after spawn about 2.1 s on both. So the base's novice step (n32's share 0.9 + rounds 1.2, +27 %
  over main) is mostly given back by the signatures: a novice now takes about what main gave him (70.0). Per kind (damage
  per living minute, seed bootstrap 95 % interval of final/base): no kind moves more than 15 % beyond its noise band.
  Rocket troopers deal 0.64x [0.47, 0.90] (the k=0.65 cut, by design); thug 0.71x, turret 0.60x and gunner 1.39x points
  move more than 15 % but their intervals span 1. My pick: keep it. One value each if a kind should bite harder
  (`weapons.rocket` damage, the gunner's burst k).

- **Shorter morale retreat for ranged foes ("AI is waiting to shoot too much"), built, default off.** At the final
  default, ranged foes still idle 34.5 % of the time they have a clear shot in range (average bot, waves 1-4, 20 seeds).
  Every idle tick was traced to its blocker (`8bf8492f6`, `evidence/n33/foes/item5/idle/cause.md`): the 3 s morale
  retreat after losses 21 % (mostly patrol cops), stepping back out of a danger radius 18 %, the opening cooldown 15 %,
  a recovery counter that outlasts the weapon's cooldown 15 %, the rocket's minimum range 12 %; the shooter cap only
  0.5 %. The lever (`4aa029155`, `70c6a4137`, `0121c60a1`, `evidence/n33/foes/item5/idle/lever.md`) cuts a ranged
  foe's retreat from 3.0 s to 0.5 s (`enemies.json` squad `ranged_panic_scale` 1 -> 0.1667; melee keep 3 s):
  - average: idle 34.5 -> 29.3 % (my bar was 26 %: MISS by 3.3 points), waves 1-4 HP 65.85 -> 69.64 (rail 71.18),
    20/20 runs end, rounds a living foe-second +9 %;
  - novice: idle 38.7 -> 29.9 %, HP 71.1 -> 81.4 (base 89.1), 20/20 end: every bar met.
  - My pick: leave it off this run, because it missed its own bar and a 0.5 s retreat all but removes a cop's visible
    break after Rivet kills its mates. Turning it on is one value. Half (1.5 s) is the middle I would try next, together
    with the over-long recovery counter (15 %, which looks like a fault).
  - Clip: `gtai-masters/n33/foes/ranged_panic_side.mp4` (`2a8a7d322`, `evidence/n33/foes/item5/idle/take.md`; seed 12
    wave 1, 20 s 1080p60, left shipped | right 0.5 s). The same patrol cop breaks on the same tick on both sides; shipped,
    it walks 8.7 m off the crossing to the far pavement and fires again 3.4 s later; at 0.5 s it steps 1 m, regroups by
    its fallen partner and fires 1.95 s sooner. I looked at the frames (`take_frames.jpg`): that is what they show.

- **Quest 1's fights are not on the gauntlet's rules.** Quest 1's Dock 9 waves (48 guards in five waves, then the
  quartermaster) are plain guards: no cover, no shooter share, every guard fires on its own cooldown. Making them squad
  foes would change quest 1's fights, and quest 1's stage code is not this lane's. My pick: leave quest 1 as it is this
  run. If its fights should feel like the gauntlet, one later item spawns its guards as `contractor` squad foes.

## Merge notes

- `NEED director`: `project/dev/gauntlet/gauntlet.gd` declared `KNOWN_FLAGS`: append `"--foe-sig"`.
- `NEED director`: `tools/merge/morning_run.break.test.mjs:134` is a timing test that fails under load.
- Shared append-only files (keep both sides on a conflict): `project/boot/launch_args.gd` `KNOWN_FLAGS` gains
  `--foe-sig` and `--foe-ranged-panic`; `docs/decisions.md` gains 29 `foes n33` lines; `steam/ai-provenance/2026-11.jsonl`
  one line (the cop diagonal walk edit); `tools/debt/baseline.json` moved only through the debt tool (after a conflict:
  `node tools/debt/merge_baseline.mjs`, then `--update`).
- Digests: the gauntlet's default now runs six signatures, so gauntlet runs differ from the base; no replay, tape,
  golden or parity digest was re-pinned (each decisions line says so), and quest 1, the prologue and the city replay
  stay identical (final gate: scenarios 68, parity bit-exact).
- Off by default, one value each: `--foe-sig=patrol_cop` / `rocket_trooper` (arms), `swat.signature.flank_deg`
  (0), `enemies.json` squad `ranged_panic_scale` (1).
- `NEED fight`: `project/features/combat/react/react_link.gd:95`: a visible riot cop outside the full-rig pool skips the
  blocked reaction, so a frontal plate hit there has no feedback.

## Next steps

1. **Item 1 kinds:** done for six kinds (rocket k=0.65 inside the rail, shield screen in the default). The SWAT flank
   is the weak one: round 4's ring goal found no clear flank point in the gauntlet street. A next try needs a goal that
   uses cover boxes or side alleys as the flank point, not open street; or a wider arena to test the pair in.
2. **Item 2 tells:** done (claw, baton, stomp ring in play). The ring's draw-call arguments (start angle, segments,
   antialias) are only visible in pixels: a look golden would pin them.
3. **Item 3 walk:** done (S/N and diagonals, delivered frames <= 4 px); l.186 and l.189 pinned (`e9377b030`), the
   stance-shift block pinned (`a907cca8d`: four hand mutants each fail a test; mutate l.175-184 6/9, two survivors
   equivalent, l.184's `body - placed * local` sign open).
4. **Item 4 silhouettes:** PASS on the grey sheet. If time is left: the flat-black weak side (SWAT's rifle outside the
   body outline, Mulroney's cap and shotgun apart from the patrol cop).
5. **Item 5 cover and shooters:** done except the owner's calls (final default: novice -18 HP, average +4 HP in waves
   1-4; quest 1 left as it is).
6. **"Waiting to shoot":** ranged foes still idle 34.5 % of their clear in-range time. The causes are measured
   (`evidence/n33/foes/item5/idle/cause.md`). The "recovery that outlasts the cooldown" (15 % of idle) is not a fault:
   a foe's gun cooldown only counts down on ticks its trigger may run (`foe_own_gun.gd:38-41`; the squad gates token,
   range, sight and gait first, `arena_squad.gd:180-191`), so a cop that moved or waited for a slot for a second still
   owes its full cooldown when it can shoot again (median 82-104 extra ticks on the intervals that run long;
   `evidence/n33/foes/item5/idle/recovery_cause.md`, `00389ce75`). Next: a lever that lets the cooldown run on every
   tick (a gun reloads while its holder moves), measured against the same bars, together with the ranged retreat at
   1.5 s (`--foe-ranged-panic=0.5`).

## Builder ledger

| call | min | verdict |
|---|---|---|
| b1-kind-probe (opus) | 78 | accepted |
| a1-dot-clips (Astra) | 31 | accepted |
| b2-claw-art (opus) | 60 | accepted |
| a2-land-sweep (Astra) | 70 | bounced (hook flake, nothing landed) |
| b6-sig-frame-charge (Astra) | 1 | abandoned (cwd) |
| b4-cop-diagonals (opus) | 56 | accepted (negative result) |
| b5-sig-cause (opus, read-only) | 17 | accepted |
| b8-base-seeds (sonnet) | 49 | accepted |
| j1-blind-judge (sonnet) | 1 | accepted |
| b10a-claw-ship (sonnet) | 12 | accepted |
| a4-land-then-frame (Astra) | 72 | accepted (partial) |
| b9-sig-gunner-plant (Astra) | 60 | accepted (partial: 3/5 bars) |
| b13-cop-diag-legs (opus) | 18 | accepted (negative result) |
| b11a-silhouette-tool (sonnet) | 5 | accepted |
| b12-thug-charge (sonnet) | 63 | accepted (partial) |
| b7-sig-patrol-peek (Astra) | 2 + 37 | bounced, then accepted partial (factory not wired) |
| b12b-thug-pressure (sonnet) | 66 | accepted |
| b7c-peek-wire-measure (sonnet) | 12 | accepted (1 of 4 bars) |
| b7d-peek-cause (opus) | 20 | accepted |
| b15-sig-swat-pair (Astra) | 59 | accepted (partial: 4/6 bars, not legible) |
| b17-tell-audit (sonnet) | 48 | accepted (partial: found the missing claw tell) |
| b7e-peek-fix (Astra) | 30 | accepted (negative) |
| b19-thug-claw-tell (sonnet) | 16 | accepted |
| b19b-thug-strike-row (sonnet) | 10 | accepted |
| b19c-claw-take (sonnet) | 41 | accepted |
| b18-sig-riot-wall (Astra) | 64 | accepted (partial: difficulty) |
| b20a-cop-sn-film (sonnet) | 31 | bounced (cop out of frame) |
| b15b-swat-pair-legible (Astra) | 36 | bounced (partial: no real run) |
| b18b-riot-wall-fair (Astra) | 30 | accepted (5/5) |
| b12c-thug-retake (sonnet) | 22 | bounced (take shows nothing new) |
| b20a2-cop-sn-refilm (sonnet) | 80 | accepted (partial: film yes, boot slide no) |
| b7f-peek-last-lever (Astra) | 51 | accepted (negative: both arms miss) |
| b15c-swat-pair-run (Astra) | 1 | bounced (my allowlist left out the motor, which is ours) |
| b12d-thug-stalk-take (sonnet) | 13 | bounced (negative: no circling on film) |
| b15d-swat-pair-run-motor (Astra) | 41 | accepted (partial: 4/5, the mover really runs; take not legible) |
| b10c-dodge-pilot-takes (sonnet) | 43 | accepted (partial: pilot + thug take, no hit table, riot take void) |
| b20a3-cop-sn-boot-slide (sonnet) | 10 | accepted |
| b22-sig-rocket-still (Astra) | 32 | accepted (negative: still-hit x1.00) |
| b15e-swat-pair-take (sonnet) | 15 | accepted (take 4 shows a runner) |
| b26-decisions-masters (sonnet) | 4 | accepted |
| b9b-gunner-round2 (Astra) | 46 | accepted |
| b10d1-dodge-log (sonnet) | 9 | accepted (partial: not run in Godot) |
| b11b-lineup12 (sonnet) | 25 | accepted |
| j4, j4b silhouette judges (sonnet) | 1 + 1 | accepted |
| b11c-silhouette-robot-shadow (sonnet) | 15 | accepted (partial) |
| b11c2-commit (sonnet) | 7 | accepted (bounced once) |
| b11d-silhouette-war-shadow (sonnet) | 8 | accepted |
| j5a-c, j6a-c silhouette judges (sonnet) | 1 each | accepted (j6: negative, native crops) |
| b11e-grey-sheet (sonnet) | 3 | accepted |
| j7a-c grey-sheet judges (sonnet) | 1 each | accepted (item 4 PASS) |
| b23-default-flip (Astra) | 26 | accepted (partial) |
| b23b-flip-stall-rail (Astra) | 27 | accepted |
| b23c-flip-rocket-cause (Astra) | 33 | accepted (evidence only) |
| b24-contractor-shift (Astra) | 34 | accepted |
| b24t-contractor-take (sonnet) | 12 + 25 | bounced, then accepted |
| b25-shield-screen (Astra) | 50 | accepted (negative for the flip) |
| b25b-shield-round2 (Astra) | 16 | accepted |
| b26-decisions-masters, b30-decisions, b37-decisions-owed (sonnet) | 4 / 2 / 2 | accepted |
| b27a1-pins, b27a2-mutate (sonnet) | 30 / 27 | accepted |
| b27b1-novice, b27b2-bearing (sonnet) | 15 / 11 | accepted |
| b28-owner-film-flip (sonnet) | 25 | accepted (partial) |
| j2 blind judge (sonnet) | 2 | accepted |
| b10d2-dodge-table (Astra) | 50 | accepted |
| b22b-rocket-standing (sonnet) | 8 | accepted (negative) |
| b22c-rocket-stalk (sonnet) | 40 | accepted |
| b31-danger-ring (sonnet) | 11 | accepted (partial) |
| b33-cop-diag-lever3 (opus, art) | 19 | accepted |
| b34-cop-diag-adopt (Astra) | 1 | bounced (correct NEED: provenance line) |
| b34b-cop-diag-adopt (Astra) | 44 | accepted |
| b35-blind-j3 (sonnet) | 16 | accepted |
| j3a-f blind judges + j3-score (sonnet) | 1-2 each | accepted |
| b36-cop-diag-play (sonnet) | 24 | accepted (weak take) |
| b38-pose-pins (sonnet) | 26 | accepted (partial) |
| b40-rail-rocket (Astra) | 40 | accepted |
| b41-shield-flip (Astra) | 25 | accepted |
| rocket-director-line (sonnet) | 1 | accepted |
| b43-ring-pose-pins (sonnet) | ~10 | abandoned (session ended; work finished by b43b) |
| b43b-ring-pose-finish (sonnet) | 21 | accepted |
| b44-swat-pair4 (Astra) | 43 | accepted (negative: round 4 MISS) |
| b42-owner-film-six (sonnet) | 4 | bounced (tool fault, base rev could not run the take) |
| b42b-rev-tree-films (sonnet) | 22 | accepted |
| b46-final-difficulty (Astra) | 41 | accepted |
| b48-riot-wall-retake (sonnet) | 8 | accepted (negative: no rank in the full default) |
| b49-riot-wall-iso (sonnet) | 7 | accepted |
| b47B-stomp-still (sonnet) | 9 | accepted as a take (the ring filmed is probably not the stomp ring) |
| b47A-stance-pin (sonnet) | 13 | accepted |
| b50-stomp-ring-ingame (sonnet) | 22 | accepted (the b47 circle was the stomp ring; 2 px on screen) |
| b52-ring-width (sonnet) | 17 | accepted |
| b53, b55 decisions lines (sonnet) | 1 / 1 | accepted |
| b51-shooter-idle (Astra) | 65 | accepted (cause found; lever missed its idle bar, left off) |
| b54-idle-take-flip (Astra) | 25 | accepted (take + recovery cause; no flip, bar missed) |
| b56-patrol-call-take (sonnet) | 18 | accepted (the patrol call's clip) |

What I would brief differently: name every caller of a changed signature; say that the subject stays in frame and check
the first and last frame before any number; pick the take window from the track before filming; do not count on
single-kind waves in the gauntlet; check that a take tool runs at the base rev before a film call (b42); and a
frames.json prune drops rows, never files a REPORT cites (two riot wall clips were lost that way).
