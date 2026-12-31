# n45 dead-linger: report

Worked 00:59 to 02:00 on 31 December 2026. The switch is `--dead-linger-n45`, off by default. Only the drawing changes.

## Now against before
1. Before, a dead man turned black and shrank away six seconds after his death, wherever he lay. Now he lies as he fell for as long as the picture shows him.
2. He goes once he lies 20 m outside the picture. If more than 48 lie there, the farthest one nobody sees goes first.
3. In ten counted street fights, 89 bodies vanished in the picture before. Now none do.

**What a player will not notice:** the limit of 48. The most that ever lay in the picture was 24.

## What I expected, and whether it held
- *Expected: the fault sits in `project/features/combat/decay/`.* Only for the arena. The street never loads that code: a second clock with the same rule in
  `project/features/combat/kills/robot_death_decay.gd` blackens the men Rivet kills with a finale, and every robot. Both are covered now.
- *Expected: many bodies cost frame time.* Nothing I could tell from the noise (below).

## Earlier work found and used
- The rule is the owner's wish of 4 November 2026: hordes without a floor full of bodies. The sim's half of it is untouched: the dead still leave the fight after 7.2 s.
- `CrowdRemains` (n45 bystander-steps, dead-stay) keeps the city crowd's dead by taking over their lying sprites. I use the same way.

## Landed
- `LingerLedger`, `LingerDecay` and `CorpseLinger` in `project/features/combat/decay/`; the numbers are in `project/data/tables/corpse_decay.json`, row `linger`.
- A counter, `project/dev/dead_linger/`: it plays each seed with the switch off and on in one engine.
- `project/tests/unit/test_dead_linger.gd`, five tests.

Taken back: nothing. Not built: letting a body go because something covers it.

## See it
`node tools/dev/run.mjs gauntlet --windowed -- --seed=11 --bot=average --pick-view --pick-hold=0 --waves=5 --start-loadout=machine_pistol --dead-linger-n45=on`
(from tick 660, beside the crates).

## Measured
Bodies that vanish in the picture, no window, average bot, 30 to 40 s a fight:

| | dead | vanished, off | vanished, on | most in the picture, off / on |
|---|---|---|---|---|
| Five fights: seeds 11, 12, 4, 13, 3 | 106 | 70 (23 a minute) | 0 | 11 / 24 |
| Five new ones: seeds 21 to 25 | 58 | 19 (7 a minute) | 0 | 12 / 14 |
| Two full waves: wave 9 seed 1, wave 12 seed 3 | 44 | 17 | 0 | 12 / 19 |
| Seed 11 with `--n45=on` | 22 | 15 | 0 | 8 / 15 |

- Of the new five, seed 24 had no dead and seeds 23 and 25 lost one body each, so they prove little.
- The state hash of every second is equal, off against on, in all thirteen pairs.
- Frame time, `street_ab` bare, seed 11, two waves, 1080p, in the order off, on, on, off: median 6.28, 6.50, 6.89, 6.52 ms; 99th percentile 12.0, 13.7, 14.0,
  13.6 ms; slowest 35.1, 26.0, 36.4, 34.1 ms; over 25 ms 2, 1, 4, 1 frames. On is 0.3 ms higher on average, and two equal runs differ by 0.2 to 0.4 ms, so it is
  not proven either way. Two more draw calls. The processor stood at 25 to 53 % and two or three other engines were running. The fullest waves were not timed.

## Checks
- Lint: all 24 checks passed at the code commit. An earlier run under load showed `tools/gauntlet/batch.test.mjs` red once; it did not come back.
- Unit: the last run, eight files, 53 passed, `test_crowd_readback` among them.
- Scenarios: `corpse_horde`, `brutality_kills`, `quest_collect_call` passed, with the switch off. None ran with it on.
- Not run: the full suites, as the rules say.

## Written outside my folders
`robot_death_decay.gd` and `kill_view.gd` in `project/features/combat/kills/`, `project/features/arena/arena_robot_rigs.gd`, the schema of the decay table, a line in
`docs/decisions.md`, four in `tools/debt/accepted.jsonl`. No quest file. Quest 1 and the prologue's own bodies keep the old rule by the code; I did not play them with
the switch on. A quest fight in the open city uses the same drawers, so its dead stay too.

## Found, not mine
Nothing new.

## For the owner
One question: may the dead stay? It undoes the look of the November rule. I recommend yes: 24 bodies did not hide the living in the stills I looked at.

## Still weak
- **In the arena the body outlives its blood.** The blood goes after 16 s, as before, and the oldest men then lie on a clean floor. The brief says to leave the blood
  alone. The film `arena_horde_on.mp4` shows it. In the street the blood stayed throughout the film.
- The slow fade at the limit of 48 was never reached. A unit test covers its numbers; nobody has seen it.
- Survival and the police chase use the same code, but I neither counted nor filmed them.
- I looked at stills of the films, not at them moving.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/dead-linger/` with `frames.json`. The pair for a card is `close_off.jpg` and `close_on.jpg` (seed 11, same frame).
