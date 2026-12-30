# n45 kings-men: report

The men on King's car. Switch `--kings-men-n45`, off by default, drawing only.

## How it is now against before

- **The leap:** before, two guards stood beside the car from one frame to the next while all four riders stayed: six men. Now two riders
  go down in the knees, jump and land; their places stay empty: four men.
- **The heads:** before, all four looked away from Rivet. Now all four look at him.
- **The decree:** before, a red-orange ring on the street under each guard. Now they burn: amber flames over the head, glowing fists, arms low and
  wide while they walk. The rings are gone.

Also mended: a rider shaken off the worn car vanished. Now he is thrown off, lies in the street and sinks away like a beaten guard.

**What the car does afterwards:** nobody gets back on. The empty places stay empty for the rest of the fight. With both running boards
empty, King swings the chain of the gang's blow himself, as the shipped game already does. If the sim calls guards when too few riders are left, the
missing man springs out of the car's roof.

## What I expected, and whether it held

- I expected the two on the running boards to jump. They cannot both: the sim's two places lie on one side of the car, so one would
  have to cross the roof. Now the nearest men go, often one from a board and one who pushes.
- I expected the flames to beat the ring at once. They did not, see "The readers".

## Earlier work found and used

- `docs/night/2026-12-30/n45-doctor-more/REPORT.md` (the fault, tick 445) and `docs/night/2026-12-30/n45-guard-poses/REPORT.md` (the head
  strip drawn looking left, the rings, `GangPuppet`, which draws all my poses).
- `docs/decisions.md`, n39 bossart: the riders crouch and the car sinks before the leap. Kept, but only those who jump crouch now.

## What landed, what was taken back

- New: `king_men.gd` (who jumps where and when), `king_men_body.gd` (the jump, the landing, the fall), `king_shed.gd` (the man thrown
  off), `king_temper.gd` and `king_blaze.gd` (the decree), nine tests.
- Taken back: lit lenses in the visor. They never showed in the game and I did not find out why; the readers judged without them.
- Rejected: letting the picture fly after a guard who already stands there. Rivet could hit a man who is drawn elsewhere. It remains only
  for the man out of the roof (16 ticks).

## See it

`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --rigs --boss=king --bot=boss --boss-cam --seed=1 --boss-beat-n45=on --guard-room-n45=on --guard-poses-n45=on --kings-men-n45=on`

The leap comes at about 7 s. With `--phase=2 --bot-style=hug --seed=7` the decree comes at about 5 s.
Takes: `C:/Users/kazda/kiro/gtai-masters/n45/kings-men/` (`frames.json`). Best first: `leap_seed1_off.mp4` beside
`leap_seed1_on.mp4` (5 s each, the leap in the first second), `decree_seed7_off.mp4` beside `decree_seed7_on.mp4` (9 s), `strip_leap.jpg`, `pair_decree.jpg`.

## Measured

**The fight does not change.** The log of the fight is equal to the byte, off against on: seeds 7 and 5 from phase 2 (close bot), seed 1
from phase 1 (dodging bot, with the leap), seed 1 with the duelling bot through the stall. After the last change to poses I repeated seed 7 and
the leap of seed 1: equal.

**The scene doctor**, `arena_king`, 30 s, people suddenly there or gone:

| seed | before | now |
|---|---|---|
| 1 | 3 | 0 |
| 2 | 5 | 1 |
| 3 | 3 | 0 |

The one left (seed 2, tick 1613) is a second leap with only one rider still on the car: the other man comes out of the roof. The doctor
reads where the sim has him, not where he is drawn. Seed 2 I repeated with the final code: the same one. Seeds 1
and 3 are from before the last small fixes (his rise out of the roof, the height of those who stay, the thrown man's arms).

**The readers** (Claude agents told nothing about the marks, not people; stills, not motion):

| question | ring | flames |
|---|---|---|
| "Are the guards stronger than usual?", 20 stills, ten with the decree | 20 right | 20 right |
| "Do they look different, and what does it mean?", 8 stills, two readers each | "attack mode, a blow is coming" 45 and 50 %; a boost second, 30 % | "the king has powered them up" 65 and 65 %; "they burn" second, 20 % |
| took it for one guard's blow | nobody | nobody |

The first question is a draw: it told the reader that some are stronger, and then any mark will do. I wrote the bar for the second question
down before I asked it. By that bar the flames win, on four readers and eight stills. That is thin. Earlier readers who took a ring for "this
one strikes" were not repeated here: none of my three ring readers did.

## Checks

All with the final code unless a line says otherwise, against my branch point `0e0185343`, not `int-n45`.

- **Unit tests:** `run_unit.mjs --changed=0e0185343` took the full suite: 8838 passed, 0 failed, 3 skipped (493 s). My first run had two failures,
  both mine, in `test_king_car_lean`; fixed in `0ad40527e`.
- **Scenarios:** `--changed`: 5 passed, run at `0ad40527e`, not repeated after the last two commits to poses.
- **Lint:** the full lint passed (23 checks) before the first commit; the commit hook's 22 passed on every commit.

## Written outside my own folders

`project/dev/scene_doctor/doctor_boss.gd` (two lines: a man thrown off the car counts as beaten, so his sinking away is no fault; the doctor's
"now" column needs this), `project/tests/unit/test_kings_men.gd`, one line in `docs/decisions.md`, five lines in `tools/debt/accepted.jsonl`.

## Found, not mine

- The gang's second leap can come when the car has almost no riders left. The sim does not know how many still ride.
- A guard who lands behind the car is half hidden by it, also in the shipped game: the sim's place is there.

## For the owner

1. **Turn `--kings-men-n45` on?** I recommend yes, together with boss-beat, guard-room and guard-poses. I tested it only with those three.
2. **Do the flames fit the gang?** They are loud, three burning heads at once for six seconds. If that is too much, make them lower
   (`KingBlaze.TONGUES`) rather than bring the ring back.

## Still weak

- The jump out of the roof is the poorest piece: he is small for about four ticks and grows. I looked at the final version
  only as sprites (seed 2, ticks 1606 to 1636), not on film.
- When the tell is broken in mid-air, the man glides back to his place in about ten ticks. It has a test; I have not seen it in a fight.
- The films came in the last minutes: I looked at eight frames each of three of them, not at the motion. Nobody played it with a hand on the stick.
