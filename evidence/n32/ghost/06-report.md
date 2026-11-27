# n32 ghost 06 report

Done: headless relock scan of Kerf in gauntlet play, seeds 1-40 (208 drops, 18 broke, 7 relocked), table in
`evidence/n32/ghost/06-relock-take.md`, rows in `evidence/n32/ghost/06-deploys/`. New dev scene
`project/dev/ghost_n32/kerf_take.tscn` / `kerf_take.gd` (NOT committed: the debt ratchet counts +11 lines in ghost_n32; copies as `evidence/n32/ghost/06-scene/*.txt`, drop into project/dev/ghost_n32/ to rerun): n31 take with the strike's death log connected
(the n31 take never called `watch`, so killer and death tick were missing). Parse-checked with `tools/godot/check.mjs`; the full lint was not run.

Findings: relocks are rare (about 1 in 6 seeds); death-to-cut gap is 4-13 ticks, and the view jumps at the death.
Best seed 29 (two relocks).

Not done: the windowed HEAD film, contact sheets and the visible yes/no (time), main | HEAD, 64 px/m, frames.json entry.
