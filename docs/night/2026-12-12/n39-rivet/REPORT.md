# n39 rivet: REPORT

## Design note, in three lines

Filmed on the base, a perfect parry changed nothing on Rivet (the reward was the boss lane's
icon), a timed parry showed less than a held block, and in the boss pitch his guard was a robot
2/3 of his size. The guard sheet already had the brace and the crouch; they never showed at the
right moment. So one small state machine (`RivetBeats`) plays what the sim just did to him on his
own body, fed from the duel's own signals, with lean, slide, pop and a collar glow as code.

**How it plays now against the base.** With `--rivet-feel=on` a parry is a pose: the cross-block
snaps up on the contact tick, he pops and shoves into the blow, and the collar goes white-hot. You
can read a perfect parry with the icons covered. The swing that takes the opening hangs on its
contact. A blow that lands throws him the way it travelled. Attack out of a held block now
swings. It is body language on the existing cells: no new art, so his silhouettes are the same
ones, moved. The counter is heavier, not different; death is still one cell.

## Flag and one command

`--rivet-feel=on` (experiment, default off, sim true; also on under `--n39=on`; `--rivet-feel=off`
wins over the umbrella). `--rivet-feel=draw` plays the body without the input half, so a
before | after runs on one tape.

```
node tools/bosses/take.mjs --boss=kronk --bot=duel --seed=1 --ticks=330 --ppm=64 --follow=mid --stills=100-140 --out=build/take -- --defence-pays=on --rivet-feel=on
```

To play it: the arena with `--boss=kronk --boss-brain=on --duel-kit=on --stance=on
--defence-pays=on --rivet-feel=on`, or the melee yard `res://dev/duel/duel.tscn --stance=on
--rivet-feel=on`.

## The ranked move list (worst first, as filmed on the base) and what changed

| # | Move | Base, as filmed | Now (flag on) | Still weak |
|---|---|---|---|---|
| 1 | Perfect parry | nothing on his body; the icon is the reward (kronk s1 t113) | cross-block at once, 16 % pop, shove into the blow, collar white-hot, 7 ticks | the same row as a plain block, only bigger and lit |
| 2 | Guard in the boss pitch | drawn at 2/3 of his size (helmet 46 px on screen against 67-71 for the cells beside it, at 64 px/m) | at his size | the fit is a factor in code; the p55 sheet itself is unchanged |
| 3 | Timed parry | less than a held block: the 7-tick lift never reaches the cross-block | cross-block on the contact tick, 7 % pop, collar flare | - |
| 4 | Heavy hit (22 hp) | no reaction while he swings; alone, one cell for every direction | thrown the way the blow travelled, weight by hp; arms flung for 15 hp and more when none of his swings runs | no directional hit cells; a hit never interrupts his swing (sim, not touched); the arms-flung row was seen for one frame only (the bots swing at once) |
| 5 | Counter (the swing that takes the opening) | an ordinary swing | pulls back, comes 0.2 m forward 8 % bigger, hangs 5 ticks on its contact cell at 14 %, collar at full | same cells as any swing |
| 6 | Death | standing, then the sprawl cell, in one frame | lands stretched, squashes, settles in 14 ticks; collar gutters out | one cell; a fall needs 2-3 drawn cells |
| 7 | Attack under a held block | the press is lost | swings; the guard returns on a new guard press | - |
| 8 | Walk in the boss pitch | turns pink copper (3 grids 27 % brighter than the rest) | levelled to the other sheets' mean | highlights still a little lighter (paint style) |
| 9 | Perfect dodge | the icon | the ball pops and its stripes flare; collar lit and a lean at the foe while the opening is live | - |
| 10 | Dodge roll | a full ball pops in, a standing cell pops out | tucks in over 5 ticks, lands low and wide for 8 | the tuck reads (dodge bot, kronk s1, t105-107); the landing is faint (t127-131): 16 % is too little once he fires out of it |
| 11 | Held block | no recoil | rocks back, slides 0.1 m, squashes; a round weighs 0.35 of a slab | - |
| 12 | Claw chain | one frame of the walk cell between two swings | strike cell held 3 ticks: the frame at t125 gone | the one after the finisher (t134) remains |
| 13 | Counter stance (READY) | none | collar pulses and he leans at the foe while the opening is live; standing with bare hands he crouches | **the crouch is not on film**: every bot swings or walks inside the opening |
| 14 | Start, stop, turn | no weight | leans the way he accelerates, up to about 8 degrees | small: 3-5 px of helmet at 32 px/m, seen only in a side-by-side crop |
| 15 | Guns, the blades, knockdown and get-up | not filmed tonight | untouched | not judged: the showcase reel's bot has no pilot, so the flag does nothing there (181 frames, off = on) |

