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
