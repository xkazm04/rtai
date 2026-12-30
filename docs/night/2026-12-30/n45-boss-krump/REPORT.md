# n45 boss-krump: report

`--krump-look-n45`, off by default, drawing only. Branch `n45-boss-krump`.

## How it is now against before
- **Before**, his medal shield was a disc nobody held: facing the camera, it hung between his boots. **Now** it is on his left arm, hangs dark after a blow and
  swings up when he is ready again.
- **Before**, he slid about 3 m after a charge with his fist stuck in the floor. **Now** he walks out of it, stooped.
- **Before**, he flickered between two drawn sides while he turned with Rivet, and the general, hit by a counter-strike, became a flat green sack.
  **Now** he keeps a side until he has really turned, and the general is a man bent double.

## Expected, and whether it held
- That he stands idle in reach: **no**. Standing still with Rivet within 5 m: 109 ticks in five fights with the boss bot, 134 in five with the human bot.
- That his wind-ups look alike: **mostly no**. Blind readers named 69 of 80 stills right, off and on. The airstrike is the exception, see below.
- That something floats: yes, the medal, and it was worse than I thought (off his arms on 69 to 78 % of the ticks he wears the suit).

## Earlier work found and used
- n39 `between: shared` (he moves through his recoveries, chosen by measurement). So I did not plant him; I changed the drawing. The SPENT drawing of the same
  night was made for a boss who stands, and that is where the slide came from.
- n43 weight: its hand-read marks of shoulder and fist in every drawing carry the medal. n37 put the medal "clear of the legs" because it hid his feet.
- n45 `tell-reader` for the blind reading, with `Explore` readers.

## What landed, what was taken back
- `krump_look.gd` (side, feet, the general struck) and `krump_medal_arm.gd` (the medal), with 8 tests; the counter `project/dev/krump_look/`.
- **Taken back:** the medal right on the fist (it sat on the tip of his finger when he points an airstrike); a medal held close on his far arm
  (his chest hid it); keeping the old side when a blow begins (he pointed straight up while the strike went left).

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --boss=krump --boss-brain=on --duel-kit=on --stance=on --bot=boss --seed=1 --krump-look-n45=on`

Without `--bot=boss` you play Rivet. Run once with `--quit-after=300` added: exit 0, no script error.
Takes in `C:/Users/kazda/kiro/gtai-masters/n45/boss-krump/`: `suit_s1_off/on.mp4`, `general_s2_off/on.mp4`, `medal_off/on.jpg` and two sheets of pairs.

## Measured
`project/dev/krump_look/`, whole fights, off -> on, the same fights on both sides:

| | boss bot, seeds 1-5 | boss bot, seeds 6-10 (new) | human bot, seeds 1-5, `--n45=on` |
|---|---|---|---|
| ticks with the medal over 0.6 m from both arms | 19865 -> 5 | 21059 -> 5 | 8901 -> 0 |
| medal changes size in one tick | 304 -> 0 | 306 -> 0 | 217 -> 0 |
| metres slid in the "spent" drawing | 111.8 -> 0.1 | 128.5 -> 0 | 38.3 -> 0 |
| metres slid in any drawing that does not walk, suit | 155 -> 43 | 174 -> 45 | 134 -> 95 |
| a side left and taken again within 15 ticks, suit | 39 -> 5 | 21 -> 3 | 104 -> 4 |
| the same, the general | not reached | not reached | 21 -> 2 |

- The medal rows are partly true by construction: it is drawn where the arm is.
- **Same fight:** state hashes equal every 600 ticks in all 15 pairs, and the same tick of defeat. So fight length (45 to 74 s with the human bot) and blows a
  minute (20.5, boss bot, seeds 1 and 2, before the change) cannot differ.
- The boss bot never beat him in 90 s, so those ten fights show only the suit. For "average" I used the human bot with the duel style: the arena has no `--bot=average`.
- **Blind reading**, 20 stills a set, the same ticks off and on, one `Explore` reader a set ("about to strike, or not?"):

| | off | on |
|---|---|---|
| phase 1, seed 1 | 19 | 19 |
| phase 2, seed 2 | 18 | 15 |
| phase 2, seed 3 | 16 | 18 |
| phase 2, seed 4 | 16 | 17 |
| together, of 80 | 69 | 69 |

- Seed 2 looked worse with the switch on, so two more readers an arm read it: 18 and 19 off, 17 and 16 on. That difference is real for those stills. Seeds 3 and 4
  were shot afterwards to see whether it holds elsewhere: it does not.

## Checks
- **Lint:** all 23 checks pass (full run in the commit hook).
- **Unit:** 90 passed, 0 failed over twelve files beside the change; then `test_crowd_readback` with `test_krump_look`, 12 passed.
- **Scenarios:** no scenario plays Krump. `arena_stations` and `torque_duel` pass. The full suites were not run, as told.

## Written outside my own folder
- `project/data/tables/launch_flags.json`: the row. The common rules say it exists; it did not.
- `tools/tells/cases.json`: Krump added to the bosses the still reader knows; without it the tool crashed on him.
- `project/dev/krump_look/`, `project/tests/unit/test_krump_look.gd`, `docs/decisions.md`, two lines in `tools/debt/accepted.jsonl` (the counter).

## Found, not mine
- Nothing outside Krump, apart from the missing flag row and the missing entry in `cases.json` above.

## What a player will not notice
- The flicker on its own, unless he circles Krump closely. The medal and the slide are seen at once.

## For the owner
Turn it on? **I recommend yes.** It only draws, and the loose medal is the first thing one sees in the fight.

## Still weak
- He still slides up to half a metre in the last drawing of a blow, before he sets off, and when a hit or a parry shoves him.
- "Spent" is now a walk with the medal hanging, quieter than the fist in the floor. Over the four seeds one of 40 quiet stills was taken for a wind-up with the switch on, two with it off.
- One stomp seen from behind (phase 2, seed 2, 4 ticks before it lands) was read as a wind-up by all three readers with the switch off and by none with it on. The
  body is drawn the same; only the medal differs. The three other stomps were read right in both. Not mended: I do not know the cause.
- From the side, the medal is half behind him; in the crouch before a charge it is hidden.
- When a blow lands or is parried early, his body is thrown up to 1.35 m in one tick (15 times in three fights). The n43 springs should soften it on screen; I did
  not check that on film. Left as it was.
- The airstrike's flash is a plain cream disc. Not touched.
- **The airstrike's wind-up in phase 2 does not read**, with or without the switch: the first readers missed 6 of 8 off, 7 of 8 on. They say he only shouts, or that
  shells are already falling. This is older than this change, and the next thing I would mend on him.
- Seen as stills and sheets, not at full speed, and nobody played it by hand. Frame time was not measured.