## What landed

- `64e7d44c6` a parry, a perfect parry and the answer read on his body; the boss-pitch guard at his size
- `d92a6a41c` a round rattles him, a slab throws him; `dev/rivet_motion/frame_grab` (a png per frame of any dev scene)
- `64db134a9` attack out of a held block swings (the sim half of the flag)
- `759f938dd` his own weight in a start, stop and turn; a heavy blow flings his arms; the boss-pitch walk keeps his colour; `--rivet-feel=draw`
- `fc2b23cfa` the swing that takes the opening is the heavy one and hangs on its contact; death drops and the collar gutters out
- `c8e7499ba` no guard row is drawn over one of his strikes
- `cfe27d2b6` the dodge roll tucks in and lands with a squash
- `c3b748cbf` the beats attach for every pilot, guard or not
- `e58ef0a3f` the claw chain keeps its strike cell; the counter crouch only with bare hands
- `2d9261fc7` the parry's cross-block shows again: my own regression from `c8e7499ba` + `e58ef0a3f`
  (a swing the guard cancelled left its clip running and hid the row), found by filming at the
  game's own 32 px/m for the first time, 40 minutes before the close
- `572e69c27` the guard row override stays on the drawn Rivet (a ghost form keeps its own rows)

Masters were rebuilt on the final code after `2d9261fc7`.

Tried and dropped: letting a held guard come back by itself after an attack out of block (mash
attack and every swing ends in a fresh parry window); a slide of the corpse along the killing blow
(it left its cast shadow behind); new generated cells (0 of the 12 images used: two pitches by five
facings to match by 01:30, and the existing rows turned out to be the right poses).

## Numbers

- On the contact tick of a perfect parry the base draws the guard cell it drew the tick before
  (kronk s1, t112 -> t113); now the cross-block row, 16 % bigger, for 7 ticks, and the collar
  stays lit for as long as the opening is live.
- Guard pose in the boss pitch against the strike and walk cells (helmet width on screen at
  64 px/m, measured on the base stills): 46 px against 67-71. Now x1.5, level with them.
- Melee press under a held guard: 0 swings -> 1 (`test_guard_strike`).
- p55 walk grid mean colour: (117, 76, 59) in the sheet; times the grade (0.79, 0.83, 0.75) that
  is (92, 63, 44), the mean of his other p55 sheets. Arithmetic on the sheets, not a screen read.
- Unit tests added: 25 (`test_rivet_beats` 12, `test_rivet_beats_body` 7, `test_guard_strike` 6).

## Shared edits

None in shared code. Outside my row only: `project/data/tables/launch_flags.json` (the
`rivet_feel` row), `docs/decisions.md` (one line), `tools/debt/accepted.jsonl` (one line, through
`debt.mjs --accept-regression`: 48 dev lines for the frame grabber).
`features/characters/rivet_frames.gd` (one line) and `rivet_windup.gd` (the claw hold) are Rivet's
draw code.

## Digests and gates at the end

Run on the final tree, 00:56 - 01:13, flags off (the tests set their own):

