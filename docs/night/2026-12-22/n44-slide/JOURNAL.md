# n44 slide: journal

## Design note (10:30)

What I saw, today's roll in `halves_course --act=dodge` (new act), eight headings, both pitches, one crop every third tick:

1. **He sinks into the road.** The ball turns about his boots, not about its own middle, so at half
   the roll it hangs upside down below the street, 0.8 m under where he stands, and swings back up.
2. **No robot.** One egg without arms or legs, the same for all eight directions, with white motion
   arcs painted into it. He is gone for 22 ticks and then stands there, whole.
3. **A dead stop.** The curve ends at 0 m/s and the recovery starts again at 3.4: he halts, then goes.

**Prediction.** The gain will be largest sideways and on the diagonals, where the body makes one long
low line; smallest straight away from the camera, where the helmet covers the rest. Test: a reader
who is told nothing says "he slides", and he can be followed through the whole move. The risk is the
opposite of the roll's: a held pose that glides like a cut-out if the road does not answer it.

## Animatic: two slides, 62 px/m, eight directions, both pitches, true speed

`gtai-art/n44-slide/mannequin.py`: his build as posed 3D balls and tubes, right ground projection.

- **A, hip slide** (`animatic_hip.mp4`): feet first on the claw-side hip, claw trailing on the road.
- **B, skid** (`animatic_skid.mp4`): side-on on both boots, claw down, three points on the road.

**A kept.** From this height B's crouch lies under his own helmet: in five of eight directions it
reads as a man sitting. A makes the figure half as long again as it is tall, so the shape itself
says low. Side lean varies by direction (`SIDE`), or straight diagonals foreshorten to a lump.

**Speed.** `f(u) = (1+c)u - cu^2` over the same 3.2 m and 22 ticks. Today c = 1 (stops dead). With
c = 0.6 he leaves the slide at 3.5 m/s, the recovery's own 3.4: constant braking, no halt.

The mannequin sheets are also the pose guides for the drawings (Ref 2), his run the model (Ref 1).

## Cycle 1 (10:20 to 10:55): drawn, in the game, on film

- 16 cells a sheet (drop, slide, brake, rise in four facings), front and back, both pitches, painted over
  my clay mannequin. 4 calls. The street's two were right at once.
- Boss pitch, back facings: the rise had its arms swapped and the collar hung like cloth. Drawn again, then
  the front for the collar (calls 5 and 6).
- On film the feet were wrong, not the drawings: he sank a boot's height into the road as he dropped and
  hopped as he rose, because a run stands on its lowest sole and my cells on the middle of the pose. The
  packer now raises the upright poses; the slide itself stays where it was measured.
- He came out of the slide into the walk, upright for four ticks, then ran: the recovery holds him under
  the run's threshold. Out of a slide his stride is now the run, on its lowest step.
- Dust read as a string of beads: one merged plume. Sparks flew beside the claw: read off the cells by eye.

## Cycle 2 (11:25): the director's two faults (collar, metal)

- Metal, helmet median against `rivet_level.json` (lane stand): street within 3 %, boss pitch within 4 %,
  every facing. The dullness at the boss pitch was the missing pale edges, not the shade.
- Collar: the street's is his flat band. The boss pitch's was a twisted rope, and my own words had made it:
  I had asked for "a torus, round like a rubber tyre in section". Drawn again (calls 7 and 8, the last):
  flat, straight edges, broad near-black stripes. From behind it stands out a little wider than on his run.
- **For `roll`, what worked** (`gtai-art/n44-slide/r3/`, `jobs.json` and `refs/`): not a new drawing but an
  *edit*: Ref 1 = the finished sheet ("paint it again, figure for figure, correct only two things"), Ref 2 =
  head and chest of his run enlarged, in stand's levelled metal (`collar_front_55.png`,
  `collar_back_55.png`: ready to use). Words: "a FLAT, WIDE, RIGID SHEET-METAL BAND like a barrel hoop,
  crisp straight-cut upper and lower edge, no roundness; FEW, BROAD, STRAIGHT stripes, orange and
  NEAR-BLACK, five to seven across the front" and "the finish of Ref 2: pale worn highlights along the plate
  edges". Do not say ring, torus, pipe or flange. All sixteen figures kept their poses to the pixel (the
  packer found the same ground points), so nothing had to be measured again. Add "no wider than the
  shoulders, no pointed corners" for figures seen from behind.
- Rejected: laying the run's own collar over the painted one in the packer. Tried on 32 cells; the bend
  differs from pose to pose and it tore.

## Cycle 3 (11:45 to 12:15): the pace, the way out, a shot out of it

