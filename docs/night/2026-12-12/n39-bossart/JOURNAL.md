# n39 bossart: journal

Lane: the boss's body tells the attack (look only). Flag `--boss-poses=on` (also on under `--n39=on`).

## Design note (22:40)

What I saw. I filmed the five duels with the floor zones off (`take.mjs`, humanduel bot, seed 1,
48 px/m, `--follow=boss`) and cut a sheet per boss with one row per blow: wind-up at tick 9, the
lock, the strike, the recovery (`tools/bossart/strip.mjs`). Then I built the n38 x-tells outline
measure for every boss (`tools/bossart/poses.mjs` + `project/dev/boss_poses/pose_meter.tscn`): the
boss's own body view alone on a clear canvas in the 55 degree boss view, 8 facings, the pixels in
only one of two wind-up outlines over their union.

Base, wind-up against wind-up at tick 9 (mean over pairs; closest pair):
- King 0.097; closest 0.014. On foot, every blow starts from ONE generated coil: slam / crush /
  sweep / coin toss share 87-96 % of their outline (pairs 0.04-0.15). On the car the car is the
  outline and the blows differ by 4-8 %.
- Servo 0.25; closest 0.10 (led dash against vault).
- Krump 0.35; but the jab and the shield charge share the cocked-fist cell (0.05).
- Kronk 0.46 (his claw, jib and magnet are big moving parts; the number is honest but he is 8 m tall
  and the fight camera shows his legs).
- Torque 0.56 (the n38 code poses).

The worst three things a player would notice:
1. King on foot: he coils the same way before every blow, so the plates on their pistons are the
   only tell, and they are thin at 32-48 px/m.
2. Krump's jab and charge start alike; Servo's dash and vault start alike.
3. Nobody but King and Krump LOOKS hurt when a parry lands or the stance breaks.

Approaches weighed. (a) A whole new sheet for Servo (approved follow-up): he is a procedural
top-down part rig with legs, pads, racks and drones, so a card sheet means replacing the rig and
its walk in one night; too big to finish and film. (b) Code poses everywhere (lean, limb offsets):
cheap, but King's body is a painted card and cannot bend. (c) Generated pose rows for the worst
boss with the proven n38 pipeline (5 facings in a row on green, keyed and cut to cells, drawn in
place of the bust card), then code poses on the rig bosses.

Chosen: (c). King first, because he measures worst by a factor of two and his pipeline is proven:
one generated row per blow family (slam, sweep, charge, crush, decree, coin toss wind-ups; slam,
sweep, decree strikes), then Krump's shared cell and Servo's shared start, then hurt poses.

## Cycle 1 (21:57-22:40): measure and film the base

- Takes of all five bosses in `build/n39/base/<boss>/` (not committed: build/), sheets looked at.
- The pose meter: three fixes before its numbers meant anything. (1) King's stalled car is drawn
  where the phase began, so the boss stands 60 m from the start point. (2) The combo view only
  eases to 55 degrees on `boss_engaged`; alone it is 70 degrees and King has no pose sheet there,
  so the meter runs `--view=tilt` (55 degrees, p55 art: what the fight shows). (3) A rig is built on
  sim ticks, so the idle stand steps ten brainless idle ticks; every cell starts from the same
  tick so Kronk's orbiting scrap is not counted as a tell.
- Art round `gtai-art/n39-bossart`: 9 King rows asked for (9 of 40 images).

## Cycle 2 (22:40-23:05): King, a body per blow

- Worst thing: King on foot coils the same way before every blow (base pairs 0.04-0.15).
- Cause checked in code: `KingPoseCard.pose_of` returns one WINDUP / STRIKE / RECOVER for every
  attack; only the code-drawn plates differ.
