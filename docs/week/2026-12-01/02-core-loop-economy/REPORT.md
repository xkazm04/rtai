# Area 02 (core loop, economy): session 1 report

The director saved this report from the builder's final message, because the harness refused the builder's own write.

- **Branch:** `wk-02-core`, last commit `d6ffbbfb8`, with int-week `62e47e285` merged in (`2b51a62c0`).
- **Gate** (`node tools/evidence/run.mjs --no-bench` on `d6ffbbfb8`): lint 22/22; unit 5,686 passed, 0 failed; scenarios 70/70 with digests unchanged; parity, selftest and release compile pass (1,179 loaded, 0 failed).
- **Evidence:** `evidence/week/02-core-loop-economy/`.

**Headline:** the wave-5 wall is the stomp, not the cards. Turning on 03's `--war-stomp=floor` raises the share of bots that reach the boss and beat it from 8 to 14 of 17. Nothing on the card or loadout side moved the wall at all.

## Status by item

| Item | Status | Main commits | Bar → measured |
|---|---|---|---|
| CL-01 batch flag arms | DONE | `68cda1831` | `--entry-flags` and `--pause` work; 15 node tests; the 2-seed smoke run shows the flag on the engine command line |
| CL-02 targets v2 + judge | DONE | `8ca5b6567` | See "CL-02 judge baseline" below |
| CL-03 filmed run = batch run | DONE | `3536454c6` | See "CL-03 filmed vs headless" below |
| CL-04 boss intel, scout picker, start loadout | DONE | `b91a3eca5`, `1d58a2225`, `bfdfb2cdb` | Exact picks pinned in tests; greedy and random picks are identical before and after on seeds 1-3; `--start-loadout=chainsaw` records the chainsaw in the result |
| CL-05 wave-5 diagnosis | DONE (street: all arms; yard: A-D) | `6c8918fd7` … `d6ffbbfb8` | See "CL-05 results" below |
| CL-06 boss intel on the pick screen | PARTIAL | `6a71034d9` | The banner appears before waves 5, 10 and 15. No takes yet, so `--boss-intel` stays off |
| CL-07 guaranteed counter card | PARTIAL | `b5b9f8eee` | The chainsaw is in the pre-wave-5 hand on 20/20 seeds. The flip batch was not run, so `--boss-counter` stays off |
| CL-08 survival as its own mode | DONE | `4d5685c66` | Waves announce `survival`; the strict schema test passes |
| CL-09 run scrap | DONE (code) | `beddabbed`, `69ab4e3ca` | Wave 1 pays exactly 19 scrap; with the purse off, seeds 1-3 are byte-identical. `--purse` stays off |
| CL-10 re-roll and second card | PARTIAL | `c221afdbc` | Prices, escalation and the kept-open hand are tested. The flip batch and the human take are not done |
| CL-11 progress store and ledger | DONE | `9420eeda7` | See "CL-11 progress store" below |
| CL-12 run-end lines | DONE (model only) | `4f6ea0f77` | `RunSummary.rows` feeds 06's card through `extra_rows` |
| CL-13 unlock ladder and workshop | DONE (code) | `4f6ea0f77` | Mid fixture: chainsaw start, +5 % hull, 1 token. Max fixture: hull capped at +15 % |
| CL-14 `run_ended` event and campaign unlocks | DONE | `8080ac36d` | Exactly one event per run; unlocks persist; the quest 1 scenario is unchanged |
| CL-15 heat ladder v2 | DONE (code) | `17856fff2` | Levels per crime, per-level drain and cap all exact |
| CL-16 search zone and escape probe | DONE; all four bars MISSED | `17856fff2`, `a93cb0eeb` | See "CL-16 escape probe" below; both flags stay off |
| CL-17 week verdict | NOT STARTED | | Day 7 |

