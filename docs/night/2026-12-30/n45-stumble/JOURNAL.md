# n45 stumble: journal

**Seen (02:13, `solid_lab --lab=walk_man_side`, a normal launch).** Rivet walks into a cop at 6.75 m/s. The cop is
moved up to 0.6 m in about 0.1 s and keeps aiming with both hands, knees and cap unmoved. Worst: nothing on his
body says that anyone touched him; the picture of him is simply somewhere else.

**What will be different.** He is thrown on one heel with his arms up, steps back, catches himself wide-legged, and
comes up (about 0.45 s). The boot that carries him stays on its spot. One can tell by a still picture alone, and by
the centimetres his planted boot travels while it is down.

**The brief's pointer was wrong:** `squad_shoulder.gd` is the squad's formation (walking at a shield bearer's
shoulder). The shove is `SolidPress._shove`. A sprint is a tackle and already plays the drawn knockdown.

## Who is shoved (`dev/shove_lab/shove_census.tscn`, waves 1-2 or 1-3, eight fights)

- 23 of 24 shoves are the patrol cop, one a pouncer. The early waves are nearly all patrol cops, so this says
  little about later ones.
- A shove lasts 1 to 7 ticks and moves him 0.03 to 0.66 m. 11 of the 24 are under 0.1 m: a brush, no stumble.
- He is mostly shoved sideways to where he looks (median turn 97 degrees), so he cannot simply be drawn
  falling back along his own facing.

## What was built, what lost

- **Way 1, kept:** four new drawings a facing (jolt, step, wide catch, way up), 3 images of the 6 allowed, no retry.
  Each boot that comes down is locked to its spot; the body is sheared after the man's true place.
- **Way 2, lost:** the wound's own thrown-back cells played on the shove. No new art, but he clutches his belly, the
  pistol vanishes and comes back, and he slides 136 to 178 cm on his feet (`lab_rival.mp4`).
- He first came up facing the shove and then popped round to his aim. The last drawing is now in his own facing.

## The staged shove from four sides (`shove_lab`, planted boot, cm slid while one drawing is held)

| he looks | off | on | wound cells |
|---|---|---|---|
| left | 12.3 | 0.0 | 136.3 |
| up | 18.6 | 0.0 | 178.4 |
| down | 19.0 | 0.0 | 166.1 |
| right | 17.2 | 0.0 | 166.9 |

The "on" figure is read at the point the drawing is locked to; the unit test checks the drawn sole itself.

## Two readers who were told nothing (stills in a strip)

- Off: "unsure whether he was knocked at all"; no stagger, no flailing arms, no step.
- On, first version: bumped, drops into a wide low squat with his arms out, "about 75 %" sure he is knocked off
  balance and catches himself; but the squat stood still for three frames and "could also read as a deliberate
  crouch". So the knees now give and push up, the shoulders swing on and back, and the hold is shorter.
- A second reader on that version: a squat "held, symmetrical", only 45 % that it is a stumble. So the jolt and the step
  now have 14 of the 27 ticks, the catch 7, and a shove up or down the screen tips his shoulders to one side.
- A third reader on the final version (strip that follows the man): "shoulders him aside, so he stumbles with his arms
  flung out, catches his balance in a low wide-legged squat, and then gets back into a ready stance", 80 %. The squat
  is still named as what could mislead. A fourth reader on the same strip with the switch off also guessed "a brief
  stumble", 70 %, or a duck, because Rivet's legs hide him.

## Only drawn

Gauntlet, rushing bot, seed 60, windowed: a running hash of the stage's state is the same off and on at tick 2160
(386054887), with 0 and 2 stumbles drawn (`shove_census --census-out`).
