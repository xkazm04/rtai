# n45 cult-walk: report

Kronk's two scrap priests. Switch `--cult-walk-n45`, off by default, drawing only.

## How it is now against before

- **Walk:** before, one front-facing card slid over the floor, as dark as the scrap heaps. Now he hobbles in on two boots that stand
  while he passes over them, his hood turned to where he goes, a chain dragging behind him.
- **Blow:** before, the same card with a thin orange line. Now his hook goes up and back over a crouch, then one line at Rivet, then
  he slumps. While he waits for his turn the hook trembles at his shoulder.
- **Beaten:** before, gone on the same tick. Now he folds, lies as a low heap for 7 s and fades.

The brief's bar is met: blind readers are right in 18 and 16 of 20 stills (bar: 15). **The old card gets 15**, so on a still the gain is
small; its orange line already told the blow. What is new is the walk, the size, the side he faces and the fall.

## What I expected, and whether it held

- That cutting his one card would not do: held. It is a front; it has no side and no back.
- That one image would be enough: held. All thirteen parts were usable at the first try.
- That it would be good once it walked: **did not hold.** The first film showed him blurred, grey as the street and two thirds of
  Rivet's height. Sheet, size and paint were done again.

## Earlier work found and used

- `n45-guard-poses/REPORT.md`: the tell counts back from the blow (22 ticks, `BossBeat` holds a helper at 24), whoever waits is smaller,
  whoever is beaten lies. My own test then found the same trap here: seen from behind, the waiting hook was nearly as high as the
  striking one.
- `n45-kronk-seen/REPORT.md`: "his cultists go dark with him". They have layers and a thinner soot of their own now.
- `n37-kronk`: his original painting was the reference for the new parts. `n45-stumble`: how a packer is written.

## What landed, what was taken back

- `67520ce82` the walk, the poses, the heap. `f099281c7` sharp, bigger, the lower waiting hook.
- `kronk_cult_feet.gd` (the boots), `kronk_cult_pose.gd` (what he does when), `kronk_cult_figure.gd` and `kronk_cult_chain.gd` (the
  cut-out), `kronk_cult.gd` (the layers), `art/cultist_parts.png`, seven tests, a board of all sides.
- **Taken back:** mipmaps and a sheet seven times too large; a waiting hook at the height of the hood; a chain from the fist (it
  hung in the air; it comes out from under the robe).

## See it

`node tools/dev/run.mjs arena --windowed -- --boss=kronk --kronk-seen-n45=on --boss-beat-n45=on --guard-room-n45=on --cult-walk-n45=on`

All eight sides at once: `node tools/dev/run.mjs project/dev/cult_walk/cult_walk.tscn --windowed`

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/cult-walk/` (`frames.json`).

## Measured

**The slide**: metres a sole moves over the ground while it stands, read off what is drawn. Three fights, each off and on, 32 px a metre
or closer, the three other switches on in both:

| fight | the two walk | off | on |
|---|---|---|---|
| dodge bot, seed 1, 1480 ticks | 36.2 m | 36.2 m | 0.00 m |
| orbit bot, seed 2, 766 ticks | 30.4 m | 30.4 m | 0.00 m |
| stand bot, seed 7, 756 ticks | 38.7 m | 38.7 m | 0.00 m |

Those three ran on the first version of the drawing. On the final one, the nine fights of the reader's lot: 316 m walked, 0.00 m slid
(off: every metre slid).

**The fight does not change:** in those three fights, and in the nine on the final drawing (3753 ticks), Kronk's place, state, attack and
health, Rivet's place and health, and every cultist's place and state are equal on every tick, off against on. That is the takes' log; the
game's own replay file was not compared off against on.

**The doctor** (`arena_kronk`, 20 s, the three other switches on in both, the same course by its hashes):

| seed | off | on |
|---|---|---|
| 1 | 2 glides, 1 car in a wall | 1 car in a wall |
| 2 | 2 glides, 1 car in a car, 1 car in a wall | 1 car in a car, 1 car in a wall |
| 3 | 2 glides, 1 car in a wall | 1 car in a wall |

**The blind reader**: twenty stills by lot, fixed before I saw any of them, 14 with a striker (14 different blows, nine fights by nine
bots), 6 without. Same ticks and camera off and on, 480x390 px blurred by 0.9 px. "Who is about to throw his blow, or nobody?"

| reader | arm | right | strikers | nobody |
|---|---|---|---|---|
| D | on | **18 of 20** | 12 of 14 | 6 of 6 |
| E | on | **16 of 20** | 10 of 14 | 6 of 6 |
| F | off | 15 of 20 | 9 of 14 | 6 of 6 |

- Every miss on "on" is a striker behind Kronk: three of the 14 are covered whole (5, 11, 12), a fourth nearly (14). Of the ten one can
  see, both readers name ten. With the old card it is eight.
- D's answer in still 12 was a guess (40 % sure).
- **Three earlier readers do not count.** They got 18 and 16 on, 16 off, but one of them said that it saw the git log, where my own commit
  title says who holds his hook lower. D, E and F ran without the log and say so.

## Checks

- **Lint:** all 23 checks pass, in the hook of both code commits.
- **Unit:** `--changed=0e0185343` (where this branch began): 89 passed, 0 failed, 0 skipped. `test_cult_walk` alone, on the final code: 7 of 7.
  The whole suite was not run.
- **Scenarios:** `--changed=0e0185343`: 5 passed (city_replay, gunplay_fight, moves_replay, react_line, replay_60s). The rest were not run.

## Images

1 of 3: all thirteen parts on one sheet, through Codex. No retry.

## Written outside my own folder

- `project/dev/scene_doctor/doctor_boss.gd`: the doctor asks the new body for its drawn place, or it would go on judging the old card.
- `project/dev/cult_walk/` (the board), `tools/art/cultist_parts.py` (the packer), `project/tests/unit/test_cult_walk.gd`.
- One line each in `docs/decisions.md` and `steam/ai-provenance/2026-12.jsonl`, four in `docs/bosses/kronk.md`, four in
  `tools/debt/accepted.jsonl` (board and doctor are dev code; `kronk_body_view.gd` is 211 lines).

## Found, not mine

- **A cultist who strikes from behind Kronk cannot be seen.** Kronk covers him whole, off and on: 3 of the 14 blows in the reader's
  lot, and nearly a fourth. No pose helps there. `BossBeat` could choose the helper who stands free, or Kronk could thin out over him.
- A sedan stands in a wall at (80, -26) in all three seeds; a small car and a van overlap at (123, -4.5) in seed 2.
- **Blind readers started as general agents see the git log**, commit titles included. Other lanes' readers may have been told the answer
  the same way. The agent type `Explore` does not get it.
- `tools/bosses/take.mjs` drops a still asked for in the last ticks of a take. I asked for 110 ticks more.
- The `adds` of a take's probe are in an 800-line picture: at 1600x900 they need times 1.125.

## For the owner

Turn `--cult-walk-n45` on? **I recommend yes**, together with `--kronk-seen-n45`, `--boss-beat-n45` and `--guard-room-n45`: it was built and
judged with those three on.

## Still weak

- The readers are Claude agents and see stills, not a player in a fight.
- Only daylight and the first part of the fight were looked at. Frame time was not measured.
- He turns in hard steps between his drawn sides. The heap always lies to the left or the right.
- He is about half again as tall on screen as the old card (115 against 73 px in the same still); the old one was two thirds of Rivet.
  What can be hit is unchanged.
- Without `--kronk-seen-n45` he is drawn in full rust colour beside a Kronk who is not toned to match.
