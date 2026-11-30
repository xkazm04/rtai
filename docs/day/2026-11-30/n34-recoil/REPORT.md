# n34 recoil: REPORT (branch `n34-recoil`, slot `gtai-wt/n23-street`, base 2e64c1baf)

## Summary
R1 (drawn gun recoil) is built, measured and tested: a round now bends Rivet's drawn arm and gun on the card
(muzzle flip + fold back), body and boots still. It passes its probe bars and reads in the hand cannon gauntlet
take. **It ships OFF**, because the pistol gauntlet take draws Rivet fully transparent on the warped shot frames
and I did not find the cause in the time box. `--gun-recoil-draw=on` turns it on. R2 (armed walk/run) is
measured only. The real defect is not weapon drift. A shot swaps the run grid for a standing fire cell, so the
figure stops its legs and glides. Building that fix needs muzzle tables for the armed grids, which is more than
this box. Item 3 was not started.

## R1 drawn recoil (commits `14dd5c0ca`, `a793e2139`, `15b74c533`)
- What: `RivetRecoilDraw` (`project/features/characters/rivet_recoil_draw.gd`) + `rivet_recoil.gdshader`. On
  a cell with a measured muzzle (`rivet_muzzle.json`), the arm/gun capsule turns about his shoulder (0.45 of his
  figure above the boots), up to the cell's muzzle. It also folds back along the barrel. The weight is 0 at the
  shoulder and 0 within a foot guard of each boot. It is half on the round's frame and full a tick later. It
  eases to 0 on the fire cell's last tick (FIRE_TICKS - 1). The rest cell after that has no muzzle, so a later
  rest would pop. Per-gun lift/fold table in the file. The published muzzle (flash fx) rides the warp. The hit
  flash wins over the warp. Raw material is restored at rest. n33's body snap is unchanged.
- Measured before -> after (probe `res://dev/recoil_n34/recoil_probe.tscn`, 32 px/m, muzzle push of the drawn
  arm/gun alone; before = 0 px everywhere; details `evidence/n34-recoil/r1.md`):
  pistol **0 -> 7.5 px** side (bar 6), hand cannon **0 -> 12.4 px** (bar 10), max one-frame drop 1.8 / 3.0 px (bar 3).
  Shown on 3 consecutive frames at >= half the peak. Boots **0.00 px** in all four facings. Before the foot
  guard the camera cell dragged the boots up to 14 px.
  Miss: pistol facing the camera, 1.6 px. Its muzzle lies between the boots, inside the guard.
- In play (gauntlet census `armed_census.tscn`, seed 1, 1800 ticks): frames with the drawn muzzle moved >= 3 px:
  hand cannon 0 -> **79**, pistol 0 -> **178**. Sim tracks are identical off/on, so it is render only.
- How it feels: in the hand cannon take, each side shot visibly flicks the gun up and back toward him for about
  4 frames. It reads as the gun bucking in his hand, which n33's body push did not show. At play speed it is a
  quick flick, not a throw. The bigger visual noise is still the run-grid / fire-cell swap on each shot (R2).
  In the pistol take, Rivet **vanishes** on the warped frames (`r1_pistol_32_shot_x4_off_top_on_bottom.png`,
  reproduced on a clean re-take). The same cell draws correctly in the probe at 32 and 64 px/m, and so did the
  hand cannon take, which was recorded before the foot guard edit. The cause is open; suspects are the
  staged-project gauntlet render path and the foot-guard shader change. That is why the default is OFF.
