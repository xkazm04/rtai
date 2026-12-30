# n45 boss-beat: report

Switch `--boss-beat-n45`, off by default. Branch `n45-boss-beat`.

## How it is now against before
- **King's guards and Kronk's cultists no longer strike on the same moment as their boss, or as each other.** On 20 seeds
  nobody had looked at, 36 pairs of blows within 0.35 s became 1.
- **A helper whose moment is taken stands with his arm cocked, turning with Rivet, and steps in after the boss.** From there he
  always needs 0.4 s, so the release can be seen.
- **The boss waits for nobody** and is as busy as he was; the helpers swing as often.

## What I expected, and whether it held
| expected | result | |
|---|---|---|
| collisions are common wherever a boss has helpers | common only up close in King's court (about a third to a half of the gang's blows); rare with Kronk | half |
| the conductor's way (do not raise the arm before the moment is free) carries over | the arm is nearly always up before the boss begins a quick blow; the gate halved the gang's blows | **missed**, replaced |
| pairs down by three quarters | 36 -> 1 | held |
| blows a minute within 5 % | boss -2 %, all blows -2 %, helper swings -1 %; helper blows that reached Rivet -6 %, inside the noise | held, the last one not shown |

## Which boss fights have helpers
King (three bodyguards in his second phase) and Kronk (two cultists at a time, up to four a phase). Krump and Torque have none.
Servo's drones are his own attack, not fighters with a clock: not touched, not measured. The gauntlet can put a real boss (Torque) among
a squad, but only with `--gauntlet-boss=on`, which is off in a normal launch: **not covered**.

## Measured, off -> on
The boss bot with a person's late reads (`average`: the gauntlet's own bot of that name does not see a boss's tells, so I used the boss
bot's `--bot-human`), and the same one that fights close and parries (`parry`: `--bot-human --bot-style=duel`). 60 s a fight at most,
King from phase 2. Rates a minute; a helper's over the time one stood.

Final code, seeds 31 to 50, never looked at before:

| | pairs within 0.35 s | boss blows | helper swings | helper blows that reached him |
|---|---|---|---|---|
| King, average | 7 -> 0 | 14.9 -> 14.6 | 8.1 -> 8.4 | 1.5 -> 1.2 |
| King, parry | 19 -> 0 | 26.8 -> 26.2 | 25.0 -> 23.9 | 13.8 -> 11.8 |
| Kronk, average | 5 -> 1 | 17.9 -> 17.9 | 10.2 -> 10.0 | 3.3 -> 2.2 |
| Kronk, parry | 5 -> 0 | 22.8 -> 22.4 | 12.9 -> 11.0 | 5.0 -> 6.0 |
| **all 80 fights an arm** | **36 -> 1** | 19.9 -> 19.6 (-2 %, 90 % range -4 to +1) | 11.7 -> 11.5 (-1 %, -8 to +6) | 4.2 -> 3.9 (-6 %, -19 to +7) |

- Of the 36, 29 had the boss in them. Health lost 9994 -> 10239, deaths 59 -> 61: no easier and no harder that one could tell.
- The pair left: Kronk's magnet drags Rivet into a cultist's lunge, 20 ticks after the pull caught him.
- Two rows go beyond 5 % on their own: Kronk with the average bot loses a third of the cultists' few blows that arrive, Kronk with the
  parrying bot 15 % of their swings. On seeds 11 to 30 the first went the other way (+15 %), so I read it as noise; it is not proven.
- A helper's wind-up, 0.8 s (King) and 0.9 s (Kronk): with the wait half are under 0.92 s, nine in ten under 1.6 s, the longest 2.5 s.

Earlier versions: seeds 1 to 10 for choosing (18 pairs -> 0), seeds 11 to 30 for the version before the last (38 -> 0, but helper swings
-12 %, which is why there is a last version).

## What landed
- `aeadd6f8d` helpers hold their raised arm until the boss's blow is over (`BossBeat`), on the conductor's own `ConductorCalendar`, which
  now books a boss's blow; whoever raised his arm first strikes first; the drawn arm of King's guards waits with him.
- `b4fe21a04` a lunge that ends more than a metre short of Rivet needs no turn and takes none.
- The lab that counts: `tools/bosses/beat.mjs`.

**The rival that lost, and taken out:** the gate. Same seeds: as few collisions (1), but King's gang landed 5.6 blows a minute on the close
fighter instead of 12.6. **Changed on the way:** the spacing from 0.43 to 0.5 s.

## Earlier work I found and used
`n43-conductor` (the calendar; "boss blows are not in the calendar"), `n44-turns` (as a part of the phrase it cost a fifth of the blows, as
an extra nothing: so the wait here comes off the idle end of the helper's own cooldown), and `docs/decisions.md` for both.

## See it
`node tools/dev/run.mjs dev/arena/arena.tscn --windowed --rigs --boss=king --phase=2 --boss-brain=on --duel-kit=on --stance=on --boss-beat-n45=on`

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/boss-beat/`, one before/after pair on one seed and camera, two stills, `frames.json`. The
camera is nearer than in play, so that the guards' arms can be read. No Kronk film.

The numbers again: `node tools/bosses/beat.mjs --boss=king --phase=2 --seeds=31-40`.

## Checks
- **Lint:** all 23 checks pass (full run, before this commit).
- **Unit**, the 508 files `--changed=int-n45` reaches, in six parts: 3240 passed, 0 failed. One part did not start at first (Godot "cannot
  be run" on the busy machine) and passed when run again. After that only one line of my own test changed (it now says "off" outright).
- **Unit with the switch on** (row set to `arm` / `on` for the run, put back): the boss, King, Kronk and conductor tests, 646 passed, 0 failed.
- **Scenarios**, the 44 that `--changed=int-n45` reaches, in four parts: 44 passed, switch off. None of them plays a boss with helpers, and I
  did not run them with the switch on.
- **Switch off changes nothing:** 20 fights (King and Kronk, seeds 1 to 10) end in the same state hash as before my first change, 20 of 20.
- The parity, bench and full suites were not run.

## Written outside my own files
- `project/features/bosses/boss_hook.gd`: one line, hands the helpers their beat (null with the switch off).
- `project/features/bosses/king/king_rigs.gd`: two gated lines, the guards' drawn arm waits. Kronk's cultists needed none.
- `project/features/bosses/boss_beat.gd` (new), `project/dev/boss_beat/` (new), `tools/bosses/beat.mjs` and its test (new).
- `project/data/schemas/squad_conductor.schema.json`: two rows for the two new numbers of my table.
- Two debt rises accepted: the dev lab (148 lines), `king_rigs.gd` at 202 lines.

## For the owner
**On?** *Recommendation: yes.* If the guards stand cocked for too long, `boss_beat_s` in `squad_conductor.json` is the number.

## Still weak
- Nobody has played it with a stick. A cocked arm that waits a second may read as menace or as a stall; the bots cannot say.
- Up close in King's court the guards stand in a heap, so one often cannot see which arm is up. This lane does not change that.
- The gauntlet's real boss among a squad (off in a normal launch) is still not in the squad's calendar.
