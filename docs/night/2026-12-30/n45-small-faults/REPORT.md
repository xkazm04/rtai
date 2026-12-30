# n45 small-faults: five small faults

**Before / now**
1. A man thrown flat by a ground slam fired off his face: 76 of 497 rounds in six slam fights. Now none; he aims anew once he is up.
2. On seed 404 the rocket trooper stood out of the fight from second 15 to the end, and a SWAT man walked on the spot at the kerb for 11 s in all. Now nobody does either.
3. Gloria's flash began up to 137 texels beside the barrel. Now it begins on it, in all nine poses measured. Torque's parked car is not mended here: the fault lies in another folder, and the mend is ready as a patch.

Faults 1, 2 and 4 are behind `--small-faults-n45`, off by default. Fault 5 is data only, with no switch, and is the last commit of the branch.

**Expected, and did it hold?** I expected those counts to go to nothing and a standing man to shoot as often as before. The counts did. The rate did not quite, see "Rounds" below.

## See it
`node tools/dev/run.mjs project/dev/small_faults/slam_look.tscn --windowed -- --bot=average --flat-seeds=1-1 --flat-tough=on --run-n43=off --cop-low-n45=off --start-loadout=ghost_tonnage --small-faults-n45=on` (Tonnage's slam after about six seconds; the same line with `off` for before)
Films and stills: `C:/Users/kazda/kiro/gtai-masters/n45/small-faults/` (`frames.json` names them).

## The five, one by one
1. **The cop on his face: landed.** The sim never lays him down; only the picture does. For the length of the drawn fall (123 ticks) he now gets no turn, no round and no blow, and his gun waits one whole aim once he is up. He may still move as before: a body that lay still would make the slam stronger. A patrol cop with `--cop-low-n45` on is drawn on his feet, so the rule leaves him alone.
2. **The rocket trooper: landed.** He had no firing spot he could walk to and no sight of Rivet, and no rule for that. He now walks the squad's own way until he has one of the two.
3. **The sedan in the wall: not mended here.** Kronk's yard and downtown_court are already mended behind `--free-spot-n45`. Torque's is only half mended by that switch, and it adds a new fault: the drawn car moves, its solid box does not. Two cars are affected: one is drawn at (21.5, 26) and solid at (25, 26), the other drawn at (-0.5, 12) and solid at (5, 12). So Rivet and Torque run into nothing one can see. A test proves it, red today. The place is `project/features/bosses/boss_floor.gd:35`, which moves only the drawn car; `torque_lot.gd:17` and `boss_room.gd:187` still read the old place. That is not my folder. The mend, three lines and the test, is `torque_parked_cars.patch` beside this report (`git apply`). With the patch in the tree the test and 24 others around it pass. The doctor still names Torque's sedan with `--free-spot-n45` on, now at (21.5, 26); by reading, the "wall" it stands in there is its own box left behind. I did not run the doctor with the patch applied.
4. **The gunman at the kerb: landed.** The part of his way that leads out of the street is dropped. After 10 ticks of getting nowhere he stands if he has a shot, else he takes another way for a stretch.
5. **Gloria's barrel: landed, as the last commit.** Nine points were in texels where the table wants 110-space, or were measured on the wrong thing: in the pose half towards the camera the point lay beside his empty claw. In a normal launch `--armed-body-n45` already covered eight of the nine; that one pose was still wrong. A switch would have been more code than the mend. Leave the last commit out if you want it behind one.

## Measured
All with `project/dev/small_faults/faults_gauge.tscn`, which plays whole fights and only watches.

| | Switch off | Switch on |
|---|---|---|
| Rounds fired by a man drawn lying down (slam fights with men made eight times as tough, seeds 1 to 6) | 76 of 497 | 0 of 279 |
| Rocket trooper idle, tape seed 404 | from tick 880 to the end | never |
| Walking on the spot, same tape | SWAT man, 4 times, 656 ticks | 0 |
| Gunmen walking on the spot, street wave 5, seeds 200 to 209 | 5 times, seeds 201 and 209 | 0 |
| Rounds a minute, same ten fights | 57.1 (343 rounds) | 57.9 (332 rounds) |
| Rounds per 1000 ticks a gunman is up and sees Rivet, same fights | 9.0 | 9.3 |

**Rounds.** In the ordinary street fight nothing is lost. In the slam fights the men who stand fire less: 7.2 rounds per 1000 ticks before, 6.0 now. That is the whole aim they start anew, and the turns they gave up. It is what the brief asked for, but it does make a slam that does not kill worth more. Those fights are built to show the fault (men eight times as tough); in the ten ordinary fights nobody was thrown.

**Off is off.** The tape of seed 404, recorded before my change, replays identically with the switch off (2382 ticks). `fuzz check` on the same tape: off it breaks as recorded, on it is quiet, also with two other hands.

## Checks
- **Lint:** all 23 checks passed at the last commit but one; the last one went through the same hook.
- **Unit:** everything the branch reaches since its base `ee34ebecc`, with the last commit's data in the tree: 3235 passed, 0 failed. The full suite was not run.
- **Scenarios:** all 43 the branch reaches: 43 passed. `int-n45` has moved on since my base, so I measured against the base; the two new scenarios of `n45-watch-mends` have not seen this branch.
- **Doctor,** both arenas, seed 1, ten seconds, `--free-spot-n45` off against on: Kronk's sedan is gone from the wall, Torque's is not.

## Written outside my own folders
- `project/data/tables/launch_flags.json`: the row `small_faults_n45` (the brief said it was there; it was not), and `cop_low_n45` is now `sim: true`, because fault 1 asks it who is drawn flat, so a tape must name it.
- `docs/decisions.md`, `tools/debt/accepted.jsonl` (my own rises), `project/dev/small_faults/` (gauge and tick finder).
- Last commit: `tools/art/rivet_muzzle.py` (same points, or the next run would bring the old ones back) and `test_rivet_muzzle.gd`.

## Found, not mine
- **Torque's invisible boxes**, see 3. They matter as soon as `--free-spot-n45` is on.
- The war machine walks on the spot against something, up to 1004 ticks 19 m off (street wave 5, seed 211, tick 399; seed 208, tick 460). By reading: `project/features/combat/squad/foe_walker.gd` does not let him step without a clear line.
- Men under `RouteOrders` stand still 10 to 12 m off for 800 ticks (seed 204, two of them, switch off as well). By reading: `project/features/gauntlet/route/route_orders.gd:181` stands a caller there on purpose. If "no foe ever stands idle" counts for him too, that is the place.

## What you decide
1. **Turn `--small-faults-n45` on?** I recommend yes.
2. **Take the last commit (Gloria's points)?** I recommend yes; it changes only where a flash is drawn.
3. **Apply the patch for Torque's cars together with `--free-spot-n45`?** I recommend yes. Without the patch I would not turn that switch on in Torque's arena.

## Still weak
- Two riot cops still walk on the spot at the kerb (seed 203 tick 994, 99 ticks; seed 209 tick 2665, 161 ticks): `FoeKerb` is for gunmen only.
- With the switch on, one patrol cop still walks on the spot for 382 ticks (slam fights, seed 4, tick 1417). My kerb rule does not reach him; I suspect `RouteOrders._walk`, not proven.
- A man who is drawn lying down still glides, as before.
- The brief's own ticks for the flat cop (953, 1440, 1449) did not come out again with the flags I had, so the pair is of seed 1, ticks 397 and 411, with Tonnage from the start.
- Gloria's before and after is drawn from the sheets, not filmed in a fight.
- The patch's test passes but trips the leak watch: it needs a line in `tools/tests/leak_allow.json`.
