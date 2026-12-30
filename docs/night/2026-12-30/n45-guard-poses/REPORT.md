# n45 guard-poses: report

King's three guards in his second phase. Switch `--guard-poses-n45`, off by default, drawing only.

## How it is now against before

- **Who strikes:** before, a guard with his blow coming looked like one who walks. Now his fist goes high and back, his free arm points at Rivet and he crouches, for the last 22 ticks.
- **Who is done:** after the blow his arms are in and low. A beaten guard falls the way he was hit and lies. Before, he stood with both arms spread for 7.5 s, the loudest shape in the fight.
- **The blind reader** is right in 16 of 20 stills, against 6 and 5 of 20 before. That is the brief's bar, met with nothing to spare.

## What I expected, and whether it held

- The brief guessed that the spread arms belong to a guard whose punch is over, or who is beaten. They are the **beaten** one. The rig's fall flings both arms out for a camera straight above; under the tilted camera his head and legs are upright cards, so he never lies down.
- I expected the tell to be too small. It was worse: from all eight sides it is the same picture as walking.
- I expected the first version to pass. It did not (10 of 20), see below.

Ticks over all guards, seeds 7, 3 and 11, close bot, 1482 ticks a fight:

| body | ticks | before | now |
|---|---|---|---|
| beaten | 3977 | stands, arms spread wide | falls in 13 ticks, lies |
| walks or waits | 3491 | arms forward | the same |
| arm up | 1798 | the same as walking | fist cocked beside the head, trembling; high and back for the last 22 ticks |
| after the blow | 902 | arms forward, sinking | arms in, low, bent |
| the blow | 462 | arms forward | one line from shoulder to fist |

## Earlier work found and used

- `docs/night/2026-12-30/n45-guard-room/REPORT.md`: its reader named the striker in 1 and 4 of 10 stills and blamed the spread arms. That was the start of this.
- `docs/night/2026-12-30/n45-boss-beat/REPORT.md`: a guard can be held with his arm up. So the full tell counts back from the blow and not forward from the raised arm, and he trembles while he waits.

## What landed, what was taken back

- `gang_poses.gd` (what he does when), `gang_puppet.gd` (lays it on the cut-out), `gang_fade.gd` (the old fade, moved out unchanged), lines in `king_rigs.gd`, six tests, a board of all moments from eight sides.
- Under the switch his head also looks at Rivet. As shipped it looks away: the head strip is drawn looking left and the code takes it to look right.
- Taken back: the high fist during the whole wait. A guard who only waited looked like the one who struck.

## See it

`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --rigs --boss=king --phase=2 --boss-cam --boss-beat-n45=on --guard-room-n45=on --guard-poses-n45=on`

Takes, same seed, tick and camera: `C:/Users/kazda/kiro/gtai-masters/n45/guard-poses/` (`frames.json`). Best first: `pair_tell.jpg`, `pair_beaten.jpg`, `strip_blow_off.jpg` with `strip_blow_on.jpg`, then the two films of seed 7.

## Measured

- **The fight does not change.** The log of the fight is equal to the byte, off against on, on seeds 7, 3, 11 (first version) and 7, 5, 9, 13 (final code), with boss-beat and guard-room on in both.
- **Cost:** two pairs of runs, off against on: 213 against 214 and 230 against 230 microseconds a guard a tick. No difference.
- **The reader.** 20 stills a side, 14 of them 12 ticks before a blow and 6 where nobody strikes, drawn by lot from the fights' states before I looked at them:

| lot | version | right of 20 | strikers of 14 | "nobody" of 6 |
|---|---|---|---|---|
| 1: seeds 7, 3, 11 | before | 5 | 0 | 5 |
| 1 | first version | 10 | 4 | 6 |
| 2: seeds 5, 9, 13 | before | 6, second reader 5 | 5 and 2 | 1 and 3 |
| 2 | final | **16, second reader 16** | 10 and 10 | 6 and 6 |

What to hold against that number:

- The readers are Claude agents who were told nothing about the poses, not people. They saw stills, not motion.
- **I changed the question between the lots.** Lot 1 asked who is "about to hit the hero", and readers answered "too far away" for true strikers. Lot 2 asks who is "about to throw his blow, whether or not it reaches". So 10 and 16 cannot be compared with each other; 16 against 6 and 5 can, the same question and the same moments.
- Lot 2 also leaves out strikers who are off the screen or under the HUD.
- Seeds 5 and 13 are nearly one fight, and one wind-up is in the lot twice (stills 6 and 19). Without the copy it is 15 of 19. That leaves 13 different wind-ups.
- The second final reader gave the same answer on all 20 stills, so he confirms the first and adds little that is new.

The four misses: in stills 14 and 18 two or three guards have their arms up within 10 ticks of each other and look alike; in 2 and 12 the striker is at or behind King.

## Checks

- Lint: all 23 checks pass (commit hook, full).
- Unit, `--changed=4ddd0c4e5` (my branch point): 330 passed, 0 failed, 0 skipped.
- Scenarios, `--changed=4ddd0c4e5`: 5 passed (city_replay, gunplay_fight, moves_replay, react_line, replay_60s).
- **Not finished: both with `--changed=int-n45`.** `int-n45` has moved on, so that names 198 files, mostly other lanes'; my time limits (270 s and 200 s) stopped them without a result. My own 16 files are what the runs above cover.

## Written outside my own folders

`project/tests/unit/test_guard_poses.gd`, `project/dev/guard_poses/`, one line in `docs/decisions.md`, three lines in `tools/debt/accepted.jsonl` (all for the board, 118 lines of dev code).

## Found, not mine

- The orange rings under the guards say nothing: several burn at once, also under guards who do not strike. Readers of both versions looked at them and were misled or left in doubt.
- The guards who ride King's car in his first phase use the same head strip, so by the code they look away from Rivet too. I did not change them.
- King's gold plates and his body hide a striking guard. No pose mends that.

## For the owner

1. **Turn `--guard-poses-n45` on?** I recommend yes, together with boss-beat and guard-room; I tested it only with both.
2. **Mend the riders' heads too?** I recommend yes. It is a small change, but it shows without any switch today, so it needs your word.
3. **Drop the rings under the guards?** I recommend trying it: the body now tells what the ring cannot.

## Still weak

- Two guards who strike within 10 ticks of each other look the same. The one who is first has no sign of his own.
- From behind, the high fist reads less well than from the front and the sides.
- I judged stills, strips and a sheet of film frames, never a fight at full speed with a hand on the stick.
