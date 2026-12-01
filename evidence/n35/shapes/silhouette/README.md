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

## Rejected variant: gunner v2 (`after_g2/`)
- A second Codex pass (6 plates, gtai-art/shapes-n35 jobs `g2_*`) made the gunner's shoulder barrel half again as thick with a
  square muzzle block in place of the flared mouth, everything else as shipped in G1. Lineup `gtai-masters/n35/shapes/lineup_after_g2`.
- 24 fresh judges (seeds 401-412, 501-512; 12 Sonnet + 12 Opus), same protocol: robot_gunner 14/24 (v1 15/24) and 8 of 24 judges
  named the gunner `rocket_trooper` (v1: 3): the fat round muzzle read as a rocket warhead; rocket_trooper fell to 14/24 (v1 17/24).
  The v2 sheets were not committed; the shipped gunner is v1.
- Noise floor: the untouched patrol cop scored 12/24 in one 24-judge run and 21/24 in the other on the same human art, so a
  difference of a few judges between two runs is not a result.
