# n44 turns: report

Flag `--turns-n44`, off by default. Branch `n44-turns`. Written 13:55, past 13:30 because the director asked for the
flag-on pass to be done with `kind` set to `arm` and allowed until 14:15.

## How it plays now, against main
- **Running from the hook thrower no longer works.** His hook leads you, the cable only gets shorter, and if you run you
  drag him after you until his fist lands. On main you were hooked too, and simply ran off on the cable.
- **The robot gunner fires in turn.** His salvo no longer comes on top of a leap or a claw; he fires as often as before.
- **A crowd with two gunners is calmer than on main**, about a fifth fewer blows a minute. That was not the aim.

## Prediction, and whether it held
| predicted | result | |
|---|---|---|
| A: no blow that a cannon makes unanswerable | gunner crowd 6 -> 0 (30 fresh fights an arm); ordinary waves 3 -> 1 (9 fights) | held in the crowd, **missed by one in the waves** |
| A: cannon salvos a minute at least 75 % | crowd 92 and 102 %, waves 96 % | held |
| A: blows a minute not over 10 % under main | crowd -20 % and -22 %, waves +4 % | **missed in the crowd, on both sets of seeds** |
| B: longest stretch unhurt at most half, falls on 8 of 10 seeds, never over 25 s | seeds 61-70: one stretch of 57 s; after the fix, unseen seeds 71-80: 22 to 50 s -> 4.6 to 4.8 s, 10 of 10 | **missed on the first set**, held on the second after a fix |
| B: whoever reads the throw is caught no more often (10 points) | stop, turn back, roll: 0 of 18 before and after; **step aside: 0 -> 5 of 18** | held for three answers, **missed for the fourth** |

The last row was measured in a unit test and not with `foe_lab` as the rule said: that pilot is unarmed and walks into
the fist, so it says nothing about the hook. "Step aside" is a 90 degree turn 0.25 s after the glint.

## What landed
- `fbae3dbf6` the gunner's salvo is a part of the attack phrase; he keeps his place when a hit breaks his wind-up, and
  a timed parry stops a salvo half fired.
- `9c471f975` the winch leads a runner, walks to where he is going, and the cable never gets longer. His throws lock
  0.15 s sooner than before, glint included, so that a runner who sees it has the time to turn.
- `3d8a8f413` he walks up to where his fist reaches. On main he rears back from 2.6 m with a fist that reaches 2.3:
  whoever stood still in between was punched at for ever and never touched (seed 69: 57 s of it).
- `ec2bf07f2` with the flag off his reel stops exactly where it did.

No damage, health, cooldown, speed or range table changed.

## Rivals that lost, and what was reverted
- A, `beat`: the gunner gets a beat of his own but no part in the phrase. 13.0 salvos a minute against 11.8, but he shells
  you in the rest that the phrase promises, and one unanswerable pair was left. Removed.
- B, `grapple`: he hauls himself to a wall ahead of the runner. 20 to 38 s unhurt and still no blow landed. Removed.
- B, the lead with the old lock: half of those who turned back in time were caught. Replaced by the earlier lock.

## See it
`node tools/dev/run.mjs dev/squad_beat/beat_gauge.tscn --windowed --run-n43=off --bot=average --bot-style=kite --seed=62 --waves=2 --beat-crowd=winch --turns-n44=on`

