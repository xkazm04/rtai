# n45 kronk-scrap: report

`--kronk-scrap-n45`, off by default, drawing only. It does nothing without `--kronk-seen-n45`, which is on for everybody.

## How it is now against before
- **Rivet before Kronk or his magnet:** the paint right behind him goes dark. Before, he and the pale magnet were equally light.
- **Circling scrap** no longer covers a cultist: he stands before it, or it is thin where it lies on him.
- **When Rivet slips a blow and Kronk's guard falls,** Kronk is thrown back and lists. Before, only his colour came back.

## What I expected, and whether it held
| expected | result |
|---|---|
| Scrap over Rivet is a big part of it | **No.** `RivetSeen` (n44) already prints him through it. On Rivet the scrap half is hardly seen; on the cultists it is |
| The magnet is the worst place | Yes |
| Note 26: the shield means his guard is broken | **No, the opposite.** That small closed shield says his guard has just gone UP (`BossDefence.braced`) |

## Measured, off -> on, the same frozen frames
Seeds 1 to 5, the boss bot with a person's reads, ticks 0 to 1900, `--n45=on`. CIE L*, median, worst tenth in brackets. "Lost" = share of the
12 px round him within 10 L* of his own colour. "Plain" frames were taken at set ticks, "bad" ones when the magnet or scrap lay at him.

| behind Rivet | 14 plain frames | 12 bad frames |
|---|---|---|
| step to Kronk and his magnet | 11.7 [2.2] -> 23.3 [8.7] | 10.5 [1.7] -> 22.5 [10.5] |
| outline lost there, % | 22.6 [42.9] -> 12.6 [41.0] | 23.0 [42.5] -> 7.2 [42.5] |
| step to the scrap | 24.4 -> 31.4 | 14.5 -> 15.2 |
| **step to the open street** | **-0.3 -> -0.3** | 0.7 -> 0.7 |
| outline lost on the street, % | 69 -> 69 | 70 -> 70 |

- **Covered, in 9318 ticks of five fights** (counted from places, not pixels): by a near chunk of scrap up to 822 ticks -> 67; the magnet 771;
  Kronk's body 216; the claw 23. The last three are as they were: this switch does not move them.
- **Cultists under scrap,** in 6400 cultist ticks: up to 1073 -> 139. (A tick with one chunk before and one behind him counts twice in "up to".)
- **Wind-ups:** Kronk's rim against what is round him, 11 frames in his tells: 12.3 to 26.9 off, 12.9 to 26.9 on, none lower.
- **Normal start** (without `--n45=on`), seed 2, two bad frames with Kronk behind him: 12.5 -> 22.4.
- **Same fight:** 5 of 5 state hashes equal off and on (seeds 1 to 5, 30 s). That lab runs without the views.
- Frame time was not measured.

## What a player will not notice
- The scrap going under Rivet himself, and the chunks' shadows, which now lie on the ground and not on the men.
- The guard's fall is rare: twice in these five half-minute fights. A better player sees it more often.

## Earlier work found and used
- `n45-kronk-seen` (the soot; it had named the magnet as its weak spot), `n45-cult-apart` (scrap over cultists), `n44-seen` (why Rivet is seldom hidden).
- n39/n40's drawings for a parried blow: the listing trunk and the stumbling legs. No new image.

## What landed, what was taken back
- `KronkGiveWay`: scrap and paint. `KronkGuardDrop`: the fall, 32 ticks. The `assert` in `kronk_cult_edge.gd` no longer holds the `decompress()` call.
- **Lost:** a first, weaker darkening (step 8 -> 13; measured with a mask that still counted Kronk's floor shadow).
- **Not built:** a body that gives way when the shield shows. Hits glance off then; it would tell the player the opposite of what is true.
- After a parry he already reels, and a guard that runs out by itself is not Rivet's work: neither shows the new fall.
- Not done as asked: two rival ways side by side. Fading a whole chunk was ruled out by thought, not by a picture.

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=kronk --bot=boss --bot-human --boss-brain=on --duel-kit=on --stance=on --seed=1 --kronk-scrap-n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/kronk-scrap/`: three close pairs, ten seconds off and on, `measure.txt` with every frame's numbers.
I looked at 24 moments of each film as small stills and at the guard's fall frame by frame (every fourth), not at full speed.

## Checks
- **Lint:** all 24 checks pass (commit hook).
- **Unit:** 171 passed, 0 failed: every `test_kronk_*`, `test_launch_*`, `test_crowd_readback`. The runner called that run unverifiable, because I had
  also asked for `test_boss_poses*`, which does not exist. `test_boss_brace_skin`, `test_cult_walk` and `test_guard_apart` passed in a run before it.
- **Scenarios:** `torque_duel` and `arena_city` pass. None plays Kronk.

## Written outside my own folder
- `project/dev/kronk_scrap/` (the meter), `project/tests/unit/test_kronk_give_way.gd`, one line in `docs/decisions.md`, lines in `tools/debt/accepted.jsonl`.
- `project/data/tables/launch_flags.json`: the row `kronk_scrap_n45`. It was said to be there; it was not.

## Found, not mine
- **Rivet is exactly as light as the street** (step 0; 70 % of his outline within 10 L*). Only his paper line and his hue part him from it. In the open
  that is a weaker step than he now has before Kronk. It belongs to whoever owns the arena floor or its light.

## For the owner
**On?** *Recommendation: yes.* Show the magnet pair and the guard pair; the film shows the guard's fall at 5.2 s, the rest is quiet by intent.

## Still weak
- In some frames nothing changed (seed 1 ticks 533 and 544, seed 3 ticks 410 and 1781, seed 4 tick 336): the worst tenth of "lost" stands where it stood. There
  Rivet is beside Kronk, not before him. I did not find out what the mask still counts there.
- The dark patch on the magnet moves with Rivet. In stills it reads as his shadow; nobody but me has judged it, and not at full speed.
- Not looked at: rain, night, the storm phase.
