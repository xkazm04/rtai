# n33 fight 04h: why the katana, baton, plasma sword and chainsaw hold the drawn weapon after the last cut (cause, read only)

Code read on `n33-fight` at `48add3950` and on `n33-fight-04b` (`git show n33-fight-04b:<path>`; it changes
`rivet_strike.gd` (+3), `rivet_thrust.gd` (+80), `rivet_swipe_view.gd`, `rivet_swipe.gd` (glow colour only)). Per-tick cells are
the measured transitions in `phase_ticks.json` (46f2690ae, east press, empty street, p70) and the 04b probe's cells for the
04b katana (`04b.md` table). No Godot was run. Paths: `F` = `project/features/characters/`, `P` = `project/features/player/`.

Clock: `r` = ticks since the press (`phase_ticks.json` `t`). The view clip tick is `c = r + 3` (`clip_t` 0.05 s at `r` 0);
the sim's `tick_in = r + 1`. Transitions below are the measured ones; a model-derived `c` can sit one tick off the measured `r`
because of float noise on `strike_t < ph.x` (`F/rivet_windup.gd:104-112`). Cut ticks are `MeleeSweep.window`
(`P/melee_sweep.gd:31-35`, `first = ceil(w - min(2, w/2))`, `last = ceil(w + a + 0.12 r) - 1`, in `tick_in`), measured
`sweep_test` ticks: katana r 4-11, baton r 1-7, plasma r 5-15, saw r 9-33.

## 1. What picks the drawn weapon, and the per-tick tables

Swing rows (single_swing, `data/tables/melee_weapons.json`): katana 7/4/16, baton 4/3/14, plasma 8/6/19, chainsaw 12/4/18
(windup/active/recovery ticks). The view clip is `RigClips.strike_t`, set by `RigInput.strike` (`F/rig_input.gd:61-67`) with
`strike_hold = RivetWindup.hold_s(rig)`: `HOLD_TICKS` 6 for `BLADE_LEFT` = katana, plasma sword, chainsaw (`F/rivet_windup.gd:34,39,96-100`),
0 for the baton. The clip ends at `ph.x + ph.y + ph.z + hold` (`F/rig_clips.gd:143`), so the last drawn tick is
`total + hold - 3`: katana r 30, baton r 18, plasma r 36, saw r 37, as measured.

The chain that picks the cell for a blade's equipped strip (`rivet_eq_<weapon>.png`; all four ship it):

