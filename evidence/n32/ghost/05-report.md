# n32 ghost 05 report: Tonnage at 7 m

Full tables, commands and caveats: `evidence/n32/ghost/05-tonnage-7m.md` (+ raw json, stills, `05-tonnage-7m-bond.py`).

Commits: `641e953c0` (lab), `5138d1d07` (play, bond, mastery, radius). Nothing outside `evidence/n32/ghost/05-*` changed.

Commands (all `node tools/dev/run.mjs <entry> ... --`, lane lock tag 05, exit 0, SCRIPT ERROR 0):
- lab: `ghost_measure -- --mode=lab --radius=6.5,7 --full=only --at=spot`
- play 7 m: `ghost_measure -- --mode=play --seeds=10 --waves=4 --form=tonnage`; 6.5 m: plus `--radius=6.5 --full=only --at=spot`
- stills: `ghost_n31_beats --windowed -- --ppm=64 --at=25,27,28,30` and `--at=30,...,60`

| | 6.5 m | 7 m |
|---|---|---|
| lab 8 cops hit | 86.7 % | 89.2 % |
| lab 12 cops hit | 89.1 % | 92.9 % |
| play hits / deploy, median / mean | 4 / 4.83 | 4 / 5.19 |
| play kills / deploy, median / mean | 4 / 4.83 | 4 / 5.19 |
| deploys per run | 5.2 | 4.8 |
| bond per deploy | 19.3 | 20.8 |
| mastery (70) reached in 4 waves | 7 of 10 | 8 of 10 |
| mastery wave per seed 1..10 | 3,-,2,2,3,3,3,-,-,4 | 3,-,3,2,3,3,3,-,4,3 |

Drawn radius at 64 px/m: crack front 448 px = 7.00 m (dump tick), shock ring 443 px = 6.92 m (6 ticks after, horizontal axis; vertical is ~0.93 from the tilt). Both pass 7.00 +- 0.25.

7 m raised the share of a cluster hit by 2.5 to 4 points at 8 and 12 cops and the play mean by about 0.36 hits and kills per deploy (median unchanged at 4), costing nothing in deploys. It brought Tonnage's mastery bar one run earlier on average (8 of 10 seeds vs 7, median wave 3 either way), within the noise of 10 seeds.

Could not do or caveats: the 6.5 m play and lab arms are the tool's what-if full circle, not the old shipped strike code (HEAD is 7); bond is computed from the logged deploy kills at 4 each (no stun log, Tonnage stuns nobody), not read from `GhostBond` live; seeds diverge after the first deploy. Ring radius depends on a centre estimate (988, 578 px) from the frame, error under 3 px.