### CL-02 judge baseline
The judge reproduces the n33 base over 20 runs:
- 11 of 20 survive wave 5 (0.55).
- 9 die at wave 5: 8 to the stomp, 1 to a rocket.
- 3 are alive at the wave cap.

### CL-03 filmed vs headless
- With `--pick-hold=0`, filmed runs match headless runs byte for byte on 3 of 3 seeds.
- With the default hold, the bytes differ on 3 of 3, and seed 2's fate flips: it was alive at wave 6, but filmed it dies to the stomp at wave 5.

### CL-11 progress store
- The save cold path passes.
- The 1,000-write census passes.
- The `progress_v1.sav` fixture passes.
- With `--meta=on` and an empty ledger, 2 seeds are byte-identical.

## CL-05 results (`cl05/measure.md`)

20 seeds, average bot, greedy picks unless the arm says otherwise. "Boss-5 clear" counts the bots that reached the wave-5 boss and beat it.

| Arm | Mode | Median death wave | S(5) | Boss-5 clear | Boss-5 HP lost | Seeds better / worse vs A |
|---|---|---|---|---|---|---|
| A base | street | 5 | 8/20 | 8/17 | 86.5 | |
| A3 base after the int-week merge | street | 5 | 8/20 | 8/17 | 86.5 | identical |
| B scout picker | street | 5 | 8/20 | 8/17 | 86.4 | 0/0 |
| C chainsaw start | street | 5 | 8/20 | 8/18 | 78.8 | 5/5 |
| C2 chainsaw start + `--bot-switch=on` | street | 5 | 6/20 | 6/18 | 86.8 | 3/5 |
| D a boss every 7 waves | street | 7 | 16/20 | 9/13 (wave 7) | 77.6 | 8/3 |
| F `--war-stomp=floor` | street | 6 | 14/20 | 14/17 | 61.8 | 7/1 |
| G floor + `--war-lead=on` | street | 6 | 11/20 | 11/17 | 76.8 | 6/3 |

In the survival yard, arms A, B and C are all 7 of 15. Arm D survives wave 5 on 14 of 20, and the wave-7 boss is cleared 5 of 13.

What the arms show:
- **Scout picker (B):** changes nothing. The chainsaw was in only 2 of 37 hands right before wave 5.
- **Chainsaw start (C):** doubles the waves cleared on 6-10 (13 → 24 on the street), but not wave 5. Even with switching on, the bot lands no hit on the machine: on seed 2 the machine lost 0 HP, with 3 claw hits.
- **Verdict:** by the rule written before the arms ran, neither B nor C moves the wave-5 clear share by 10 points. So the encounter itself is over the damage rail, which is 03's to fix.
- **Stomp floor (F):** this is the lever. Wave-5 survival rises by 30 points, with 7 seeds better and 1 worse.
- **Leading cannon (G):** gives back about half of the floor's gain.
- **Bosses every 7 waves (D):** helps on the street, but not in the yard.
- **Not run:** arm E, and arms F and G in the yard.

## CL-16 escape probe (`heat/escape.md`)
Medians over 5 seeds, both flags off → both on.
- **Hiding near the scene now keeps Rivet hot:**
  - heat 3: 75 → 180 s (the cap);
  - heat 2: 50 → 100 s.
- **Driving away from heat 3:** 179 → 154 s.

All four bars miss:
- hiding takes at least 2× as long as driving, at heat 2;
- the same, at heat 3;
- driving away from heat 3 takes at most 60 s;
- re-sightings do not drop. Driving at heat 1 went from 8 to 4.

The probe's drive is a straight line through the city, not the road graph, so its driving numbers can't be trusted yet.

## Flags (registry rows; none default on)

