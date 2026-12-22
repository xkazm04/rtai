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

**The picture to judge (13:30):** `C:\Users\kazda\kiro\gtai-masters\n44\roll\strip.png`. A small copy is
`strip.png` beside this file. Real frames, play size, today's roll over the new one: right, toward
us, away; then the boss pitch.

Bots, gauntlet, 20 seeds, average bot, four waves (`dev/rivet_motion/dodge_bots.tscn`), off to on: hits
taken 688 to 710, damage 1671 to 1716, deaths 0 and 0. A run differs by +1.1 hits, standard error 1.5:
no difference to be seen.

## Cycle 4 (11:45 to 12:15): the way in and the way out

A second reader who was told nothing saw the new drawings at play size: "dives into a forward roll, comes up in a
crouch and runs on"; "tumbles over his head"; "somersaults and keeps running"; "rolls, gets up". So the shape is
right. What he disliked was the seam: where the run takes over he turned redder and his helmet shrank, and the last two
poses "stutter". Measured, he was right:

- The run grids are not painted at one size. With tools/art/rivet_hips.py's helmet circle, the roll's helmet was
  1.03 to 1.14 of the run's at p70 and 0.95 to 1.17 at p55, by facing. Each row is now packed at the run's size of
  its own facing (`AS_RUN` in pack.py).
- The run's metal differs by facing too (red to green 1.42 toward us, 1.67 to the right). Each row now takes the
  metal of its own facing's run (two parts) and walk (one part), not one mean for all.
- The last two poses hold 4 ticks each, not 5 and 6: 27 ticks from the press, then the run. While they hold he still
  covers about 0.27 and 0.2 m, so the planted boot now moves back under him (`along_m`) instead of sliding along.

The course started him so near the kerb that he ran into it after rolling toward or away, and stood there; he now
starts 2.5 m further back. Exits filmed (p70): a shot, a claw blow and a raised guard on tick 24 or 32 end the roll on
that tick, the pistol is gone for the roll and is back in his hand in the frame that fires; letting go of the stick
ends in his stand. No pop in any of them. The one jump left is to the standing drawing, which is greyer and broader
than run and roll alike; lane `stand` repaints it.

King, `--mode=boss --boss=king`: 40 fights an arm, 20 seeds for each of two bots (rolls every blow to his left, to
his right; neither ever swings), 90 s a fight, reborn where he dies. A hit = a tick in which his hp fell, so two
blows on one tick count once and a combo counts per blow. Off to on: left bot hits 625 to 620, damage 9166 to 9016,
deaths 82 to 80; right bot 623 to 628, 9194 to 8980, 82 to 80.

The director asked why the sum is 1248 both times. By chance: -5 and +5. The files differ in all 40 fights (state hash
of every fight, and the hit counts of 27 of them; seed 6 right goes 44 to 51, seed 16 left 29 to 40). It is also a blunt gauge: a bot
that never leaves King's reach takes what King's rhythm gives, about 31 hits a fight in either arm. The gauntlet
column is the better one: average bot, 20 runs an arm, four waves, he fights back.

## Cycle 5 (12:15 to 12:40): out of the lunge into the stride (the director's note)

After the lunge came a nearly upright figure with his legs together: the recovery holds him to 35 % speed for ten ticks,
below the run's threshold, so for five ticks the WALK's grid drew him. Now the roll's row names, for each facing and
pitch, the column of the run whose legs match the last drawing (`exit_cols`: the push-off, rear leg long, the same knee
up), his run starts there, and for 12 ticks out of a dodge the run's grid is drawn instead of the walk's, with at least 2.5
strides a second so he drives off rather than hangs in one cell. Tick by tick, all eight ways, both pitches: lunge,
push-off (3 ticks), flight (3), contact. No upright cell left. It is render only.

The rival also went through the game (same street, seed, camera and player, both as the clay dummy, p70):
`C:\Users\kazda\kiro\gtai-masters\n44\roll\rival_over_own.png`, the somersault in rows 1, 3, 5, the shoulder roll under it.
It loses where I said: toward us and away it is a round thing with everything on one axis, while the shoulder roll's
legs come over to one side and say which way he turns.

## Cycle 6 (14:05): the prologue says the pace may cost him

With the row really on (`arm` + `on`; `default` alone does nothing) 46 of 47 scenarios pass and `prologue_pilot` moves.
Shipped yard, seeds 100-139, main to roll: deaths 3 to 11 (runs with a death 2 to 4, all 40 end). Six of the 11 are one
seed, so it is weak evidence, but it points the wrong way, and there is a reason for it: when his untouchable ticks end he has
covered 80 % of the way, on main 90 %, so he stands 0.3 m nearer to what he rolled from.
Rule set before the next numbers: fresh seeds 200-319, three arms (main, this pace A, a pace B that pushes off softer but
is back on main's curve from tick 5). A goes if it is worse. B stays only if it is not worse than main. Else main's pace.

14:35. Pace A on the fresh seeds 200-319: 28 deaths in 120 runs, 10 runs with a death, none endless. The director's rule: mine is
out unless the seeds clear it plainly; between main's and B the picture decides. With the poses timed again (2, 2, 3, 3, 3, 4, 4, 4,
about the same way per pose as before) the frames of main's pace and of B side by side, camera still, right, toward and away, both
pitches, look the same: knee and boots stay on their spot. So main's pace is back, the pace code is gone and the flag no longer
moves the sim. B was stopped before its seeds ran, because it had lost on the picture.

15:10. The finished build, flag on: seeds 100-139 give the same bytes as flag off, 40 of 40. Seeds 200-319 on main's pace: 25 deaths,
10 runs with a death, none endless; pace A had 28, 10, none. So the 3 to 11 of the first 40 seeds was mostly luck, and I had
called it too early: A is not shown to be harder. It stays out because main's pace looks the same and moves nothing.
