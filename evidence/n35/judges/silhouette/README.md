# n35 judges J2: flat silhouette, fair pack, 30 blind judges (register `silhouette` source)

- Render: `cast_lineup.gd` at HEAD `fae9d550e` (int-n35 + J1), 32 px/m, tilt 70, front three-quarter; the
  shadow-free twin `audit_lineup_32ppm_tilt70_body.png` (rig cast shadows, card contact shadows and war rings hidden).
- Pack: `python -I tools/art/silhouette_pack.py --sheet=<..._body.png> --out=<dir> --seed=<s>` (cut `body`: nothing cut).
- Brief: `evidence/n35/judges/brief_silhouette.md` (the n33 j5 brief; flat crops only, no grey, no key).
- Judges (Claude sub-agents, each fresh, blind, read-only; answers returned as text and written by the builder):
  - `sil_body` seed 35: 6 x claude sonnet (np1-np6) + 6 x claude opus (no7-no12), one shared sheet order.
  - `sil_body_s36` seed 36: 6 x claude sonnet (nr1-nr6), one shared sheet order.
  - `multi/s101..s112`: one judge per shuffle; s101-s106 claude sonnet, s107-s112 claude opus.
- This folder: every judge mapped onto the seed-35 image names through the kind each image truly shows
  (`python -I tools/art/judge_rates.py --merge=... --key=sil_body/key.json <packs>`). `answers_n*.json` = 30 judges.
- Rates: `python -I tools/art/judge_rates.py evidence/n35/judges/silhouette` (Wilson 95 %; pass = 2/3 of judges).