1. `RivetWindup.path_or` (`F/rivet_windup.gd:59-80`): while `winding` (`strike_t < ph.x`, `:104-107`) the `_windup.png` /
   `_left_windup.png` strip; past the wind-up, on the LEFT strip and under `left_strike`, the `_left_strike.png` cell
   (`:74-75`) until the clip ends (`struck`, `:110-112`: no end bound but the clip's own end). First it asks
   `RivetThrust.path_or` (`:66`), which only answers for a lunging hit that has a drawn thrust strip (only the katana).
2. `RivetFrames.cell_of` (`F/rivet_frames.gd:114`): `RivetStrips.draws_fire(.., RivetStrips.fire_latched(rig))`;
   `fire_latched` is true for the whole clip (`strike_t >= 0.0`, `F/rivet_strips.gd:157-158`). At the blade-drawn octants
   (`RivetSwipe.BLADE_DRAWN` = [1,0,1,0,1,0,0,0], `F/rivet_swipe.gd:11`: east, camera, west) `draws_fire` is true
   (`rivet_strips.gd:169-171`) and the cell is `Eq.FIRE_SIDE`/`FIRE_CAM` (cell 5, the baked strike cell). At the other five octants
   `off` is set (`:170`), the facing cell (`EQ_OCT`, the guard) stays, and only the smear shows the cut: **no hold there**.
3. `RivetHeldView` hides the held sprite while the figure owns the weapon (`RivetStrips.hides_held`, `rivet_strips.gd:143-153`;
   only p55's baton is in `NO_ARC`, so only that one keeps a held sprite with `MeleeSwing.angle`, `P/rivet_held_view.gd:152-157`).
   The chainsaw's bite parks the clip at `ph.x + ph.y*0.95` while `combo.ground > 0` (`:153-154,189-193`).
4. The cut itself is the crescent/smear: `MeleeSwing.cutting` (`P/melee_swing.gd:69-70`, cut_start to active end + 12 % of
   recovery) plus `LINGER` 6 ticks (`P/rivet_swipe_view.gd:LINGER`). It is bounded; it is not the hold.

So after the wind-up the drawn weapon is ONE baked cell (or the thrust/recovery cell for the katana) for the rest of the clip,
whatever the sim does. Held by drawn octant (east / camera / west), flag off:

**Katana** (cut r 4-11; clip ends r 30; `RivetThrust` active: `sweep_lunge_ticks` 4 gives the hit `lunge_ticks` 4, `P/melee_hit.gd:66-67`)

| r | before 04b (measured) | 04b (probe) | sim cuts |
|---|---|---|---|
| 0-4 | thrust cell (0-7) | wind-up cell | r 4 only |
| 5-7 | thrust cell | thrust (CUT) cell | yes |
| 8-11 | thrust_recover cell (blade level, drawn back) | recover cell (8-14) | yes (to r 11) |
| 12-14 | recover cell | recover cell | no |
| 15-22 | recover cell | wind-up cell again (REWIND, blade high) | no |
| 23-30 | recover cell | facing guard cell (GUARD, `settle`) | no |
| 31 | guard (rest) | rest | no |

Left octant (4): 04b has two steps, recover r 8-18, left wind-up cell r 19-30 (no guard; `STEPS.size() - LEFT`, 04b `rivet_thrust.gd` `stage`).
After the last cut: before 19 ticks held; 04b 3 ticks of recover, then 8 of re-chamber, then guard at r 23 (11 ticks of
non-guard after the cut; 04b's own bar was "no cell held over 10").

**Electro baton** (p70; cut r 1-7; clip ends r 18; no hold)

| r | cell | sim cuts |
|---|---|---|
| 0-1 | wind-up strip (cell 0) | r 1 |
| 2-18 | strike cell 5 (left octants 3-5: `_left_strike` cell, `rivet_windup.gd:74`, no `blade_drawn` check for the baton) | r 2-7 |
| 8-18 | same cell, rotation within +-0.09 rad | no (11 ticks after) |
| 19 | guard (rest) | no |

p55 only: the held sprite also shows, its angle the `crack` style (`P/melee_swing.gd:18`: follow -0.42*arc, held 0.18 of the recovery
= 2.5 ticks, then `smoothstep` home): a real ease, not a hold.

**Plasma sword, flag off** (cut r 5-15; clip ends r 36 with the 6-tick hold)

| r | cell | sim cuts |
|---|---|---|
| 0-5 | wind-up strip | r 5 |
| 6-36 | strike cell 5 (west: `_left_strike`, `blade_drawn(4)` true), one baked image, tip moves 1.06 px | r 6-15 |
| 16-36 | same | no (21 ticks after) |
| 37 | guard | no |

**Plasma sword, `--plasma-wide`** (`RivetSwipe.plasma_held`, `F/rivet_swipe.gd:96-100`: true from `cut_start` (c 6, r 3) to the clip's
end, no upper bound). `RivetWindup._plasma_grid` (`rivet_windup.gd:85-88`) puts the bladeless claw grid on the figure, drawn by
`RivetStrike.placed` -> `col_of` (`F/rivet_strike.gd:37-43`): column 0 r 3-4 (c < 8), column 1 r 5-10 (c < 14), column 2 r 11-36
(c >= 14, to the clip's end: 21 ticks past the last cut r 15). The held blade is `MeleeSwing.angle` with the plasma's `sweep` style
(`rivet_swipe.gd:121-127`, SHAPES `sweep` = (1.0, -1.0, 0.42)): cock +arc to r 3-5, through the aim line at r 5, -arc at r 11, held
to c 22 (r 19: `0.42 * 19` ticks of the recovery), eased to 0 by c 33 (r 30), then 0 deg (straight at the aim) r 31-36 on the held
column 2. So the blade angle holds 4 ticks past the last cut (r 16-19), eases r 20-30, and the claw figure holds to r 36.

**Chainsaw** (cut r 9-33: the timed bite runs even with no victim; clip ends r 37)

| r | cell | sim cuts |
|---|---|---|
| 0-9 | wind-up strip | r 9 |
| 10-37 | strike cell 5, one baked image, tip moves 0.17 px | r 10-33 (land pulses 11, 22, 30) |
| 34-37 | same | no (4 ticks after: exactly the 6-tick hold minus the bite's tail) |
| 38 | guard | no |

No drawn thrust strip for the saw (`rivet_eq_chainsaw_thrust*` is not shipped), so 04b's staging leaves it
(`04b.md` "A lunge with no drawn thrust keeps its before"). A swing whose bite is released early ends its window at r 17
(`ceil(12+4+0.12*18)-1`), leaving 20 ticks; the measured 4 is the bite case.

## 2. Does the 04g claw change cover any of them

04g edits `rivet_strike.gd` (`col_of`, `:37-43`) and `rig_clips.gd:143` for the strike GRID. Only a card that `RivetStrike.shows`
takes it: the bare claw, and the plasma sword under `--plasma-wide`. Katana, baton, plasma (flag off) and chainsaw never draw
the grid: they draw their `rivet_eq_*` strips by the chain above, so **04g covers none of the four default blades**.
Plasma-wide only in part: if 04g derives the window end from `clips.strike_ph` the figure's column 2 eases back too, but then
`plasma_held` (no upper bound) still true makes `_plasma_grid` return the grid and the held blade and glow stay
(`rivet_swipe.gd:105-110,140`); and if 04g reads the claw's `MeleeHit` it does not reach the plasma at all. Each weapon needs its own lever:

| Weapon | Own lever |
|---|---|
| Katana | thrust cells (`RivetThrust.stage`, 04b): recover/rewind/guard timing; left octant `RivetWindup.path_or:74` |
| Baton | strike cell choice (`fire_latched`, `rivet_strips.gd:158`) and the left strike (`rivet_windup.gd:74`); p55 held angle already eases |
| Plasma (off) | same as the baton; `blade_drawn` octants only |
| Plasma `--plasma-wide` | `plasma_held` upper bound (`rivet_swipe.gd:100`), SHAPES `sweep` z (held angle past FOLLOW); the grid column is 04g's |
| Chainsaw | none needed for the bite case (4 ticks <= 6); the same gate as the baton for an early release |

## 3. Where follow-through stops being follow-through: the smallest view-only lever

Define the follow-through end as the last cut + 6 ticks. The cut's last clip tick is `F = ceil(w + a + 0.12 r) + 1` (clip
ticks, `ph` in ticks; katana 14 = r 11, baton 10 = r 7, plasma 18 = r 15, saw 20 = r 17; same expression as
`MeleeSweep.window`, rebuilt from `clips.strike_ph` because the clip has no `MeleeHit`; the sim file stays read-only). The
view keeps the clip running (`strike_t`, reach, lean, hold for a next swing) and only the DRAWN cell eases to the facing guard
cell from `c > F + 6`:

- **Baton and plasma (flag off), and a saw whose bite released:** one gate, `RivetStrips.fire_latched` (`rivet_strips.gd:157-158`):
  the `strike_t >= 0.0` clause becomes `strike_t >= 0.0 and not past_follow(rig)` (new `RivetWindup.past_follow(rig)`). The
  callers pass it as `firing`, so `draws_fire` and its tests (which pass `firing` directly) do not move. Plus the left strike:
  `RivetWindup.path_or:74` takes `struck(rig) and not past_follow(rig)`; do NOT change `struck` itself (its tests pin the
  hold). Baton guard from r 14 (was 19), plasma from r 22 (was 37).
- **Katana (04b):** `RivetThrust.stage`: replace the thirds with RECOVER up to `F + 6` (r 17), then GUARD (drop REWIND, or
  one step of it), and for the left octant let GUARD return the `_left.png` path while `path_or:74` is gated as above. The
  blade stays back 6 ticks after the cut (r 12-17), then the guard; the 04b bar of 10 holds trivially. 04b's design gives up
  "re-chamber" as a stage; it can keep it only if REWIND is compressed inside r 15-17.
- **Plasma `--plasma-wide`:** `plasma_held` ends at `F + 6` (r 21); and SHAPES `sweep` z 0.42 -> about 0.1 (view-only: sim
  `MeleeSweep.drawn` passes no style, `melee_sweep.gd:61`) so the held blade has eased home by r 21 instead of snapping from
  about -80 deg at r 22 to the guard cell; column 2 follows 04g.
- **Chainsaw:** none for the bite case; the baton's gate covers an early release.

Pop check: the guard cell is the cell the clip's end already draws (`RivetFrames.EQ_OCT`), so no new facing or size pop,
only an earlier one (04b's `settle` already did it for the katana).

Tests that pin the current hold and would move (not run; names from the grep):
`tests/unit/test_rivet_left_strike.gd:33` (the left strike through the recovery);
`tests/unit/test_rivet_thrust.gd:106,118,134` (recovery strip through the hold) and, on 04b,
`tests/unit/test_rivet_thrust_stages.gd` `test_the_recovery_steps_back_and_holds_no_cell_over_ten_ticks` (the RECOVER, REWIND, GUARD order and
the left REWIND end) and `test_the_settle_poses_the_facings_guard_cell_from_two_thirds_in`;
`tests/unit/test_plasma_wide.gd:71,87` (grid at the cut; `plasma_held` bounds), `:183`; `tests/unit/test_rivet_blade_left.gd:51`.
`tests/unit/test_rivet_strike_hold.gd:33,42` pin the clip's hold (`strike_hold`, `struck`) and stay if the lever is a view gate and
`HOLD_TICKS` stays 6. `test_rivet_frames.gd` and `test_rivet_fire_cam.gd` call `draws_fire(.., firing)` with a literal and do not
move. A re-run of the move probe (`project/dev/fight_n33/moves/move_measure.gd`) is the before/after measure.

## 4. Digests and goldens that read these view paths

None. `grep -l "RivetThrust|RivetWindup|RivetStrike|RivetStrips|plasma_held|fire_latched|draws_fire|strike_hold|RivetSwipe"`
over `project/tests/scenarios`, `golden`, `parity`, `integration` finds nothing; `tests/support` only
`move_calls/call_stills.gd` (stills, no digest). The replay log, `MeleeSweep`, `MeleeCombo` and the scenario digests hash sim
state; the clip, `strike_hold`, the cell choice and the smear are view state the sim never reads. A view-only change moves
no digest; `MeleeSwing.SHAPES` (view-only styles) is the one shared file: `MeleeSweep.drawn` calls `angle` without a style, so
only the default shape is sim-read, and SHAPES values are not. Unit tests in section 3 are the only things that move.

## Summary

1. Default-flag blades draw one baked cell from the wind-up's end to the clip's end (`fire_latched` is true for the whole clip,
   `rivet_strips.gd:158`), at the east/camera/west octants only; the other five show the guard and the smear.
2. After the last cut the cell is held: katana 19 ticks (04b: 3 recover + 8 re-chamber, guard at r 23), baton 11, plasma 21, saw 4;
   plasma-wide holds the claw grid 21 ticks and the blade angle 4 then eases 11.
3. 04g (`col_of` on the strike grid) covers none of them; plasma-wide needs `plasma_held` bounded and SHAPES `sweep` z lowered.
4. Smallest levers: a `past_follow(rig)` gate on `fire_latched` and the left strike (baton, plasma, saw), RECOVER then GUARD at last cut + 6
   in `RivetThrust.stage` (katana), `plasma_held` upper bound (plasma-wide); all view-only.
5. No digest or golden reads these paths; the unit tests listed in section 3 move.
