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