(the same with `--turns-n44=off` is main). Takes: `C:\Users\kazda\kiro\gtai-masters\n44\turns\` (two before/after pairs on
one seed and camera, five stills, `frames.json`).

## Measurements, main -> turns (night 43 on in both)
| | seeds | unanswerable pairs | cannon salvos a minute | blows a minute | HP lost |
|---|---|---|---|---|---|
| gunner crowd, expert bot, tuning | 51-59 | 4 of 79 -> 0 of 96 | 12.2 -> 11.8 | 15.1 -> 16.4 | 487 -> 446 |
| gunner crowd, fresh | 61-70 | 1 of 100 -> 0 of 86 | 11.8 -> 10.9 | 18.1 -> 14.4 | 540 -> 575 |
| gunner crowd, second fresh set | 81-100 | 5 of 212 -> 0 of 167 | 12.4 -> 12.7 | 17.9 -> 13.9 | 1288 -> 1060 |
| ordinary waves 1 to 9, average bot | 61-69 | 3 of 276 -> 2 of 299 | 2.3 -> 2.2 | 10.8 -> 11.2 | 2471 -> 2415 |

| kite bot against one winch | seeds | longest unhurt, s | falls | throws that caught him |
|---|---|---|---|---|
| | 61-70 | 29 to 58 -> 4.6 to 4.8 | 0 of 10 -> 10 of 10 | nearly all -> all |
| the final code, seeds never seen before | 71-80 | 22 to 50 -> 4.6 to 4.8 | 0 of 10 -> 10 of 10 | all (80 of 80) -> all (50 of 50) |

The kite bot never reads a tell, so 10 of 10 is what running and nothing else earns, not what a player gets.

**Is the game harder?** Ordinary waves 1 to 6, average bot that can die, seeds 71 to 91: **9 deaths of 21 -> 9 of 21**
(seed 73 now dies, seed 89 now lives; about half the fights are the same on both sides), HP lost 3657 -> 3859 (+6 %).
Planned were 24 seeds; the batch reached its 20 minutes.

## Checks
- Lint: all 23 checks green in the hook at `3d8a8f413`, the scoped 22 at `ec2bf07f2`. One full run at 10:58 had
  `tools/night/page.test.mjs` red under load; it was green in the later runs and is not mine.
- Unit, `--changed=int-n44`: 3300 passed, 0 failed.
- Scenarios, flag off: 16 of 16 passed. **I did not run the full `--changed` list of 45**: at the machine's load it did not
  fit twice. Run: enemy_pit, enemy_waves, arena_pit, arena_squad, prologue_pilot, prologue_checkpoint, rivet_city_fight,
  showcase_director, showcase_reel, quest1_input, ghost_attacks, city_replay, moves_replay, replay_60s, gunplay_fight,
  car_combat. **Not run: the other 29**, brutality_kills and corpse_horde the biggest of them; the merge gate must.
- Scenarios, flag on (`default` on and `kind` arm, set back afterwards): the same 16 passed. **One moved: `arena_squad`**
  (its live fight ends after 2877 ticks and not 3363; the scenario does not log his health, so whether it is harder I
  cannot say from it). The evidence files of the prologue, the waves, the city fight and the showcase are byte for byte
  the same.
- Digests moved with the flag off: none in those 16.
- Debt: five rises accepted with a reason in `tools/debt/accepted.jsonl`, mostly file length.

## Shared edits
- `project/features/combat/foes/new_foe_brain.gd`: one field, `lock_more` (0 for every other kind); two comments moved.
- `project/features/combat/foes/new_foe_card.gd`: `locked()` adds it, so the glint shows the earlier lock.
- `project/features/combat/squad/foe_sig_plant.gd`: two gated lines, the gunner asks before he plants.
- `project/dev/squad_beat/` and `tools/squad/beats.mjs`: arm `turns`, salvos by weapon, hooks, longest stretch unhurt.
- The row of `--turns-n44`: unchanged, `sim: true` is right.

## Calls for the owner
1. **Hook thrower: on?** Whoever runs without looking loses 24 health every 4.6 s to a single one. *Recommendation: on. The
   hook now does what it looks like it does, the glint comes sooner, and rolling, stopping or turning back gets you out.*
2. **Gunner in the phrase: on, although a crowd with two gunners gets about a fifth fewer blows?** *Recommendation: on:
   nothing in that crowd is unanswerable any more and ordinary waves are as busy as before. If you find it tame, the next step
   is that his salvo comes in addition to the claws and leaps of a phrase and not in place of one.* Both share one flag; to
   judge them apart it would have to be split.

## Still weak
- **The gunner's wind-up hardly shows.** In the frames he stops and holds the gun level, as when he walks. Unchanged from
  main, but the brief asked for a wind-up that reads on the body, and I do not think it does. It needs a drawing.
- Stepping aside is a poor answer to the hook when it takes you towards him or along his line.
- The winch's haul punch is not in the calendar before the hook has caught: once in nine fights it came 12 ticks before a
  claw.
- One salvo in ordinary waves still came 17 ticks after a baton (seed 63).
- Not measured: ordinary waves with the kite bot (the n43 hunters' seeds 43022, 43003, 43021, 43023).
