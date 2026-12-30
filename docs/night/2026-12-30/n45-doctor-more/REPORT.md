# n45 doctor-more: report

**Now against before.** Before, the doctor listed one build's faults, read no boss and passed a Rivet torn in half.
Now `doctor.mjs compare <cases> --seed=1..3 -- <flags>` says what a switch mends and breaks, with stills side by side;
King, Krump, Kronk and Torque are read; a `torn` rule finds Rivet's halves apart; `night close` runs the doctor itself.

**Expected, and whether it held.** I expected the traffic switch to show the cars in cars gone: held, 17 to 0. I
expected the torn rule to fire at once: it did not, twice (see the journal, 05:35). I expected a sliding boss to turn up:
none did. What slides is Kronk's cultists, one painted card pushed over the floor.

**Earlier work used.** The scene doctor's report (its NOT READ list, its way of counting real by eye); walk-collar's
report (the torn still, frame 700); whole-body's report and its list of bad cells, which is what the rule was checked
against. `docs/decisions.md` has nothing earlier on comparing two runs.

**Landed**
- `tools/doctor/compare.mjs` (and the `compare` word of `doctor.mjs`), with tests.
- `project/dev/scene_doctor/`: `doctor_boss.gd`, `doctor_torn.gd`, `doctor_brawl.gd`; the sim's hash once a second in
  `findings.json` (`course`).
- Four new cases: `arena_king`, `arena_krump`, `arena_torque`, `rivet_claw` (he runs and claws in all eight ways).
- `tools/night/doctor_step.mjs` and a `doctor` step in `night close`, between smoke and page. Never red.

**Taken back.** One false finding: Torque "slides" while he is bounding through the air. No rule had to go.

**See it**
`node tools/doctor/doctor.mjs compare city_toner city_dock --seed=1..3 -- --traffic-n45=on` (needs a window; 12 runs),
then open the `compare.html` it names.

## Measured
**Traffic off against on** (`city_toner city_dock`, seeds 1 to 3, 25 s; all six pairs take another course, so matched
by kind and count):

| Kind | off | on | new | gone | still |
|---|---|---|---|---|---|
| car_in_car | 17 | 0 | 0 | 17 | 0 |
| glides (dock bystanders) | 13 | 17 | 4 | 0 | 13 |
| pops | 1 | 0 | 0 | 1 | 0 |

**Torn, without and with the fix** (`rivet_claw`, seeds 1 and 3, 20 s, `--whole-body-n45=on`; same course, matched by
place): `torn` 2 to 0, `pops` 8 and 8 still there. The fix is not in this branch: I borrowed its five files from
`int-n45` for this run and put them back. Seeds 1 and 3 gave the same findings at the same ticks: the seed does not
vary this case, so this is one sample, not two.

**Bosses** (seed 1, 25 s). Before: `boss` NOT READ in all four, no glide possible. After: NOT READ is empty.

| Case | Findings | Real by eye | What |
|---|---|---|---|
| arena_king | 3 | 3 | two gang members appear beside the car; one worn rider vanishes |
| arena_krump | 0 | 0 | |
| arena_kronk | 4 | 4 | two cultists slide; two car faults the first doctor report already has |
| arena_torque | 1 | 1 | a sedan stands in a wall |

The cultists' slide is judged from the code (one painted card moved over the floor); a still cannot show motion. The
King's two were checked against logged positions: the four riders stay while two more appear.

**The new rule's findings.** `torn` tells one finding a run (one body), so "the first ten" are its samples: in the run I
logged, every sample over 4 px was `rivet_blows` cell 11 or 13, both on whole-body's list of bad cells. None false.

## Checks
- Lint: all 23 checks pass, tool tests among them (`dev_loc` rise accepted in the ledger).
- Tool tests of what I touched: doctor 13 passed; `close` and its doctor step 10 passed.
- Unit: `--changed=5b354890b` (the commit this lane was cut from), 12 passed, 0 failed. Not `--changed=int-n45` as the
  rules say: `int-n45` has moved many lanes on, so that selects the full suite, which is Athena's.
- Scenarios: `--changed=5b354890b` reaches none; nothing was run.

**The `close` step, run for real** on the four boss cases (`--n45=on`, 20 s each): 6 findings, the three worst stills
in the report, exit 0. It has not run inside a real `night close`, nor over all twelve cases (estimated 8 to 10 min).

**Written outside my folders.** `tools/night/close.mjs` and its test (the step), `tools/debt/accepted.jsonl` (one line,
`dev_loc`), `docs/decisions.md` (one line), `project/tests/unit/test_scene_doctor_torn.gd`. No game file, no switch.

## Found, not mine
- Rivet is torn in half for two samples at the slam's raise (up to 31 px of air) on the build without
  `--whole-body-n45`. That fix is in `int-n45`, off by default.
- Kronk's two cultists slide over the floor (up to 23 m in the run): one painted card, no walk.
- King's arena: two gang members appear out of nothing beside the car while its four riders stay (seed 1, tick 445).
- The dock's bystanders slide aside standing still (in the first doctor report too).
- Torque's arena: a sedan stands in a wall from the start (25, 26).
- The arena's pit (`rivet_claw`): foes jump up to 10.8 m in one tick, in view. A test scene; I did not look for this in
  the game's own fights.

## For the owner
Nothing has to be decided.

## Still weak
- **No boss was found sliding**, so the boss readers are proven by NOT READ emptying and by Torque's glide (false, then
  fixed), not by catching a sliding boss. Krump found nothing at all. `doctor_boss.gd` has no unit test.
- `torn` knows Rivet's halves only. It cannot see a narrow slit at the waist, and it does not measure a boss's parts
  (King's bust over his legs card, Kronk's trunk over his legs).
- One `torn` finding a run however often he tears; the still shows the widest.
- Once the courses part, "still there" is only a count: a fault mended in one place and another born elsewhere reads as
  still. The course is the sim's whole hash, so any sim switch parts it, seen or not.
- A comparison is slow: two cases by three seeds is twelve windowed runs, and on tonight's shared capture slot it took
  30 minutes, nearly all of it waiting.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/doctor-more/` with `frames.json`.
