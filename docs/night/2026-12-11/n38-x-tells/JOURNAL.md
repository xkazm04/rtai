## Design note

**00:19–00:54 CET, 12 Dec.** On 4b54d4c75 I can see Torque attack. I can't see whether
to parry him. Look at humanduel seed 1 at movie frames 847 and 905. Same profile, right arm
drawn behind him in both. The first is a cross that defeats a parry, the second is a jab a
parry turns. Facing down at frames 648 and 709 Rivet hides the centre of both bodies. The
outside edges of the silhouette and especially the high hand are what survive.

Three choices I considered.

* Cue by sparks alone. Cheap but the player already has a bright blade arc to ignore, and
  the owner's test is whether the body does the work.
* Cut the hand out of each facing and move it. The near forearm overlaps the chest in
  the tucked cell. Moving it would leave either a second arm or a hole.
* **Pose from the sole up.** Use the four existing attack drawings, the turn between
  facings, and load the weight onto a different leg or shoulder early. Pull in for a jab,
  throw the rear shoulder out for a cross, twist before a whirl. Keep the outside contour
  readable even on a hit. Spend the rest of the tell on tension, then show the release
  at the actual lock and a visible recovery. Try a small glint on the moving part once
  the black silhouettes alone separate. No more time on the clock.

First measure the body in isolation. For each of eight facings at the same ground point
compare all 36 attack pairs at tick 9 by the fraction of the union of their opaque pixels
belonging to just one silhouette. No colour, dust, gait, hit flash, camera translation or
glints. Track the worst pair too. Also check the film at play scale. Different masks don't
prove that anyone can name them. The bots read state, never pixels.

### Baseline

One governed job, seeds 1–3, duel kit, stance, brain on, auto zones off. All 15 runs clean
of script errors. Used the common command's 14,400 frames. Last night's 160 s cut differs.
All three huggers still lose at 160 s and win late at 169.3–182.3 s. Leave the ward alone for
now. The duel mean was 61.6 s, humanduel 81.1 s with five deaths. Evidence in
evidence/bosses/n38-base-torque.json. Film at 48 px/m with the ordinary boss camera,
humanduel 1, 6,000 frames. All nine rows appeared.

* 54/54 tells on attack row 0 at tick 9, so at fixed facing and gait every pair ties.
  1,613/1,690 adjacent wind-up steps (95.4%) kept the same sheet and row. That's cell
  reuse, not a measure of whole body motion. 124/1,744 wind-up and 50/113 held ticks
  show hit cells, including 19 of the 20 ticks in the first hold. The proxy keeps the
  previous hurt tick, which can still be live when a tell starts.
* IDLE, inside 3.4 m, position exactly unchanged from previous tick on 75/5,232 ticks
  before defeat (includes earned openings). Idle by itself is a bad proxy for feet.
* The half-time drawing change in TorqueCard is unrelated to lock. Brain and his own
  read opener both lock led rows immediately. The spin's travel starts then too.
  Check the real target contract separately before changing any aim. The hero already
  gets punished for missing a read. No hp, damage or tell-duration changes.

## C1 • 00:19–01:08 • Read the high hand

Set the pose by tick 7 around planted feet. A tucked, high jab and the wide, low cross make
different outside contours over Rivet's head. Loaded in the same gameplay card that the game
uses, all 288 tick-9 comparisons on the unmodified game gave 0.0000. Now the mean is 0.6836,
minimum 0.3323 (burst/wall-kick looking right). The brain-off control still gives 0.0000.
Masks use raw sheet alpha >= 0.5 inverse sampled through the card transform on a 32 px/m grid.
Threshold 0.25 for each pair. The two 6,000-frame base probes with zones off/on were identical.

In the 1,450-frame repeat, the hand reaching well out behind him at frames 648 and 847
reads against the lot while the jab at 709 and 905 is compact even in overlap. The spin
already winds backwards by frame 1051. Hit cells cover zero of 441 wind-up ticks. The cost
is visible too. The crouch keeps loading, but he stays in one drawing through every tell
in this excerpt. There is still no clear release beat. Next, put the load on the real
tracking clock and carry it through recovery. No sim edit in C1.

01:26. Changed units 60/60. The first lint flagged a six-line excess over the soft
cap. Moved the old attack-row selection to TorquePose and repeated both checks. 60/60
and all 22 lint checks green. Earlier test caught a reserved _set method name, now
_load_weight. Zone on/off films saved as before_on.mp4 and before_off.mp4.
