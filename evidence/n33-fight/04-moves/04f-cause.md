# n33 fight 04f: why the drawn claw passes through living bodies (cause, read only)

Data: `pass_through.json` + `raw/seed_01..10.json` (measured at `46f2690ae`). Code read at `03fa73c87`;
`git diff 46f2690ae 03fa73c87` is empty for every file cited below. No Godot was run. Swing tick
`r` = frame tick - swing start (press = r 0; `combo_tick` = r + 1). Claw phases from `phases.md`:
wind-up r 0-2, contact r 3, follow-through r 4-5, recovery r 6-23, rest r 24. Sim cut window r 2-9.
Reach line = `reach_m` 1.4 + body radius 0.45 = 1.85 m centre distance (`melee_sweep.gd:79`).

## 1. Where the 40 (and the 58) sit

| Split · 46f2690ae | 40 untouched swings (190 ticks) | 58 no-event ±3 swings (328 ticks) |
|---|---:|---:|
| Ticks by phase: wind-up / contact / follow / recovery | 19 / 5 / 15 / **151** | 25 / 5 / 15 / **283** |
| Swings by phase of their deepest tick (same order) | 5 / 3 / 8 / **24** | 10 / 3 / 8 / **37** |
| Swings by deepest tick's off-arc (<15 / 15-45 / >45 / none) | 7 / 4 / **28** / 1 | 8 / 11 / **38** / 1 |
| Ticks off the swing's whole tested arc (<15 / 15-45 / >45 / none) | **126** / 43 / 9 / 12 | **274** / 33 / 9 / 12 |
| Ticks inside reach / beyond | **155** / 35 | **299** / 29 |
| Ticks on a sim cut tick / not | 28 / 162 | 53 / 275 |
| Ticks by strike-grid column (0 wind-up / 1 strike / 2 follow) | 19 / 20 / **151** | |

The "off arc" in `pass_through.md` (43-75 deg) is measured against the **nearest cut tick's
one-tick sector** (`score_streets.py:12-18`, `off_arc` uses `cut["span"]`), which in recovery is
the last cut tick, parked at the arc edge (±62 deg). Against the union of the swing's tested
sectors 123 of 190 ticks are at 0 deg. The bodies are dead ahead: the untouched recovery bodies sit
at median **-0.3 deg** off the aim (quartiles -3.3 / +1.1). 151 of 151 recovery ticks show column 2,
the follow-through cell. Cells (index = row*3 + col on the 3x8 grid; row = `BASE_OCT[octant]`,
`rivet_frames.gd:13`): **8** (row 2 = octant 0, screen right) 56 ticks, **5** (row 1 = octant 1) 36,
**20** (row 6 = octant 4, screen left) 26, **2** (row 0 = octant 2) 12; all others <= 7.
Of the 26 targets still untouched at r >= 10, **24 were beyond 1.85 m at r 4-5** (when the sim's
sector crossed the aim line) and walked into the held claw afterwards; 2 were within reach.
By r, the untouched ticks rise through recovery: r 18-23 alone hold 96 of 190.

## 2. Sim vs drawn

