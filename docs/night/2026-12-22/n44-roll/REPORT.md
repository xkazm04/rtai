# n44 roll: report

On main a dodge turns Rivet into a ball that wheels under the road and turns back. Now he pushes off with a hand
out, drops a shoulder with the helmet tucked aside, goes over his back with the boots in the air, comes up on one knee
and drives off into his run, the same robot in the same size and metal from run to run. Drawn for eight ways at the
street and the boss pitch; dust where he touches, one quiet thud under the shoulder.

**Verdict: good enough to replace today's roll.** A fresh reader who was told nothing said of the four
strips "dives into a forward roll", "tumbles over his head", "somersaults", "rolls, gets up". I would not fall back to the slide on the drawings' account. What a
person has to say is how it feels under the thumb; nobody has played it yet.

**Prediction** (journal, 10:25): the gain is the silhouette, plainest sideways, weakest straight away from us; a new
speed curve may cost him blows. The first held: away is weaker but reads. The second is not shown either way; the curve is out.

See it: `node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=roll --sprint --span=39 --view=tilt70 --roll-n44=on`
(`--view=tilt` the boss pitch, `--change=press` from a stand). To play it: the arena or the gauntlet with `--roll-n44=on`.
Takes: `C:\Users\kazda\kiro\gtai-masters\n44\roll\` (`strip.png` first).

## What landed

- `1855798cd` `RivetDodge`, the player for a drawn dodge (also under lane slide)
- `e46f31712` the roll drawn for both pitches, his pace through it, dust and thud
- `4687079a8` one robot all the way round: flat hazard band, ten weak cells drawn again, left drawn and not mirrored
- `928daf852` out of the lunge straight into his stride; size and metal levelled to the run, facing by facing
- `59291e551` the arena and the film tools take the flag
- `0f98e4a8c` the roll's sheet is loaded before the first dodge
- `2657970a4` the roll keeps main's speed and safety, its poses are timed to it

**Rival that lost:** a straight somersault over the crown, same clay dummy, street, seed and camera
(`rival_over_own.png`). Sideways as good; toward us and away a round thing turning on one axis, which is what we have.
**Reverted:** my own speed curve and its code (below). Replaced on the way: a tube for a collar, one mean metal for all facings, a last pose of 6 ticks.
Images: 14 of 14 calls.

## The dodge itself is main's

Distance (3.2 m), 22 ticks, untouchable on ticks 2 to 14, recovery 10, cooldown 8 and now the speed curve too: with the flag
on nothing in the simulation moves, only what is drawn, the dust and the thud. Checked on the finished
build: the prologue pilot ends with the same bytes as with the flag off on 40 of 40 seeds (100-139).

I first gave him a softer start. When his untouchable ticks end he had then covered 80 % of the way, on main 90 %, so he stood 0.3 m
nearer to what he rolled from. The prologue pilot on the shipped yard:

| speed curve | seeds 100-139: deaths, endless runs | seeds 200-319: deaths, endless runs |
|---|---|---|
| main's (kept) | 3, 0 of 40 | 25, 0 of 120 |
| mine (out) | 11 (6 in one seed), 0 of 40 | 28, 0 of 120 |
| mine, back on main's curve from tick 5 (out) | not run | not run |

The first 40 seeds looked like harm; 120 fresh ones do not confirm it (10 runs with a death in both; 0.03 deaths a run more,
standard error 0.06). So mine is not shown to be harder. It is out because main's looks as good with the poses timed to it, and moves nothing.

So the poses were timed again to main's curve (2, 2, 3, 3, 3, 4, 4, 4 ticks; about the same way per pose as before). I took main's curve and the third one
right, toward us and away at both pitches with the camera still and laid the frames side by side, one every 2 ticks: knee and boots
stay on their spot in both and I saw no difference, so main's was taken. `rival_over_own.png` was shot on the old curve.

Two more checks of my curve: 20 gauntlet runs (hits 688 to 710, deaths 0 to 0) and 40 King fights (hits 1248 to 1248 by chance,
-5 with the bot rolling left, +5 right; the flag did arrive, every state hash differed) showed no harm. Those numbers belong to the curve that is out.

Size: his helmet against the run's was 1.03 to 1.14 (street) and 0.95 to 1.17 (boss pitch) by facing; each facing is now
packed at the run's size. Run to roll to run was then looked at tick by tick, all eight ways, both pitches.

## Gates

On `2657970a4`, all from this worktree:

- unit `--changed=int-n44`: 8615 passed, 0 failed, 3 skipped
- lint: 23 of 23 checks pass
- scenarios `--changed=int-n44`, flag off: 71 passed of 71
- scenarios with the row as `arm` and `on` (then set back): 47 passed of 47, `prologue_pilot`, `prologue_checkpoint`, the moves and
  the rivet ones among them. None moved, no digest moved, so nothing is harder. (With my own curve `prologue_pilot` moved.)

## Shared edits

- `rig_input.gd` one line (a dodge begins), `rivet_frames.gd` three hooks, `rivet_beats_draw.gd` one (no squash on a
  drawn dodge), `rivet_beats_view.gd` two (touches; the old puffs only without a drawn dodge), `rivet_strip_warm.gd` one (the sheet
  is loaded before the first dodge: the same change as slide's `fe698db6e`).
- `dev/prologue_yard/yard_pilot_rows.gd`: `--with=` passes game flags to each run (slide has the same change). Without it
  the tool drops them silently.
- Tables: `audio_cues.json` `roll_thud` (an existing sound, quieter and lower), `rivet_dodge.json` new.
- With slide: it has merged this branch (`2f9655527`), a trial merge back is clean and its row stays first, so with both flags on the slide is drawn. Neither
  lane changes the speed curve any more.
- With stand: two text conflicts. `dev/rivet_motion/halves_course.gd`: both added course flags, keep both.
  `rivet_strip_warm.gd`: take stand's `_add(out, RivetStand.sheet(dir + file))` in the loop and keep my dodge lines after it.
- Debt accepted: `rivet_frames.gd` 203 to 218 lines, `project/dev/rivet_motion` 2946 to 3391, `project/dev/prologue_yard` 819 to 821.

## Calls for the owner

1. **Replace today's roll with this one?** I recommend yes, after two minutes with it in hand.
2. **Slide as well?** I recommend no: one dodge that reads is enough.

## Still weak

- Toward us, the pose with both soles up (0.05 s) hides most of him behind his boots.
- Straight away from us the turn itself is short: helmet down, boots up, then his back.
- The step to the standing drawing still jumps (greyer, broader); lane stand repaints that drawing.
- Down-left and up-left are mirrored from the right, so for 25 ticks claw and drill change sides; they are folded in or
  behind him in most of those poses, plain in the push-off and the lunge.
- Nobody has played it by hand.
