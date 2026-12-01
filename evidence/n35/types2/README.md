# n35 types2: make the weapon choice visible in play

- `waves.mjs`: the paired waves batch (copy of `evidence/n35/types/waves.mjs` plus `--entry=gauntlet|survival`
  and a pause file so a builder can take the one Godot slot between runs). Re-make:
  `node evidence/n35/types2/waves.mjs run --out=<abs dir> --seeds=1-20 --bot=average --arms=off,on --to=10 [--entry=survival]`
  then `... sum ... --from=6 --to=10` (and `--from=1 --to=5`).
- `waves/`: the summaries (`summary-<entry>-average-off-on-<from>-<to>.json`) and `runs.json` (every run's waves,
  compact) on the n35-types2 tree (= int-n35 `0ba7cd3bc` + view-only changes: cadence, deaths, react, survival merged).
- `take.mjs`: the staged robot take (`tools/film/owner_take.tscn`) with hit feel on, so the type sparks draw.
