# n44 impact: report

**Now against main** (with `--impact-n44=on`; the car fix has no flag)

1. Men and robots under Tonnage's press end flat on the road. On main they stood upright in their own blood.
2. A city car throws Rivet down and costs health: 18.7 at a braking 10 m/s, 23.8 at 12 m/s, of 100. Red edge, crash
   sound, drawn fall and get-up. At 10 m/s the sixth hit in a row kills; he wakes where he started, with a line that says why.
3. The man the claw throws knocks the next enemy off balance, and the burned-out car is off the roof.

**Prediction.** Three parts held: the crushed men are the plainest gain, a car hit costs 15 to 40, and most
finishers knock nobody over (nobody stands in front of him). One did not: I expected the roof car to be a drawing
fault. The car was placed where the tilted roof is drawn.

## What landed

| commit | what |
|---|---|
| `bbdc71b4b` | crushed enemies fall |
| `576bd3727` | a city car that hits Rivet throws him down and costs him health |
| `8a1b02187` | a man thrown by the claw knocks the next enemy off balance |
| `3ffa205aa` | no parked car stands on a roof, on any seed (generator v40, re-baked) |

**The rival that lost.** For the throw, the landing spot fixed at the moment of the kill, as the old picture did it.
Same seeds 1 to 5: it met somebody in 6 of 46 throws; following the enemy until the release, 16 of 48.
For the roof car, drawing the roof over the car was rejected without building it: it leaves a solid car nobody sees.

**Reverted:** nothing.

## See it

`node tools/dev/run.mjs gauntlet --windowed --pick-view --seed=1 --impact-n44=on`
Cars: `node tools/dev/run.mjs project/dev/n40_roam/car_hits.tscn --windowed -- --impact-n44=on --roam-take=stand --roam-seconds=22`

Takes: `C:\Users\kazda\kiro\gtai-masters\n44\impact\` (four before and after pairs, `frames.json`).

## What happens when a car kills him

- Roam: he goes home as after any lost fight, full health, heat off. Notice: "Run down in traffic. You come to where
  you started." Filmed and tested.
- Quest 1: the same code wakes him at the Toner Room. No civil traffic drives there, only a police car can hit him.
  I read this in the code and did not see it in play.
- Found on the way: with traffic able to hurt him he never repaired while any officer could see him, wanted or not.
  Now an officer only holds up repair while he is wanted.
- A guard or a roll does not stop a car. For the 1.2 s he lies he cannot act.

## Measurements

| | before | after | how |
|---|---|---|---|
| parked cars under a drawn roof | 26 of 775 | 0 of 775 | 24 seeds, 70 degrees |
| health lost to a car at 12 m/s | 0 | 23.8 | `test_car_knock_costs` |
| throws that move somebody | 0 | 16 of 48 | gauntlet seeds 1 to 5, waves 1 to 8, average duelling bot |
| deaths, throw off against on | 14 of 20 | 13 of 20 | gauntlet seeds 1 to 20, waves 1 to 5, novice duelling bot |
| damage he took in those runs | 3373 | 3281 | the same; 44 of 168 throws met somebody |

The fight got neither harder nor easier that I can measure: which seeds die changes, how many does not. This batch
measures the throw only (the crush is a picture, and no city car drives in the gauntlet). How much more often a
player dies in roam because of cars was **not** measured: no bot walks the city streets over many seeds.

## Status

- Lint: all 23 checks pass (commit hook, last on `3ffa205aa`).
- Unit `--changed=int-n44`: 4363 passed, 0 failed, 3 skipped.
- Scenarios `--changed=int-n44`, flag off: 60 of 60. No digest moved against the integration tree's run of 11:19;
  only the 256 chunk hashes in `city_chunks.sha256` changed.
- Parity gate: bit for bit over 1200 steps, planted mutation caught (run on the code of `3ffa205aa`, before its commit).
- Flag on: 22 scenarios, prologue pilot and checkpoint, quest 1 and the car ones included: 22 pass and **none moved**
  against off (printed digests and result files). The row was set to `default: on` and `kind: arm`, then set back; a
  control run without the flag on the command line lost 18.7 health to a car, so it was really on. My first pass
  used `default` alone, ran with the flag off and is discarded. This says little about the new rules: no scenario puts
  Rivet on a stage in traffic or runs a gauntlet wave. Their proof is the unit and integration tests and the films.
- Finished after 13:30 because of that rerun, on the director's word (limit 14:15).

**Shared edits** (hook lines): `boot/collect_call/collect_call_stage.gd` (2), `boot/collect_call/stage_pilot.gd` (1),
`features/arena/arena_rigs.gd` (1), `features/bodies/rivet_body.gd` (the price kept), `features/roam_fight/`
`roam_stage.gd`, `roam_pocket.gd`, `roam_notice.gd`, `features/combat/duel/` `duel.gd`, `stance_finish.gd`,
`stance_marks.gd`, `stance_tally.gd`, `claw_hold.gd`, one line in `en.po`. Eight debt lines accepted.

## Calls for the owner

1. **Turn `--impact-n44` on?** Recommended: yes.
   It is a small gain in the fight and a plain one in the look; the car is the only part that takes something away.
2. **Is 19 to 24 health a hit right?** Recommended: keep the table's price for now and judge it by playing roam.

## Still weak

- Two finishers in three still throw at nobody: there is no one in front of him. War machine, warden and turret
  do not react to a body.
- The knocked man has no drawing of his own: a burst, a shove and the dazed pose he already had.
- The throw works only in the gauntlet's ordinary waves. In the 55 degree view, or with `--claw-n43=off`, men still
  stagger, but the body is not drawn flying to them.
- The city view has no health bar, so the cost of a car reads from the red edge and the fall only.
- In the 55 degree view the tallest houses (17 m and more) can still cover a car parked at the kerb north of them.
- I never saw a robot under the press on film, only in the unit test.
