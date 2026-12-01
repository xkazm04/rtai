# n35 judges J3: dot paths for all 12 kinds, 12 blind judges (register `dots` source: `merged/`)

- Tracks: gauntlet `node tools/gauntlet/kinds.mjs --out=<dir> --seeds=8 --tracks-seeds=1-8` (10 kinds) and the
  prologue `node tools/dev/run.mjs res://dev/cast/cast_prologue_tracks.tscn --seeds=1,3,4,5,6,8 --out=<dir>`
  (subjects: appliance_warden, sergeant_mulroney; seeds 2 and 7 loop the formation for the whole 300 s budget and
  were left out). Both sets in one folder.
- Packs: `node tools/gauntlet/dot_clips.mjs --tracks=<dir> --out=packs/dN --seconds=8 --partners --shuffle-seed=35N`
  (N = 1..12): the same 24 clips (2 per kind, pick seed 1), each pack its own order. Clip PNGs kept for d1 only.
- Brief: `evidence/n35/judges/brief_dots.md` (n33 j3 brief, flip kind lines, plus the two prologue kinds from
  enemies.json `doc`). Judges got a copy of the pack without key.json.
- Judges: d1, d3, d5 claude sonnet; d2, d4, d6..d12 claude opus. Answers returned as text, written by the builder.
- `merged/`: every judge on d1's clip names, matched by subject window (kind, seed, uid, t0);
  `python -I tools/art/judge_rates.py --merge=merged --key=packs/d1/key.json --prefix=answers_ packs/d*`.
- Rates: `../dots_rates.md`.
