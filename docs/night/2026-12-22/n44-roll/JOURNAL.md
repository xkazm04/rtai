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

### For `slide` too: draw over a dummy

`tools/art/rivet_roll/` (`dummy.py` the jointed dummy, `poses.py`, `guide.py` the green 4 x 2 pose guide,
`prompts.py` the wording). With the guide as Ref 2 the image model painted Rivet over it almost to the
pixel (silhouette overlap 0.81 to 0.94, right the first time, 5 of 5), and `pack.py` then knows each
cell's ground point from the dummy.

## Cycle 1 (10:50): the animatic, then the street's five directions drawn

- Before, on film: worse than I read in the code. The egg swings *under* the road for half the roll and
  has drawn motion arcs round it.
- The dummy in the real game (eight poses, both pitches, eight directions) read as a roll at once; only
  then drawn. Street: `right front back fright bright`, 5 calls, all kept.
- Pace: 5.8 m/s on the first tick, 12.8 at the most (tick 4), 4 at the end, still 3.2 m in 22 ticks
  (before: 17 m/s on tick 1, nothing at the end). Bots not run yet.

## Cycle 2 (11:00): the boss pitch drawn, the road answers

- `right front back fright bright` at the boss pitch: 5 calls, all kept (10 of 14 used).
- The old roll threw a puff at the press and another at the landing. A drawn dodge names its own touches
  (rivet_dodge.json `touches`): dust behind the push-off, a little to both sides and one quiet thud under
  the shoulder, dust ahead of the boots. `slide`: your boot and claw can be rows there.

## Cycle 3 (11:20 to 11:45): the same robot all the way round

A reader who was told nothing (three strips, right, toward us, away): "dives into a forward roll", "ducks
its head, somersaults, lands on its seat", "tips over into a roll". Pass. What he and the director called
wrong, and what I did:

- The collar was a rope. `tools/art/rivet_roll/collar.py` draws a real flat band round the dummy's neck,
  same camera, hidden by the same parts of him, and lays it over the painted tube.
- The metal was flatter than the run's. `pack.py` now matches dark, middle and light tones to the walk and
  run as the game draws them, not only the median.
- Ten weak cells drawn again at another moment of the turn: the push-off toward us shows visor, fist and
  boot; the dive is long instead of a knot; from behind, both boots trail toward us; the helmet no longer
  vanishes under him.
- Facing left he is drawn, not mirrored: hose near, claw far. Down-left and up-left are still mirrored.
- 14 of 14 image calls used, none thrown away.

**Losing rival:** a straight somersault over the crown, same dummy, same eight moments. Sideways it is as
good. Toward us and away it stands on its head on the spot for three poses, the limbs hidden behind the
helmet: at play size a ball that changes its spots, which is what we have today.
(`gtai-art/n44-roll/work/rival_vs_own.png`)

**The picture to judge (13:30):** `C:\Users\kazda\kiro\gtai-masters\n44\roll\strip.png`. Images stay out of
git (LFS), so it lives with the takes. Real frames, play size, today's roll over the new one: right, toward
us, away; then the boss pitch.

Bots, gauntlet, 20 seeds, average bot, four waves (`dev/rivet_motion/dodge_bots.tscn`), off to on: hits
taken 688 to 710, damage 1671 to 1716, deaths 0 and 0. A run differs by +1.1 hits, standard error 1.5:
no difference to be seen.