- `node tools/lint/lint.mjs`: all 22 checks pass over 3338 GDScript files.
- `node tools/tests/run_unit.mjs --changed=main`: 2480 passed, 0 failed, 0 skipped (45 leaking
  scripts on the allowlist, none mine). The full suite was not run; the three known DLL failures
  (`test_city_cop_fire`, two of `test_city_police_run`) are outside the changed set.
- `node tools/tests/run_scenarios.mjs --changed=main`: 40 passed. **No digest moved with the flag
  off.** With `--rivet-feel=on` (or `--n39=on`) a fight where attack is pressed under a held guard
  plays differently by design; `--rivet-feel=draw` changes no sim state.
- Smoke, headless, 900 frames, `--n39=on`: the gauntlet with `--controls=legacy` and with
  `--controls=wheel --stance=on`: exit 0, SCRIPT ERROR 0.
- Debt: one accepted rise (`dev_loc` +48, the frame grabber). No file past the 200-line soft cap
  that was not already.

## Takes worth two minutes (gtai-masters/n39/rivet, best first)

1. `parry_counter_slow_before_after.mp4`: the perfect parry and the answer at 1/6 speed.
2. `parry_counter_play_zoom_before_after.mp4`: the same parry at the arena's own 32 px/m.
3. `perfect_parry_contact.png` and `counter_contact.png`: the two contact frames, before | after.
4. `street_parry_slow_before_after.mp4`: a riot baton parried in the street.
5. `hit_reaction_slow_before_after.mp4`: a 22 hp slam (the pale shape behind him is Kronk's claw).
6. `parry_counter_before_after.mp4`, `hit_reaction_before_after.mp4`, `street_parry_before_after.mp4`: the same at normal speed.
7. `street_fight_20s.mp4`: 20 s of the melee yard with the whole flag on.

## What I got wrong tonight

- Chased a "double image" of Rivet through two fixes; it was Kronk's claw behind him. The fix it
  produced (no guard row over a swing) then hid the parry's cross-block once the claw hold landed,
  and I only saw that because I finally filmed at 32 px/m. Fixed in `2d9261fc7`; every earlier
  frame-by-frame judgement in the journal was made at 64 px/m.
- My clock: I ran the first hour believing it was two hours later than it was (I guessed instead
  of reading `date`); the journal's times are corrected.

## Calls for the owner

1. **Attack out of a held block.** Now the press swings and the guard stays down until you press
   guard again. The other reading is that the guard returns by itself when the swing ends. I
   recommend the one built: the other gives a free parry window after every swing.
2. **The counter stance.** After a perfect parry, stand still with bare hands: he should crouch
   with his claws forward, collar pulsing, for as long as the boss is open. I could not film it.
   If it reads as "now", keep it; if the crouch hides too much of the fight, the lean and the
   pulse alone remain by deleting one line. My recommendation: keep it.
3. **How loud the collar is.** White-hot on a perfect parry, pulsing while the opening is live.
   It is the only light on him. I recommend keeping it this loud in duels; say if it is too much
   in a street crowd.
4. **A hit while he swings** only tips him; the swing goes on. Interrupting it is a sim change I
   did not make (it would decide fights). I recommend leaving it.
5. **"Perfect" without `--defence-pays`.** The pop and the white collar come from the parry
   window (its first 4 ticks, the bosses' own number), so they show in the street and in a duel
   without the defence economy too, where the sim pays nothing extra for it. The counter stance
   and the heavy answer only follow a real opening. I recommend keeping the pop: it teaches the
   timing the bosses then pay for.

## What I would do next

- Three generated cells per pitch that the parts cannot make: a perfect-parry deflect (arms thrown
  open, not the block row), a directional hit, and two fall cells for the death.
- Carry the beats to the showcase reel and to any pilot-less Rivet, and film the blades and guns
  under the flag.
- The claw chain's remaining idle frame after a finisher (the reel-in ends the clip early).
- Repaint or re-pack the p55 guard sheet at the strike sheet's scale and drop the x1.5 factor.