Sim (the claw's `swing` row, `rivet_melee.json:48-63`): windup 5, active 3, recovery 18
(`sweep_recovery_ticks`), reach 1.4, `cone_dot` 0.5 (half-arc 60 deg), `sweep_arc_deg` [-62, 34]
in the side frame, style `rake` (`:64`). Cut window `melee_sweep.gd:31-35` (first = ceil(5-2) = tick_in 3,
last = ceil(5+3+0.12*18)-1 = 10, so r 2-9; `CUT_TICKS` 2, `melee_swing.gd:24`). The sector per tick is
`MeleeSweep.span` (`melee_sweep.gd:66-71`) from `MeleeSweep.drawn` (`:57-61`), which calls
`MeleeSwing.angle(t, ph, side, arc)` **without a style**, so it takes the default shape
(`melee_swing.gd:40`: side*1.3 anticipation, -side*1.35 follow, side-dependent), clamped to
[-62, 34]*side. Test: `player_melee.gd:120-146` (every crossing, unstruck fighter is hit; no
one-target rule; `struck` only blocks re-hits of the same id, `melee_sweep.gd:21`).

Drawn: (i) the crescent `rivet_swipe_view.gd:107-116` calls the same `MeleeSwing.angle` **with
the table style `rake`** (`melee_swing.gd:17`: -0.82*arc -> +0.65*arc, no side factor), radius
capped at max(1.35, reach) = 1.4 m (`rivet_swipe_view.gd:57,105`); (ii) the figure is the strike
grid `rivet_strike.gd:37-43,58`: column 2 from strike_t >= windup+active to the end of recovery +
hold (`rig_clips.gd:143`), one cell per octant, no rotation (`card.global_rotation = 0.0`, `:63`).

Measured angles off the aim (median per r, screen degrees, all 239 swings):

| r · 46f2690ae | 2 | 3 | 4 | 5 | 6 | 9 | 10-23 |
|---|---|---|---|---|---|---|---|
| Drawn crescent (oldest -> newest) | -25 -> 0 | -24 -> 22 | -25 -> 35 | -4/-10 -> 39 | 16/22 -> 39 | 14/23 -> 39 | col 2 at the aim |
| Sim sector, side -1 (81 swings) | -34 | -34 | -34 -> 0 | 0 -> 45 | 45 -> 62 | 62 | not tested |
| Sim sector, side +1 (158 swings) | +34 | +34 | 34 -> 0 | 0 -> -45 | -45 -> -62 | -62 | not tested |

So: the drawn rake always sweeps about -25 -> +39 deg and then holds the pincer straight down the
aim for 14 more ticks; the sim sweeps 96 deg, **in the opposite direction in 158 of 239 swings**
(side +1), ends 23 deg past the drawn end (side -1) or 101 deg away from it (side +1), and stops
testing at r 9 while column 2 stays on screen to r 23. Untouched rate: 20/81 side -1, 20/158 side +1.

## 3. The 18 cut-tick swings (28 ticks), rule by rule

Re-running `MeleeSweep.crosses` (`melee_sweep.gd:76-86`) on the recorded positions, yaw and span:
**11 swings beyond reach only** (centre 1.89-2.80 m > 1.85, `:79`; the crescent stops at 1.4 m, so
from ~2.0 m it is the strike cell's pincer art reaching past the sim reach), **5 outside the tick's
sector** (centre 0.96-1.39 m, inside reach; bodies at -100 to +125 deg or on the side the sim had
not yet swept, `:83-86`), **2 mixed** (seed 3 @2099, seed 9 @3224: beyond on early ticks, then one
tick the formula calls "in" at 1.79 / 1.42 m that the sim did not strike; most likely the frame is
sampled after the fighter's move that tick, 0.06 m from the line, or `exposed` false, `fighter.gd:25`;
not resolvable without a run). No case is one-target-per-cut, i-frames or an already-struck list.

## 4. Levers (counts from `pass_through.json`; "removes" = every untouched tick of that swing covered)

- **(a) DRAW**: from the sim's last cut tick (r 10) column 2 eases to guard (column 0 cell, or the
  strike grid off so the facing cell returns) instead of holding to r 23; cells 8/5/20/2 carry 130 of
  151. Removes **21 of 40** (all of col 2 from r 6: 23). Cost: `rivet_strike.gd:37-43` reads
  `MeleeSweep.window`; risk: the "snaps back to guard" pose reads earlier, no digest move (view).
- **(b) SIM**: (1) `MeleeSweep.drawn` passes the table style (`melee_sweep.gd:61`) and the arc is
  re-measured in the rake frame (no side mirror) so the sector is the crescent's -49 -> +39;
  targets the 5 outside-sector swings; (2) window to r 23 along the held pincer (±pad at the aim):
  removes 17; with reach matched on cut ticks (to 2.35 m) 24. Cost: every claw scenario, replay
  digest and `tests/unit/test_melee_sweep*.gd` golden moves; a 22-tick live window lets a held claw
  kill walk-ins (each claw damaging hit here was a kill): about +17 hits / 239 swings = **+7 % claw
  DPS** in this sample, more with reach 2.35. Balance risk high.
- **(c) VIEW graze**: a body the drawn claw overlaps on a non-cut tick, unstruck this swing, gets a
  flinch with no damage through `features/combat/react/human_react.gd:59` (`play`). Non-cut only:
  **22**; any tick: **40**. Cost: a per-tick claw-sector test in the view; no digest move; risk:
  a graze can read as "hit, no damage", and the 18 cut-tick cases still look like failed hits.
- **(d) MIX (recommended)**: (a) + (b1) + (c) on non-cut ticks only, no window change, reach
  unchanged. Expected: 40 -> 18 after (a)+(c) [`retract r>=10 + graze non-cut` = 22 removed];
  (b1) aims at the 5 outside-sector swings; the 13 beyond-reach swings need the strike cells' pincer
  art or placement shortened to 1.4 m (DRAW, not SIM), leaving 0-2 (the 2 sample-order cases).
  Pins: `tests/unit/test_rivet_strike.gd` (column vs `MeleeSweep.window`), `test_melee_sweep_arc.gd`
  (sector = crescent angles per r, both sides), `test_melee_swing.gd` (rake shape), plus a re-run of
  this probe (bar 0) and the gauntlet scenario digests (b1 moves them; say so in the decision line).

## 5. The other melee weapons (code only)

Sim and held view call the same `MeleeSwing.angle` with **no style** (`melee_sweep.gd:61`,
`rivet_swipe.gd:121-127`; only `--plasma-wide` plasma takes its style), so their held-blade sweep
matches the sim by construction. Default-shape sweep, clamped to `sweep_arc_deg`
(`melee_weapons.json:53/144/228/313`):

| Weapon · 03fa73c87 | Half-arc | Sim sector (side frame) | Cut r | Drawn on screen after the window |
|---|---:|---|---|---|
| Katana | 71 deg | +20 -> -96 (116) | 4-11 | blade held back r 8-30 (`phases.md`) |
| Electro baton | 53 deg | +45 -> -50 (95) | 1-7 | strike cell to r 18 |
| Plasma sword | 101 deg | +41 -> -48 (89); wide ±101 | 5-15 | one baked strike cell r 6-24, rest r 37; tip moves 1.06 px |
| Chainsaw | 37 deg | +24 -> -44 (68) | 9-33 (bite) | one baked cell, rest r 38; tip moves 0.17 px |

The claw's direction/style mismatch does not exist for them; the **held-after-window** mismatch
does for all four (katana 19 ticks, baton 11, plasma 21, saw 4), and plasma/saw draw a near-static
cell while the sim sweeps 89 / 68 deg, so their drawn sweep is ~0 deg vs the sim's. Unmeasured.
