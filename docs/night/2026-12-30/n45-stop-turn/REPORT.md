# n45 stop-turn: report

**Before:** when Rivet turned a strafe round, his body flipped by 90 degrees in one frame; when he stopped, a leg stayed
in the air and then he snapped to another facing.
**Now** (`--stop-turn-n45`, off by default, on in `--n45=on`): he turns through the side view, and he stops on both feet,
turns on them and stands.
**Unchanged:** when he moves and stops. Place, pace and aim are the same on every tick; only the drawing differs.

## Expected, and did it hold
The brief expected the stop to be the fault. Counted, stops are rare for the bot (12 in ten fights of 50 s) and the flip is
common (81). So the flip came first; both are mended. The 28-frame held drawing of `gun-steps` did not occur in my ten
fights (longest 10): the stick let go brakes at 40 m/s2, he stands after about 4 ticks and keeps the walk drawing 3 more.
"A run becomes a walk in one frame" is mostly the same event: 64 of 97 with the pistol are a turned strafe.

## Measured
Average bot in the gauntlet, seeds 1 to 5 each, 2000 ticks a fight, the same fights off and on, final code but for the
last tidying (no change of behaviour; the units, scenarios and course film ran after it, and the bare-hand counts too).

| | pistol, off | pistol, on | bare hands, off | bare hands, on |
|---|---|---|---|---|
| body flips two facings in one frame, aim still | 42 | **0** | 8 | **0** |
| ticks under 1.5 m/s with a leg out | 226 | **17** | 83 | **45** |
| stops, and of these from a leg out | 3, 1 | 2, **0** | 2, 2 | 2, **0** |

- One stop fewer with the pistol: in seed 2 he walks on after two ticks, still turning, so the stand is never drawn.
- Leg-out ticks that are left are steps he takes while speeding up.
- State hash at the end of each fight: equal off and on, 10 of 10. Rivet's place, pace, aim and gun: 0 of 20000 ticks differ.
- A blind reader given one turned strafe, unlabelled: the one with the switch on is smoother "because its turn goes through
  a side view"; the flip in the other is "the biggest jump in either strip".

## How
- `rivet_stop.gd` (new): slowing under 1.5 m/s, the walk takes the passing drawing of the step it is in; after the halt he
  turns to his aim on that drawing for up to 5 ticks, then stands. A new aim, a blow, a shot, a reload or a roll ends it in the same tick.
- `rivet_stride.gd`: the row his legs walk in moves one facing at a time. One line each in `rivet_walk.gd` and `rivet_frames.gd`.
- No new image.

**Taken back:** standing first in the facing he walked in. With the pistol, walking right, the gun arm flew out and back and
the gun pointed off his aim for 7 ticks (`first_way_taken_back.png`).

## Earlier work used
`n45-gun-steps` (the two faults, and that passing drawings are not to be bent), n10 `RivetStride` (dwell and hold), the
three-tick dip of `RivetWalk`, `n45-armed-walk` (the sheets).

## See it
`node tools/dev/run.mjs gauntlet --windowed -- --bot=average --seed=1 --waves=4 --start-loadout=weapon_pistol --stop-turn-n45=on`
Counts: `dev/rivet_motion/stop_count.tscn --stops=<folder>`, then `python tools/art/rivet_stops.py <off> <on> --same`.
Takes with `frames.json`: `C:/Users/kazda/kiro/gtai-masters/n45/stop-turn/` (the 8 s fight off and on; strips of a stop and a
turned strafe, bare and pistol; the boss camera).

## Checks
- Lint: all 23 pass (in the commit hook).
- Unit: 136 passed, 0 failed, in eighteen files, with `test_rivet_stop` (new) and `test_crowd_readback`.
- Scenarios: `gunplay_fight`, `gunplay_fire`, `arena_pit` and all ten that name a quest: 13 passed. No digest moved.

## Written outside my folders
The switch's row in `launch_flags.json` (it was not there, though the common brief says so), one line in `docs/decisions.md`,
one in `tools/debt/accepted.jsonl` (the dev scenes), two dev scenes (`stop_count`, `stop_course`) in `dev/rivet_motion/`, `tools/art/rivet_stops.py`.

## Found, not mine
- After a dodge the running drawing stays up for a few ticks at 0 to 0.7 m/s, then he stands (pistol, seed 2, ticks 782 and 2258).
- At the boss camera his standing drawings are visibly taller than his walking ones, so he grows as he stops.

## Still weak
- Only the pistol and bare hands were filmed. Other weapons use the same sheets' layout and pass the unit tests, unseen.
- At normal speed the turned strafe is what one notices; the stop is over in a sixth of a second.

## For the owner
Turn it on: I recommend it. It changes nothing in how he answers the stick.
