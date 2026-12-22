# n43 claw: journal

## Design note (00:45)

**What I saw in the running game** (`claw_yard`, a staged fight on the real gauntlet street, flag off;
take `finish_before.mp4`, trace `before.csv`):

1. *A finisher never touches the man it finishes.* Rivet lunges in, plays the same rake as any other
   swing, and stops. The victim turns once on his own spot beside him, sags and lies down. Claw to
   chest on the contact tick is 0.21 m, then 0.63 m and the claw goes home. Nobody holds anybody.
2. *One silhouette for every hit.* Jab, backhand and slam share the strike grid's three cells, so in
   a boss chain the three hits differ only in length. On the street every blow is the same rake.
3. *The crescent and the ring are the picture.* On the contact frame a white crescent and a ring lie
   over the pair and sell a slash even where the claw should be closing on a neck.

**Prediction.** The hold will do more for the fight than the distinct hits: it changes what the
finisher *means* (I have him), at a moment the player already waits for. The distinct hits will read
only in boss duels, where the chain is on. The risk is length: a hoist longer than about a third of a
second will feel like the game took the stick away, so the hold must let go the moment he does
anything else.

**Two rival approaches for the finisher** (same yard, seed and camera):

- A *drawn pair*: new whole-figure poses (seize, hoist, overhead, hurl) and the body hung by the neck
  on the drawn claw's measured mouth.
- B *procedural pair*: the strike grid Rivet already has, the body slid onto its claw, dragged back
  with it and flung. No new drawing.

## Drawings (3 of 6 calls)

`grab_70`, `strikes_55`, `strikes_70`: all three came out right the first time (gtai-art/n43-claw).
Packed by `tools/art/rivet_claw.py`: soles on the foot line, centred on the dome or the boots, sized
by the dome against the strike grid of the same pitch.

## Cycle 1 (01:25): the drawn pair stands

- Worst thing: the finisher touches nobody. Cause: Rivet's swing and the victim's finale are two
  pictures that never look at each other; the finale turns the body about its own feet.
- Fix: `ClawHold` (Rivet's side: seize, hoist, overhead, hurl on the arena's clock; lets go the
  moment he swings, rolls, fires or is hit) and `FinaleHold` (the body's side: hung by the neck from
  the measured mouth of the drawn claw, then an arc to the pavement, short of the next enemy in the
  fan). The kill, its tick and Rivet's freedom to move are the sim's and did not change.
- Seen on the first take (`f1`, four facings): a cop and a thug are plainly *held* in the front and
  three-quarter facings. In the side facing the claw hides the cop: grip moved down to the chest and
  the overhead hold up onto the hands (not yet filmed).
- Trap for the next reader: the yard's wave is a foe-lab wave, so `StreetFinales` was off in it and
  the first "before" take was wrong. The yard now marks its wave as an ordinary one.
- `RivetBlow`: backhand and slam have their own drawings by the chain's hit; the street's one rake
  alternates jab and backhand (picture only). Not filmed yet.

## Cycle 2 - the backhand's own contact picture, and blows on running legs

- Worst thing (found by the director on `poses_p55.png`, true at p70 too): the backhand went through
  the target on the strike grid's own cell, so the frame hit-stop holds was the jab's.
- Fix: a fifth row, HIT, in both `rivet_blows.png` (drawings 4 and 5 of 6, first try each). He stands
  tall and side-on, the back of the shut claw leads, the hose goes straight out behind: one line from
  drill to fist, against the jab's low lunge with open jaws. It shows for 2.5 ticks from the contact
  tick (longer under hit-stop), then the claw ends flung wide.
- Cost, to judge in motion: the claw is a closed fist for those ticks.
- Merged `n43-halves`: coil, hit, wide and raise, and the hold's hoist and overhead, have leg cuts, so
  they ride his stride. Seize, hurl and slam-down stay whole and planted.
- The thrown body lands with the game's own thud (`body_fall`, machines `impact_wreck_thud`).

## Cycle 3 (02:35) - rivals judged on the same seed and camera; the throw

- **A kept, B lost.** `finish_rival_b.mp4` against the eight-facing take of A. B's numbers are as good
  (body 0.06 m from the claw for 8 ticks), but nobody holds anything: Rivet is bowed over the strike
  cell and the man floats before him under the flash. A shows a grip, a lift and a throw in all eight.
- A, claw to body per tick: 0.21 m on the contact tick, 0.06 m seize and hoist, 0.12 m overhead at
  most (main: 0.21 m, then 0.63 m, the man never leaves his spot).
