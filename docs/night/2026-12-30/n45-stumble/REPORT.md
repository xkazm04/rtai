# n45 stumble: report

**Now against before**
- Before: Rivet shouldered a patrol cop up to 0.6 m aside and the cop kept aiming, arms and knees unmoved.
- Now (`--stumble-n45=on`, off by default): his arms fly up, he steps back, catches himself wide-legged and comes up
  aiming, in about 0.45 s. The boot that carries him stays on its spot. A thrown body that hits him does the same.
- It is only drawn. If he shoots, strikes, is hurt or falls, the stumble gives way at once.

**Expected, and whether it held.** I expected that one still would be enough to see it and that the boot would stand.
The boot stands. The still is enough in the staged shove, not in a crowded fight: there he is small and Rivet's body
often covers him.

**Earlier work used.** The brief names `squad_shoulder.gd`; that is the squad's formation walk. The shove is n44's
`SolidPress._shove`, the thrown body n44's `StanceTally.knocked`. The lab builds on n44's solid lab and gauge, the
packer on `tools/art/rivet_stand.py`. A sprint already knocks a man down with its own drawings; left alone.

**Landed.** Twenty drawings of the patrol cop (3 images of the 6 allowed, no retry), the view, a lab, a census, 7 tests.
**Taken back.** The wound's own drawings played on a shove: he clutches his belly, the pistol vanishes, he slides.
Two timings of the catch that readers took for a crouch.

**See it:** `node tools/dev/run.mjs dev/shove_lab/shove_lab.tscn --windowed --any-flag --pick-view --stumble-n45=on`
(add `--lab-thrown` for the thrown body; `--stumble-n45=off` for before).

**Measured**

| | off | on |
|---|---|---|
| planted boot slides, staged shove, he looks left / up / down / right | 12.3 / 18.6 / 19.0 / 17.2 cm | 0.0 in all four |
| a reader told nothing | "a brief stumble", or a duck, 70 % | "shoulders him aside, so he stumbles with his arms flung out, catches his balance", 80 % |
| state hash at tick 2160, gauntlet, rushing bot, seed 60 | 386054887 | 386054887, 2 stumbles drawn |

- The 0.0 is read at the point the drawing is locked to; a unit test checks the drawn sole itself.
- The off reader guessed a stumble too, so the reading test separates the two less clearly than the pictures do. Two
  earlier readers, on earlier timings, took the catch for a possible crouch (75 % and 45 % sure of a stumble).
- Census of eight bot fights: 23 of 24 shoves hit a patrol cop; 11 of 24 were under 0.1 m, which draws no stumble.

**Checks**
- Unit: `--changed=int-n45` 8691 passed, 0 failed, 3 skipped. That run began before the last changes to the timing and
  the lab; what those reach was run again on the final code: 7 passed, 0 failed.
- Lint: all 23 checks pass. Four debt rises are accepted by name in `tools/debt/accepted.jsonl`.
- Scenarios: `--changed=int-n45`, switch off: all 51 ran without a failure, but the frame budget of `rig_stress` could
  not be judged on the busy machine (1.008 ms against 1.000). Run alone afterwards it passed.

**Written outside my folders:** `project/features/bodies/solid_bodies.gd` and `solid_press.gd` (they note how far a man
was shoved; not part of the state), one line in `project/features/combat/squad/foe_cast_view.gd`,
`tools/art/cop_stumble.py`, `project/dev/shove_lab/`, `project/tests/unit/test_street_stumble.gd`,
`tools/debt/accepted.jsonl`, `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`.

**For the owner:** switch it on? I recommend yes, after a look at `lab_on.mp4` and `rush60_on.mp4`: it changes no fight.

**Still weak**
- Only the patrol cop. Riot cops, the pouncer and all others still slide.
- In a real fight it is easy to miss: a shove big enough comes about once or twice a fight, often half behind Rivet.
- A thrown body hitting a cop was seen only staged. Duel fights with seeds 1 to 5 (two waves) and seed 1 (four waves)
  never showed it; seed 2 with four waves ran out of time.
- Seen from the front or the back the wide catch is still the most ambiguous drawing.
- The drawings are made for the 70 degree camera and are used in the other card views too.

**Images used:** 3 of 6. **Takes:** `C:/Users/kazda/kiro/gtai-masters/n45/stumble/` with `frames.json`.
