# n45 tell-reader: report

## How it is now against before
- **Before:** two lanes had asked a blind reader, each with its own hand-made sheet. Their numbers could not be compared.
- **Now:** one command takes stills of any foe or boss out of a real fight, with the truth in a file the reader never sees. Twelve kinds are read.
- **Hardest to read:** Torque, then Kronk, then the patrol cop. King is read best of the bosses.

## The table
20 blurred stills a kind, half from wind-ups, one fresh reader a kind, seed 1. A guesser gets 7 to 10 right.

| kind | right of 20 | chance | wind-ups named | quiet called quiet | wind-up, ticks | what the reader looked at |
|---|---|---|---|---|---|---|
| Torque, phase 1 | 9 | 10.0 | 4 of 10 | 5 of 10 | 27 to 54 | his raised fist and wide stance, which are his walk |
| Kronk, phase 1 | 12 | 10.0 | 4 of 10 | 8 of 10 | 27 to 102 | only the magnet: is it high, does it have a ring |
| patrol cop | 14 | 7.5 | 6 of 10 | 8 of 10 | 16 to 30 | the red gun tip |
| contractor | 15 | 7.1 | 8 of 10 | 7 of 10 | 16 to 22 | the rifle levelled at Rivet; three times he held it so and did not shoot |
| Torque, phase 2 | 15 | 10.0 | 7 of 10 | 8 of 10 | 30 to 57 | the coiled body of the spin kick; the raised fist misled twice more |
| Kronk, phase 2 | 16 | 10.0 | 7 of 10 | 9 of 10 | 27 to 102 | the magnet again, and the cracks where it landed |
| King, phase 1 | 18 | 10.0 | 8 of 10 | 10 of 10 | 30 to 60 | both arms overhead, the car gun's glow |
| robot gunner | 19 | 7.3 | 9 of 10 | 10 of 10 | 54 | his wide squat, the cannon level instead of on his back |
| robot thug | 19 | 7.2 | 10 of 10 | 9 of 10 | 48 | the red ring on his body |
| SWAT | 19 | 7.6 | 9 of 10 | 10 of 10 | 16 to 36 | the red gun tip |
| King, phase 2 | 20 | 10.0 | 10 of 10 | 10 of 10 | 30 to 57 | arms up or drawn back; steam means it is over |
| rocket trooper | 20 | 7.4 | 10 of 10 | 10 of 10 | 48 | the red aim line |

**Two street foes are read by their bodies:** the gunner and the contractor. None of their 17 named wind-ups was put down to a mark. For the gunner that means `--gunner-tell-n45` does what it was built for.

**The other street foes' good scores belong to the marks.** In all 35 wind-ups the readers named on the other four street kinds, the reason given was a ring, a red gun
tip or an aim line. That does not prove the bodies say nothing, only that nobody needed them. For the bosses it was 17 of 40.

**What the numbers carry.** One reader a kind is one reading, and a still has no motion, sound or rhythm. Kinds three points apart are equal: Torque and
Kronk share the last place. 15 of 20 is the first number that guessing at a boss seldom reaches (about one time in fifty).

## The worst three, and what the body would have to do
1. **Torque.** His fists must hang low while he walks, so that a raised or drawn-back arm only ever means a blow; the lunge (1 of 5 named) needs a crouch
   with the arm behind him, because today the arm is already forward and reads as a blow that is over.
2. **Kronk.** The low sweep (1 of 5 named) must begin with the whole trunk wound away from Rivet and the magnet dragged up behind; today the magnet lies on the
   ground and reads as "over". The back claw (1 of 3) has to lift the claw, not leave it at his knee.
