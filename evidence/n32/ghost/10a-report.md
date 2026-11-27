# n32 ghost 10a: Kerf relock readable, the Change (view + tests + decision)

Brief: `evidence/briefs/n32-10-kerf-jump-readable.md`, section "Change" only. "Prove it" (re-film,
mutate) is a later call.

## What draws what (read first)

- `GhostDeployView` (`project/features/souls/ghost_deploy_view.gd`) owns `KerfSightLine` and puts it
  on z band `fx` (400). The Kerf ghost body is `actors + Z_OVER_RIGS` (160), its victim body +1
  (161), cops / Rivet on the actors band: the line node was already above every body and the
  ghost sprite. What failed in 06b was shape, weight and time, not z.
- `KerfSightLine` drew the beam (2 px teal over 4 px ink) and the two 1.8 px white open arcs;
  `KerfLockJump` carries the brackets from the lost body to the preview pick over 7 ticks. After the
  cut the beam was 0 (`KerfDropBeats.sight_k` is 0 from the cut on) and brackets lived only until
  cut + 11 (TRAVEL + FLASH): hence "line, then no line" in s01 / s20.

## Change (commit below)

- New `project/features/souls/kerf_redirect_mark.gd` (`KerfRedirectMark`, RefCounted, static draw
  helpers, every value a const): teal streak (STREAK_M 0.1 m = 3.2 px at 32 px/m over STREAK_INK_M
  0.2 m ink) from the lost body's spot to the travelling bracket centre, chevron at the new end
  (CHEVRON_M 0.35, CHEVRON_DEG 32); `live(struck)` until cut + HOLD_TICKS 18, `fade(struck)` 1 then
  down to 0 over the last FADE_TICKS 8. Corner brackets: four L ticks of a square frame
  (`corners()`, LEG_K 0.45, BRACKET_M 0.1 white over BRACKET_INK_M 0.2 ink), turned to the beam.
- `kerf_sight_line.gd`: the streak from the break (wind-up, only when the preview has a pick) and
  after a relock's cut; the post-cut window is `KerfRedirectMark.live` (was cut + 11); after the cut
  the beam stays full (`after_cut_k`) from Kerf's wind-up spot (`KerfDropBeats.at(ghost, age, -1)`,
  no jump at the cut) to the travelling bracket centre, everything faded by `fade(struck)`; arcs
  replaced by `draw_brackets`; `z_band()` = fx. MIN_LINE_M 0.6 unchanged.
- `kerf_lock_jump.gd`: `lost_spot()` getter (the streak's start). No pick logic touched.
- `ghost_deploy_view.gd`: `_sight.z_index = KerfSightLine.z_band()` (same value as before).
- `docs/decisions.md`: one line, `DECISION ghost n32 10`.
- New test `project/tests/unit/test_kerf_redirect_mark.gd` (8 tests): redirect lives to cut + 18
  and outlives call 02's cut + 11; fade monotone to 0 at cut + 18; widths >= 3 px at 32 px/m and
  scale with ppm, ink outline wider; streak colour is KerfView.TEAL (g, b > r); chevron shape;
  brackets are four square L corners; line keeps k = 1 after the cut while the wind-up sight_k is
  0, far end between old and new; `KerfSightLine.z_band()` above actors + Z_OVER_RIGS + 1.

## Checks run

- `gdformat` / `gdlint` on the 5 .gd files: 1 reformatted (the test), then `Success: no problems found`.
- `node tools/tests/run_unit.mjs --select=test_kerf_redirect_mark,test_kerf_lock_jump,test_ghost_deploy_view,test_dent_drop_beats`
  (under the lane lock, 03:22-03:25): `unit-tests: 24 passed, 0 failed, 0 skipped (GUT, headless)`.
- `node tools/godot/check.mjs` on the 4 feature files + the test: `ok` x5.
- `node tools/lint/lint.mjs`: `lint: all 19 checks pass over 2438 GDScript files` (debt ratchet
  included: no `--accept-regression` needed).
- Not run: `node tools/gate/quick.mjs` (the director's prompt for 10a named run_unit --select +
  lint), no headless look at the drawing (no headless-safe frame path for this view; the re-film
  in "Prove it" is the look).

## Commits

- `03d9e3a96` n32 ghost 10a: Kerf relock redirect streak, corner brackets, line swings past the cut (8 files; hook: `lint: all 18 checks pass over 5 staged of 2438 GDScript files`, 03:33:54).
- this report (next commit).

## Open

- Prove it (call 10b): re-film the 8+ windows, crop sheets, table, hstacks, reel, mutate.
- The streak only appears in the wind-up when the view's preview finds a pick (same picker as the
  cut); a whiff keeps call 02's shrinking brackets and no streak.
- Post-cut brackets now hold (faded) to cut + 18 instead of vanishing at cut + 11.
