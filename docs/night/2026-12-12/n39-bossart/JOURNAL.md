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
