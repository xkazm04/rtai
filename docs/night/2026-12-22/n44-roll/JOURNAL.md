# n44 roll: journal

## Design note (10:25)

What I saw (code and the shipped cell; the film of it is in cycle 1):

1. One drawing for every direction: an egg with a visor, no arms, no legs. Whatever way he dodges he
   turns into another object and back.
2. That egg is a flat card spun once round its bottom edge, so it wheels like a coin, against the
   ground instead of over it. Away from and toward the camera it spins sideways, which no roll does.
3. The speed starts at 17 m/s on the first tick and ends at nothing: he is shot off, then brakes on
   his face, then walks. His sprint is 9.3.

**Prediction.** The gain is the silhouette: hand down, boots over, one knee, and it will be plainest
sideways, weakest straight away from the camera (his helmet hides him). How to tell: someone told
nothing says "he rolls" from a strip, and no frame shows him without a head, two arms and two legs.
The speed curve is what I am least sure of: a gentler start may cost him blows.

**Method.** A jointed dummy with Rivet's proportions, seen by the two cameras his run is drawn in,
gives the poses first (animatic, in the real game through the same player), then is the pose guide
the drawings are painted over. So a cell's contact point is known, not guessed.

## RivetDodge, the shared player (10:35)

`features/characters/rivet_dodge.gd`, `rivet_dodge_move.gd`, `data/tables/rivet_dodge.json` (its `doc`
says what every number means). For `slide`: add one row **before** `roll` (the first row whose flag is
on and whose strip exists is drawn), put `rivet_slide.png` under `art/view/p55` and `p70`, done: no
code. `RivetDodge.age(rig)` is the tick since the press (-1 outside), for sparks and dust. Poses may run past
tick 22 over the recovery; a strike, a shot or the guard ends them. To film it:
`halves_course.tscn --act=roll --flag=--slide-n44 --pair --sheets=<dir>` (`--change=press` = from a stand).
