# n45 they-come: report

`--they-come-n45` works and is committed on `n45-they-come`: off by default, on under `--n45=on`, free roam only. Worked 23:56 to 01:30.

## Now against before
1. **Before:** his car is gone, he stands in the road, and the police cars that hunt him pull the handbrake wherever they are. In 4 of 10 chases like the one in the finding, no officer was near him within 10 s; in 2 of them nobody came at all.
2. **Now:** they drive on by the road, stop 11 to 21 m from him, and two officers (four at wanted 3) get out and shoot. In the same ten chases an officer was near within 10 s every time.
3. **A police car that drives past and sees him stops**, as long as no crew is with him yet.

## What I expected, and whether it held
- **Hunting cars no longer stand far off:** mostly. 139 s of standing in thirty chases became 24 s. The rest are cars wedged in something.
- **The finding itself (seed 5) is mended by the hunting car:** no. That one is wedged 67 m off and only pushes. The car that comes is the one that used to drive past.
- **It gets harder:** yes, see below.

## Earlier work used
- **look-whole, number 1:** the cause it measured is right. The car it could not name is one of the city's own street police cars, not a hunter (seed 5, slot 17).
- **chase-bites, cruiser-loose, free-spot:** its chase in one engine, braking for police cars that stand, backing out, officers getting out at the doors.
- **n39/n40:** the pack's limits. At most two hunting cars at a time, four or six in a wanted episode; that is unchanged.

## See it
`node tools/dev/run.mjs project/dev/bench/city_frames.tscn --windowed --drive=chase --drive-heat=2 --drive-seconds=70 --seed=5 --they-come-n45=on`

He loses the car at about 31 s. Put `=off` for before.

## Measured
The 40 s after he is out of his car; he stands still and does not defend himself. Seeds 1 to 30, and ten new ones (31 to 40), wanted 1 to 3 by seed. "As in the finding": seeds 5 to 14, he drives until the car is lost (two of them get out at 50 s), wanted 2 and up.

| | 30 chases, normal start, off | on | 10 new, normal start, off | on | all 40, `--n45=on`, off | on | as in the finding, normal start, off | on |
|---|---|---|---|---|---|---|---|---|
| chases | 30 | 30 | 10 | 10 | 40 | 40 | 10 | 10 |
| no officer within 15 m in 10 s, wanted 2 and 3 | 3 of 21 | 0 of 21 | 0 of 6 | 0 of 6 | 1 of 27 | 0 of 27 | 4 of 10 | 0 of 10 |
| the same, wanted 1 | 9 of 9 | 7 of 9 | 2 of 4 | 2 of 4 | 8 of 13 | 6 of 13 | 0 of 0 | 0 of 0 |
| median s to 15 m, all (40 if never) | 2.8 | 1.6 | 0.1 | 0.1 | 1.6 | 1.3 | 3.0 | 1.8 |
| longest time nobody comes nearer, mean s | 2.8 | 2.0 | 1.1 | 1.1 | 2.8 | 1.3 | 3.4 | 0.1 |
| hunting cars standing >40 m off for >1 s: how many, s | 5 (139 s) | 2 (24 s) | 2 (57 s) | 1 (3 s) | 10 (264 s) | 2 (5 s) | 5 (181 s) | 3 (48 s) |
| street police cars that drive past | 10 | 7 | 0 | 0 | 21 | 12 | 7 | 2 |
| street police cars that stop | 0 | 4 | 0 | 0 | 0 | 7 | 0 | 4 |
| officers let out by hunters | 77 | 103 | 18 | 24 | 126 | 172 | 20 | 42 |
| most officers within 60 m, mean | 11.7 | 12.8 | 14.6 | 15.1 | 11.5 | 12.9 | 9.5 | 13.1 |
| health lost, mean | 66 | 75 | 84 | 84 | 75 | 85 | 73 | 100 |
| goes down | 17 | 20 | 7 | 7 | 29 | 31 | 7 | 9 |
| s until down, mean of those | 23 | 23 | 23 | 22 | 24 | 21 | 23 | 25 |
| police cars in each other | 3 (55.0 s) | 1 (17.4 s) | 2 (10.1 s) | 2 (10.1 s) | 1 (0.1 s) | 3 (24.3 s) | 3 (83.6 s) | 3 (57.2 s) |
| police cars in walls | 93.8 s | 76.4 s | 25.3 s | 25.3 s | 0.0 s | 0.0 s | 55.5 s | 54.7 s |

