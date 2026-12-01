# n35 shapes2 F3: flat-black re-judge after the contractor kit (G2) and the gunner runs (F1)

- Render: `cast_lineup.gd` on branch `n35-shapes2` (`node tools/art/cast_lineup.mjs`), 32 px/m, tilt 70, the shadow-free twin
  `audit_lineup_32ppm_tilt70_body.png` (gtai-masters/n35/shapes2/lineup_after2 = shipped art, lineup_after = before the brim ink pass).
- Pack: `python -I tools/art/silhouette_pack.py --sheet=<..._body.png> --out=<dir> --seed=700 --judges=12` (shipped art, seeds 701-712)
  and `--seed=600 --judges=12` (pre-ink art, seeds 601-612); every judge on its own shuffle, cut `body`.
- Brief: `evidence/n35/judges/brief_silhouette.md` verbatim (flat crops only, the pack path filled in).
- Judges: fresh blind Claude sub-agents (read-only Explore agents, answers returned as text, written by the builder):
  per batch jNN 01-06 claude sonnet, 07-12 claude opus (6 Sonnet + 6 Opus per batch, 24 judges in all).
- `after/` = **the pack for the register**: the 12 judges on the SHIPPED art (all 12 kinds), mapped onto the seed-701 image names
  (`judge_rates.py --merge --key=<j01 key>`). `after_preink/` = the 12 judges before the brim ink pass (same kit, the brim edge
  without its 4 px ink line), kept as a second sample: the art differs only in the brim's edge pixels.
- `rates.md`: after (12) beside pre-ink (12) and the call-1 shapes pack (24), Wilson 95 %; pass = 2/3 of judges.
- `judge_sheet_after_s35.png`, `judge_sheet_after_preink_s35.png`: the seed-35 order for a look by eye (contractor = 11).

## Result

| kind | before (shapes call 1, 24) | after, shipped (12) | after, pre-ink (12) | both after batches (24) |
|---|---|---|---|---|
| contractor | 3/24 | 4/12 | 5/12 | 9/24, fail (bar 2/3) |

The contractor reads three times as often as before but stays under the bar. The misses moved: before he was a patrol cop
(11 of 21 misses); now the long rifle carried low on a diagonal reads as a riot cop's baton (4), Mulroney's shotgun (5) or a catch-pole
(1). The brim is named by the judges who get him ("wide flat brim", "hard-hat bump").

Untouched kinds move by several judges between 12-judge batches (shield robot 9/12 and 7/12, rocket trooper 5/12 and 8/12 on the
same robot and trooper art), so a one-batch drop of an untouched kind is noise, not a result. Kinds this lane edited in the lineup: the
contractor only (the gunner's run sheets are not drawn by the lineup).

## Rejected variant: hat toned off the paving (`after_tone_rejected/`)
- `tone.py` (gtai-art/shapes2-n35) lifted the hat's pale greys that sat within 16 levels of the arena paving 60 % toward white
  (fewer "holes" in the flat-black dome). 12 fresh judges (seeds 801-812, 6 Sonnet + 6 Opus): contractor 2/12 (5 of 10 misses said
  Mulroney). Not shipped; the sheets were restored to the inked version.

## Note on the judged art
The `after/` lineup was rendered before `clip.py` cleared the long muzzle's pixels under the boot line on the standing sheets
(commit 80cabe915; 155 px across the 40 cells of the p70 walk). In the lineup's front pose that is the muzzle tip below the
boots, 1-2 screen px at 32 px/m; everything else the judges saw is the shipped art.
