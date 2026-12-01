# Survival wave arena

Survival starts Rivet in the middle of a 44 × 44 m enclosed yard. The first enemy enters on tick zero. Each wave rotates a 21 m ring from its own seeded start angle, distributes the roster evenly, and releases one enemy every five ticks. Four cover boxes break lines of fire. The player can hold ground, circle a box or move to any wall. The camera follows Rivet.

## Run it

```powershell
node tools/dev/run.mjs survival --windowed --pick-view --seed=1 --waves=10
node tools/gauntlet/batch.mjs --entry=survival --profile=average --pick=greedy --seeds=10 --waves=10
```

The survival entry accepts the street’s human and bot controls, pick policy, bot salt, pick filter, pick presentation, seed, wave limit, timeout override and result path. Batch output defaults to `build/survival/batch`. Survival results carry `gtai.gauntlet-run/1` and `"mode": "survival"`. The batch CLI selects the yard with `--entry=survival`. The engine uses the existing flags, and a plain gauntlet batch runs the street.

## What changed

- **V1.** `project/features/gauntlet/gauntlet_live_wave.gd` accepts a member-position callable and tick spacing. The default retains street-anchor reuse, seeded offset and final wall ejection. `project/features/gauntlet/gauntlet_waves.gd` accepts a wave driver, with the original street driver as its default.
- **V2.** `project/features/survival/` contains the yard, ring and wave rules. `project/data/tables/survival.json` and its schema describe geometry, cover, cadence, deadlines and the composer table. The static route grid and the visible floor share the same props. The gauntlet composer, squad, bonuses, live-wave counters, picker, HUD and cards are reused. Deadlines are 90 s through wave 5 and 45 s from wave 6. A timeout stacks a roster. Clearing the entire field opens the owed picks. Rivet can move in any direction between the yard walls.
- **V3.** `project/features/gauntlet/bot/bot_view_arena.gd` reads the whole wave roster and wheel. In the yard the bot holds position when idle. `tools/gauntlet/commands.mjs` routes `--entry=survival` through the batch and replay commands, with validation in `tools/gauntlet/contract.mjs`.
- **V4.** `project/dev/survival/` contains the play entry and centre-start capture scene. Tests cover seeded rotation, 45° spread, radius and clamping, walking inward from all four quadrants, wall collisions, stagger, rosters, timeout overlap, manual picks and late deadlines. The street test checks its default provider against the existing anchors.

## Ten paired seeds

Both arms used seeds 1–10, average bot, greedy picks, wheel controls and a ten-wave limit. The street baseline was recorded at `ddb2e38d5`. All ten instrumented street replays produced byte-identical result files. Seed 1’s SHA-256 was `27719d0f13abc2ade0ef5713a9215c3e13843e7575eece896d5b2153e1931801`. Every batch result validated and the two batch manifests ran through `tools/gauntlet/compare.mjs`.

| Seed | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Median |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Street wave reached | 5 | 10 | 10 | 6 | 6 | 7 | 4 | 10 | 8 | 4 | 6.5 |
| Survival wave reached | 6 | 5 | 6 | 5 | 4 | 5 | 4 | 5 | 5 | 4 | 5 |

Mean HP lost includes each started wave, through death when applicable. Mean seconds includes only clears. A dash means no observation. Neither arm timed out a wave.

| Wave | Street started | HP lost | Cleared | Clear s | Survival started | HP lost | Cleared | Clear s |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 10 | 17.4 | 10 | 16.3 | 10 | 20.8 | 10 | 28.7 |
| 2 | 10 | 14.4 | 10 | 15.1 | 10 | 23.2 | 10 | 30.4 |
| 3 | 10 | 15.7 | 10 | 14.0 | 10 | 22.5 | 10 | 24.9 |
| 4 | 10 | 41.8 | 8 | 14.1 | 10 | 20.4 | 7 | 25.0 |
| 5 | 8 | 61.2 | 7 | 26.2 | 7 | 24.1 | 2 | 20.7 |
| 6 | 7 | 49.1 | 5 | 19.3 | 2 | 13.2 | 0 | — |
| 7 | 5 | 35.3 | 4 | 15.5 | 0 | — | 0 | — |
| 8 | 4 | 52.9 | 3 | 23.1 | 0 | — | 0 | — |
| 9 | 3 | 24.1 | 3 | 28.5 | 0 | — | 0 | — |
| 10 | 3 | 101.8 | 1 | 26.8 | 0 | — | 0 | — |

Across waves 1–3, which every seed cleared, mean HP lost rose from **15.8 to 22.1 per wave** and mean clear time rose from **15.2 to 28.0 s**. A rear contact was a nonzero `CombatArena.struck` direction on Rivet pointing into the same half-plane as his facing at impact. This counts directional contacts, including reported blasts. It cannot classify attacks that omit that signal. Rear share rose from **128/823 (15.6%)** on the street to **157/675 (23.3%)** in the yard.

The comparison measures the whole mode, including the loss of travel time to repair between waves. Among bots reaching wave 5, median starting HP was **100.0 on the street and 20.0 in survival**. Lower mean HP loss on the fatal late waves therefore needs to be read together with HP on arrival and the clear counts. The same composer budgets remain in force in both modes. Raw per-seed wave damage, HP samples, clear times, roster counts, result hashes and directional counts are in the masters folder’s `balance.json`.