- Faults found on A and fixed: (1) on the first throw tick the claw was already forward and the body
  still overhead (2.0 m apart): the body now rides the claw down for 3 ticks and leaves from it;
  (2) the impact beat's 14 % pop made him grow while he gripped: he keeps his size in the grab
  poses; (3) one tick of the slam drawing flashed after the throw: the throw's pose outlasts the clip.
- Rake: jab and backhand alternate with opposite swooshes; swing count and ticks as on main.
- Boss chain (`--duel-kit=on`, p55): on main its three hits play the same three cells. Now jab,
  backhand and slam have their own wind-up, contact and end on the same ticks. Fault fixed: the
  street's alternation leaked into the chain's first hit; a chain always opens on the jab.

## Cycle 4 (03:10) - out of the yard: the hold in ordinary play

- `--yard=play`: the real gauntlet waves with the duelling bot, nothing staged, traced the same way.
- Worst thing: a winch hung 1.9 m above the claw, a contractor 0.37 m beside it. Cause: the body was
  hung from the fighter's sim position; its drawing stood elsewhere (a stagger shoves the card, a
  winch's card has its origin higher). Fix: it hangs from where the drawing stood. In the grip now
  0.09 m and 0.07 m, same seed.
- Also fixed: a victim whose drawing cannot be carried no longer leaves Rivet miming a hold; a hold
  dropped because he was hit could come back 20 ticks later (my own bug from cycle 3).
- Seeds 7, 11, 23, six waves each: 25 finishers, 24 gripped, the largest gap in the grip 0.14 m; one
  dropped on its first tick (he was hit). Ten kinds of enemy. In a herd he finishes one every 14
  ticks or so (seed 23: nine in 140 ticks): each new swing lets the last man fly.
- The throw looked like a drop (0.4 m in six ticks): now fastest off the claw, 2.8 m instead of 2.0.
- Slip of mine: the two backhand drawings were made without sourcing `gov/env.sh`, so they did not
  take the shared image lock. Both came out; no other lane reported a clash.

## Cycle 5 (04:20) - the grab's own effects hid the grab

- Worst thing (the director's finding on `crowd_after.mp4`, and plain in my strips): for the first
  six ticks the finisher's ring, stars, flare and sparks lay over the claw and the man in it.
- Fix: marks born while he holds, within 4.5 m, are drawn on the street under the bodies
  (`HoldMarks`; one changed line each in `StanceMarks` and `ImpactFx`). The other way, starting them
  at the throw, was not built: the ring would show 16 ticks after it took its stance from the crowd.
- The throw's whip takes one tick instead of two (body to claw 2.1 and 1.5 m before, one tick of
  1.4 m now), then he is back in the claw as it opens.
- Merged halves 6793e30f7 (one size for every action sheet). Its tool misread my raised-arm cells
  (0.83 to 1.59), so the spec states them: street sheets 1.14, boss sheet 0.99 to 1.17 a row. Its
  correction also took the boss pitch's 1.15 strip factor off my sheet, which never had it: fixed.
- With him smaller the hold still closes: largest gap in the grip 0.14 m in eight facings.
- Honest limit of that number: the code puts the neck on the drawn grip point, so it proves the two
  are drawn together, not that it looks held. The films are the test of that.

## Cycle 6 (05:15) - what the hit-stop really froze

- Worst thing (looking for the director's question, does the claw still reach): facing the camera the
  backhand did not touch the man in front of him. The trace: the sim's hit lands on tick 5 of the
  swing and the hit-stop holds the *next* picture (tick 199, seven frames of film), where the fist
  had already given way to the flung-open follow-through. My "2.5 ticks" of cycle 2 was one short.
- Fix: 3.5 ticks, as long as the jab's own contact cell; a test pins the frozen frame.
- The slam's chop line and the three claw rakes no longer cross a man he has just seized.
- Found for halves, not touched here: its size correction matches strikes to his run, but his
  standing strip is painted larger than his run, so he shrank into every blow thrown standing.
- Correction to my own numbers: the yard's 1.72 m is not the end of the reach. A body is 0.45 m, the
  claw 1.4 m: the edge is 1.85 m.

## Close (06:30)

- `reach.png`: both blows in eight facings on the frozen frame, man at 1.84 m of 1.85, main above mine.
  It touches in the five facings where it is in view; the three away from the camera cannot be judged; no lunge and no longer arc was needed.
- Real waves again on the final code with halves on, seeds 7, 11, 23: 25 finishers, 24 gripped, 0.14 m.
- Takes shot before the marks fix were shot again; `frames.json` lists every file.
- Left as found: off a parry its teal ring and star overlap the first frames of the grab.