3. **Patrol cop** (14; the contractor and Torque's second phase have 15, which is the same). He must carry the pistol down at his leg between shots and bring it up only to fire; today he walks with the arm at Rivet, and only a red dot differs.

Stills, told apart beside not told apart: `C:/Users/kazda/kiro/gtai-masters/n45/tell-reader/` (`torque.jpg`, `kronk.jpg`, `patrol_cop.jpg`). Each pair is one fight, seed and camera.

## What I expected, and whether it held
I wrote down no forecast for each kind, so there is none to check. Two things I had taken for granted did not hold:
- that the score would speak about the bodies. On the street it speaks about the marks.
- that tougher foes would not change the pictures. They did, and spoiled the first street round (next section).

The gunner repeats `gunner-tell`'s blurred result: 19 of 20 here in a real fight, 20 of 20 there on its stage.

## What was thrown away
- **The first street round** (gunner 9, contractor 14, pouncer 20 of 20). To get enough blows I let the asked foes take eight times as much. They then lived
  through ground slams, and half the gunner's wind-ups showed him under dust. I changed the rule after seeing that: a still counts only if its
  foe was not hit for 30 ticks. The six street kinds above were taken and read under the new rule; the gunner's 9 became 19, the contractor's 14 became 15.
- Boss rounds were not redone: bosses are not made tougher, only held in their phase.
- Foes kept alive for good: they played their deaths and then struck.

## Missing
- **Riot cop**, the second most met: in 100 s only 5 of the 8 blows the rule asks for came (probably because the bot keeps its distance). He needs several seeds in one set.
- **Pouncer:** no clean round: he was hit so often after his leaps that only 1 of 5 recoveries counted, 16 of 20 stills in all. In the spoiled round he had 20 of 20, every wind-up named by a ring drawn round him.
- **The free city itself:** no stills from there.

## Earlier work found and used
The blurred stills (my blur is my own setting) of `n45-gunner-tell`; the loud recovery found by `n45-guard-room`; the scene doctor's way of hosting any scene and finding a
figure's pixel; the chosen crowd of `project/dev/squad_beat/beat_gauge.gd`; `tools/dev/entries.mjs`.

## Which kinds
Counted over 200 gauntlet runs of ten waves: patrol cop 36 a run, riot cop 11, SWAT, rocket trooper and contractor 10 each, pouncer 8, robot thug and gunner 5 each.
The city's police send patrol, riot and SWAT cops (`project/data/tables/heat.json`), so its order is the same at the top. I read that table, I did not count in the city.

## See it
`node tools/tells/tells.mjs shoot torque:1`, then `sheet torque:1`, then a reader with `tools/tells/question.md`, then `score`. A kind takes 35 to 110 s and needs a window.

## Checks
- **Lint:** all 23 checks pass (commit hook, full).
- **Unit**, `--changed=int-n45` (it chose the full suite): 8780 passed, 0 failed, 3 skipped.
- **Scenarios**, `--changed=int-n45`: 65 of 65 passed, no digest moved.
- **Tool tests**, `tools/tells/tells.test.mjs`: 7 passed.
- `int-n45` took in other lanes since I branched; I did not test against its newest state.

## Written outside my own folders
`project/tests/unit/test_tell_reader.gd`, one row in `tools/README.md`, one line in `docs/decisions.md`, a line for each growth of the new dev code in `tools/debt/accepted.jsonl`. No game file, no switch, no image.

## Found, not mine
- **A cop on his face fires.** Thrown flat by the ground slam, patrol cops keep their shooting clock and shoot while drawn lying (seed 1, ticks 953, 1440 and 1449;
  `flat_cop_fires.jpg`). Three of his six misses are this; without them he has 14 of 17. In the game he usually dies of that slam, so it needs a tougher foe
  to show. I did not look for the cause.
- **`--beat-crowd` is ignored while the route waves are on** (the normal launch): give `--run-n43=off` with it.

## For the owner
**Which piece first?** I recommend Torque's walk: his raised fist made four of the reader's eleven mistakes in phase 1 and two of five in phase 2, and one walking pose may answer them all.

## Still weak
- The readers saw the game's marks. Whether the patrol cop's, the thug's, SWAT's or trooper's body says anything needs the same round with rings, red tips and aim lines hidden.
- Boss wind-ups are drawn as the fight gives them, so some attacks have only one or two stills. "1 of 5" is a hint, not a rate.
- The patrol cop shares his crowd with two of his own kind only; a mixed crowd is harder.
- The reader's folder lies beside the truth's. The readers were told to open nothing else, and each used 21 tool calls: twenty pictures and one answer file.