- Takes in `C:\Users\kazda\kiro\gtai-masters\n34\recoil\` (see `frames.json`):
  `r1_hand_cannon_32_off_on.mp4` (+ `_x2`), `r1_hand_cannon_32_shot_x4_off_top_on_bottom.png`,
  `r1_*_64_probe_off_top_on_bottom.png`, `r1_pistol_32_off_on.mp4` (shows the bug). Raw .avi deleted.

## R2 armed walk and run (measured, not built)
Gauntlet census, gun out, seed 1, 1800 ticks (`evidence/n34-recoil/r1.md`):
- Pistol: 1681 moving frames, of which 82 % on the armed grid and 15 % on the standing fire cell. He swaps
  drawings **105** times while moving (3.5 per second) and glides **522 px** on standing cells.
- Hand cannon: 92 % on the grid, 43 swaps, 201 px glide.
- Weapon-to-hand drift on the armed grids is 0 by construction, because the gun is drawn in the hand.
- What breaks "one body in motion" is `RivetStrips.fire_latched`. Every round latches the standing fire cell
  for about 7 ticks while he runs: his legs freeze, he slides, then he snaps back to the run grid.
- Fix: keep the armed run/walk grid through a shot while moving. This needs muzzle points for the armed grid
  cells (17 weapons x 64 cells, a `rivet_muzzle.py` extension) so the flash, and then the drawn recoil, sit on
  the drawn gun. Stopped there: too big for the remaining box. No `--armed-walk` flag landed.

## Tests, lint, mutation
- `test_rivet_recoil_draw.gd`: 6 tests. They cover the envelope (no pop, rest tick), the muzzle lifting and
  folding while the shoulder and boots stay, heavier guns bending harder, the no-warp cases, the material
  lend/return, the camera cell's boots, and off by default.
- `run_unit --changed`: 4919 passed, 0 failed (1 flaky re-run, not mine). Lint 19/19.
- Mutation `rivet_recoil_draw.gd` @ `15b74c533` (`--max=20 --tests=test_rivet_recoil_draw`): **60 %**
  (killed 12 of 20, 661 s). The 8 survivors are not pinned yet:
  - :59 `or`->`and`, the tint/rest gate;
  - :102, the rise edge (`< 0.0`);
  - :116, the cell row/origin arithmetic (row 0 only in the tests);
  - :124, the 2.0 side factor and the headroom clamp;
  - :166, the `tex_px` uniform feed (a shader input that no test reads).
  Next: tests on a two-row grid, a near-top muzzle, a tinted rig, and the material's uniforms.

## Digests, decisions, flags
- No digest moved. View only; quest 1, city sim and parity are untouched.
- DECISION line `fight/drawn-recoil (n34 recoil R1)` in `docs/decisions.md`. It records default OFF and the
  re-check trigger.
- Flags: `--gun-recoil-draw=on|off` (CastFlags, `launch_args.gd` KNOWN_FLAGS next to `--rivet-height`, and the
  gauntlet's KNOWN_FLAGS). Debt baseline raised via `--accept-regression`, for the `rivet_frames.gd` +1 line,
  `launch_args` / `gauntlet.gd` +1, and the new `dev/recoil_n34`.

## NEED director
- `project/dev/gauntlet/gauntlet.gd` KNOWN_FLAGS: I added `"--gun-recoil-draw"` (dev file outside my list) so
  the gauntlet take can switch it. Keep or drop on merge.
- The merge-clash hook warned on `launch_args.gd` vs n34-foes. I moved my line off the tail, next to
  `--rivet-height`.

## Calls for the owner
- The drawn recoil flicks the gun up about 7 px (pistol) and 12 px (hand cannon) at 32 px/m on top of n33's body
  push. When it is fixed and on: is that the weight you want per gun, or should the heavy guns throw harder?
- R2: running and shooting currently freezes his legs on each shot. Should a moving shot keep the run animation
  with the gun drawn in it? That is the next package (grid muzzle tables).

## Next steps
1. Find the transparency bug. Re-take the hand cannon now, with the foot guard. Dump the material uniforms on a
   vanished frame. Test the gauntlet render path (CanvasGroup / cast material parent).
2. Flip the default ON once a gauntlet take shows Rivet on every warped frame.
3. R2: muzzle points for the armed walk/run grids, then stop latching the fire cell while moving.
4. Item 3, the three-gun take.

Minutes: about 190.
