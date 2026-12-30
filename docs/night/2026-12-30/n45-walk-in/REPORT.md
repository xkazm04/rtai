# n45 walk-in: report

**Now against before.** Before, 177 of 440 officers and robots of the gauntlet's first three waves (ten seeds, average bot)
stood inside the picture from one frame to the next, the nearest 5.2 m from Rivet. With `--walk-in-n45=on` it is 0 of 443:
they run in from the edge, gun low, and the wave is about as hard. Off by default; off, nothing changes.

**Expected, and whether it held.** I expected the survival ring to be too tight by mistake. It was set for a 1280 px picture, but
the canvas expands: a 16:9 window is 1422 px wide and shows 22.2 m to each side, past the ring (21 m), the flankers' 22 m and
most of the block's points (17 to 30 m). I feared a late first shot; it is 0.4 s later in the gauntlet, 0.1 s in survival.

**Earlier work used.** `SquadEntry`'s run-in of n39 (extended with a stopping distance for each man, no second one written), the
`ChoiceTape` of n43, survival's ring of 1 December, the scene doctor.

**Landed**
- `SquadWalkIn`: a spot inside the picture moves, on its own line, to the nearest ground outside it. He runs until he is as near
  as he would have appeared, or his gun reaches. In the yard he can come from any edge.
- Any window size: a picture larger than 16:9 is told to the run as a recorded choice (`WalkInPicture`), so tapes replay. In a
  window wider than the block they come from past its seam. Tested at 32:9 in both modes, with replay.
- Robots too. Emplaced guns are set outside the picture where the block is long enough.

**Taken back.** Nothing. Doors and shelters were not built: the kerb is a wall to a fighter, so it needs a second run-in. One bug
of mine was found and fixed: rounding pushed some arrivals to the kerb line.

**See it**
`node tools/dev/run.mjs gauntlet --windowed --seed=1 --walk-in-n45=on`

## Measured (average bot, seeds 1 to 10, committed code)
| | Gauntlet off | on | Survival off | on |
|---|---|---|---|---|
| Waves | 30 | 30 | 20 | 20 |
| Arrivals in the picture | 177 of 440 | 0 of 443 | 92 of 270 | 0 of 270 |
| First shot, median | 0.98 s | 1.42 s | 1.17 s | 1.24 s |
| First hurt, median | 2.12 s | 2.09 s | 1.65 s | 1.76 s |
| Wave length, median | 16.6 s | 18.8 s | 29.3 s | 26.5 s |
| Health lost a wave, mean | 21.0 | 17.4 | 29.1 | 27.0 |
| Health at its end, median | 86.2 | 85.5 | 74.8 | 76.0 |

- One wave varies far more than these gaps. Over 20 gauntlet seeds, before the rounding fix, health lost was 15.5 off, 15.9 on.
- Waves 6 to 8, four seeds, also before the fix: arrivals in the picture 60 of 199 off, 0 of 222 on. Median first shot 1.12 to
  1.53 s (gauntlet) and 1.40 to 1.61 s (survival). In three of the eight gauntlet waves, made
  mostly of robot thugs or riot cops, it came 7.5 to 9.8 s in, against 1.7 and 4.0 s before (in the third nobody had fired at all).
- Doctor, officers suddenly there. Off: gauntlet 3 on seed 1 (my run), 3 on seed 3; survival 0 on seed 1 (my run), 4 on seed 3
  (seed 3 from the doctor's own report). On: none on seeds 1 to 3 in both modes, and no glides. Survival seed 3 on was run before
  the rounding fix, the other five on the final code. Seed 2 with the switch off was still waiting for the capture slot.
- Biggest picture: both modes stay at 32 px/m. Half width 20 m (16:10), 22.2 (16:9), 29.9 (21:9), 44.4 (32:9); half height 13.3 m,
  15.3 when a boss tilts the camera.

**State**
- Lint: all 23 checks pass.
- Unit `--changed=int-n45` (it chose the full suite): 8757 passed, 0 failed, 3 skipped.
- Scenarios `--changed=int-n45`: 71 of 71 passed, in two goes (my time limit cut the first after 40). No digest moved.

**Written outside my folders.** `gauntlet_street.gd` (one condition), `route/route_live_wave.gd` (guns, run-in distance), `walk_in_picture.gd`,
one call each in `project/dev/gauntlet/gauntlet.gd` and `project/dev/survival/survival.gd`, the probe `project/dev/walk_in/`, two
test files, `docs/decisions.md`, the debt ledger.

**Found, not mine**
- When a road is chosen, the block ahead is swapped in full view: cars, props and passers-by change in one frame (gauntlet
  seeds 2 and 3, about x 62 to 68). `RouteStreet.lay_next`. It is what the doctor still lists there.
- `RouteOrders.OUT_M` is 21.5 m, so a man who runs off can vanish 0.7 m inside a 16:9 picture. Read in the code, not seen.

**For the owner.** Turn it on? I recommend yes.

**Still weak**
- Slow robots walk at their own pace, so a wave of them opens later (above). Letting them run would cost them their weight.
- Emplaced guns cannot leave the block; in a window wider than about 21:9 they can still appear in the picture.
- A window taller than it is wide can show more of the yard than there is ground outside it.
- A real boss's own entrance is untouched. Survival has no film: that take was still waiting for the capture slot.
- Before the rule of 05:05 I ran up to four engines at once for some minutes.
