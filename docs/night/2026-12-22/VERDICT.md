# Night 43 verdict (owner, 2026-12-22)

Nine of the ten Opus 5.6 directions ship on by default. Merged in `70f52e2ca`, reviewed on the results page, promoted by the owner the same morning.

| Direction | Verdict | Compare with |
| --- | --- | --- |
| Bosses learn you, and remember | on | `--bossmind-n43=off` |
| Rivet in two halves | on | `--halves-n43=off` |
| Claw and finishers | on | `--claw-n43=off` |
| Weight between poses | on | `--weight-n43=off` |
| Bodies stay out of walls | on | `--hunt-n43=off` |
| A street with a life | on | `--street-n43=off` |
| Attacks in turn | on, with less waiting: `wait_m` 1.5 -> 1.0 in `squad_conductor.json` | `--conductor-n43=off` |
| Enemies that lose you | on | `--hunters-n43=off` |
| A run with a shape | on | `--run-n43=off` |
| Ink light and boss rooms | kept, off | `--light-n43=on` |
| Enemies that change plan | kept, off | `--hunters-plans=on` |

`--n43=off` plays the night 42 profile. `--n43=on` equals a normal launch, so it leaves the light off too (`NightUmbrella.HELD`). A tape with a flags header from before this promotion replays without night 43.

## Answers
- The robot gunner's cannon waits its turn in the phrase: yes.
- A car hit costs health at the price already in `bodies.json`: yes.
- Boss memory lines: the director drafts two a boss, the owner approves them.

## Next, picked by the owner
Rivet stays visible in close fights. Street enemies are solid to him. The hook thrower against a runner. A thrown enemy knocks others off balance, without damage. Rivet's standing pose repainted to match his run. Enemies crushed by the ghost's slam fall. The parked car on a city roof.

Not picked: people keeping their distance from a body; officers ignoring a still Rivet at the start of quest 1.

## Known when it shipped
- Torque's leaping kick crosses an object in 4 of 34 random boss fights (bodies crossed walls in 11 of 34 before).
- A typical gauntlet frame took 9.1 ms against 7.1 (one pair on a shared machine), with a short burst of slow frames in wave 2; the living street is most of it.
- Nobody had played it by hand when it was judged; the attack wait of 1.0 m was not measured again beyond the test suites.
