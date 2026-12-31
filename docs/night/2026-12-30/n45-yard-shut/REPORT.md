# n45 yard-shut: report

Switch `--yard-shut-n45`, off by default (`sim` true). 00:43 to 02:00 on 31 December 2026. No images used.

## Now against before
1. **Rivet stays on the floor.** Before, he walked, rolled or was thrown off it in all five yards, up to 5.2 m on to blank paper. Now 0 ticks outside in 75 one-minute fights; he slides along the edge.
2. **Servo is not trapped.** Before, he stood in the black hut for 140 of 600 s, 27 s at a stretch. Now the hut is not there in a boss fight.
3. **The upper wall has no gaps,** so nobody rolls out behind it, and no boss gets through a high wall.

**A player notices** the edge, and Servo in the open. **He will hardly notice** the two shut gaps, and that no boss gets through a high wall: with the hut gone, only the upper wall is left to stop one.

## Expected, and whether it held
- The edge was as the brief said.
- **How Servo gets in: my first guess was wrong.** I thought he squeezes through on foot; my own test said no. Traced tick by tick (seeds 4 to 8): on foot he stops at the door. Then he lunges (swipe, backhand) or vaults to a spot fixed inside.
  The door holds him up, so his last steps grow to 0.5 to 2 m and carry his middle between the door's two ends. No wall is crossed, so nothing stopped him. Out again a vault takes him through the wall itself.

## Earlier work found and used
- look-whole (numbers 7, 8, 17) and arena-edge, which measured the same 5.9 m and recommended a limit.
- servo-duel's `ServoFlight` (merged): it mends the long last steps, but flies him over whatever is in the way, walls too. The new rule holds with it on.
- `KrumpLanding.stopped` (n37) had solved the wall for Krump alone.

## Measured
Human-like boss bot, one minute a fight; nobody wins in that time. Seconds in all / longest stretch.

**Normal launch, seeds 1 to 10**

| | Rivet outside, off | furthest | on | boss where the hut stands, off | on | health lost, off -> on | deaths, off -> on |
|---|---|---|---|---|---|---|---|
| Servo | 15.0 / 2.0 | 4.4 m | 0 | 140.2 / 27.0 | 16.4 / 5.0 | 1519 -> 1717 | 11 -> 12 |
| Krump | 9.3 / 1.4 | 4.3 m | 0 | 0 | 19.5 / 6.2 | 1974 -> 1988 | 24 -> 25 |
| Torque | 9.1 / 0.9 | 2.3 m | 0 | 21.1 / 21.1 | 29.2 / 6.0 | 1013 -> 1056 | 3 -> 5 |
| King | 4.9 / 0.7 | 1.2 m | 0 | - | - | 1588 -> 1618 | 10 -> 11 |
| Kronk | 10.2 / 1.4 | 5.2 m | 0 | - | - | 1575 -> 1803 | 11 -> 13 |

"On" is time on that patch, which is open ground then.

**`--n45=on`, new seeds 11 to 15** (off = `--yard-shut-n45=off`)

| | Rivet outside, off -> on | boss where the hut stands, off -> on | health lost | deaths |
|---|---|---|---|---|
| Servo | 4.0 s -> 0 | 14.9 / 14.9 -> 12.3 / 4.5 | 864 -> 812 | 7 -> 6 |
| Krump | 3.0 s -> 0 | 0 -> 5.5 / 3.0 | 1028 -> 1105 | 13 -> 13 |
| Torque | 4.4 s -> 0 | 31.3 / 31.3 -> 9.5 / 2.4 | 496 -> 508 | 2 -> 2 |
| King | 1.9 s -> 0 | - | 873 -> 917 | 5 -> 6 |
| Kronk | 3.4 s -> 0 | - | 863 -> 818 | 6 -> 6 |