- Pace in (roll's table, my row first): 13.7 m/s on the first tick, 3.7 on the last, still 3.2 m in 22.
- Coming out he stood on a flight cell of the run while the recovery held him back: a man hanging in the
  air. The rise is now held to the end of the recovery (3, 13, 6, 9 ticks), unfolding by an eighth, and the
  run takes over on its lowest step with the same arm back. Head height no longer jumps.
- Looked at frame by frame: out of a run, from a stand, with a pistol (gone while he slides, back in his
  hand on the first step), a shot fired two ticks after the slide (the rise is cut, the gun is there on the
  same frame). A claw press on the recovery's last tick starts on the same frame as today, and his body runs
  straight into it.
- Against Torque with a bot that dodges every blow to the left (`dev/boss_mind/mind_take.tscn`,
  `GTAI_MIND_PLAN=left`): he goes out flat from under the cannon arm while it swings over him. This is the
  picture the brief asked for.

**The picture to judge (13:30):** `C:\Users\kazda\kiro\gtai-masters\n44\slide\strip.png`. Real frames, play size,
every second tick from the press; today's roll over the slide, going right, toward us and away; the street
first, then the boss pitch. One line: *today a ball with stripes, now a robot going under a blow feet first;
plainest sideways, weakest straight away, where his helmet hides the leg.*

## Cycle 4 (12:25): the blind reader

One helper, the street strip (right, toward us, away), told nothing: "a low, feet-first slide on his side, one
hand dragging and sparking behind him, then starts to get up"; "drops into a slide with one boot out in front";
"drops low and slides away from us". Three of three say slide: pass. Sure sideways, fairly sure for the others.
What it called wrong, and what I did:

- "Frozen, like a sticker being dragged": he now rocks 8 degrees from his back toward his boot over the
  slide, is drawn out 6 % while he is fast, and rattles.
- "The shadow all but disappears": it now stays as long as he lies.
- "Two styles of dust, a column like smoke": fresh dust keeps its ink, old dust thins out as the game's does.
- "Sparks hang like straw": lower and shorter.
- Not fixed: straight away from us the leading leg is a stub behind his shoulder. That is the drawing, and my
  eight image calls are spent.

## Cycle 5 (12:50 to 13:15): the collar from behind, the exit, the bots

- Judged at 1.4 times play size, the boss pitch's collar from behind was a cape with a pointed corner. No calls left, so
  the packer draws the picture together round the band (0.80 of its width, 0.66 of its height, the back and
  the arms follow) and cuts the trailing corner square: `tools/art/rivet_slide_collar.py`. It is a rigid ring now.
  Only the four back facings at the boss pitch needed it.
- Helmet against the run of the same facing (rivet_hips' circle): street 0.94 to 1.09, boss pitch 0.95 to 1.06. One facing
  (street, left) measured 0.83; there the circle fits the run's helmet badly, and laid side by side they are alike.
- Lane roll's exit (`exit_cols`: the run's column that goes on from the last drawing, and the run instead of the walk
  for 12 ticks) does what my own two lines did; mine are gone, `rivet_walk.gd` is as on main again. The slide leaves
  into the low flight cell with the same arm back, not into roll's tall push-off: his head does not jump.
- His sheet is loaded with his other strips before the first dodge, not on it.
- Bots, off (lane roll's runs, same base and seeds) to on. Gauntlet, 20 seeds: hits taken 688 to 675 (a run -0.65,
  standard error 2.07), damage 1671 to 1566, deaths 0 and 0. King, 20 seeds for each of two bots that dodge left or right:
  hits 1248 to 1252 (+0.10, 0.24), damage 18360 to 18082, deaths 164 to 162. All 60 fights differ in their state hash,
  so the flag was on. No difference to be seen: the speed curve costs and gives nothing.

## Cycle 6 (14:00 to 14:20): main's way over the ground after all

With the flag as the default (`default` on and `kind` arm) three scenarios went red under my softer speed curve: `moves_fuzz`
(its random tape no longer reached a vault), `prologue_pilot` (every pinned run moved) and `prologue_handover` (seed 7
ran out of its 300 s). Lane roll had found the same: a softer curve has covered less when the safe ticks end. Mine
81 %, main 90 %, so he stood 0.3 m nearer to the blow. Shipped yard, seeds 100 to 139, main to the softer curve: deaths
3 to 6, runs with a death 2 to 4, all runs end. Few deaths, so not proven, but it points the wrong way and
buys only looks.

So the curve is gone and the poses are timed to main's: 3 ticks drop, 11 slide, 5 brake, 9 rise. It costs nothing: main's
ease-out is an even braking, which is what a skid does. He is down for the safe ticks, his boot bites at 6 m/s,
and he gets up as he stops. The flag now only draws (`sim` is false in its row).

The bots' table in cycle 5 belongs to the retired curve.

## Cycle 7 (14:24 to 14:35): the second blind reader

A second helper, told nothing, six clips (street and boss pitch; sideways, toward us, away): "runs, drops into a low
feet-first slide with one hand scraping sparks and grooves, pushes up and runs on", for all six. Sure for the boss
pitch sideways and toward us, fairly sure for the street sideways and toward us and the boss pitch away, "fairly to guess" for the street
away. The collar in the slide: "a stiff ring" from the side and behind; toward us at the boss pitch it still reads
as folded cloth to him, in the run as well as in the braking pose.

- "Flips from leaning back to lunging forward": the brake now tips on over the boot and the rise starts tipped back
  (6 degrees each), so one leads into the other. Still two drawings.
- "The long shadow barely changes when he lies down": at the boss pitch it is now half as long.
- Not fixed, drawings: straight toward us on the street the rise is a head on one leg; the slide's metal and build differ from the
  run's, most of all away from us at the boss pitch, where the run itself is olive (lane stand evens the runs out).

## Cycle 8 (14:41 to 15:32): the merges

- n44-roll dropped its speed list too; `RollPace` is out of this branch, and the slide's test asks main's own ease-out.
- int-n44 (seen, impact, stand) merged. Slide and stand filmed together, sideways both ways, away, up-left, at both
  pitches: his metal and build carry from the slide into the run, but for straight away at the boss pitch (run greyer).
