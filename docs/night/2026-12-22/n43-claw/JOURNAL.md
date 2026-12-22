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
