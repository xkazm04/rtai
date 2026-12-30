# n45 bystander-steps: journal

## Before writing anything (06:50 to 07:00)
- **Seen** (scene doctor's stills, `city_findings.jpg`, dock): bystanders dragged 1.7 to 2.4 m in their standing drawing,
  one still reading the paper, as Rivet walks past.
- **Cause**, read and worked out: `StreetPerson._walk` sets him straight onto a goal within 5 px (`NEAR_PX`), and
  `StreetEnv.aside` moves that goal with Rivet every tick. Rivet covers about 4.3 px a tick at 8 m/s, so he is never
  more than 5 px off it: he is carried, and `pose` is never set to walk.
- **Worst thing about it:** it is the one moment a passer-by notices Rivet, and it reads as ice.
- **Different:** a spot is chosen once and walked to with the walk drawings; he turns to Rivet there and walks back.
  Told by the doctor (no glide of a bystander) and by a film of Rivet along a full pavement.

## Earlier work
- `docs/decisions.md` 2026-12-22: bystanders keep 2.4 m from Rivet (one inside the claw's reach reads as a target). Kept
  for Rivet standing. A walker cannot keep it from a runner: on the move he steps out of the line instead.
- n43-street report: draw only, no RNG; its tests. n45 frame-cost: nothing new in `StreetCast._draw`.

## Items 2 and 3 (07:10 to 08:12)
- Both are the city crowd, not the street's bystanders. Vanishing: the sim's 8 s despawn (ticks 71 -> 552, 437 -> 918).
  Frozen step: the cower's knee tuck stops the walk phase while the sim runs the person.
- Two ways for the dead: a longer despawn in the sim (native code and digests) lost to keeping the drawing in the view.
- Seen: the same body before and after both ticks; in the dodge, steps where there was a carried stand. Seen too: on a
  1.25 m strip one passer-by ends right beside Rivet.

## Second round (09:12 on), after Athena's look at the dodge stills
- Fault: a man stepped into Rivet's line and ended under them. Cause: the side with more room was chosen, even across.
- Counted headless on the real world boot (dock, seeds 1-3, 6.8 m/s): more than 5 ticks under 0.6 m, switch off 6/8/6,
  first version 4/6/4, now 0/0/0. The unit harness runs pre-night rules: without the shipped defaults Rivet "walks" at 25 m/s.
- Gauntlet: nobody gives way (3 seeds headless, closest 3.6 m); seed 1's two films are identical to the pixel.
- Seed 3, dock and chase: passer-by glides 4 and 1 with the switch off, none with it on. Seeds 1-2 keep round one's numbers.
- Full unit 8943 passed, 0 failed, 3 skipped; scenarios `--changed=int-n45` 27 passed.
