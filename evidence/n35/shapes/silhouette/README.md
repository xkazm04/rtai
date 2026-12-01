# n35 shapes G3: flat-black re-judge after the robot signature edits

- Render: `cast_lineup.gd` on branch `n35-shapes` after G1 (`d724762d4`), 32 px/m, tilt 70, the shadow-free twin
  `audit_lineup_32ppm_tilt70_body.png` (gtai-masters/n35/shapes/lineup_after). Before = the n35 judges' 30-judge pack
  (`evidence/n35/judges/silhouette`, same protocol, same twin, pre-edit sheets).
- Pack: `python -I tools/art/silhouette_pack.py --sheet=<..._body.png> --out=<dir> --seed=200 --judges=12` and again with
  `--seed=300 --judges=12`: 24 judges, each on its own shuffle (seeds 201-212, 301-312), cut `body`.
- Brief: `evidence/n35/judges/brief_silhouette.md` verbatim (flat crops only).
- Judges: fresh blind Claude sub-agents (read-only Explore agents, answers returned as text, written by the builder):
  seeds 201-206 and 301-306 claude sonnet; 207-212 and 307-312 claude opus (12 Sonnet + 12 Opus).
- This folder: `after/` = every judge mapped onto the seed-201 image names (`judge_rates.py --merge --key=<j01 key>`).
  `rates.md` = after (24) beside before (30), Wilson 95 %; pass = 2/3 of judges.
- `judge_sheet_{before,after}_s35.png`: the same seed-35 order before / after, for a look by eye.
