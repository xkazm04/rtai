# RTAI n34, package chores: report (2026-11-30)

Branch `n34-chores`, slot `gtai-wt/n23-street`, base `main` = `30769039f`. Builder: Claude sub-agent (Sonnet), about 190 min.
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here.

Commits: `e4dfe3cfc` C1+C3, `3ab2058bd` C2, `b0140d7e0` C5, `ea87494cb` `0e740823d` `f5b37453b` `3ec786073` `7685d7273`
`dc84e3385` C4, `4d6dd89ea` C1/C2 last survivor pins.

## C1 Kerf brackets at claw range (view only)
- When Rivet's body reaches Kerf's lock frame, the frame is drawn round Rivet's whole circle plus a 0.3 m ring
  (`KerfRedirectMark.frame_half_m`, used by `KerfSightLine._draw`). Pick and sim untouched; `--kerf-ring=off` is the before.
- The n32 seed-42 relock no longer exists on this build (s42 now breaks its claw-range lock at tick 1034 with no relock).
  A scan of 33 seeds found claw-range locks on seeds 13, 32, 42; seed 32 (cut tick 1058) shows the complaint, so the take
  is s32 `--from=1030`, 70 frames, 32 and 64 px/m.
- Before: a small bracket pile over Rivet's claw and the cop. After: the frame is about 1.7 m half-size and all four
  corners clear Rivet. 12 of 70 frames differ: exactly the lock's 12. A 0.2 m ring still read as touching the claw.
- Feel: it reads "the lock is on that cop" with Rivet inside. At claw range the frame is big, about two bodies wide.
- Tests: 4 new in `test_kerf_redirect_mark.gd`; mutate `kerf_redirect_mark.gd` lines 27-75 18/20 (the touching boundary,
  since pinned in `4d6dd89ea`, and a pre-existing `draw_streak` guard).
- Films (`gtai-masters/n34/chores/`): `c1-kerf-ring-s32-32ppm-before-after.mp4`, `c1-kerf-ring-s32-64ppm-before-after.mp4`,
  `c1-kerf-ring-s32-64ppm-still-before-after.png`, `frames.json`. Films are 1280x800 (write-movie ignores `--resolution`).

## C2 Overkill Carry card icon
- Cause: `GauntletPickCard` had picture rules for stat, weapon and ghost/mastery cards but none for kind `effect`.
- Fix: `GauntletEffectIcon` loads `features/gauntlet/art/effect_<ref>.png`; rank 2 shares rank 1's file.
- Art: one Codex image (1 of 2 allowed), referencing the molotov, katana and mini-nuke icons: a cream body down, an amber
  zigzag arrow arcing to a second cream body, ink outline, no red. Background keyed, cropped; provenance line in
  `steam/ai-provenance/2026-11.jsonl`; source `c2-icon-overkill-carry-source.png` in the masters folder.
- `test_gauntlet_card_icons.gd`: every dealable card resolves a picture. Mutate `gauntlet_effect_icon.gd` 7/8, survivor pinned.
- Proof: `c2-pick-cards-overkill-carry-1080p.png` (Overkill Carry I and II beside the katana card) from the new dev scene
  `project/dev/gauntlet/pick_cards_still.tscn`. Reads at card size; the amber arrow carries it. Rank II looks the same as I.

## C3 `--ppm` on the ghost take
`--ppm=32|48|64` on `project/dev/ghost_n31/ghost_n31_take.gd` (the kerf take extends it), value check, declared in KNOWN.
At 64: `ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked: 6 against KNOWN`; `--ppm=65` exits 2.

## C4 Mutation hygiene (killed / (killed + survived), `--max=20`)
| file | before | after |
|---|---|---|
| `blade_marks.gd` | 1/20 | 17/20 (two more survivors pinned in `3ec786073` after the run, not re-scored) |
| `ink_hit.gd` | 14/20 | 19/20 |
| `shot_draw.gd` | 4/19 | 15/18 |
| `rivet_swipe_view.gd` | 12/20 | 15/20 |
| `rivet_swipe.gd` | 16/20 | 20/20 |
| `human_react.gd` | 10/20 | 20/20 |

- New seam: `project/core/render/draw_sink.gd` (`DrawSink`) and `project/tests/support/draw_recorder.gd` (`DrawRecorder`);
  `BladeMarks` and `ShotDraw.smoke_to` draw through a sink, callers unchanged. Pure helpers `ShotDraw.exhaust_points`,
  `ShotDraw.closed` replace untestable draw calls.
- New tests: `test_blade_marks_draw.gd`, `test_ink_hit_material.gd`, `test_shot_draw_smoke.gd`, `test_human_react_limp.gd`,
  additions to `test_rivet_swipe*.gd`.
- Survivors read: blade_marks `tilt = 0.0` default (equivalent, `from_row` overwrites); ink_hit `+ -> -` in the material
  key (equivalent, key stays unique); shot_draw `free_rid` in the destructor (unobservable), `bare()` width l.108 and
  `canvas_item_add_line` l.160 (no seam yet); rivet_swipe_view `_plasma` initial value (equivalent), colour-array length and
  `draw_polygon` / `draw_polyline_colors` (draw only).

## C5 README "Where it stands"
From `gate.json` of `0839b04ae` (read, not re-run): lint 19/19 over 2,589 files; 4,991 pass / 0 fail / 2 skipped; 68
scenarios; parity bit-exact over 1,200 steps (planted fault caught at 629); goldens 11/11 and 5/5; release compile 1,067 /
0. Says measured on `0839b04ae`, merged as `30769039f`. "Playable today" names the gauntlet with `--pick-view` cards;
`combo` is the default view per `view.json` (the old README said `top`).

## Checks
- Lint 19/19 on every commit. `run_unit --changed` fell back to full (launch_args is an autoload): 5,018 pass, 0 fail,
  2 skipped, 1 FLAKY (`test_audio_driving`, passed alone). Scenarios, parity, bake not run (view-only and dev-tool changes).
- No digest moved; quest 1 and the native sim untouched. Debt baseline: `--kerf-ring` reads and `dev_loc` for the
  pick-cards still, both through `--accept-regression`.
- DECISION lines: `gauntlet-cards`, `kerf-view`. Flags: `--kerf-ring=off|on` (launch_args, gauntlet, ghost take),
  `--ppm=32|48|64` (ghost take).

## What did not work
- Finding a claw-range lock that still exists took about 25 min.
- Two parallel mutate runs on one HEAD collide on the worktree dir; the second needed `--worktree` outside the repo.
- Film `--resolution` is ignored by write-movie.
- Mixed CRLF working copies broke two scripted edits in `shot_draw.gd`; the file was normalised to LF.

## NEED director (optional)
`project/features/combat/shot_draw.gd:108` (`bare()`) and `:160` still draw straight to a CanvasItem / RenderingServer;
moving them behind `DrawSink` like `smoke_to` would pin the last two shot_draw survivors.

## Director decisions on the builder's calls
- Kerf frame at claw range: kept at RING_M 0.3 m (a view value, decided, not asked; 0.2 m touched the claw).
- Overkill Carry II shares rank I's icon for now; a distinct rank II face waits until a card row shows ranks side by side in play.