## Play evidence

[Survival film](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-waves-3-and-6-32.mp4>) · [Street film](<C:/Users/kazda/kiro/gtai-masters/n35/survival/street-waves-3-and-6-32.mp4>) · [64 px/m still](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-wave-3-64.png>) · [Pick screen](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-pick-32.png>) · [Raw balance measurements](<C:/Users/kazda/kiro/gtai-masters/n35/survival/balance.json>)

Each film is 1,860 frames at 1920 × 1080, 60 fps and 32 px/m. Wave 3 uses seed 1. Wave 6 starts at 15.5 s with seed 3. Both entries use the real test player with wheel controls and greedy picks. The capture scene steps through earlier waves, then places Rivet in the middle for the survival opening. He retains his earned equipment and current HP. The measured batches ran continuously with no repositioning. At this resolution the camera spans 60 m horizontally, so the 21 m ring is visible at the sides.

On the street, several warning lines point toward Rivet from the same crossing. In yard wave 3, a launcher fires across his path while other enemies close from above and below. Moving along the wall leaves him open to the next angle. In wave 6 he turns and changes direction amid shots crossing the centre. This is a visual review of actual bot play. The human pick check separately drove the opening fight through scripted input, waited for the death hold, activated the Tonnage card's button and verified the next wave started.

The masters directory includes the ordered `frames.json` manifest. The raw AVI files were removed after encoding. Both street and survival Movie Maker runs reported Godot resources still in use during shutdown. All four segments reached their requested frame counts and had zero script errors.

## Tooling checks and limitations

- The batch CLI tests passed 8/8. The wider gauntlet Node suite passed 129/130. Its cannon-tuning test also failed on an isolated copy of the starting revision with the same values. **NEED director** at `tools/gauntlet/tune.test.mjs:699`: give the cap test an explicit current cannon damage whose allowed range overlaps the synthetic baseline, or revise its expected result for the shipped current value. It presently expects 16 from current damage 32 with a baseline of 8. The tuning helper keeps the current value when the bounds do not intersect.
- The batch snapshot hashes the shared combat tables. The archived measurements also record the survival layout hash. **NEED director** at `tools/gauntlet/table_snapshot.mjs:13`: include `survival.json` in the automatic table hashes for survival runs and use the selected composer’s repair tuning in that snapshot. The current combat and gauntlet tables both specify 10 HP/s. HP and clear times came from the live simulations. The survival batch’s dirty marker was the pending decision line, with gameplay committed at `a9a2bc23a`.
- At 1920-wide and 32 px/m, hiding the whole 21 m ring horizontally would require a narrower view or a larger yard. The shipped geometry follows the requested yard size. Both modes use the existing artwork and wave budgets. The original street replay hashes still match.

## Verification

- Lint passed all 19 checks. All eight survival GUT tests passed, including a real three-second fight with a stationary Rivet and foes advancing from all four quadrants. The default street provider passed its anchor test. The final no-argument GUT run completed in 341 s with 5,046 passed, zero failed and two skipped.
- All 68 scenarios passed in 540 s. Native and GDScript CitySim matched at all 40 snapshot checks over 1,200 steps. Their final hash was `94b2865f7f17d778`. The control mutation first diverged at step 629.
- The changed-file GUT run fell back to the full fast tier because the change includes a data schema. It recorded 5,027 passed and two skipped after the driving-radio test passed its isolated retry.

## Planted faults

Each file used the committed source, the survival GUT suite and a cap of 20 sampled variants. Scores below count killed / (killed + survived).

- **Ring placement.** The first pass caught 5/6. Narrowing the first angle to start at one radian survived. A new test samples 128 seeded rosters and checks that every octant can open a wave. An isolated rerun caught the remaining variant (1/1), giving **6/6 distinct faults caught**.
- **Wave flow.** The first pass caught 15/19 scored variants. A twentieth variant failed to compile. Two survivors removed the steps that preserve attribution for rounds still in flight and release the retired squad. The new wave-transition test caught both on rerun (2/2), giving **17/19 distinct scored faults caught**. The other survivors changed how unrelated corpses are filtered and the special case for a one-second timeout override.
- **Yard construction.** The suite caught **8/19** scored variants. One further variant failed to compile. Survivors included input routing, wall length away from the principal axes, repair setup and the kill feed. Some changes are equivalent at the authored 1 m wall thickness. The full bot batches and human pick run exercised both input paths separately.
- The yard check first exposed an untyped assertion in the extended test. After that was corrected, the stock runner stopped on its eighth variant when Godot exited before writing JUnit. The original source passed again in a fresh private snapshot. The remaining 13 variants then ran through the repository's same GUT oracle and deterministic sample, including the interrupted variant. All 20 yard variants have verdicts.

## Handoff

No gameplay decision is pending for the owner. The two director follow-ups above cover the existing tuning test and automatic batch provenance. For future quest balancing, the wave-5 starting HP difference is the main variable to isolate in a follow-up comparison. This lane took about 110 minutes, including captures and test runs.