- Built: `king_bust_blows.png` (5 facings x 9 rows, 360 x 420 cells, hem anchor 180,400), generated
  with the n38 refs (bust card + the n38 wind-up and strike rows as style and scale anchors), one
  row per image, 9 images, all 9 kept at first try: slam wind-up (both arms straight up), slam
  strike (bent double, arms in the floor), sweep wind-up (twisted, both arms to one side), sweep
  strike (a spinning top, the cape a disc), charge wind-up (bull, head down), crush wind-up (a T),
  decree wind-up and strike (megaphone swung to the face), coin toss wind-up (one arm up).
  `KingBlowPoses.row_of` picks the row; `KingPoseCard.step` draws it in place of the n38 pose. The
  jab keeps the n38 coil. The slam's strike is held 60 % of its recovery (stuck in the floor = the
  opening). Packer `gtai-art/n39-bossart/pack.py`: the n38 crown-width measure fails when arms
  rise over the crown, so each row's scale is set from its crown width read off the image and
  checked on a contact sheet against the n38 wind-up row.
- Filmed off | on at seed 1 from phase 2 (`take.mjs -- --phase=2 --boss-poses=off|on`): the fights
  are tick for tick the same (hp 87 / Rivet 18 at 1371 ticks both), so the flag is render only.
  What I see: the slam is now unmistakable (a tall goalpost, then folded in half); the crush's T
  and the charge's bull hump read at 48 px/m from any side; the sweep's wind-up is the weakest of
  the new ones (arms to one side is a small change against the cape), its strike (the disc) is
  strong. The slam wind-up first drew 1.6x his standing height: too much, re-packed at 0.88
  (crown 12 % smaller for that row only).
- Meter, King on foot, the six pairs of four filmed blows: mean 0.112 -> 0.331; closest 0.041
  (toss / crush) -> 0.181.
- Tests: `test_king_blow_poses` (5), `test_king_pose_card` still green.

## Cycle 3 (23:05-23:25): Krump's shared cell, Servo's shared start, a parry shows

- Krump. Worst: the jab and the shield charge wind up in the same cocked-fist cell (pair 0.046);
  the cross (phase 2) uses it too; a blow has no recovery pose, he just walks again. One image
  (`gtai-art/n39-bossart-krump`, the n38 suit refs and layout, 5 facing bands x 3 poses, kept at
  first try, packed with the n38 packer and column factors): BRACE (crouched low behind a dropped
  shoulder: the charge), HAMMER (a fist straight up: the cross), SPENT (bent double, the fist stuck
  in the floor: the rest of a jab's, cross's, backhand's or charge's recovery after the held
  blow). `KrumpSuitSheet.cell` picks them under the flag. Meter: pairs 0.347 -> 0.409, closest
  0.027 -> 0.289; jab / charge 0.046 -> 0.412.
- A parry shows on the suit: `BossHurt` (new, `features/bosses/poses/`) reads the stance's last
  perfect parry; for 0.6 s after it the suit is drawn in its STAGGER cell. Before, only the cross
  and the backhand (KrumpReel -> DOWN) staggered him; a parried jab left him walking.
  Checked the other four in code: King (reel row on stagger and DOWN), Torque (reel), Servo
  (thrown back, the choked pad smoking, kneel on DOWN) and Kronk (reels back off the blow, kneels
  on DOWN) already draw it.
- Servo. Worst: the led dash and the vault both tuck the pads (pair 0.108 at tick 9), and every
  tell grows over the whole 0.9 s wind-up (sqrt easing), so at 150 ms a pose has hardly begun.
  Code poses (he is a rig; no image can help): the tell is struck in 12 ticks and held; the
  vault swings both pads back and out and crouches back; the dash leans further in; and the rack
  wings, his biggest shape, now sweep about their roots: back like a dart for the dash, cocked
  forward for the vault and the slam, one wing back with the drawn pad for the swipe, backhand
  and thrust, wound like a pinwheel for the spin. The docked drones ride the wing.
  Meter: pairs 0.252 -> 0.377, closest 0.133 -> 0.261; wind-up against idle 0.237 -> 0.401.
- Filmed off | on at seed 1: Krump and Servo fights are tick for tick the same with the flag on.
  What I see. Krump: the brace is the best new cell (he gets low and you know the charge is
  coming); the hammer reads; the spent cell makes the opening obvious. Servo: the dash's swept
  wings are the clearest change of the night on him; the vault's forward wings read; the thrust's
  single wing is small.
- King again: on the throne each car blow now has his gesture from the same sheet (arm up for
  the volley, the bull for the ram, the T for the shunt, the coil for the spin, the megaphone for
  the running-board swat), and the shrug throws both arms wide when it bursts.
