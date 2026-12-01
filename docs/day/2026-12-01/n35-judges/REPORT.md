# RTAI n35, lane judges: report (2026-12-01)

Branch `n35-judges`, slot `gtai-wt/n25-yard`, base `int-n35` `c92d76218`. Builder: Claude sub-agent (Opus), about 75 min (01:18-02:35).
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed.
Commits `fae9d550e` (J1), `34396eba7` (J2 + J3 probe), `e5153d1c8` (J3 tooling, also carries the J4 evidence), `60385914b` (J3 judging).
Images 0. Stills `C:\Users\kazda\kiro\gtai-masters\n35\judges\` (`frames.json`); evidence `evidence/n35/judges/`.

**In short:** the silhouette pack now cuts each kind's true outline (a shadow-free exposure); 30 blind judges: 5 of 12 kinds pass flat black,
7 truly fail (Mulroney among them). Sheet ORDER was the big noise, not the cut (the thug 12/12 in one order, 2/6 in another): every judge now
gets their own shuffle. Dots cover all 12 kinds (a new headless prologue probe for the warden and Mulroney); with 12 judges 7 pass. The
down-right walk slide is the drawing (the deliberate glide), not the anchors. Nothing in play changed.

## J1 the true outline
`CastPlate.save_sheet` also writes `<sheet>_body.png` (same layout, no shadows); `cast_lineup` now also hides card contact shadows and the war
machine's rings. `silhouette_pack.py --cut=body` (default for `*_body.png`) cuts nothing; `--cut=shadow` keeps the old heuristic for photo
sheets. Selftest case: a pale vest and grey cuff touching the paper (shadow cut eats them; body cut keeps the 25 x 71 px outline whole).
Flat-black ink px old -> new cut: contractor 574 -> 1030 (4 pieces -> 1), warden 926 -> 1071, rocket trooper 980 -> 1085, Mulroney 1298 -> 1371,
war machine 3778 -> 2417 (contact blob gone). `cut_compare.png`.

## J2 30 blind judges
Fresh blind Claude sub-agents (18 Sonnet, 12 Opus; `brief_silhouette.md`, flat crops only): shared order seed 35 (6 + 6), seed 36 (6 Sonnet),
12 on their own shuffle (seeds 101-112); merged onto one key. Control: the old protocol on the same render, 6 Sonnet. Pass = 2/3 named; 95 %
Wilson interval.

| kind | old cut, 6 | new cut, 30 (95 %) | verdict |
|---|---|---|---|
| appliance_warden | 6/6 | 30/30 (0.89-1.00) | pass |
| sentry_turret | 6/6 | 27/30 (0.74-0.97) | pass |
| robot_thug | 6/6 | 26/30 (0.70-0.95) | pass |
| swat | 6/6 | 23/30 (0.59-0.88) | pass, waiver retires |
| rocket_trooper | 2/6 | 21/30 (0.52-0.83) | pass, borderline |
| patrol_cop | 1/6 | 17/30 (0.39-0.73) | fail |
| riot_cop | 6/6 | 13/30 (0.27-0.61) | fail |
| war_machine | 4/6 | 11/30 (0.22-0.54) | fail |
| sergeant_mulroney | 0/6 | 8/30 (0.14-0.44) | fail (register says pass today) |
| shield_robot | 4/6 | 8/30 (0.14-0.44) | fail |
| contractor | 0/6 | 6/30 (0.10-0.37) | fail |
| robot_gunner | 1/6 | 4/30 (0.05-0.30) | fail |

Contractor's true outline reads as a plain small human (rifle low and vertical inside the outline). SWAT passes on either cut now (the long rifle).
Swaps: riot cop <-> shield robot (the slab reads robotic); gunner / shield robot / war machine; patrol / contractor / Mulroney interchangeable.
Answers `evidence/n35/judges/silhouette/` (key, 30 `answers_n*.json`, README with judge models). Retires `swat/silhouette`; keep waivers for
contractor, patrol, riot, gunner, shield robot, war machine; new fail `sergeant_mulroney/silhouette`.

## J3 dots for every kind
`project/dev/cast/cast_prologue_tracks.tscn`: the prologue headless with the bot pilot, standard tracks file naming the warden and Mulroney as
clip subjects (seeds 1, 3, 4, 5, 6, 8 finish in 85-97 s; seeds 2 and 7 loop the shield formation for 300 s and spawn Mulroney 30 times: left
out, worth a look). `dot_clips.mjs`: a tracks file can name its subjects (test added; no field = unchanged). 24 clips, 12 judges (3 Sonnet,
9 Opus), own shuffles.

| kind | all 12 | Opus 9 | verdict |
|---|---|---|---|
| riot_cop | 12/12 | 9/9 | pass |
| robot_thug | 11/12 | 9/9 | pass |
| sentry_turret | 11/12 | 9/9 | pass |
| rocket_trooper | 10/12 | 9/9 | pass, waiver retires |
| shield_robot | 10/12 | 8/9 | pass |
| robot_gunner | 8/12 | 8/9 | pass |
| war_machine | 8/12 | 8/9 | pass |
| patrol_cop | 7/12 | 6/9 | fail by one |
| swat | 7/12 | 7/9 | fail by one |
| appliance_warden | 5/12 | 5/9 | fail |
| contractor | 5/12 | 5/9 | fail (register says pass today) |
| sergeant_mulroney | 1/12 | 1/9 | fail |

Sonnet judges read only contact sheets (~90 s) and named few; Opus judges timed firing flashes frame by frame (8-18 min) and named most: the dot
test needs judges who read frames. Answers `evidence/n35/judges/dots/merged/`. Retires `rocket_trooper/dots`; new fail `contractor/dots`.

## J4 down-right walk slide
`evidence/n35/judges/feet/j4.md`: on the down-right walk the "planted" sole moves with the character every frame (SWAT 1.76 of 1.81 px/frame,
riot 1.45 of 1.49); side walk and both runs lock at 0.00. It is the deliberate glide (`GLIDE_NO_STEP`, 2026-11-26; owner n31 "cops glide until
the walk is redrawn"): the three-quarter drawings have no planted step and locking a boot makes the head hop 10-36 px. Needs an art run (three-
quarter walk columns for riot, SWAT both pitches, patrol, with a forward step and a held boot). Also: the riot side walk's drawings 4 and 8 lift
the toe 7-12 px; the patrol cop's `quest` and `far` hosts fail even the side walk.

## Checks
`run_unit --changed` (full fallback) 5038 passed, 0 failed, 2 skipped, 1 flaky not ours. Lint 20/20. Selftests `silhouette_pack.py`,
`judge_rates.py`; `dot_clips` tests 11/11. No scenarios / mutation (no sim or GUT-tested logic). Debt dev_loc 52561 -> 52707 accepted.
DECISION lines `judges n35 silhouette protocol`, `judges n35 dots protocol`.

## NEED director
- `tools/enemy/stages.mjs:154` `judged()`: `named >= JUDGE_BAR` is an absolute 2; make it `3 * named >= 2 * pack.judges.length`; update stages
  9 and 10 in `docs/enemies/pipeline.md`.
- Repoint the register: `silhouette` -> `evidence/n35/judges/silhouette`, `dots` -> `evidence/n35/judges/dots/merged`; `--sync`.
- `pipeline.md` stage 9: `python -I tools/art/silhouette_pack.py --sheet=<dir>/audit_lineup_32ppm_tilt70_body.png --out=<pack> --judges=12`
  (a blind folder per judge), fold with `judge_rates.py --merge`; stage 10: add the prologue tracks command.

## Next steps
A silhouette art pass (contractor: rifle out of the outline or a hard-hat brim; gunner / shield robot / war machine: one signature shape each;
Mulroney: shotgun across the body, cap); Mulroney's path has no dot signature; the prologue bot loop on seeds 2 and 7.
