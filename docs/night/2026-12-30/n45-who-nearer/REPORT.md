# n45 who-nearer: report

Switch `--who-nearer-n45`, off by default, drawing only. 31 December, 05:56 to 07:00. All three faults are mended.

## Now against before
1. The King stands before the crates and one sees all of him; a stack nearer than his car stands before the car.
2. The soul at a car's wheel is painted with his car. Torque and Servo before the car are before him too.
3. A dead robot behind a stall lies behind it, with its oil and rifle. The roof is clean.

## One rule, or three mends?
Three, on what was there. The crates are floor paint printed again over the bodies, the cars are two batches of cards, a dead body has
one of four drawers. One rule needs one sorted list, so all of them drawn anew. King-behind's order did take the crates in;
the driver and the dead needed a place, not a rule.

## What I expected, and whether it held
- *That the crates lie over the King because Rivet is behind them:* yes, they are only then printed over the bodies.
- *That the driver's fault is "who stands before the car":* no. Torque stands half beside it. The fault is somebody painted over the
  car and under its driver, and that is what I count.
- *That feet decide:* not for one who stands beside. My form of 06:33 put crates over the pad of Servo's slam. I saw it on film only;
  my count said 0. Now a piece goes over a boss only when he is clearly behind it.

## Earlier work found and used
look-again (faults, seeds, ticks: all found where it said), king-behind (`ArenaOrder`, its counter), stall-roof (laying the printed street
back over a body), krump-call (`ServoOver`), survival-roof, `RivetSeen` (not touched).

## Landed
- `WhoNearer`: king-behind's order with crates, dumpsters and high walls. **It holds king-behind's rule too**, so it works alone.
- `PropPaste`: in a boss fight the crates laid over somebody keep their print. Before, they turned pale and coarse.
- `DentCabSeat`: the driver on his car's layer. `StreetFallen`: the stall's covering asks where the dead lie, not who draws them.
- The counters: `project/dev/king_behind/who_watch.gd`, `project/dev/stall_roof/roof_wrecks.gd`.

**Taken back:** crates drawn anew over a boss (pale); "behind" by the middles (the slam).

## See it
`node tools/dev/run.mjs arena --windowed -- --boss=king --boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human --seed=5 --n45=on` (21 s in)

## Measured: ticks painted wrong, `--n45=on`, this switch off -> on
| Fight | fault | off | on |
|---|---|---|---|
| King, seed 5, 25 s | crates over him | 66 | **0** |
| | crates over his car | 6 | **0** |
| King, seed 2, 24 s | crates over his car | 45 | **0** |
| | his car over nearer crates | 130 | **0** |
| Torque, seed 5, 21 s | driver over him | 14 | **0** |
| | he over nearer crates | 13 | 8 |
| Servo, seed 5, 37 s | driver over him | 36 | **0** |
| | driver over Rivet | 37 | **0** |
| | Rivet over him from behind (the owner's choice) | 64 | 64 |
| Krump, seed 5, 40 s | he over nearer crates | 114 | 19 |
| Kronk, seed 5, 40 s | any | 0 | 0 |
| Street, seed 11, 2400 ticks | a dead robot's middle on the stall | 30 | **0** |

- King-behind's own count (cars against bodies) is 0 off and on in all six boss fights. Every pair ends in the same state hash.
- Normal start, this switch alone: Torque the same (14 -> 0, 13 -> 8), same hashes. King, seed 5, plays another fight there and shows no
  such fault, so **the crates are proved with `--n45=on` only**.
- The boss rows are in the last form. The street row is from before the last two commits, which touch boss fights only; its film is from the last form.

## Films
`C:/Users/kazda/kiro/gtai-masters/n45/who-nearer/`: six pairs of the same tick and camera, all with `--n45=on`; `sheet.jpg` shows them all.

## What a player will not notice
Krump and Torque over nearer crates: a boot and a box. The King, the drivers and the stall one sees.

## Checks
- **Lint:** all 25 checks pass (the commit hook).
- **Unit:** 78 passed, 0 failed in 13 files, `test_crowd_readback` among them; 6 tests are new.
- **Scenarios:** `arena_pit`, `arena_stations`, `street_wave`, `quest_collect_call`, `quest_selftest` pass. They run without a picture and with
  the switch off. Full suites not run, as told.
- `nogo.mjs`: no quest file touched. No picture is read back from the card.

## Written outside my folder
`arena_depth.gd` (attach and give-back), `prop_occlusion.gd` (two hooks), `gauntlet_prop_front.gd`, `dent_cab_view.gd`,
`dent_ready_car_view.gd`, one row in `launch_flags.json`, one line in `docs/decisions.md`, lines in `tools/debt/accepted.jsonl`.

## For the owner
Turn it on? I recommend yes: drawing only, and the King is no longer hidden by a box. With it on, `--king-behind-n45` is not needed.

## Still weak
- **Frame time not measured.** While somebody is behind crates in a boss fight, or a dead one behind a stall in the picture, the frame
  costs one more copy of the picture. A dead one stays there, so the street pays it for longer than before.
- One seed a fight, two for the King; a bot at the controls.
- A living man who walks behind a stall with a dead one there makes the stall half clear for both, over about ten frames. Not filmed.
- Blood that lies on a stall goes while a dead one lies behind it.
- A boss before one stack and behind another at once, or before a stack with a car nearer still, stays as it was.
- Survival takes the street's covering with it: one still, seed 3, tick 2724, shows no difference. No case of a dead robot behind a piece there was looked for.
- The city's free roam is not touched: its cars have another drawer.
