# 04b cause: the katana is fully out at the press and frozen through its recovery

Read on `n33-fight-02c` (abdf074b0) against Astra 04a's trace (`evidence/n33-fight/04-moves/phase_ticks.json`
on `n33-fight`, measured at 46f2690ae; the drawing code is the same on both).

## Which code picks the katana's cell each tick

`RivetFrames.step` (`project/features/characters/rivet_frames.gd`) builds the path:
`RivetWindup.path_or` -> **`RivetThrust.path_or` runs first** and, when it swaps, its strip wins;
`RivetStrike.placed` then poses a thrust strip itself (`RivetThrust.place`: cell 0 side, 1 camera, 2 left,
only on `RivetSwipe.BLADE_DRAWN` octants 0, 2, 4).

The shipped katana is `single_swing` -> `katana_cut` in `data/tables/melee_weapons.json`: windup 7, active 4,
recovery 16, `lunge_m` 0.55, `sweep_lunge_ticks` 4 (adopted as `lunge_ticks` by `MeleeHit.adopt_sweep`).
The view's strike clip (`RigClips.strike_t`, `strike_ph` = 7, 4, 16 ticks; `strike_hold` = `RivetWindup.HOLD_TICKS` 6)
is started `late` (`RigInput.pack_hit`: tick_in + 1), so at the probe's tick t the clip reads t + 3 ticks
(trace `clip_t`: 3.0 at t 0). The sim's `combo.lands()` (tick_in == windup) is t 6 = clip 9; the lunge
(tick_in 3..6) moves the body on t 2..5 and has arrived at clip 8 (t 5).

## Why tick 0 already shows the extended thrust

`RivetThrust.thrusting()` is true from `ph.x - lunge_ticks` (7 - 4 = clip 3) to the end of the active ticks
(clip 11). The clip is already at 3 on the press tick, so the drawn thrust cell (`rivet_eq_katana_thrust.png`,
the blade level at full reach, front foot forward) shows from t 0 to t 7. Because `RivetThrust.path_or` returns
before `RivetWindup`'s own wind-up swap, the drawn wind-up cell (`rivet_eq_katana_windup.png`) that every other
blade shows for `strike_t < ph.x` is never reached on the thrust octants. The n17 intent was "draw the thrust
through the lunge so the figure does not slide in one wind-up cell"; with the 7-tick wind-up starting at clip 3
that left zero wind-up ticks.

## Why t 8-30 holds one cell, then jumps

`RivetThrust.recovering()` is true from the end of the active ticks (clip 11) to the end of the clip including
the hold (clip 33): one drawn cell, `rivet_eq_katana_thrust_recover.png` cell 0 (blade drawn back level, feet
planted), for 23 ticks. At clip 34 the clip clears and `RivetFrames.cell_of` returns the facing cell
(`rivet_eq_katana.png` cell 2): a jump from a lunging stance with a level blade to the upright guard.

## Cells that already exist (no new art)

| Strip (p70 and p55) | Cells | Use |
|---|---|---|
| `rivet_eq_katana_windup.png` | 0 side wind-up (blade cocked high behind the shoulder), 1 camera wind-up | wind-up, and the recovery's re-chamber |
| `rivet_eq_katana_left_windup.png` | 0 left wind-up (02e-b's baked LEFT WIND-UP) | left facing (octant 4) |
| `rivet_eq_katana_thrust.png` | 0 side, 1 camera, 2 left: blade level at full reach | the cut |
| `rivet_eq_katana_thrust_recover.png` | 0 side, 1 camera, 2 left: blade drawn back level, both feet planted | the follow-through |
| `rivet_eq_katana.png` | 0-4 facings, 5/6 slash strike side/camera (arc painted), 7 `Eq.REST` (blade raised forward-up, relaxed) | 7 = the settle before the guard on octants 0 and 2 |
| `rivet_strike.png` | the bare-claw grid (wind-up / strike / follow-through x 8 rows) | not the katana's (no blade) |

Octants 0 (east), 2 (camera) and 4 (west) have a drawn thrust; 1, 3, 5, 6, 7 keep the eq strip's
wind-up -> slash-cell path (unchanged here). Octant 4 has no REST-like cell on its left strip.