- **A high wall between boss and Rivet:** Servo 85.8 s, Krump 8.6 s, Torque 0.7 s before (seeds 1 to 10); 0 after.
- **Servo's middle went through a high wall** on 10 ticks before, never after.
- **Longest time without coming nearer: not better.** Servo 7.8 -> 7.6 s, Torque 3.2 -> 3.3, King 42.1 -> 42.1, **Krump 27.8 -> 47.7, Kronk 40.8 -> 52.5**. With the new seeds Krump 21.4 -> 15.5, Kronk 53.1 -> 49.5. These three fight from afar; it swings from fight to fight, and I did not look into the 47.7 s.
- **Health lost, all five together:** 7669 -> 8182 (7 % more), deaths 59 -> 66 in the normal launch; 4124 -> 4160, 33 -> 33 with `--n45=on`. Chance, or a little harder because he cannot step out of reach: I cannot tell.
- **Length of whole fights** (duelling bot, seeds 1 to 4, cut at 180 s): Servo 82, 112, 82, 63 s -> 79, 144, 81, 66 s, all won. Torque 171, 86, 93, 180 (not won) -> 91, 176, 74, 80 s, all won. Four fights each: no trend to be read.
- **Switch off:** state hashes equal to the untouched tree each second, 15 of 15 fights (all five bosses, seeds 1 to 3), on the final code. The switched-on counts repeat on the final code too (Servo, Torque, seeds 1 to 3).

## Landed, and taken back
- `project/features/arena/yard_shut.gd`, hooks in `arena_stage.gd`, a prop's `boss_kind` in `arena_station.gd`, `arena.json` and its schema.
- **Tried and dropped: a door of 4 m.** Servo and Rivet then fight in the hut's corner, 17 s at a stretch, half behind its front wall.
- **Tried and dropped: the hut for Torque alone,** who fits its door: 36.5 s at a stretch in it, and one of his four cars stands in its wall.
- **Quests:** only a launch with `--boss` changes anything. The prologue, survival, gauntlet and roaming have stations of their own or no `--boss`; `prologue_pilot` passes.

## See it
`node tools/dev/run.mjs arena --windowed --rigs --boss=servo --bot=boss --bot-human --boss-brain=on --duel-kit=on --stance=on --seed=5 --yard-shut-n45=on`

Without `--bot=boss --bot-human` you walk to the edge yourself. Takes in `C:/Users/kazda/kiro/gtai-masters/n45/yard-shut/`: Servo, seed 5, ticks 3000 to 3600, off and on, and stills. The counter is in `labs/` there, not in git, because a dev folder counts as debt.

## Checks
- **Lint:** all 24 pass (commit hook).
- **Unit:** 9 files, 48 passed, 0 failed: `test_yard_shut_n45` (new), `test_arena_stations`, `test_arena_edge_n45`, `test_arena_hooks`, `test_arena_walls`, `test_crowd_readback`, `test_n38_spar_floor`, `test_boss_respawn`, `test_servo_flight`.
- **Scenarios:** `arena_pit`, `arena_stations`, `torque_duel`, `prologue_pilot`: 4 passed. The full suites were not run.

## Written outside my folder
The station schema, one row of `launch_flags.json`, one line of `docs/decisions.md`, one line of `tools/debt/accepted.jsonl` (four lines in `arena_stage.gd`), the test.

## Found, not mine
- **Servo's lunge steps still grow when a crate holds him up** in a normal launch; `--servo-look-n45` mends that.
- Krump, Kronk and King go 28 to 53 s without coming nearer (table above; King seeds 1 to 10, 42 s, off as well as on).

## For the owner
- **Turn it on?** I recommend yes, together with `--arena-edge-n45`, which draws a kerb where Rivet now stops. Alone, he stops at the line where the floor ends and blank paper begins.

## Still weak
- **Rivet held at the edge was counted, not filmed;** no hand on a stick has tried how it feels.
- Only Servo was filmed. Krump and Torque without the hut were counted only.
- A car that Dent rides is not held by the edge; when he gets off outside, Rivet is walked back in at 0.3 m a tick. Read in the code, not played.
- The boss fights in the gauntlet's street are not touched.