- **Near** means within 15 m. At wanted 1 no police car hunts him in either column; there, only a passing car can come.
- **Thirty chases, normal start, by wanted level:** health lost at 1: 5, now 31; at 2: 92, now 96; at 3: 92 and 92.
- **More officers are let out** (77, now 103), because cars that stood far off now arrive. New police cars are not made: the ones that stop were already driving there.
- **Police cars in each other:** fewer in a normal start. With `--n45=on` it rose. One of those pairs is mine (seed 38, two hunting cars that come in a line, 15.8 s); the 8.3 s in seed 11 are two street cars that also touch with the switch off.
- **Switch off:** the state hashes, one a second, equal those from before my change in 30 of 30 chases.
- **Not measured:** the cost of the road search in frame time.

## Checks
- **Lint:** all 24 checks pass.
- **Unit:** 85 passed, 0 failed, in fifteen files: the ten new tests, the pursuit's neighbours and `test_crowd_readback`. No full suite.
- **Scenarios:** `city_chase`, `vehicle_carnage`, `vehicle_drive`, `city_replay` and `quest1_input` pass. They run with the switch off.

## Taken back
- **Every passing police car stops:** 119 officers got out instead of 103. Now only while no crew is with him.
- **Two cars in a line stop in a line:** built, and it cured seed 38, but there was no time left to count it on all seeds, so it went back. On seeds 1 to 15 it counted as well as the kept form. Its runs over seeds 16 to 30 were cut off after 400 s on a very busy computer, in seeds 21 and 28; with `--n45=on` both of those then finished normally, so I take it for load and not a hang. The code is commit `eed5b229a`, undone by the commit after it. **I recommend bringing it in** once somebody has counted seeds 16 to 40.

## Outside my folders
- `project/boot/city_chase.gd`: three lines, so that the hunting cars know when an officer in the street sees him
- `launch_flags.json`: the switch's row was missing, so I added it
- The count in `project/dev/chase_bites/` (`they_come_*`), the new unit test, `docs/decisions.md`, `tools/debt/accepted.jsonl`

## Found, not mine
- In a normal start a hunting car wedges in a wall or a parked car and stays there (seed 5: 67 m off; seed 14: in a wall for all 40 s). `--car-loose-n45` with `--cruiser-loose-n45` frees them.
- Two street police cars stand in each other for 8 s: `--n45=on`, seed 11, 17 s after he gets out.

## For the owner
**Turn it on? Yes, together with `--car-loose-n45` and `--cruiser-loose-n45`.** At wanted 1 he can now get a crew of two where nobody came before. If that is too much, let passing cars stop only from wanted 2 on: one number, `FROM_LEVEL` in `vehicle_pursuit_foot.gd`.

## Still weak
- **It gets harder**, and how much for a player who fights or runs I do not know: the count is of a man who stands still, and nobody has played it by hand.
- **Two hunting cars in a line** can still stop in each other (seed 38; the cure is above).
- **If he walks off unseen**, the car goes to where he got out and the officers search where the police last saw him. A unit test covers that, no film.
- **A player will not notice** the shorter times in the chases where a crew was already beside him, which is most of them.

Takes are in `C:/Users/kazda/kiro/gtai-masters/n45/they-come/` with `frames.json`: seed 5 off and on (12 s, tick 1840, the same camera), a sheet of both, one close still.
