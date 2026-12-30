# n45 guard-room: report

King's three guards in his second phase. Switch `--guard-room-n45`, off by default. Commit `c83eff770`.

## How it is now against before

- Before, the guards ran at Rivet on one line and stood in one another. Now each has a side of Rivet and a lane of his own.
- Two guards' drawn bodies overlap by more than a quarter 74 % less often. A raised arm is hidden by a mate 73 % less often.
- **One proof failed:** a reader told nothing still could not say who is about to strike (1 of 10 stills before, 4 of 10 now).

## What I expected, and whether it held

- *Overlap falls by two thirds:* held over both bots together (-74 %). Not for the close fighter alone (-39 %).
- *Swings stay within 10 %:* -5 % together, but the range is -18 to +9 %, so it is likely, not proven. The average bot alone lost 11 %.
- *With air between them one sees whose arm is up:* did not hold. Air was only half of it, the guard's poses are the other half (below).

## Measured, off -> on

King's second phase, `--boss-beat-n45=on` in both arms, seeds 121-160, looked at once, after the code was final. 40 fights per bot
and arm; a fight ends when the guards are down. Brackets are 90 % ranges.

| | average bot | close, parrying bot | both together |
|---|---|---|---|
| ticks with two bodies overlapping over a quarter | 16.9 -> 3.1 % | 9.9 -> 6.0 % | -74 % [-80, -67] |
| guards' swings a minute of guard | 3.81 -> 3.39 (-11 % [-22, +2]) | 9.22 -> 9.15 (-1 % [-9, +8]) | -5 % [-18, +9] |
| raised arm covered by a mate | 33.1 -> 6.3 % | 18.6 -> 7.8 % | -73 % |
| King's blows | | | +1 % [-2, +4] |
| health lost, sum of 40 fights | 2678 -> 2826 | 1254 -> 1086 | +3 % [-8, +15] |
| deaths | 5 -> 7 | 0 -> 0 | |

- Guards standing behind King: 29 % less. Ready, in reach and idle: 3 -> 6 ticks and 0 -> 2 ticks in 40 fights.
- Feet inside a wall: 49 -> 40 and 40 -> 40 ticks, about one tick a fight, at the spawn, as before.
- The 120 seeds I tuned on (240 fights an arm) agree: overlap -68 % [-72, -63], swings -4 % [-12, +5], King -1 %, health +1 %.
- There, guards who never got a blow off rose from 31 to 66 and from 15 to 35 of 360. They no longer hide behind each other, so they
  die sooner.
- Kronk, seeds 1-20: overlap 2.3 -> 0.7 % and 0.8 -> 0.7 %, swings 6.1 -> 6.81 and 6.42 -> 6.19 a minute.

**The blind reader.** An agent told nothing saw 20 stills, 10 an arm, mixed, from the seed 7 films. It named the striker in 1 of 10
off and 4 of 10 on. The stills come from few moments: the 10 on are about 5 wind-ups, and 3 of the 4 hits are the same one. So the
gain is not proven. Its reasons say why: "arms spread wide" was read as the threat, and that is a guard whose punch is already over or
who is already beaten. The real tell looks quieter than both.

## What landed, and what was taken back

- Landed: a side of Rivet per guard, lanes one body wide, a way round King and round a mate who stands with his arm up; who finds no
  free side comes in behind the one who strikes. While `BossBeat` holds a guard he may step aside.
- No change to damage, health, cooldown, number or size. A guard walks up to 1.3 times his pace while he comes in from the side,
  1.1 times when he trails; without it the swings fell by 16 %.
- Taken back: bodies that only push each other off (overlap -52 %, swings -10 %), and hurrying up to a mate's back (the heap returned).

## Earlier work I found and used

n43-conductor (places round Rivet, free ground), n45-boss-beat (says when a blow lands, untouched), the owner's d8 (a guard's aim is
fixed from the first tick of the tell, so a cocked guard does not move), the gang sizes of 2026-11-06.

## See it

`node tools/dev/run.mjs dev/arena/arena.tscn --windowed --rigs --boss=king --phase=2 --boss-brain=on --duel-kit=on --stance=on --boss-beat-n45=on --guard-room-n45=on`

Films and strips, seed 7, same bot and camera: `C:/Users/kazda/kiro/gtai-masters/n45/guard-room/`. The films show the middle 1280
pixels of a wider picture, so the edges of the HUD are cut.

Numbers: `node tools/bosses/beat.mjs --boss=king --phase=2 --flag=--guard-room-n45 --game-flag=--boss-beat-n45=on --alone --seeds=121-160`

## Checks

- Lint: 23 of 23 in the commit hook.
- Unit: `--changed=int-n45` ran the full suite: 8707 passed, 0 failed, 3 skipped.
- Tool test `tools/bosses/beat.test.mjs`: 7 passed.
- Scenarios: `--changed` against the commit I started from: 19 passed of 19, switch off.
- Switch off against the base's `boss_adds.gd` and `boss_hook.gd`: same state hash in 20 of 20 fights (King and Kronk, seeds 1-10,
  average bot).
- Not run: the whole unit suite with the switch on. `project/tests/unit/test_guard_room.gd` (7 tests), the fights above and one film
  ran with it on.

## Written outside my own files

- `project/features/bosses/boss_hook.gd` (one line), new `guard_room.gd`, `guard_rules.gd`, `guard_sides.gd`, `guard_moves.gd` beside it.
- New `project/data/tables/guard_room.json` and `project/data/schemas/guard_room.schema.json`.
- `project/dev/boss_beat/blow_lab.gd`, new `project/dev/boss_beat/room_watch.gd`, `project/dev/n37_torque/torque_take.gd`,
  `tools/bosses/beat.mjs` and its test: measuring only.
- One line in `docs/decisions.md`, two in `tools/debt/accepted.jsonl` (dev code grew: boss_beat 0 -> 298, n37_torque 170 -> 183).
- `project/features/bosses/king/` and `king.json` did not need a change.

## For the owner

1. **Turn it on?** I recommend yes, together with `--boss-beat-n45`, after one fight by hand. It clears the heap and costs little.
2. **Next: the guard's poses.** I recommend a run on them: a tell that is louder than the recovery, and a beaten guard who does not
   stand with his arms spread. That is what kept the reader from seeing the striker, and room alone will not fix it.

## Still weak

- A close fighter still sees overlap 6 % of the time; it fell by 39 % there, not by two thirds.
- A guard is still partly hidden behind King at times (16 % of the time with the close bot, 21 % before).
- The average bot was hit a little more and died 7 times instead of 5 in 40 fights; that is within chance, but watch it.
- Bots only. Nobody has played it with a stick.