| Flag | Kind | Before | sim | Retire |
|---|---|---|---|---|
| `--start-loadout` | dev | | no | keep |
| `--boss-intel` | experiment | off | no | 7 days after default ON |
| `--boss-counter` | experiment | off | no | 7 days after default ON |
| `--purse` | experiment | off | no | 7 days after default ON |
| `--meta` | experiment | off | no | owner verdict, call 3 |
| `--meta-fixture` | dev | | no | keep |
| `--heat-ladder` | experiment | off | yes | owner verdict, call 6 |
| `--heat-zone` | experiment | off | yes | owner verdict, call 6 |

## Decision lines

- [2026-12-02] DECISION batch entry flags: `tools/gauntlet/batch.mjs --entry-flags="--a=on --b"` passes checked tokens before `--result` and refuses batch-owned flags. It records `entry_flags` in batch.json and labels compare/pacing arms. `--pause=<abs file>` holds the next job. This retires the evidence-local `waves.mjs` copies. Rejected: per-lane scripts.
- [2026-12-02] DECISION pacing targets v2: `tools/gauntlet/targets.json` is `gtai.gauntlet-targets/2`, from plan 02 section 2.4, with the v1 keys kept. `tools/gauntlet/pacing.mjs` is the one PASS/MISS judge for areas 02 and 03 (`gtai.pacing/1`, paired CI95, boss-1 sign test, null floor). Owner call 02-5 is pending.
- [2026-12-02] MEASURE take parity: average bot, greedy picks, wheel, `--waves=6`, seeds 1-3. `--pick-view --pick-hold=0` equals headless on 3 of 3. The default hold differs on 3 of 3 and flips seed 2 (alive at wave 6 → stomped at wave 5). Bot takes use `--pick-hold=0`; a person keeps -1. `evidence/week/02-core-loop-economy/cl03/parity.md`
- [2026-12-02] DECISION scout picker and start loadout: `--pick=scout` is greedy plus `pick_values.scout` (counter 7, armour 2, lookahead 1, front), using the session's composer (`GauntletWaves.composer()`). Greedy and random picks are byte-identical on seeds 1-3. Flag `--start-loadout`: dev, sim false; retire: keep (paired arms and the CL-13 slot).
- [2026-12-02] MEASURE wave-5 diagnosis (gauntlet, 20 seeds, average bot, greedy unless named; base `1d58a2225`/`2b51a62c0`; `evidence/week/02-core-loop-economy/cl05/measure.md`). Boss-5 clear among entrants:
  - A: 8/17.
  - B (scout): 8/17.
  - C (chainsaw start): 8/18.
  - C2 (chainsaw start + `--bot-switch=on`): 6/18.
  - D (a boss every 7 waves): 9/13 at wave 7. Wave-5 survival 16/20; median death wave 5 → 7.
  - F (`--war-stomp=floor`): 14/17. Wave-5 survival 8 → 14/20, boss-5 HP lost 86.5 → 61.8, seeds better/worse 7/1.
  - G (floor + `--war-lead=on`): 11/17.

  Neither B nor C moves the wave-5 clear share by 10 points, so the encounter is over the damage rail (03's CB-03), and the floor is the lever.
- [2026-12-02] MEASURE wave-5 diagnosis (survival, same protocol): A 7/15, B 7/15, C 7/16. D: wave-7 boss 5/13, wave-5 survival 7 → 14/20. F and G not run in the yard.
- [2026-12-02] DECISION survival encounter: `GauntletWaves.encounter` (survival announces `survival`). The run schema gains optional mode, ticks, rear_contacts and directional_contacts. `survival.json composer_overrides` holds budget, boss_every and tier_unlock_wave; absent means today's behaviour.
- [2026-12-02] DECISION boss intel: a pick-screen banner (next boss, weak types front and rear) and a TypeHint pip on each weapon card against the boss front. Flag `--boss-intel` (experiment, before off, sim false; retire: 7 days after default ON). Not flipped: no take yet.
- [2026-12-02] DECISION boss counter: `gauntlet.json boss_counter {enabled false, face front, ignore_min_wave true, lookahead 1}`; the reserved slot is drawn from the same stream. Flag `--boss-counter` (experiment, before off, sim false; retire: 7 days after default ON). Not flipped: the flip batch was not run, and CL-05 shows the bot can't use the counter on the machine.
- [2026-12-02] DECISION run economy table: `run_economy.json`:
  - kill_value_by_tier [1, 2, 4, 6, 25];
  - clear_base 5, clear_per_wave 1, flawless_k 0.5;
  - re-roll 15, plus 5 per earlier re-roll of the same offer;
  - second card 30.

  Flag `--purse` (experiment, before off, sim false; retire: 7 days after default ON). Not flipped.
- [2026-12-02] DEVIATION SAV-06: `profile/progress/{auto_a,auto_b}/state.sav` and `progress/meta.json` hold between-run progress (`gtai.progress/1`) in their own rotating pair. The autosave slots can't hold it: they carry build-bound replay checkpoints, which another build refuses (`features/save/checkpoint_slot.gd:27`). Same container, protocol and cloud patterns. Re-check: when SAV-06 is revised or a third profile file family is proposed.
- [2026-12-02] DECISION progress ledger and --meta: salvage 3 per cleared wave plus 10 per boss. `--meta` (experiment, before off, sim false; retire: owner verdict on call 02-3) and `--meta-fixture` (dev; keep). With the flag off, no file is touched.
- [2026-12-02] DECISION unlock ladder: progression.json rows:
  - reroll_token 30/90;
  - intel_wave 40;
  - loadout_slot 60;
  - hull +5 % ×3 (50/100/150), applied as one hp_max stat, max +15 %;
  - ghost_start 80.

  The intel_wave row's effect is not built yet.
- [2026-12-02] DECISION run_ended event and campaign unlocks: `Events.run_ended(mode, wave, cause)` (death, limit or quit) fires once per waves run, from `RunEndHook`. `Unlocks.has/grant` sit over the ledger. Quest 1 grants its unlocks when save_path != "".
- [2026-12-02] DECISION heat ladder v2:
  - crime points: ped_struck 3, ped_killed 10, cop_killed 30, hijack_seen 5, shot_seen 2;
  - level_at [1, 20, 50];
  - drain 10, 15 and 20 s per level.

  Flag `--heat-ladder` (experiment, before off, sim true; retire: owner verdict on call 02-6).
- [2026-12-02] MEASURE + DECISION search zone: `--heat-zone` (experiment, before off, sim true; retire: owner verdict on call 02-6). Radius 40/70/110 m, inside_k 0.25. Escape probe medians, before → after: hiding at heat 3 75 → 180 s; driving at heat 3 179 → 154 s. All four bars MISS (`heat/escape.md`). The flag stays off; the probe's drive needs the road graph.

## Needs from other areas
- **05 (GA-22), icons in HUD px:**
  - `icon_reroll` and `icon_second_card`, 32×32, on the two pick-view buttons (220×40).
  - `icon_scrap`, 24×24, beside the HUD wave clock.
  - `icon_salvage`, 24×24, on the results card and the workshop header.
  - Workshop row icons, 32×32 (the row buttons are 180×34): `reroll_token`, `intel_wave`, `loadout_slot`, `hull`, `ghost_start`.
  - A 48×48 boss thumbnail for the pick banner, reusing the war machine card.
  - The TypeHint pip stays drawn (radius 12).
- **08:** `BossIntel.next_kinds(waves)` (`project/features/gauntlet/boss_intel.gd`, `43400fac0`) returns the distinct enemy kinds of the next wave from the composer preview. It works in both modes and draws no RNG. Call it on `GauntletWaves.pick_offered`, or on any tick between waves.
- **06:**
  - A Workshop button on the test menu and the results card. It opens `res://dev/gauntlet/workshop_panel.tscn`.
  - Input actions for re-roll and second card.
  - A style pass on the boss banner and the spend bar.
  - A heat-zone HUD cue, from `CityHeat.zone()`.
- **03:** the stomp is the wave-5 wall. Separately, the bot can't bring a counter weapon to the machine's front even with `--bot-switch=on`.
- **04:** police search can use `CityHeat.zone()`.
- **Director:**
  - `project/dev/foes_n31/play_take.gd` doesn't accept `--pick-hold` yet.
  - `tools/gauntlet/tune.test.mjs` was already failing before this lane (the n36 soften change; it is quarantined).

## For the owner
- **Call 4 / J1:** the evidence favours 03's stomp floor (F: 8/17 → 14/17) over the loop levers.
  - Intel and a guaranteed counter don't help the test player, because it can't bring the counter to the machine.
  - The leading cannon gives back about half of the floor's gain.
- **Call 6:** the search zone keeps a hiding Rivet hot near the scene. Re-measure with a drive along the road graph before deciding.
- **Not seen:** no takes, stills or films were made, and nothing was played by hand.

## Not done or weak
- **Mutation testing:** `boss_intel.gd` killed 4 of 8 mutants and `run_purse.gd` 5 of 8; pins were added for the survivors. The other new logic is not mutated.
- **Batches:** the CL-07 and CL-10 flip batches, arm E, and arms F and G in the yard.
- **Not started:** CL-17 and all takes.


# Session 2 (saved by the director from the builder's final message)

Last commit `3441937d0`. It merges int-week `457604eb0`; `launch_flags.json` and `en.po` were combined as a union. Lint passes 22/22 on every commit. `run_unit --changed` passed 5,705 tests with 0 failures. The full gate was not re-run.

Every run below is 20 seeds, average bot, greedy picks unless named. "Clear" counts the bots that reached wave 5 and beat the war machine.

## CL-05: more arms (`cl05/measure.md`)

| Arm | Street clear | Yard clear | Notes |
|---|---|---|---|
| A base | 8/17 | 7/15 | |
| E machine alone at wave 5 | 11/17 | 10/15 | HP lost 86.5 → 79.8 on the street, 90.4 → 79.0 in the yard. The stomp still kills 6 and 5. |
| F `--war-stomp=floor` | 14/17 | 10/15 | Yard HP lost 74.7; 3 seeds better, 0 worse |
| G floor + `--war-lead=on` | 11/17 | 11/15 | Yard HP lost 65.6; 4 better, 0 worse |
| H floor + `--boss-counter=on` (compared with F) | 14/17 (= F) | 9/15 (F: 10/15) | Median death wave on the street: 6 → 7 |

- **Escorts:** they cost about 3 bots in 17. The stomp is the wall.
- **G in the yard:** G beats F there.
- **H:** once the floor is in, the counter card adds nothing.
- **E's run:** it used a commit that existed only in the run clone, so the branch never had it.

## CL-16: escape probe with a road-graph drive (`heat/escape2.md`)

Seconds for heat to cool:

| Script | Heat | Flags off | Flags on |
|---|---|---|---|
| Drive along the roads | 2 | 180 (4 of 5 hit the cap) | 67 |
| Drive along the roads | 3 | 180 (5 of 5 hit the cap) | 146 (2 hit the cap) |
| Hide | 2 | 50 | 100 |
| Hide | 3 | 75 | 180 |

All four bars miss:
- At heat 2, hiding takes 1.5× as long as the road drive; the bar is 2×.
- The heat-3 drive takes 146 s, against a 60 s bar.
- Re-sightings fell from 22 to 5.

Both flags stay off. The road drive keeps meeting patrols on the roads it uses, which is a question for 04.

## Flip batches

**CL-07 `--boss-counter`:** MISS, stays off.

| | Counter off | Counter on |
|---|---|---|
| Street clear | 8/17 | 8/17 |
| Street median death wave | 5 | 5 |
| Yard clear | 7/15 | 5/15 |

**CL-10 `--purse` (street):** MISS, stays off.
- **Average bot:** median death wave 5 in both arms; 0 of 20 alive after wave 10 in both.
- **Expert vs average:** no change in the gap between them.
- **Spending:** the bot bought 29 second cards and no re-rolls.
- **Yard:** not run.

**Price retune:**
- A bug was fixed: the pacing judge read the re-roll price from the wrong key.
- An ordinary wave pays 27 scrap.
- Re-roll raised from 15 to 20 and second card from 30 to 40, so one wave now buys 1.35 re-rolls.

## BossIntel.next_kinds for area 08
- **What it is:** `BossIntel.next_kinds(waves: GauntletWaves) -> Array[StringName]` returns the distinct kinds of the next wave, in roster order, from the composer preview. It draws no RNG.
- **Where to call it:** on `waves.pick_offered`, or on any tick while `waves.live_wave_count() == 0`.
- **Headless batches:** they never emit `pick_offered`, so poll in that case.
- **Test:** `test_pick_boss_intel.gd`.

## Mutation (8 sampled mutants per file)

| File | Killed |
|---|---|
| `progress_ledger.gd` | 3/8 |
| `unlock_ladder.gd` | 6/8 |
| `heat_ladder.gd` | 4/7, plus 1 timeout |

New tests covering the surviving mutants are in `3117f8855`. The remaining survivors are defaults that the data table always overwrites.

## Takes
Not done, because there was no GPU window. `play_takes.mjs` now passes `--pick-hold=0`, and `play_take.gd` already forwards it.

## Decision lines (session 2)
- [2026-12-02] MEASURE wave-5 diagnosis, more arms (20 seeds, average bot, greedy; base `dbe2c91c5`; `evidence/week/02-core-loop-economy/cl05/measure.md`):
  - E, the war machine alone at wave 5: street 8/17 → 11/17, yard 7/15 → 10/15. The stomp still kills 6 and 5.
  - F, the stomp floor: yard 7/15 → 10/15 (3 seeds better, 0 worse).
  - G, floor plus the leading cannon: yard 11/15 (4 better, 0 worse).
  - H, floor plus the guaranteed counter, compared with F: street 14/17 for both, yard 10/15 → 9/15.

  The stomp is the wall. The escorts cost about 3 entrants in 17, and the counter adds nothing once the floor is in.
- [2026-12-02] MEASURE escape probe, road-graph drive (`dev/sim/heat_escape_route.gd`; `heat/escape2.md`): seconds to cool, flags off → on:
  - drive from heat 2: 180 (4 of 5 capped) → 67;
  - drive from heat 3: 180 (5 of 5 capped) → 146;
  - hide at heat 2: 50 → 100;
  - hide at heat 3: 75 → 180.

  The bars miss: hiding takes 1.5× the drive at heat 2, the heat-3 drive takes 146 s against the 60 s bar, and re-sightings fell from 22 to 5. `--heat-ladder` and `--heat-zone` stay off.
- [2026-12-02] MEASURE + DECISION boss counter flip (scout picker, counter off vs on, 20 seeds, both modes): street clear 8/17 in both arms, median death wave 5 in both; yard 7/15 → 5/15. The bar misses, so `--boss-counter` stays off.
- [2026-12-02] MEASURE + DECISION purse flip (street; scout picker, intel and counter on; purse off vs on; average and expert bots): average bot median death wave 5 in both arms; 0 of 20 survive wave 10 in both; the gap between expert and average bots is unchanged. The bar misses, so `--purse` stays off.
- [2026-12-02] DECISION run economy retune: reroll_cost 15 → 20 and extra_pick_cost 30 → 40. An ordinary wave pays 27 scrap, which buys 1.35 re-rolls at the new price, inside the target of 1-1.5.

## Needs
- **06:** point `PickSpendBar` at the new `card_reroll` and `card_extra` actions.
- **03:** the gauntlet bot needs a melee approach before a counter weapon can show up in its results.
- **04:** how cops search around `CityHeat.zone()` decides whether a road escape can cool heat in under 60 s.

## For the owner
- **J1:** the stomp floor is the lever.
  - Street clear: F 14/17, G 11/17, E 11/17, base 8/17.
  - Yard clear: F 10/15, G 11/15.
- **Call 6:** a road escape from heat 3 still takes about 2.5 minutes.

## Not done
- Takes.
- The CL-10 yard arms.
- CL-17.


# Session 3 (saved by the director from the builder's final message)

- **Branch:** last commit `f99469134`, with int-week `0d628afe8` merged in.
- **Gate:** passes: lint 22/22; unit 5,779 passed, 0 failed; scenarios 71/71; parity, selftest and release compile (1,196 loaded, 0 failed).
- **Defaults:** none changed.

## CL-10 in the yard: MISS, `--purse` stays off (`f99469134`)
Setup: 20 seeds, scout picks, intel and counter on, purse off vs on, at a re-roll price of 20 and a second card at 40.

| | Purse off | Purse on |
|---|---|---|
| Average bot, median death wave | 5 | 5 |
| Average bot, alive past wave 10 | 1/20 | 2/20 |
| HP lost in waves 1-4 | 106.1 | 106.5 |
| Expert bot, median death wave | 5 | 5 |
| Expert bot, alive past wave 10 | 2/20 | 2/20 |
| Seeds where the expert dies later than the average bot | 5/20 | 5/20 |

- Scrap per ordinary wave: 27.6. The target at the retuned price of 20 is 20-30, so it holds.
- The bar misses on the street and in the yard alike.

## Stills (`e4ba7cf98`)
`project/dev/gauntlet/pick_stills.tscn` stages the real pick screen (seed 7, street, wave 4, intel and purse on, 45 scrap) and the workshop (mid fixture, 120 salvage).

| | 1920×1080 | 1280×800 |
|---|---|---|
| Pick screen | `evidence/week/02-core-loop-economy/stills/pick_boss_intel_purse_1920x1080.png` | `evidence/week/02-core-loop-economy/stills/pick_boss_intel_purse_1280x800.png` |
| Workshop | `evidence/week/02-core-loop-economy/stills/workshop_mid_1920x1080.png` | `evidence/week/02-core-loop-economy/stills/workshop_mid_1280x800.png` |

What the stills show:
- **Banner:** "Next: War machine" and its weak types.
- **Pips:** chainsaw up-chevrons, pistol ring.
- **Spend bar:** re-roll 20 and second card 40, both enabled.
- **Workshop:** owned rows greyed; Hull III disabled until Hull II is owned.

Not done:
- a street drawn behind the stills;
- a bot film of a real run;
- a re-roll take.

## Decision line (session 3)
- [2026-12-02] MEASURE + DECISION purse flip, yard (`evidence/week/02-core-loop-economy/flip/{K1,P1}-survival-*`).
  - Setup: 20 seeds, scout picks, intel and counter on, purse off vs on, re-roll 20, second card 40.
  - Average bot: median death wave 5 in both arms; alive past wave 10 rose from 1/20 to 2/20.
  - Expert bot: median death wave 5 in both arms; alive past wave 10 stayed 2/20.
  - The expert outlived the average bot on 5/20 seeds in both arms.
  - HP lost in waves 1-4: 106.1 → 106.5.
  - Scrap per ordinary wave: 27.6, inside the 20-30 target at a re-roll price of 20.

  The bar misses in both modes, so `--purse` stays off.

## Needs
- **06's `card_reroll` and `card_extra` driving the spend bar:** done on int-week by 06 (`2366241c0`).
- **CL-17:** held for integration.

## For the owner
- **Stills:** the pick-screen and workshop stills are ready.
- **J1:** unchanged. The stomp floor is the lever.
