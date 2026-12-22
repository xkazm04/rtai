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

# Day 44 verdict (owner, 2026-12-22, evening)

"Ship to github main all as built." The settings are the ones recommended on the results page.

| Direction | Verdict | Compare with |
| --- | --- | --- |
| Rivet's dodge is a drawn shoulder roll | on | `--roll-n44=off`; the slide: `--slide-n44=on` |
| Rivet stands as the robot who runs | on | `--stand-n44=off` |
| You never lose Rivet | on | `--seen-n44=off` |
| Hits that land | on | `--impact-n44=off` |
| Street enemies are solid | on in street fights, off in the prologue | `--solid-n44=off`; everywhere: `=all` |
| The hook thrower catches runners, the gunner waits its turn | on | `--turns-n44=off` |

`--n44=off` plays night 43.

## Open, not built or not on
- The ten boss memory lines (two a boss) and the restart near the pistol in the prologue wait for the owner's word.
- Offered as next: the flat collar on the street walk and run, Rivet's body with a gun redrawn to match, a wind-up you can read on the gunner, a health bar in free roam, a drawn stumble.

## Known when it shipped
- Nobody had played it by hand. Frame cost: one Servo fight had 3 to 135 slow frames over four runs on a busy machine; the shipped build on a quieter one had none, with the same typical frame as without the day (8.3 ms).
