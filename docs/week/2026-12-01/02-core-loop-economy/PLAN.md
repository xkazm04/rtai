# 02 core-loop-economy: week plan, 2026-12-02 to 2026-12-08

> **Director note (2026-12-01, cross-area resolution; see `../README.md`).**
> - **The run-end screen has one owner, 06.** UX-03 builds `ResultsPage` (`project/features/menus/results_page.gd`) with
>   Retry, Next seed and Back, plus the `extra_rows(run)` hook. CL-12 shrinks to the model
>   (`project/features/progression/run_summary.gd`: scrap, salvage, best wave, affordable unlocks) fed through
>   `extra_rows`, plus the Workshop button. It doesn't build `dev/gauntlet/run_summary.tscn`.
> - **The wave-5 war machine is one diagnosis.** CL-05's paired arms include 03's CB-03 arm (`--war-stomp`, `--war-lead`)
>   next to the counter-card, the boss spacing and the no-escort arms. The baseline is int-n36 with `--light-floor` on (n36
>   soften moved survival's late waves from 9 to 12 of 18). Owner call 4 here and 03's C2 are shown as ONE call.
> - 09 moves `KNOWN_FLAGS` out of `boot/launch_args.gd` on Day 1 morning.

Area: progression, cash, wanted/heat, unlocks, and the survival/gauntlet meta. Planned on 2026-12-01 against `main`
`28ab137b1` (all of n35 merged). The n36 day run (`int-n36`: lanes soften, testmenu, hudfx and eight others) was
still in flight, so every lane below starts from `main` after n36 merges. This was a read-only analysis. No figure
here was measured for this plan. Each figure cites committed code or evidence, or a file in
`C:\Users\kazda\kiro\gtai-masters`.

Working names used below: **scrap** is the in-run currency, **salvage** is the between-run currency, and the
**workshop** is where salvage is spent. The owner names them (call 1). Until then, code and data use these ids.

A builder reads section 8 (their lane's brief) first, then the items it names in section 3.

## 1. Summary

The owner plays the fight in the two waves modes, and both loops stop at the first boss. The average test player
dies at wave 5 on the street and in the yard (median of 20 paired seeds, types on;
`evidence/n35/types2/waves/table-gauntlet.json`, `table-survival.json`). The owner's target is wave 12
(`tools/gauntlet/targets.json`). The program quits when Rivet dies (`project/dev/gauntlet/gauntlet.gd:123-125`,
`project/dev/survival/survival.gd:164-168`). Nothing is earned, spent or kept between waves except one card per
clear, and nothing at all between runs. The open city has a heat ladder but no stakes, and quest 1 pays $1,500 into a
wallet with nothing to buy. The week's outcomes, most valuable first:

1. **One pacing model and one judge** (CL-01, CL-02, CL-03).
   - Today `targets.json` holds three death waves, a 15 s ordinary wave and a 25-30 s boss wave, and covers only the
     street.
   - The stable batch cannot pass a flag to the game (`tools/gauntlet/commands.mjs:52-64`), so every n35 lane copied
     its own `waves.mjs` into `evidence/` (`evidence/n35/types2/waves.mjs:28-29`).
   - A filmed `--pick-view` run is a different run from its batch seed. Seed 2 is alive at wave 10 headless and dies
     at wave 5 on film (`docs/decisions.md:1864`).
   - After this week: `targets.json` v2 has a block per mode (death waves, boss clear rates, a damage rail, start HP,
     run minutes, economy rows), `tools/gauntlet/pacing.mjs` prints PASS/MISS and paired deltas, and `batch.mjs`
     takes flag arms. Area 03 tunes against the same table.
2. **The wave-5 wall: diagnosed with paired seeds, then fixed from the loop side** (CL-04 to CL-07).
   - Wave 5 is the first war machine. Its budget is 260 and the machine costs 200 of it (`gauntlet.json`,
     `project/features/gauntlet/gauntlet_composer.gd:49-67`).
   - 8 of 17 entrants clear it on the street and 6 of 15 in the yard. It costs a mean 86.5 HP on the street and
     92.0 HP in the yard, against 15.6-35.9 HP for each of waves 1-4. Stomp is the top killer: 9 of 18 street deaths
     and 8 of 20 yard deaths.
   - The bot arrives at full health (street median 100 HP; yard 110 HP with the breather;
     `docs/day/2026-12-01/n35-survival/REPORT.md`, Call 2), so attrition is not the cause.
   - **The greedy picker never values the answer.** In the n33 base batch (same picker and tables):
     - 13 of 20 runs met the machine with only the claw. The claw needs 22.18 s on the machine's front; the chainsaw
       needs 3.58 s (`evidence/n35/types/ttk.md`).
     - Cards that answer a robot type (chainsaw, plasma sword, plasma rifle, hand cannon) were shown before wave 5 in
       16 of 20 runs and taken once.
     - The chainsaw, the only answer to the machine's front, appeared in 5 of 85 hands.
   - The evidence does not settle the cause, because 8 of the 11 n33 bots that beat the machine did it with the claw.
     CL-05 tests three levers as paired arms: a counter-aware picker, a chainsaw start and bosses spaced further
     apart. CL-06 (boss intel on the pick screen) and CL-07 (a guaranteed counter card) ship only on a measured bar.
3. **An in-run economy with a source and a sink** (CL-09, CL-10). `Wallet` is used by quest 1 only
   (`project/boot/collect_call/collect_call_stage.gd:83`).
   - Source: scrap from kills (by tier), clears and flawless waves. It banks at each clear, so a death costs only the
     wave in progress.
   - Sink: a re-roll or a second card at the rest. Both are decisions that reward skill, and the re-roll lets a
     player dig for the counter the intel names.
4. **A between-run loop** (CL-11 to CL-14). A death closes the program and nothing persists. Quest 1's five unlocks
   are logged and dropped: `project/features/quest/quest_runner.gd:209` writes them and only tests read them.
   - After this week, a run summary offers Retry, Workshop and Menu.
   - A progress store gets its own rotating GTSV pair. The autosave slots cannot hold it: they hold build-bound replay
     checkpoints that another build refuses (`project/features/save/checkpoint_slot.gd:27-31`).
   - Salvage buys from a bounded unlock ladder behind `--meta`: choice and information first, at most +15 % hull.
5. **A heat ladder with an escape** (CL-15, CL-16). In the city, every tick of witnessed violence raises heat one
   level (`project/features/police/city_heat.gd:98-99`). Each level drains in a flat 25 s out of sight
   (`project/data/tables/heat.json:19`).
   - Three run-overs in view reach heat 3.
   - Hiding behind the nearest wall cools heat as fast as leaving the district.
   - After this week: crime points, graded decay and a search zone around the last-seen point, measured by a headless
     escape probe. Quest 1 is untouched until area 01 adopts the change.

**The rule for every item.**
- Every behaviour change ships behind a flag whose `=off` is today's game.
- A default flips only when the item's bar passes, and the flip gets a DECISION line. `--armed-run` is the model
  (`docs/decisions.md:1865`).
- This area changes no enemy, weapon or boss number. Those belong to area 03, judged on the same table.

## 2. Current state

### 2.1 The loops today

| Loop | Earn | Spend | Unlock | Lose on failure | Source |
|---|---|---|---|---|---|
| Open city sandbox (`boot/main.tscn`) | nothing | nothing | nothing | nothing. Heat 0-3 escalates: foot cops 3/4/6, cars at 2-3, a roadblock and squads at 3. It drains 25 s per level out of sight | `project/boot/world.gd:51-61`, `heat.json` `city` |
| Quest 1 (`boot/quest1.tscn`, 14 min) | +$1,500 once, at "paid" | no sink | 5 unlock strings, logged and never read | a $150 tape bill per death, taken off the payout; respawn at the Toner Room. While hot, Patch drops calls and Don's door stays shut | `project/quests/collect-call/quest.json` (`reward`, `difficulty.failStates`), `collect_call_world.gd:55`, `payphone_router.gd:46-62` |
| Gauntlet street (dev) | one card per cleared wave, from 32 rows: stats, 12 weapons, 4 ghosts, masteries, 2 effects | nothing | weapons and ghosts for that run | the run, and the program quits | `gauntlet_bonuses.json`, `gauntlet_waves.gd`, `dev/gauntlet/gauntlet.gd:123-125` |
| Survival yard (dev) | the same cards, plus a 1.5-9 s repair break | nothing | the same | the run, and the program quits | `survival.json`, `dev/survival/survival.gd:164-168` |
| Between runs | nothing | nothing | nothing | nothing | the autosave slots hold only quest checkpoints (`core/save/save_slots.gd:8-9`) |

### 2.2 Measured figures

Figures marked *aggregated* were summed for this plan from the committed per-run files. No game was run.

| What | Figure | Source |
|---|---|---|
| Median death wave, average bot, greedy picks, types on (20 seeds, `--waves=10`) | street 5, yard 5; deaths 18 of 20 and 20 of 20 | `evidence/n35/types2/waves/table-gauntlet.json`, `table-survival.json`, `on` arm |
| Street death waves (`on` arm) | 3, 4, 4, 5 x9, 6 x3, 7, 8, 8; 2 alive at wave 10 | same |
| Wave 5, the first war machine | street: 17 entered, 8 cleared, mean 86.5 HP lost; yard: 15 entered, 6 cleared, mean 92.0 HP lost | `runs-gauntlet.json`, `runs-survival.json`, `on` arm, *aggregated* |
| HP lost per wave, waves 1-4 | street 15.6 / 16.6 / 18.7 / 30.6 (sum 81.5); yard 18.5 / 20.9 / 30.8 / 35.9 (sum 106) | same |
| Clear time, waves 1-4 | street 14.2-16.1 s; yard 24.9-27.3 s | same |
| Killers (all deaths, `on` arm) | street: stomp 9, sentry 5, SWAT 2, riot 1, contractor 1. Yard: stomp 8, rocket 3, war cannon 2, riot 2, sentry 2, then SWAT, contractor and thug 1 each | same |
| HP at the start of wave 5 | street median 100; yard 20, raised to 110 by the breather | n35 survival REPORT, Call 2; `docs/decisions.md:1829` |
| Weapons before wave 5 (n33 base, same greedy values and bonus table as today) | 13 of 20 runs took no weapon in picks 1-4. Cards that answer a robot type were shown in 16 of 20 runs: plasma rifle 12, hand cannon 11, chainsaw 5, plasma sword 3, out of 255 cards. One was taken. The chainsaw, the only answer to the machine's front, was taken in 0 runs | `evidence/n33/foes/item1/base/runs/*.result.json`, *aggregated* |
| Boss cadence | the war machine fills the boss slot on every 5th wave whenever it is in the roster. `tier_unlock_wave` does not gate that slot, because the boss is skipped by the unlock check | `project/features/gauntlet/gauntlet_composer.gd:58-70` |
| Wave-5 deaths that nearly won (n33) | machine HP dealt before Rivet fell, out of 26: 25.5, 24.0, 20.1, 14.6, 10.3, 7.7, 3.3, 0, 0. The 11 bots that beat the machine lost a median of 60 HP, and 8 of them had only the claw | same, `waves[4].machine.hp_lost` |
| TTK on the war machine's front | claw 22.18 s, chainsaw 3.58 s (rend skips its plate), pistol times out at 30 s | `evidence/n35/types/ttk.md` |
| The greedy picker's values | ghost 5 (+4 Tonnage, +3 Ohm), stat 4 (+3 damage, +2 HP), weapon 3 (+4 Gatling, +3 rocket, +1 pistol); no damage-type term | `project/data/tables/test_player.json:4`, `project/features/gauntlet/bot/bot_pick.gd:23-55` |
| Counter availability before wave 5 | the chainsaw has min_wave 3 and weight 2. The rocket launcher has min_wave 5, so the pick after wave 4 cannot offer it | `gauntlet_bonuses.json:155,232`, `gauntlet_draw.gd:86-108` |
| Bots carrying two or more weapons | 3 of 20 street seeds, 1 of 20 yard seeds | `docs/decisions.md:1863` |
| Filmed run vs batch run | seed 2 is alive at wave 10 headless and dies at wave 5 under `--pick-view`. The default card hold keeps the world stepping 36-150 ticks after each clear | `docs/decisions.md:1864`, `dev/gauntlet/gauntlet.gd:45`, `dev/fight_n33/last_kill_hold.gd` |
| Expert vs average separation | last measured on the n23 street: a 0-1 wave gap, and expert lasted longer on only 1-2 of 10-15 seeds | `docs/gauntlet-loop.md` ("Where the test player is unlike a person") |
| Heat | levels 0-3 (Act 1). City: one level per tick of witnessed violence, 25 s per level unseen. Quest 1: 6 s per level, plus hide spots | `heat.json:19,58`, `city_heat.gd:98-99`, `heat_meter.gd:47-55`, `boot/collect_call/stage_police.gd` |
| Events and achievements | 18 of 40 signals. 3 achievements, against the 30-38 that ACH-11 asks for; none for waves or heat | `data/schemas/events.json`, `steam/achievements/achievements.json` |
| Run length | about 2.5 sim min to death on the street: 88 s of wave clears for waves 1-5, plus approach and repair. This is an estimate; CL-02 measures it | `table-gauntlet.json`, *aggregated* |

### 2.3 The wave-5 wall: what the evidence says and what it does not

**What the evidence shows.**
- **It is not attrition.** Street bots start wave 5 at a median 100 HP. The breather raised the yard to 110 HP, and
  the yard's median death wave stayed at 5.
- **It is a spike.** Wave 5 costs 86.5 HP (street) and 92.0 HP (yard), against 15.6-35.9 HP for each of waves 1-4.
  It is a damage race against the stomp. Two n33 deaths had dealt 24 or more of the machine's 26 HP. The n35 types
  lane found the edge as thin: when it lowered the claw's resistances, the machine became unkillable for 4 of 5
  average seeds (`docs/day/2026-12-01/n35-types/REPORT.md:25`).
- **The loop gives no warning and rarely gives the answer.**
  - No pick screen says a war machine comes next.
  - Only one card answers its front before wave 5: the chainsaw, offered in 5 of 85 hands.
  - The greedy picker scores the chainsaw 3, below every stat and ghost card.

**What it does not settle.** The claw alone beat the machine in 8 of the 11 n33 wins. Whether a counter card turns
the wall into a decision, or whether the encounter itself is over the damage rail, is a measurement. CL-05 makes it,
with a decision rule written before the arms run.

### 2.4 Pacing model (proposal; owner call 5 confirms it)

**How the curve follows from the target.** If the average median death wave is 12, half the runs must clear wave
11. With deaths spread over waves 5-20, about 85 % must clear the first boss and 60 % the second. Area 03 tunes the
levers inside a wave (enemy HP, damage, resistances and the stomp) against the damage rail and the boss rows. Area 02
tunes the levers between waves and across runs (composer budget, unlock waves, boss cadence, repair, picks, economy,
meta) against the curve and the economy rows. Both read `tools/gauntlet/pacing.mjs` (CL-02).

| Measure | Street today | Yard today | Target (proposal) | Lever |
|---|---|---|---|---|
| Median death wave: novice / average / expert | not measured / 5 / not measured | not measured / 5 / not measured | 6 / 12 / 20 (owner's, unchanged) | 02 curve + 03 numbers |
| Share of all runs clearing wave 5 (average) | 8 of 20 = 0.40 | 6 of 20 = 0.30 | ≥ 0.85; the flip bar on the way is ≥ 0.75 of entrants | 02 intel and counter, then 03 |
| Share clearing wave 10 / alive at 12 / clearing 15 / clearing 20 | 2 of 20 = 0.10 / not measured / not measured / not measured | 0 of 20 / not measured / not measured / not measured | ≥ 0.60 / 0.50 / about 0.25 / about 0.10 | all |
| HP lost in waves 1-4, summed (average) | 81.5 | 106 | ≤ 80. The owner accepted 78.5-80.7 on 2026-11-30 (`docs/decisions.md:1791`); do not raise it | 03; 02 can lower the yard's budget |
| HP lost on a boss wave (mean over entrants) | 86.5 | 92.0 | ≤ 60, and lethal for ≤ 20 % of entrants | 03 (stomp, escorts), 02 (counter) |
| HP lost per wave in waves 6-9 (mean) | 18-80, from 8 or fewer entrants per wave | 28-100, from 6 or fewer | 35-50 | 03 |
| Ordinary wave clear (average) | 14.2-16.1 s | 24.9-27.3 s | street 15 s (12-18); yard 25 s (20-30) | 02 budget |
| Boss wave clear | 27.8 s | 25.3 s | street 25-30 s; yard 30-40 s | 03 |
| Wave cycle (clear plus approach and rest) | not measured | not measured | 24-36 s | 02 |
| HP at wave start (median, share of max) | 1.00 | 1.00 with the breather | ≥ 0.90 | 02 repair |
| Run length to death, average (sim min) | about 2.5 (estimate) | about 3 (estimate) | 5.5-7.5. A person adds about 2 min of picks, for 8-10 min in total | all |
| Expert minus average | not measured since n23 | not measured | ≥ 3 waves on ≥ 75 % of seeds (owner's) | 02 economy (flawless bonus), 03 |
| Scrap per ordinary wave | none yet | none yet | worth 1-1.5 re-rolls | 02 |
| Salvage pacing | none yet | none yet | first unlock after 1-3 runs; the full ladder after 15-20 average runs (2-3 h) | 02 |
| Meta effect on the death wave | none yet | none yet | a mid profile adds 1-3 waves; the full ladder adds 5 at most | 02 |

### 2.5 Gaps, ranked

1. **The wave-5 wall.** The median death wave is 5 against a target of 12. The first boss kills about half the
   entrants, who arrive at full HP, and the loop neither warns the player nor reliably offers the answer.
   Fixed by CL-04 to CL-07.
2. **No reason to start a second run.** A death quits the program and nothing persists. Fixed by CL-11 to CL-14.
3. **No in-run economy.** There is nothing to earn beyond cards and nothing to spend. Skill pays only in depth, and
   expert and average were not separated the last time anyone measured. Fixed by CL-09 and CL-10.
4. **No shared pacing instrument.** The targets cover the street only and miss most measures, and each lane writes its
   own waves script. Filmed runs are not batch runs. Fixed by CL-01 to CL-03.
5. **Heat is a single step per witnessed act and cools on line of sight alone.** It feeds income only in quest 1,
   through the payphones. Fixed by CL-15 and CL-16.
6. **Survival is not its own mode in data or events.** Its waves announce as `gauntlet`
   (`project/features/gauntlet/gauntlet_waves.gd:164`). Its results carry fields the run schema forbids
   (`dev/survival/survival.gd:199-205` against `gauntlet_run.schema.json:266`). It can pace only with the street's
   composer. Fixed by CL-08.
7. **Campaign cash has no sink, and quest unlocks are dropped.** CL-14 persists the unlocks. The sinks come later
   (section 7).

### 2.6 The loop this plan builds

| Loop | Source | Sink | Unlocks | Cost of failure | Items |
|---|---|---|---|---|---|
| Wave to wave (arcade) | scrap: kills by tier, a clear bonus, a flawless bonus; one card per clear | re-roll the hand; buy a second card | cards: weapons, ghosts, stats. Before a boss: intel and a guaranteed counter card | the wave in progress (its kills pay nothing); the run ends | CL-06, CL-07, CL-09, CL-10 |
| Run to run (arcade) | salvage per wave cleared and per boss killed | workshop rows | re-roll tokens, a loadout slot, next-wave intel, hull (at most +15 %), a starting ghost | nothing that was banked | CL-11, CL-12, CL-13 |
| City (sandbox) | none yet (side jobs are area 01's, later) | none yet (later) | none | heat: crime points set the level; it cools when Rivet leaves the search zone unseen | CL-15, CL-16 |
| Campaign (quest 1) | the $1,500 payout (unchanged) | none yet (the Toner Room shop comes later) | quest unlocks, now persisted | the tape bill (unchanged) | CL-14 |

## 3. Work items

Priorities: P1 is the core of the week. P2 is done if there is capacity, and is the first to drop when the machine is
busy. Sizes are builder hours; a builder day is 6-8 h. Lanes are defined in section 4. Every flag named below is
appended at the end of `project/boot/launch_args.gd` KNOWN_FLAGS when `LaunchArgs` reads it. When the gauntlet or
survival entry reads it, it is also appended to that entry's `KNOWN_FLAGS`, and an on|off flag goes into `ON_OFF`.

### CL-01 Waves batch takes flag arms (P1, lane pace, 3 h)
- **Why.** Paired arms by flag are the repo's main balance instrument, but `tools/gauntlet/batch.mjs` builds only
  seed, bot, pick, controls, waves and result (`tools/gauntlet/commands.mjs:52-64`). So the n35 lanes ran ad-hoc
  scripts from `evidence/` (`evidence/n35/types/waves.mjs`, `evidence/n35/types2/waves.mjs`), and their arms cannot be
  rebuilt from a manifest.
- **Change.**
  - `commands.mjs` `parseArgs` accepts `--entry-flags="--a=1 --b"`. Each token must match `--name[=value]`.
  - `entryArgs` inserts the tokens before `--result`, and `--dry-run` prints them.
  - `batch.json` records `entry_flags`, and `compare.mjs` labels each arm with them.
  - `contract.mjs` lists the new text flags.
  - Optional `--pause=<file>`: while the file exists, the runner waits before the next job and writes `<file>.paused`,
    the same as the n35 scripts.
  - A flag the entry does not declare already exits 2 in `tools/dev/run.mjs` before Godot spawns. Keep that path and
    test it with a fake launcher.
- **Acceptance.** `node --test "tools/gauntlet/*.test.mjs"` passes. The new cases cover:
  - the flags reach the argv in order;
  - the manifest records them;
  - a malformed token is refused;
  - the dry run prints them.

  A live smoke on 2 seeds, average bot, gauntlet, with `--entry-flags="--damage-types=off"` against no flags, shows
  the flag in the engine log line.
- **Tests.** `batch.test.mjs`, `contract.test.mjs`.
- **Depends on.** Nothing. **Risk / rollback.** Low; the option is opt-in.

### CL-02 Pacing model v2 and the judge (P1, lane pace, 6 h)
- **Why.** Section 2.4 has no machine-readable home. Area 03 and every lane in this area need one PASS/MISS table
  instead of prose.
- **Change.**
  - `tools/gauntlet/targets.json` becomes `gtai.gauntlet-targets/2`. The v1 keys stay at the top as street defaults,
    so `compare.mjs` and `death_score.mjs` keep working; make their `readTargets` accept v1 and v2. Add:
    - `modes.{gauntlet,survival}`: wave, cycle and boss seconds;
    - `boss_clear` and `survive`: S(w) by profile;
    - `damage_rail`: the waves 1-4 sum, the boss mean, the late band;
    - `start_hp_min_share`, `run_minutes`, `economy`, `meta`.
  - New `tools/gauntlet/pacing.mjs --batch=<a> [--baseline=<b>] [--null=<c>] [--mode=gauntlet|survival] [--out=<dir>]`
    writes `pacing.md` and `pacing.json` (`gtai.pacing/1`). Each row has its target and a PASS/MISS verdict:
    - per profile: median death wave (censored runs count as lower bounds, as in `death_score.mjs`), S(w) at waves
      5, 10, 12, 15 and 20, and the clear rate of each boss ordinal;
    - the ordinary and boss clear medians, and the mean cycle (run sim seconds over waves started, from the
      manifest's sim time, or `ticks` in survival);
    - mean HP lost per band (1-4, boss, 6-9, 11-14), the p25 start-HP share, and median run sim minutes;
    - scrap per wave when present, and expert/average separation (reuse `compare_metrics.mjs`).

    Against a baseline it also prints:
    - the paired death-wave delta, with a bootstrap CI95 from `tools/perf/paired.mjs`;
    - the change in the boss-5 clear rate, with an exact sign test on discordant seeds;
    - the null-salt floor when `--null` is given (`tune_floor.mjs`).
  - `docs/gauntlet-loop.md` gains a "Pacing model" section with the table and the run commands.
- **Acceptance.** The judge reproduces the n33 base figures from the committed results
  (`batch.mjs --from=evidence/n33/foes/item1/base/runs`). Check by hand:
  - 20 runs, all reaching wave 5;
  - 11 clear it, so S(5) = 0.55;
  - wave-5 deaths are 8 stomp and 1 rocket;
  - 3 runs are alive at the cap.

  Unit tests use synthetic fixtures for every row and verdict.
- **Tests.** `pacing.test.mjs`, plus updates to `compare.test.mjs` for v2.
- **Depends on.** CL-01 for the labels (not blocking). Owner call 5 sets the final numbers; until then, ship the
  proposal from section 2.4. **Risk.** The metrics could drift from `compare.mjs`, so reuse its helpers.

### CL-03 Bot takes follow the batch timeline (P1, lane pace, 2 h)
- **Why.** Builders and the owner judge filmed `--pick-view` runs, but the default card hold (`PICK_HOLD_TICKS = -1`,
  `dev/gauntlet/gauntlet.gd:45`) keeps the world stepping after each clear. The headless batch picks on the clear
  tick. Y5 lost a seed's fate this way, and the n35 deaths lane lost about 80 minutes of takes.
- **Change.**
  1. Measure 3 seeds, average bot, gauntlet: compare the result SHA-256 of a headless run, a `--pick-view` run with
     the default hold, and a `--pick-view --pick-hold=0` run. Windowed runs use `--position 0,1440`.
  2. If hold 0 matches headless, make bot takes pass `--pick-hold=0` by default in the take recipes:
     `tools/gauntlet/play_takes.mjs`, `pressure_films.mjs` and the film command in `docs/gauntlet-loop.md`.
     `gauntlet.gd` and `survival.gd` log one line, `pick-hold: <n> (batch parity: yes|no)`.
  3. If it does not match, name the first different tick and the cause. Expect the cause to be the bonus applying
     mid-tick in headless runs and between ticks in the view.
  4. Report how many of the 3 seeds change fate under the default hold. This is input for a later director call on
     whether the batch should run the hold too.
- **Acceptance.** The parity table is in the report. An integration test drives `GauntletWaves` twice: once with
  `manual_picks = true` and a later `choose()`, once with `manual_picks = false`. Two waves give the same
  `run.to_result()`.
- **Depends on.** Nothing. **Risk.** Low; it changes tool defaults only, and the human hold stays -1.

### CL-04 Boss intel model, scout picker, start loadout (P1, lane pace, 6 h)
- **Why.** The batch cannot tell "the boss is too hard" from "the bot never takes the answer" (section 2.3). The pick
  screen (CL-06), the counter rule (CL-07) and the meta loadout (CL-13) all need one read-only model of what comes
  next and what answers it.
- **Change.**
  - New `project/features/gauntlet/boss_intel.gd`, `BossIntel`, a read-only RefCounted:
    - `next_boss(composer, wave) -> StringName`. It reads the composer's per-wave preview, which is deterministic
      and does not touch the live stream (`gauntlet_composer.gd:3-4`).
    - **Pitfall:** it must read the session's own composer. Expose it through a read-only `GauntletWaves.composer()`
      getter; on day 2 that one line is lane pace's. Never build a composer from the bot's private RNG registry:
      its seed comes from `registry.stream(&"gauntlet_waves")`, so it would preview a different roster. Survival
      builds its composer from the yard's rules (`survival_waves.gd`), and the getter covers that too.
    - `rate(kind, weapon_id, face) -> int`, returning EFFECTIVE, NORMAL or POOR. Use the same rule as `TypeHint`
      (`features/combat/damage/type_hint.gd`), read from the tables: `DamageResist.k` times the plate for that face;
      a type that skips the plate is EFFECTIVE.
    - `counters(kind, pool, face) -> Array[StringName]`.
    - "Next" means the wave the player will fight next (`run.wave + 1`), not `pick_wave + 1`.
  - `--pick=scout` in `BotPick`. A card's score is its greedy value plus:
    - `pick_values.scout.counter_bonus` (7, so a counter beats Tonnage's 9) for a weapon rated EFFECTIVE against the
      next boss within `scout.lookahead` (1) waves, on `scout.face` (front);
    - `scout.armour_bonus` (2) for a weapon EFFECTIVE against the most numerous robot in the next wave's preview.

    Mastery-first and the overkill rules stay unchanged, and ties keep offer order. Put the block in
    `test_player.json` and its schema. Accept `scout` in `dev/gauntlet/gauntlet.gd`'s `--pick` check and in
    `tools/gauntlet/commands.mjs`.
  - `--start-loadout=<id[,id]>` is a dev flag. New `project/features/gauntlet/run_loadout.gd` (`RunLoadout.apply`)
    grants weapon and ghost rows through `GauntletBonusApply.apply` before wave 1. The result gains a `loadout`
    field, added to `gauntlet_run.schema.json`. CL-13 reuses this hook.
- **Acceptance.**
  - Exact picks for the hand `[stat_damage_10, weapon_chainsaw, ghost_tonnage]`: at pick wave 4, scout takes the
    chainsaw and greedy takes Tonnage; at pick wave 1, both take Tonnage.
  - `BossIntel` reports the war machine after pick wave 4, and none after pick wave 2. It rates the chainsaw
    EFFECTIVE on the front. Pin the claw's and the pistol's reads at whatever the tables give.
  - Greedy and random results are byte-identical before and after this item on seeds 1-3.
  - With `--start-loadout=chainsaw`, the carry holds the chainsaw at tick 0 and the result lists it.
- **Tests.** `test_boss_intel.gd`, `test_bot_scout.gd`, `test_run_loadout.gd`.
- **Depends on.** Nothing. **Risk.** The size of the scout bonus. Rollback: the policy is opt-in.

### CL-05 Diagnose the wave-5 wall with paired arms (P1, lane pace, 4 h plus about 1.5 h machine time)
- **Why.** This answers the brief's question with seeds instead of opinion: is the wall the curve, the picks, or the
  meta?
- **Change.** No game change. Run on main after n36, which includes n36-soften's light-gun retune. Average bot, wheel
  controls, `--waves=10`, seeds 1-20, both entries:
  - **A**, greedy: the base. Reuse n36-soften's after-batch when its manifest SHA equals the lane base.
  - **B**, scout.
  - **C**, greedy with `--start-loadout=chainsaw`.
  - **D**, greedy with the bosses spaced further apart: `tools/gauntlet/ablate.mjs
    --set=project/data/tables/gauntlet.json#/boss_every=7`, or a throwaway commit that is then reverted. The war
    machine then comes at waves 7, 14 and 21. `tier_unlock_wave` cannot move it, because the boss slot ignores
    unlocks (`gauntlet_composer.gd:58-70`). Judge D with `boss_every` 7 in a copy of the targets.
  - **E**, optional when the machine is quiet: greedy with the machine alone at wave 5,
    `--set=project/data/tables/gauntlet.json#/cost/war_machine=260`. This uses the whole wave-5 budget, so there are
    no escorts. It separates the stomp from the escorts.

  A to D are 160 runs, about 80-100 min at one job; E adds 40. Judge each arm with `pacing.mjs --baseline=A`.
- **Decision rule (write it into the report before running).**
  - If B or C raises the wave-5 clear share by 25 points or more in both modes, the wall is information and loadout.
    CL-06 and CL-07 are the fix and the boss stays as tuned.
  - If B moves it by less than 10 points but C moves it by 25 or more, the pool does not offer the counter in time.
    CL-07 is the main fix.
  - If neither moves it by 10 points, the encounter is over the rail. Hand it to area 03 with the wave-5 killer
    table, plus arm E's split between the stomp and the escorts.
  - Arm D prices the curve lever for owner call 4.
- **Acceptance.**
  - `evidence/wk1201/pace/wall/<arm>-<mode>/` holds `batch.json`, `runs/` and `pacing.md`.
  - One MEASURE line per mode, covering per arm: median death wave, S(5), wave-5 mean HP lost, wave-5 killers and late
    clears.
  - Three stills for the owner page: a scout pick before wave 5, a chainsaw kill on the machine, and a greedy death
    to the stomp.
- **Depends on.** CL-01, CL-02, CL-04, and n36 merged. **Risk.** Machine contention; use `--pause`.

### CL-06 Boss intel on the pick screen (P1, lane rest, 5 h)
- **Why.** After wave 4, a person picking cards is not told that a war machine comes next, or which cards answer it.
  The wheel's type pips (n35 Y3) work only once the robot is on screen, which is too late to choose a weapon.
- **Change.**
  - In `dev/gauntlet/gauntlet_pick_view.gd`, when the next wave is a boss wave (`BossIntel`), add a banner under the
    caption:
    - "Next: <boss>", with the boss's card thumb or its name;
    - "Weak to: <types>", for the front and the rear.
  - In `dev/gauntlet/gauntlet_pick_card.gd`, each weapon card gets a `TypeHintPip` (`features/hud/type_hint_pip.gd`)
    rated against the boss's front.
  - Survival shares the view.
  - New Loc keys, appended: `GAUNTLET__NEXT_BOSS`, `GAUNTLET__WEAK_TO`, and `DAMAGE_TYPE__<TYPE>`. For enemy names,
    reuse n36-testmenu's enemy name keys if it added them; otherwise add `ENEMY__<ID>`.
  - The flag `--boss-intel=on|off` is view-only.
- **Acceptance.**
  - No sim change: headless results are byte-identical with the flag on and off (2 seeds).
  - A test shows the banner on exactly the picks before boss waves 5, 10 and 15, and each pip equals
    `BossIntel.rate`.
  - The 1280x800 compact layout does not crowd. Take a still at that size too.
  - Takes: the pick screen before wave 5 on the street and in the yard at 32 px/m (before and after), plus a
    64 px/m still.
  - The director flips it after the take (view only), unless the owner objects.
- **Depends on.** CL-04. **Risk.** Card crowding. Rollback: the flag off.

### CL-07 A guaranteed counter before a boss (P1, lane rest, 5 h including the batch)
- **Why.** Information without availability is a tease. Before wave 5, the chainsaw is the only front counter and
  appears in about 6 % of hands.
- **Change.**
  - `GauntletDraw.offer` gains an optional reserve. When the next wave is a boss wave and Rivet holds nothing rated
    EFFECTIVE against it, one of the three slots is drawn from the eligible counters.
    - Held weapons come from `GauntletBonusApply.owned()`.
    - The face is front, or either face when `face: any`.
    - The counter's min_wave is relaxed to the boss wave when `ignore_min_wave` is true.
    - The draw uses the same `gauntlet_offers` stream.
  - Keep `offer()`'s signature backward compatible: the reserve is an optional argument.
  - Data: `gauntlet.json` gains `"boss_counter": {"enabled": false, "face": "front", "ignore_min_wave": true,
    "lookahead": 1}`, with its schema.
  - `--boss-counter=on|off` overrides `enabled`. Survival gets the rule through the shared draw.
- **Acceptance.**
  - With the rule off, results are byte-identical on 3 seeds in both modes.
  - Unit tests: the hand before wave 5 contains a counter when none is held, and does not add one when the chainsaw
    is already carried. The rule never offers a held weapon. The `offer_count` projection still holds.
  - **Flip bar.** Scout picks, 20 paired seeds, both modes, counter on vs off:
    - the wave-5 clear share is ≥ 0.75 of entrants;
    - the median death wave is ≥ 7;
    - mean HP lost in waves 1-4 stays within ±2 HP;
    - greedy's median death wave does not drop.

    The default flips to on only if the bar passes. Otherwise it stays off and the report names the miss.
- **Depends on.** CL-04, and CL-05's verdict. **Risk.** The pick may become predictable ("always a chainsaw before
  wave 5"); owner call 4 covers it. Rollback: the flag off.

### CL-08 Survival is its own mode in data and events (P1, lane rest, 2 h)
- **Why.** Gap 6: survival's waves announce as `gauntlet`, its results carry fields the strict run schema forbids, and
  a survival retune can only move the street's composer too.
- **Change.**
  - `GauntletWaves.encounter` defaults to `&"gauntlet"`; `SurvivalWaves` sets `&"survival"`. `announce_wave` uses it.
  - `gauntlet_run.schema.json` gains optional top-level `mode` (gauntlet or survival), `ticks`, `rear_contacts` and
    `directional_contacts`.
  - `survival.json` gains an optional `composer_overrides` block (budget, boss_every, tier_unlock_wave), with its
    schema. `SurvivalYard.create` merges it over the street rules; absent means today's behaviour.
- **Acceptance.**
  - A strict schema test on a 2-wave survival result, like `tests/unit/test_gauntlet_waves.gd:148` does for the
    street.
  - The Events debug log shows `wave_started(survival, n)`.
  - With no overrides, survival results are byte-identical on 2 seeds.
  - An override fixture changes the composer budget (unit test).
- **Depends on.** Nothing. **Risk.** Low; the audio hook ignores the encounter (`features/audio/audio_hooks.gd:39`).

### CL-09 Run scrap: the sources (P1, lane rest, 5 h)
- **Why.** Nothing in a run rewards fighting well except survival itself. A run currency is the source half of an
  in-run economy, and a flawless bonus is a skill reward that can widen the expert/average gap.
- **Change.**
  - New `project/features/economy/run_purse.gd`, `RunPurse`:
    - its one setter is `add(amount, why)`, plus `spend(amount, why) -> bool`;
    - it emits no Event per change (ARC-07); the HUD reads it;
    - it lives on `GauntletRun.purse`, and is null when the flag is off.
  - New `project/data/tables/run_economy.json` and schema (`gtai.run-economy/1`). Starting values, which the judge
    tunes:
    - `kill_value_by_tier` [1, 2, 4, 6, 25] (tiers from the composer's map);
    - `clear_base` 5 and `clear_per_wave` 1;
    - `flawless_k` 0.5, an extra share of the wave's kill value when the wave cost no HP;
    - the prices for CL-10.
  - Credit each wave when it is cleared, from `GauntletLiveWave.members` at `finish`
    (`gauntlet_live_wave.gd:82-87`). An unfinished wave pays nothing when Rivet dies.
  - The result gains a `scrap` field per wave row and a top-level `purse` object {earned, spent, left}, with schema.
  - The HUD shows a scrap line in `GauntletHud` and in survival's `YardHud` (`GAUNTLET__SCRAP`).
  - The flag is `--purse=on|off`.
- **Acceptance.**
  - Exact credits: wave 1's 13 patrol cops pay 13 + 5 + 1 = 19.
  - With the flag off, results are byte-identical on 3 seeds.
  - With the flag on, the results equal the off results once the new fields are stripped (2 seeds).
  - The judge's scrap row shows each ordinary wave worth 1-1.5 re-rolls at CL-10's prices. Retune the table if it is
    not.
- **Depends on.** CL-08 (schema), CL-02 (judge row). **Risk.** Low. Rollback: the flag.

### CL-10 Spend at the rest: re-roll and a second card (P1, lane rest, 7 h)
- **Why.** These are the sinks, and they need no new screen. A re-roll lets the player dig for the counter the intel
  names; a second card speeds up a build. A better player makes both decisions better.
- **Change.**
  - `GauntletWaves.reroll() -> bool` spends `reroll_cost + reroll_step` times the re-rolls made at this rest, and
    offers a new hand through `draw.offer`.
  - `GauntletWaves.buy_extra() -> bool` spends `extra_pick_cost`. The hand stays open for one more `choose`, the way a
    free mastery does (`gauntlet_draw.gd:44-58`).
  - The pick view gets two buttons with prices, disabled when the player cannot afford them. Bind them to InputMap
    actions: two new rows in `data/tables/input_actions.json`, with keys and pad buttons; area 06 confirms the glyphs.
  - The bot spends through `GauntletPilot.spend(waves) -> StringName`, which returns none by default. New
    `features/gauntlet/bot/bot_spend.gd`:
    - greedy buys a second card when it can afford one and the second-best card's value is ≥
      `spend.extra_min_value`;
    - scout re-rolls before a boss wave when the hand has no counter and none is held, and otherwise acts as greedy.

    The values live in `test_player.json` `spend`.
  - Pick entries gain `rerolls` (int ≥ 0) and `paid` (bool) in the schema and in `tools/gauntlet/contract.mjs`.
  - Everything is active only under `--purse=on`.
- **Acceptance.**
  - Unit tests cover the prices, the per-rest escalation, refusal when unaffordable, the extra card keeping the hand,
    and the history still validating.
  - **Flip bar.** 20 paired seeds; average and expert; scout picks; intel and counter on; both modes; purse on vs
    off:
    - the average median death wave rises by 1, or S(10) rises by 10 points;
    - the expert-minus-average gap grows, or the separation verdict improves;
    - waves 1-4 are unchanged.
  - A human take shows a re-roll before wave 5 that turns up the chainsaw.
- **Depends on.** CL-09, CL-04, CL-06. **Risk.** The new input actions sit in area 06's table. If area 06 has not
  confirmed them, use mouse clicks plus wheel slot keys 4 and 5, and name it. Rollback: the flag.

### CL-11 A progress store and ledger that persist (P1, lane ledger, 8 h)
- **Why.** Nothing survives a run, and progression cannot live in the autosave slots: they hold replay checkpoints
  that another build refuses (`features/save/checkpoint_slot.gd:27-31`), so every update would wipe it.
- **Change.**
  - New `project/core/save/progress_store.gd`, `ProgressStore`, built from the existing pieces:
    - its own `SaveSlots` at `<profile root>/progress`: `progress/auto_a/state.sav`, `progress/auto_b/state.sav` and
      `progress/meta.json`;
    - its own `SaveWorker` and `SaveLoader`;
    - its body is `gtai.progress/1` with `save_version` 1. A `ProgressMigrations` chain, shaped like
      `core/save/save_migrations.gd`, migrates it. Its `accept` validates the body.
  - The `Save` autoload owns it, so the autoload count stays 7:
    - `Save.progress()` creates it lazily;
    - `use_root` re-roots it;
    - `reset()` and `flush()` cover it.

    The profile then holds 7 files against SAV-05's 8, and the existing Steam Auto-Cloud patterns
    (`profile/**/*.sav`, `profile/**/*.json`) already sync it.
  - New `project/features/progression/progress_ledger.gd`, `ProgressLedger`:
    - `salvage`, whose one setter is in this class;
    - `runs`, `best_wave` and `bosses`, each per mode;
    - `owned`, `known_weapons` and `campaign_unlocks`;
    - `bank(mode, result) -> int`, using `progression.json` `salvage` {per_wave_cleared: 3, per_boss: 10};
    - `to_dict` and `from_dict`.
  - Flags:
    - `--meta=on|off`. Off, the default, gives today's fresh runs and touches no file.
    - `--meta-fixture=<abs json>`. A read-only ledger for batches that is never written; the fixtures live in
      `tools/gauntlet/fixtures/progress/{fresh,mid,max}.json`.
  - Write one DEVIATION SAV-06 line (section 6, director decisions).
- **Acceptance.**
  - SAV-09 cold paths on the progress root, through `tests/support` `SaveKit`:
    - a truncated file, a flipped byte, a missing slot, a zero-length file and a leftover `.tmp`;
    - a newer version is refused and never overwritten;
    - both slots corrupt gives quarantine, a notice and a fresh ledger;
    - 1,000 alternating writes leave exactly two slot files.
  - The fixture `tests/saves/progress_v1.sav` is loaded by a test.
  - `--meta=on` with an empty ledger gives results byte-identical to `--meta=off` (2 seeds).
  - The banking math is exact.
  - `node tools/tests/release_compile.mjs` passes; features and core name no dev class.
- **Depends on.** Owner calls 1 and 2 decide `bank()` only, so the store can start before they are answered.
  **Risk.** The save-layout deviation. Rollback: `--meta=off`, the default.

### CL-12 A death ends the run, not the program (P1, lane ledger, 5 h)
- **Why.** On the human path, a death quits the process (`dev/gauntlet/gauntlet.gd:123-125`,
  `dev/survival/survival.gd:164-168`). n36's test menu returns to the menu on Esc, but a death still closes the game,
  so there is no "one more run".
- **Change.** On the human path only (no `--bot`), when `waves.done` is set the world stops and a run summary appears.
  - New `dev/gauntlet/run_summary.gd` and `.tscn`. The summary shows:
    - the wave reached and the killer (`run.death_by`);
    - the waves cleared;
    - scrap earned and spent, when the purse is on;
    - salvage banked, best wave and affordable unlocks, when meta is on.
  - Buttons:
    - Retry restarts the same mode on the next seed, through n36-testmenu's static handoff (briefed as
      `TestModeLaunch`) and `reload_current_scene()`;
    - Workshop opens CL-13's panel;
    - Menu returns to the test menu;
    - Quit closes the game.
  - The model is `project/features/progression/run_summary.gd`, built from `run.to_result()` and the ledger, with no
    UI code.
  - Bot and headless paths are unchanged: they quit with their result.
  - The flag `--run-summary=on|off`; off is today's quit.
- **Acceptance.**
  - A windowed check at `--position 0,1440`: die in wave 1 (for example a scripted stand-still with
    `--wave-timeout=1`). The summary appears within 1.5 s, and Retry starts wave 1 of seed + 1 in the same process.
    Keep two screenshots and the log.
  - A unit test checks the model against a fixture result.
  - One `--pick-view --bot` run still exits 0.
- **Depends on.** n36-testmenu merged. Without it, Retry reloads through a small handoff of this lane's own.
  CL-11 supplies the salvage lines, which are optional. **Risk.** Scene reload with static state. Rollback: the flag.

### CL-13 The unlock ladder and the workshop (P2, lane ledger, 8 h)
- **Why.** This is the meta's sink. Salvage must buy something that widens choice without erasing the curve the
  pacing model sets.
- **Change.**
  - New `project/data/tables/progression.json` and schema (`gtai.progression/1`). It holds the `salvage` rates and
    rows `{id, kind, ref?, rank?, cost, requires?}`. Starting costs, retuned at CL-17 to the 15-20-run target:
    - `reroll_token`: free re-rolls per run; rank 1 costs 30 and rank 2 costs 90;
    - `intel_wave`: the pick screen also previews the next ordinary wave's robots, with pips; 40;
    - `loadout_slot`: start each run with one known weapon; 60;
    - `hull`: +5 % max HP per rank, 3 ranks, 50 / 100 / 150. This is the only raw power;
    - `ghost_start`: start with one chosen ghost form; 80.
  - New `features/progression/unlock_ladder.gd` loads the table and validates its refs against the weapon tables and
    the ghost ids.
  - New `features/progression/run_meta.gd` applies owned rows at run start under `--meta=on`:
    - the loadout through `RunLoadout` (CL-04);
    - tokens into `RunPurse` as free re-rolls;
    - hull through `GauntletBonusApply.apply({"kind": "stat", "ref": "hp_max", "k": 1.05})` per rank, recorded in
      `mods`.
  - New `dev/gauntlet/workshop_panel.gd` and `.tscn`: a list of rows with cost and owned state, and a buy button.
    The loadout chooser lists `known_weapons`, the weapons taken in any banked run. The run summary opens the panel,
    and area 06 adds a test-menu button for it.
- **Acceptance.**
  - Unit tests per kind, plus buy, afford, refuse and requires.
  - CL-17 measures the mid fixture (`reroll_token_1`, `loadout_slot` = chainsaw, `hull_1`) at 1-3 death waves above
    fresh, and the max fixture at no more than 5.
  - Windowed: buy the loadout, and the next run starts with the weapon (screenshot).
- **Depends on.** CL-11, CL-12, CL-04, and CL-10 for the tokens; without CL-10, the token rows wait.
  **Risk.** Power creep, bounded by the bar. Rollback: `--meta=off`.

### CL-14 The `run_ended` event and campaign unlocks (P2, lane ledger, 3 h)
- **Why.** Achievements, audio stingers and the ledger need one low-frequency fact that a run ended (ARC-06). Quest 1's
  five unlocks should persist so later quests can gate on them.
- **Change.**
  - Add `run_ended(mode: StringName, wave: int, cause: StringName)` to `data/schemas/events.json` and
    `core/events/events.gd`. The cause is death, limit or quit. The emitter is `features/gauntlet`.
  - Emit it from a new `features/gauntlet/run_end_hook.gd` (an `ArenaHook` that watches `waves.done` and the entry's
    quit), so `gauntlet_waves.gd` stays with lane rest. It reads `mode` from CL-08's `encounter`.
  - Add `ProgressLedger.grant_campaign(ids)` and `Unlocks.has(id)` for area 01.
  - `boot/quest1_game.gd` `_end()` grants `session.system.runner.granted_unlocks` when `save_path != ""`. Tests run
    with `save_path` empty, so they stay off.
- **Acceptance.**
  - The events lint passes (registry and emit site).
  - A test shows exactly one `run_ended` per run, with the right arguments.
  - `scenario_quest1_input`'s final hash is unchanged.
  - A unit test shows the grant persisting through the store.
- **Depends on.** CL-11, CL-08. **Risk.** Areas 01 and 06 also edit `quest1_game.gd`; this item adds one line.

### CL-15 Heat ladder v2: crime points and graded decay (P2, lane heat, 6 h)
- **Why.** Gap 5: a run-over, a cop kill and a shot near a patrol weigh the same, and a level-3 chase cools as fast as
  a level-1 one.
- **Change.**
  - New `project/features/police/heat_ladder.gd`, `HeatLadder`. `heat.json` gains a `ladder` block:
    - `crimes` (points): ped_struck 3, ped_killed 10, cop_killed 30, hijack_seen 5, shot_seen 2;
    - `level_at`: [1, 20, 50], the points for levels 1-3;
    - `drain_s`: [_, 10, 15, 20] seconds per level in the city, so higher levels cool slower;
    - when a level drains, the points fall to that level's threshold.
  - `HeatMeter.set_level` stays the one setter.
  - Under `--heat-ladder=on`, `CityHeat` reports crimes from `pedestrian_struck`, `actor_killed` and
    `vehicle_hijacked` when seen. Off keeps today's rule.
  - Quest 1's stage-meter path is untouched.
  - The cop-kill source needs the victim's kind from the sim. If the sim does not expose it, drop that row this week
    and name it.
- **Acceptance.**
  - Unit tests on `CityWallMap`, the harness in `tests/unit/test_city_heat.gd`: exact levels for each crime sequence,
    the drain per level, and the act cap.
  - With the flag off, every existing heat test passes unchanged and the city replay hashes are identical.
- **Depends on.** Nothing; area 04 is informed. **Risk.** The cop-kill source. Rollback: the flag off.

### CL-16 The search zone and an escape probe (P2, lane heat, 7 h)
- **Why.** Escape today is line of sight only (`heat_meter.gd:47-55`): standing still behind the first wall works as
  well as fleeing.
- **Change.**
  - New `project/features/police/heat_zone.gd`, `HeatZone`:
    - its centre is `CityHeat.last_seen`, re-centred on every sighting;
    - its radius per level is `ladder.search_r_m`: [_, 40, 70, 110] m;
    - out of sight, heat drains only outside the zone. Inside, it drains at `ladder.inside_k` (0.25) times the rate.
  - `CityHeat.zone()` is a read API for area 04 (police search) and area 06 (a HUD cue).
  - The flag is `--heat-zone=on|off`.
  - Probe: new `dev/sim/heat_escape.gd` and `.tscn`, headless, declaring `KNOWN_FLAGS` and `RUN_TICKS`. It builds the
    sandbox city the way `dev/sim/heat_clip.gd` does, without the view.
    - It forces a witnessed kill at point A.
    - Then it scripts Rivet three ways: hide 20 m away behind a building, inside the zone; walk away at 4 m/s; drive
      away at 15 m/s on the road graph.
    - It runs at heat 1, 2 and 3, seeds 1-5.
    - It writes `gtai.heat-escape/1`: seconds to heat 0, re-sightings and cops engaged.
- **Acceptance.** A before and after table, with these bars, zone on:
  - hiding inside the zone cools at least twice as slowly as driving out, at heat 2 and 3;
  - driving out from heat 3 reaches heat 0 in 60 s or less (today a flat 75 s);
  - re-sightings while fleeing do not fall below before, so cops are not weaker;
  - with both flags off, the sandbox replay is identical.

  A windowed 32 px/m take shows a heat-3 car escape before and after, and the report says how it feels.
- **Depends on.** CL-15. **Risk.** A fresh worktree needs the native DLLs (section 8). Rollback: the flags.

### CL-17 The week's pacing verdict (P1, lane pace, 5 h plus about 3 h machine time)
- **Why.** The owner gets one comparable before and after, judged against the same targets.
- **Change.** No code. On the integrated tree:
  1. All new flags off, which is today: 20 seeds; novice, average and expert; both modes.
  2. Intel, counter and purse on, with scout picks: the same seeds, profiles and modes.
  3. Arm 2 plus `--meta=on --meta-fixture=mid`: 10 seeds; average and expert.
  4. As arm 3 with the max fixture.
  5. A null-salt twin of arm 2: average only, for the noise floor.

  That is about 440 runs: about 3 h at one job, or half that with `--jobs=2` if the director allocates two slots.
- **Acceptance.**
  - `pacing.md` for every arm, against arm 1 as the baseline.
  - A three-column table for the owner page: today, this week, target.
  - Three takes: the pick screen with intel before wave 5; a re-roll that finds the counter; summary, then workshop,
    then the next run.
  - A flip recommendation per flag, with the bar each one met or missed.
- **Depends on.** Everything merged by the morning of day 7.

## 4. Schedule

There are four lanes, each in its own worktree. At most three of this area's lanes run on any day, and the plan
expects the director to give the shared machine to other areas too.

| Day | Lane pace (A) | Lane rest (B) | Lane ledger (C) | Lane heat (D) | Lands by evening |
|---|---|---|---|---|---|
| 1, Wed 12-02 | CL-01, CL-03, CL-02 (targets v2 file) | (not started) | (not started) | (not started) | flag arms in the batch, with node tests and a 2-seed smoke; the take-parity table. The director publishes owner calls 1-7 |
| 2, Thu 12-03 | CL-02 (judge), CL-04 (`BossIntel`, scout) | (not started) | CL-11 part 1: `ProgressStore`, cold paths, fixture | (not started) | the judge reproduces the n33 figures; scout picks pinned; the store passes SAV-09 |
| 3, Fri 12-04 | CL-04 (start loadout), CL-05 (about 160 runs) | CL-08, CL-06 | CL-11 part 2 (ledger, `--meta`), CL-12 started | (not started) | MEASURE lines for the wave-5 diagnosis; the intel take; empty-ledger parity |
| 4, Sat 12-05 | (done) | CL-07 (with its batch, about 120 runs), CL-09 | CL-12 | CL-15 | the counter flip verdict; scrap in results; summary and Retry |
| 5, Sun 12-06 | (done) | CL-10 | CL-13 | CL-16 (zone and probe) | spending in the pick view; workshop and loadout; the escape probe before and after |
| 6, Mon 12-07 | (no Godot: write CL-17's arm list) | CL-10 flip batch (about 160 runs), takes | CL-14, meta fixtures, takes | CL-16 measurement, take | flips decided per bar; the fixtures; the heat take |
| 7, Tue 12-08 | CL-17 on the integrated tree (about 440 runs) | fixes from integration | fixes from integration | fixes from integration | the pacing verdict table and the owner-page material |

Merge order on a shared evening is pace, rest, ledger, heat. The director cuts each lane's next day from `main` after
that evening's merge. If a call is unanswered by day 3, lane ledger implements the recommended option behind its
default-off flag.

**Write sets.** Each set is exclusive for the days its lane runs. Shared append-only files are listed at the end of
this section.

- **Lane pace (A), days 1-3 and 7.**
  - Tools: `tools/gauntlet/{batch,commands,contract,compare,compare_metrics,death_score}.mjs`, `targets.json`, and the
    new `pacing.mjs` with its `*.test.mjs`. Also `tools/gauntlet/fixtures/pacing/`, `play_takes.mjs` and
    `pressure_films.mjs`.
  - Game code: `project/features/gauntlet/boss_intel.gd` (new), `run_loadout.gd` (new), `bot/bot_pick.gd` and
    `bot/gauntlet_bot.gd`. In `gauntlet_waves.gd`, only the read-only `composer()` getter, on day 2.
  - Data: `project/data/tables/test_player.json` with its schema (`pick_values.scout`), and
    `project/data/schemas/gauntlet_run.schema.json` (`loadout` only).
  - Entries: `project/dev/gauntlet/gauntlet.gd` and `project/dev/survival/survival.gd`, for the `--pick` check and
    flag appends only.
  - Tests, `docs/gauntlet-loop.md` (Pacing model section) and `evidence/wk1201/pace/**`.
- **Lane rest (B), days 3-6.**
  - Gauntlet: `project/features/gauntlet/{gauntlet_draw,gauntlet_waves,gauntlet_pilot}.gd` and
    `bot/bot_spend.gd` (new). Also `bot/gauntlet_bot.gd`, for the spend wiring after lane pace's day-2 edit.
  - Survival: `project/features/survival/{survival_waves,survival_yard}.gd`.
  - Economy: `project/features/economy/run_purse.gd` (new).
  - Tables, each with its schema: `run_economy.json` (new), `gauntlet.json` (`boss_counter`), `survival.json`
    (`composer_overrides`) and `test_player.json` (`spend`).
  - `gauntlet_run.schema.json`: the mode, ticks, contacts, purse and scrap fields, and the pick `rerolls`/`paid`
    fields.
  - Dev views: `project/dev/gauntlet/{gauntlet_pick_view,gauntlet_pick_card,gauntlet_hud}.gd` and
    `gauntlet_offers_layout.tscn`. In `dev/survival/survival.gd`, the `YardHud` inner class and flag appends only.
  - Also `tools/gauntlet/contract.mjs` (pick fields, day 5), `data/tables/input_actions.json` (two rows, with area
    06's OK), tests and `evidence/wk1201/rest/**`.
- **Lane ledger (C), days 2-6.**
  - Save: `project/core/save/progress_store.gd` and `progress_migrations.gd` (both new), and `save.gd` (`progress()`,
    `reset`, `use_root`).
  - New feature folder `project/features/progression/**`: README, `progress_ledger.gd`, `unlock_ladder.gd`,
    `run_meta.gd`, `run_summary.gd`, `unlocks.gd`.
  - Also new: `project/features/gauntlet/run_end_hook.gd` and `project/data/tables/progression.json` with its schema.
  - Events: `project/data/schemas/events.json` and `project/core/events/events.gd`.
  - Dev views (new): `project/dev/gauntlet/{run_summary,workshop_panel}.gd` and `.tscn`.
  - Entries: in `dev/gauntlet/gauntlet.gd` and `dev/survival/survival.gd`, the `_process`/`_physics_process` death
    path and flag appends only.
  - `project/boot/quest1_game.gd` (one line in `_end()`).
  - `project/tests/saves/progress_v1.sav`, `tools/gauntlet/fixtures/progress/{fresh,mid,max}.json`, tests and
    `evidence/wk1201/ledger/**`.
- **Lane heat (D), days 4-6.**
  - Police: `project/features/police/{heat_ladder,heat_zone}.gd` (new), `heat_meter.gd`, `city_heat.gd` and
    `city_heat_tune.gd`.
  - Data: `project/data/tables/heat.json`, top-level `ladder` and the city ladder keys only, with
    `heat.schema.json`.
  - The probe: `project/dev/sim/heat_escape.gd` and `.tscn` (new).
  - Tests and `evidence/wk1201/heat/**`.

**Shared append-only files.**
- Merge rules:
  - KNOWN_FLAGS lists: one flag per line, at the end of the list, never inside another lane's lines.
  - `data/loc/en.po`: new keys appended.
  - `docs/decisions.md`: append only.
  - `tools/debt/baseline.json`: only through the debt tool.
- Files that several lanes in this area edit:
  - `dev/gauntlet/gauntlet.gd` and `dev/survival/survival.gd`: A, then B, then C, each in its own region.
  - `gauntlet_run.schema.json`, `test_player.json`, `bot/gauntlet_bot.gd`, `gauntlet_waves.gd` (A adds the getter on
    day 2) and `tools/gauntlet/contract.mjs`: A, then B.

**Godot budget.**

| Day | Runs |
|---|---|
| 1 | about 10 |
| 2 | about 10 |
| 3 | about 170 |
| 4 | about 130 |
| 5 | about 20 |
| 6 | about 200 |
| 7 | about 440 |

Every batch uses `--pause` so a builder can take the one Godot slot between runs.

## 5. Cross-area interfaces

| Area | We need from them | We give them |
|---|---|---|
| 01 narrative-quests | the unlock id vocabulary (`weapon:`, `safehouse:`, `system:`, `giver:`, as in `quest.json`); a yes before quest 1's hot walk adopts the heat ladder; later, repeatable payphone side jobs as the city's cash source; currency names | `Unlocks.has(id)` and `ProgressLedger.grant_campaign` (CL-14); `HeatLadder` crime reporting that a quest stage can call; the run currencies as Loc keys |
| 03 combat-balance | enemy, weapon and boss numbers only. That covers the stomp and the escorts if CL-05 says the encounter is over the rail, and the light-gun softening (n36-soften) as CL-05's base tree. Keep `enemies.json` fixed on the CL-05 base commit while its arms run, or name the commit | `targets.json` v2, `pacing.mjs`, `--entry-flags` arms, the scout picker, CL-05's killer and boss-gate tables, and the damage rail they tune against |
| 04 ai | police search behaviour that uses the zone (go to it and sweep it); the victim kind for a cop kill, if the sim exposes it | `CityHeat.zone()` (centre, radius, level) and the level semantics. Levels stay 0-3, and the per-level dispatch stays in `heat.json` `city.cars`, `roadblock_cars` and `foot_cops` |
| 05 graphics-art | icons for re-roll, second card, salvage and the workshop rows, or reuse of existing HUD art; the boss thumb comes from the war machine's existing card | the list of new UI elements and their sizes |
| 06 frontend-ux | test-menu buttons for Workshop and for the run summary's return; pad glyphs and the two input actions; a style pass on the summary, workshop and intel banner; later, a HUD cue for heat cooling | the `RunSummary`, `ProgressLedger` and `UnlockLadder` models; the pick-screen additions; the scrap readout; `CityHeat.zone()` |
| 07 vehicles-city | later: hide spots and garages in the city as cool-off places; cooling by swapping vehicles unseen | none; we read `vehicle_hijacked` and `pedestrian_struck` without changing them |
| 08 performance | nothing | the progress store writes off the main thread (`SaveWorker`); the pick-screen additions are UI only; the batch time budget in section 4 |
| 09 code-health | the flag-retirement policy; the move of the arcade entries out of `dev/` if the owner promotes them (call 7) | a retire trigger in every new flag's DECISION line; CL-01 retires the evidence-local `waves.mjs` scripts |
| 10 audio-feel | cues for scrap banked at a clear, re-roll, second card, unlock bought, run end and heat cooling | `run_ended(mode, wave, cause)` on the bus. Scrap changes are not events (ARC-07): read `RunPurse` |

**Files this area shares with others.**

| File | Other areas | Rule |
|---|---|---|
| `data/tables/gauntlet.json` | 03 | Area 02 owns the composer keys (`budget`, `cost`, `tier_map`, `tier_unlock_wave`, `boss_every`, `max_alive`), the timeouts, `rivet` repair and `boss_counter`. Area 03 owns `enemy_damage_k`. Changes go through `tools/gauntlet/knobs.json` or a DECISION line |
| `data/tables/heat.json` | 04 | Area 02 owns `max_level`, `drain_s_per_level`, `sight_m`, `ladder`, and `city.drain_s_per_level`, `cars`, `roadblock_cars` and `foot_cops`. Area 04 owns `city.search_s`, `arrive_m`, `walk_mps`, `crew`, `car_stop_m`, `bail_s`, `squad`, `squad_looks` and `patrol_cops`. Area 02 does not edit `city_dispatch.gd`, `city_patrol.gd` or `city_roadblock.gd` |
| `tools/gauntlet/*`, `test_player.json` | 03 | This area edits them this week and area 03 runs them. If area 03 tunes the bot's skill rows, those rows are area 03's |
| `dev/gauntlet/gauntlet_hud.gd`, `gauntlet_pick_view.gd`, `gauntlet_pick_card.gd`, `gauntlet_offers_layout.tscn` | 06 (and n36-hudfx's overlay mount) | Area 02 changes content this week; area 06 restyles afterwards |
| `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd` | 06 (n36 handoff), 09, 03 | KNOWN_FLAGS are append-only; each lane edits only its own region |
| `boot/quest1_game.gd` | 01, 06 | Area 02 adds one call in `_end()` |
| `core/save/save.gd` | 09 | Area 02 adds the `progress()` accessor |
| `data/schemas/events.json`, `core/events/events.gd` | 01, 10 | Append one signal; the cap is 40 and 19 would be used |
| `data/loc/en.po`, `boot/launch_args.gd` | all | Append only |
| `data/tables/input_actions.json` | 06 | Two rows, added with area 06's OK |

## 6. Calls for the owner

Each call shows how the game plays, with stills the director can put on the verdict page.

1. **Where the run economy lives.** Stills: the scrap line on the HUD; the pick screen with the two spend buttons.
   - a) **Two currencies.** Scrap in a run is spent at rests and gone when the run ends. Salvage between runs is earned
     per wave and boss cleared, and spent in the workshop. Each loop has its own decisions and no hoarding dilemma.
     **Recommended.**
   - b) One currency: the run's leftover scrap banks as meta. More tension, but harder to balance, and it rewards
     quitting early.
   - c) No in-run currency: salvage and free tokens only. The smallest build, but it loses the skill reward and the
     in-run sink. Lane rest would then skip CL-09 and CL-10.
   - d) Campaign cash ($) in the waves modes too. One number everywhere, but the arcade would fund later campaign
     purchases.
2. **What a death costs in the waves modes.**
   - a) **The wave in progress.** Its kills pay nothing; everything banked at clears is kept, and salvage counts
     cleared waves. **Recommended.**
   - b) Half of the run's earnings.
   - c) Nothing beyond the run ending.
3. **How much power the between-run unlocks may add.** Stills: the workshop panel and a run starting with a chosen
   weapon.
   - a) **Choice and information first, plus at most +15 % hull.** The rows are re-roll tokens, a loadout slot,
     next-wave intel, a starting ghost and hull. Measured cap: a full profile dies at most 5 waves later than a fresh
     one. **Recommended.**
   - b) Choice and information only, with no stat rows.
   - c) A full stat ladder (damage, HP, repair). It pulls hardest, but it erases the curve area 03 tunes.
4. **The wave-5 war machine wall.** For the average bot, 8 of 17 entrants clear it on the street and 6 of 15 in the
   yard, and the median death wave is 5 against a target of 12. Stills: CL-05's three stills; the pick screen before
   wave 5 (`C:\Users\kazda\kiro\gtai-masters\n35\survival\survival-pick-32.png` is today's).
   - a) **Fix the loop first.** Show boss intel and guarantee a counter card before boss waves, flipped only on the
     measured bar. Area 03 retunes the boss only if that misses. **Recommended.** It keeps the fight hard and makes
     the counter a decision.
   - b) Space the bosses further apart: the first war machine at wave 7 (`boss_every` 5 to 7). Arm D shows what that
     buys.
   - c) Keep the wall and lower the average target from 12 to about 7.
   - d) Area 03 softens the stomp now.
5. **Pacing targets.** Confirm section 2.4: average death wave 12, 85 % of runs clearing the first boss, a boss wave
   costing at most 60 HP, a run of 8-10 minutes for a person, and survival's own 25 s wave. Also choose who "the
   average player" is once intel ships.
   - a) **Confirm the table.** Judge on the scout picker, which reads the intel, and report greedy beside it.
     **Recommended.**
   - b) Confirm the table; judge on greedy only.
   - c) Longer runs: an average of 15-20 minutes, dying around wave 18-20.
6. **How a city chase ends.** Still: CL-16's heat-3 car escape, before and after.
   - a) **Crime points, graded decay and a search zone.** Leave the zone unseen to cool; hiding next to the scene keeps
     you hot. City sandbox only; quest 1's hot walk stays as it is until area 01 adopts it. **Recommended.**
   - b) The same, and switch quest 1's hot walk now. This re-pins quest 1's scenario hashes.
   - c) Keep line-of-sight cooling and spend the lane elsewhere.
7. **Do survival and the waves path become player modes?**
   - a) **They stay test modes this week, under `dev/`.** The progression code lives in `features/` and `core/`, so
     promoting them later is a scene move. **Recommended.**
   - b) Promote both into the slice export now. That needs area 06's menus, area 09's move out of `dev/`, and
     achievements.

**Director decisions (not the owner's).**
- The DEVIATION SAV-06 line for the progress pair. Suggested text:

  `DEVIATION SAV-06: profile/progress/{auto_a,auto_b}/state.sav + progress/meta.json hold between-run progress
  (gtai.progress/1) in their own rotating pair, because the autosave slots hold build-bound replay checkpoints that
  another build refuses (features/save/checkpoint_slot.gd:27); same container, protocol and cloud patterns.
  Re-check: when SAV-06 is revised or a third profile file family is proposed.`
- Flipping `--boss-intel` (view only) after its take.
- The `--run-summary` default after the windowed check.
- Whether the batch should also run the card hold (CL-03's finding).
- A retire trigger for every new flag.

## 7. Out of scope, or later

- **Campaign economy.**
  - A cash sink in the Toner Room (weapon and upgrade shop).
  - City side jobs as a cash source (area 01).
  - A bounty multiplier while hot.
  - A bust or fine on death in the city.
  - Heat levels 4-5.
  - Cool-off places: a respray garage, a hide spot, or a vehicle swap (area 07).
- **More arcade content.**
  - A rest rack selling weapons for scrap, relics or items.
  - A four-card boss hand. It needs `contract.mjs` to accept 4 offers.
  - Daily seeds, leaderboards, difficulty modifiers.
- **Achievements for the waves modes and Steam stats.** These wait until call 7 promotes the modes. Until then, the
  emit sites would sit in modes a release build does not ship.
- **Promoting the arcade to the slice export** (call 7 b).
- **Retuning survival's own composer budget.** CL-08 builds the overrides and CL-17 recommends values. Applying them
  is a later item once the damage rail is agreed.
- **The tuner's knob catalogue for the new tables** (`run_economy.json`, `progression.json`, survival overrides).
- **The pit's older curve table**, `enemy_waves.json`, used by `features/combat/ai/pit_waves.gd`. The gauntlet does
  not read it.
- **Any change to enemy, weapon or boss numbers** (area 03), police behaviour (area 04), or quest 1's heat (area 01).

## 8. Builder briefs

The director pastes 8.0 before each lane block, as with the n36 `common.md`. Replace `<slot>`, `<branch>` and
`<date>`.

### 8.0 Common preamble

```text
# RTAI week 2026-12-02, area 02 core-loop-economy: COMMON (read first, then your lane block)

You are a builder for RTAI: Uprising (Godot 4.7.2, internal id gtai). You get ONE lane. Work only in worktree slot
<slot> on branch <branch>, cut from main after the n36 merge. Never touch C:\Users\kazda\kiro\gtai (the main
checkout) or another slot.

Read first:
- AGENTS.md: commands, the ten top rules.
- docs/week/2026-12-01/02-core-loop-economy/PLAN.md: section 2 for the evidence, section 3 for your items, section 5
  for files other areas touch.
- docs/gauntlet-loop.md.
- The last 40 lines of docs/decisions.md.
- docs/day/2026-12-01/n35-survival/REPORT.md and n35-types2/REPORT.md.
- The n36 reports your lane builds on (soften, testmenu, hudfx).
- The tests that name your classes: node tools/tests/test_map.mjs <paths>.

Owner's standing direction: gameplay first. A change counts only if a person holding the mouse would feel it.
Before reporting, play res://boot/quest1.tscn and either the gauntlet (res://dev/gauntlet/gauntlet.tscn --
--pick-view) or survival (res://dev/survival/survival.tscn -- --pick-view), and say how it FEELS. Colour, line weight
and small FX values are the director's. "Calls for the owner" are only about how the game plays, scope, balance
numbers or design, each with 2-4 options and your recommendation.

Method, for every item:
1. Measure the base first: a number, over several seeds when seeded. That number is the bar you move.
2. Build the smallest change that moves it, behind a flag whose =off is the before.
   - Append the flag at the END of project/boot/launch_args.gd KNOWN_FLAGS, one per line, when LaunchArgs reads it.
     Append it to the entry's KNOWN_FLAGS too (dev/gauntlet/gauntlet.gd, dev/survival/survival.gd), and add on|off
     flags to the gauntlet's ON_OFF.
   - Then run: node tools/debt/debt.mjs --update --accept-regression="<flag> for wk02 <lane>".
3. Flip the default ON only when the item's bar passes, in a DECISION line with before -> after numbers and evidence
   paths.
4. Test every behaviour with exact numbers. Run node tools/tests/run_unit.mjs --changed and node tools/lint/lint.mjs.
   Run node tools/tests/run_scenarios.mjs when sim, combat, quest or a digest may move. A moved digest is re-pinned
   once per item, with a DECISION line.
5. Mutation-test each new logic file after committing:
   node tools/mutate/mutate.mjs --file=<project-relative .gd> --max=20 --tests=<basenames>
   The bar is >= 16/20 killed; name the survivors.
6. Takes:
   - 32 px/m, 1920x1080, --fixed-fps 60, --position 0,1440, 15-40 s.
   - Before | after at the same seed and ticks, plus one 64 px/m still.
   - Bot takes pass --pick-hold=0 so the filmed run is the batch run (plan item CL-03).
   - Save to C:\Users\kazda\kiro\gtai-masters\wk1201\<lane>\ with frames.json, best first.
   - Encode with FFmpeg libx264 (fast, CRF 18, yuv420p) and delete the raw .avi right after encoding. Never delete a
     take before its replacement exists.

Machine: up to ten builders share it (16 threads, 63 GB).
- At most ONE Godot process of yours at a time; two only for a before|after pair. Prefer headless. Run one
  mutate.mjs at a time.
- If a run waits more than 20 minutes in the machine queue, stop it, say so, and do what you can without it.
- Godot: C:\Users\kazda\kiro\gtai-spike\tools\godot\Godot_v4.7.2-stable_win64_console.exe (tools/lib/godot.mjs
  finds it).
- A fresh worktree lacks the native DLLs and godot-cpp. Copy godot-cpp from an existing worktree, run
  "cd native && scons platform=windows arch=x86_64 target=template_debug" (then target=template_release), then
  --import once. Never copy old DLLs.
- Batches: node tools/gauntlet/batch.mjs ... --entry-flags="..." --pause=<abs file> once plan item CL-01 has
  landed.
- Leave no Godot or node process running when you finish.

Git:
- Stage per path. Never git add -A, git add . or git add -u. No stash, no reset --hard, never --no-verify, never push.
- Commit each item as it lands, with its .uid and .import files.
- Trailer: Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
- Append-only shared files: docs/decisions.md, the KNOWN_FLAGS lists, data/loc/en.po, and tools/debt/baseline.json
  (only through the debt tool).

Evidence: evidence/wk1201/<lane>/. Commit batch.json, runs/ and pacing.{md,json}; never logs/ or raw video.

Scope: anything outside your write set becomes a "NEED director" line (file:line + the change). No new story,
characters, quests, bosses or enemy kinds. No enemies.json, weapons.json or boss numbers (area 03). No police
behaviour code (area 04).

Report: make it your final message. The harness blocks report-file writes; the director saves it as
docs/day/<date>/wk02-<lane>/REPORT.md. Include:
- per item: what landed; before -> after numbers with evidence paths; take paths and how it FEELS;
- tests, lint and mutation scores; digests moved;
- the DECISION and MEASURE lines you wrote;
- flags: default, the bar, the retire trigger;
- what did NOT work;
- NEED director lines;
- Calls for the owner;
- next steps; minutes spent.
```

### 8.1 Lane pace (A): days 1-3, then day 7

```text
# Lane PACE: one pacing judge, a test player that reads the next boss, and the wave-5 diagnosis

Goal: give area 02 and area 03 one instrument (flag arms, pacing targets v2, a PASS/MISS judge, filmed runs that
equal batch runs). Then answer with paired seeds why the average bot dies at wave 5 (median 5 vs the target 12,
plan section 2.3).

Read: tools/gauntlet/{batch,commands,contract,compare,compare_metrics,death_score,tune_floor}.mjs,
tools/gauntlet/targets.json, evidence/n35/types2/waves.mjs (the ad-hoc script this replaces),
project/features/gauntlet/{gauntlet_waves,gauntlet_draw,gauntlet_composer,gauntlet_bonus_apply}.gd,
project/features/gauntlet/bot/{bot_pick,gauntlet_bot}.gd, project/features/combat/damage/{type_hint,damage_resist}.gd,
project/data/tables/{test_player,gauntlet,gauntlet_bonuses,enemies}.json, dev/gauntlet/gauntlet.gd, dev/survival/survival.gd,
dev/fight_n33/last_kill_hold.gd.

Day 1: CL-01, CL-03, start CL-02.
- CL-01: --entry-flags in commands.mjs (parseArgs, entryArgs before --result, dry run), recorded as entry_flags in
  batch.json and in compare labels; --pause=<file>. Node tests. Live smoke: 2 seeds, average, gauntlet,
  --entry-flags="--damage-types=off" vs none; show the flag in the engine log.
- CL-03: 3 seeds, average, gauntlet. Compare result SHA-256: headless vs windowed --pick-view (default hold) vs
  windowed --pick-view --pick-hold=0 (--position 0,1440). If hold 0 equals headless, make bot takes default to
  --pick-hold=0 in tools/gauntlet/play_takes.mjs, pressure_films.mjs and the docs/gauntlet-loop.md film command, and
  log "pick-hold: <n> (batch parity: yes|no)" in both entries. If not, name the first different tick and why.
  Integration test: GauntletWaves with manual picks + a later choose() vs instant picks, 2 waves, identical
  run.to_result(). Report how many of the 3 seeds change fate under the default hold.
- CL-02, part 1: targets.json -> gtai.gauntlet-targets/2 with the plan's section 2.4 numbers (keep the v1 keys at
  the top; readTargets accepts v1 and v2).

Day 2: CL-02 judge, CL-04 (BossIntel + scout).
- CL-02: tools/gauntlet/pacing.mjs --batch [--baseline] [--null] [--mode] [--out] -> pacing.md + pacing.json
  (gtai.pacing/1), with every row in plan CL-02. Bar: on the committed n33 base runs
  (batch.mjs --from=evidence/n33/foes/item1/base/runs) it prints 20 runs, 11 clearing wave 5 (S5 0.55), wave-5
  deaths 8 stomp + 1 rocket, and 3 alive at the cap. Unit tests on synthetic fixtures for every verdict. Add a
  "Pacing model" section to docs/gauntlet-loop.md.
- CL-04: project/features/gauntlet/boss_intel.gd (next_boss from the composer's per-wave preview, for the wave the
  player fights next = run.wave + 1; rate(kind, weapon, face) by TypeHint's rule read from the tables;
  counters()). BossIntel reads the SESSION's composer through a new read-only GauntletWaves.composer() getter (one
  line, yours on day 2 only). Never build a composer from the bot's private RNG registry: it would preview a
  different roster. --pick=scout in BotPick: counter_bonus 7, armour_bonus 2, lookahead 1, face front, in
  test_player.json pick_values.scout + schema; dev/gauntlet/gauntlet.gd accepts scout; commands.mjs too.
  Exact-pick tests from the plan. Greedy and random byte-identical on seeds 1-3.

Day 3: CL-04 start loadout, then CL-05.
- --start-loadout=<id[,id]> (project/features/gauntlet/run_loadout.gd, RunLoadout.apply through
  GauntletBonusApply.apply before wave 1; result field "loadout" + schema). Test: chainsaw in the carry at tick 0.
- CL-05: write the decision rule (plan CL-05) into your report BEFORE running. Arms: A greedy (reuse n36-soften's
  after-batch if its manifest SHA equals your base, else run it), B scout, C greedy + --start-loadout=chainsaw,
  D greedy with bosses spaced further apart (tools/gauntlet/ablate.mjs
  --set=project/data/tables/gauntlet.json#/boss_every=7, or a throwaway commit you revert; tier_unlock_wave does NOT
  move the war machine, because the boss slot ignores unlocks, gauntlet_composer.gd:58-70), optional E greedy with the
  machine alone at wave 5 (--set=...#/cost/war_machine=260). Average bot, wheel, --waves=10, seeds 1-20, entries
  gauntlet and survival: 8 batches (A-D), about 160 runs, one job, --pause.
  Judge each arm with pacing.mjs --baseline=A. Evidence: evidence/wk1201/pace/wall/<arm>-<mode>/. One MEASURE line
  per mode (per arm: median death wave, S5, wave-5 mean HP lost, wave-5 killers, late clears). Three stills for the
  owner page: a scout pick before wave 5, a chainsaw kill on the machine, a greedy death to the stomp.

Day 7 (a new session on the integrated tree): CL-17. Five arms (plan CL-17), fixtures from
tools/gauntlet/fixtures/progress/{mid,max}.json, pacing.md per arm against arm 1, the today / this week / target table,
three takes, and a flip recommendation per flag with the bar it met or missed.

Write set: tools/gauntlet/{batch,commands,contract,compare,compare_metrics,death_score}.mjs, targets.json, pacing.mjs
(new), their *.test.mjs, tools/gauntlet/fixtures/pacing/, play_takes.mjs, pressure_films.mjs;
project/features/gauntlet/boss_intel.gd (new), run_loadout.gd (new), bot/bot_pick.gd, bot/gauntlet_bot.gd,
gauntlet_waves.gd (the composer() getter only, day 2);
project/data/tables/test_player.json + schema (pick_values.scout); project/data/schemas/gauntlet_run.schema.json
(loadout only); dev/gauntlet/gauntlet.gd + dev/survival/survival.gd (the --pick check and flag appends only);
tests; docs/gauntlet-loop.md; evidence/wk1201/pace/**.

Not yours: gauntlet_draw.gd, gauntlet_waves.gd beyond the getter, the pick view and HUD (lane rest); core/save and features/progression
(lane ledger); enemies.json, weapons.json and every enemy or weapon number (area 03).

Gates:
- node --test "tools/gauntlet/*.test.mjs"
- node tools/tests/run_unit.mjs --changed
- node tools/lint/lint.mjs
- mutate boss_intel.gd and run_loadout.gd, plus bot_pick.gd's scout lines (--lines=<n,a-b>)
- scenarios once before your last commit of day 3

decisions.md lines: DECISION batch entry flags; DECISION pacing targets v2 (the proposal, "owner call 5 pending" if
not yet answered); MEASURE take parity; DECISION scout picker; MEASURE wave-5 diagnosis (one per mode); on day 7,
MEASURE week pacing and the flip DECISIONs the director asks you to write.
```

### 8.2 Lane rest (B): days 3-6

```text
# Lane REST: the pick screen tells you what is coming, offers the answer, and lets you spend for it

Goal: turn the wave-5 wall into a decision a person can see and make. Boss intel on the pick screen, a guaranteed
counter card before a boss, scrap earned in the run, and two spends at the rest (re-roll, second card). Everything
is behind flags and measured with the paired batch and the judge from lane pace (plan CL-01, CL-02).

Read: plan sections 2.3, 2.4 and items CL-06 to CL-10, CL-08; project/features/gauntlet/{gauntlet_draw,gauntlet_waves,
gauntlet_live_wave,gauntlet_bonus_apply,gauntlet_composer,gauntlet_pilot,boss_intel}.gd (boss_intel lands from lane
pace on day 2: rebase first); project/features/survival/*.gd; dev/gauntlet/{gauntlet_pick_view,gauntlet_pick_card,
gauntlet_hud}.gd; dev/survival/survival.gd; project/data/tables/{gauntlet,gauntlet_bonuses,survival,test_player,
input_actions}.json; project/data/schemas/gauntlet_run.schema.json; features/hud/type_hint_pip.gd; tools/gauntlet/contract.mjs.

Day 3:
- CL-08: GauntletWaves.encounter (SurvivalWaves &"survival") into announce_wave. Run schema: optional mode, ticks,
  rear_contacts, directional_contacts. survival.json composer_overrides (budget, boss_every, tier_unlock_wave)
  merged in SurvivalYard.create; absent = today. Strict schema test on a 2-wave survival result; survival results
  byte-identical without overrides (2 seeds).
- CL-06: --boss-intel=on|off (view only). A banner under the pick caption before boss waves ("Next: <boss>", its
  card thumb or name, "Weak to: <types>" front and rear), and a TypeHintPip on each weapon card vs the boss front.
  Loc keys appended. Bars: headless results identical with the flag on/off (2 seeds); a test that the banner shows
  exactly before waves 5/10/15 and each pip == BossIntel.rate; takes of the pick screen before wave 5 in both modes
  (before | after, 32 px/m) plus a 64 px/m still and a 1280x800 still.

Day 4:
- CL-07: --boss-counter=on|off + gauntlet.json "boss_counter" {enabled, face, ignore_min_wave, lookahead} + schema.
  The draw reserves one slot for an eligible counter when the next wave is a boss wave and nothing held is EFFECTIVE
  against it. Same gauntlet_offers stream; offer() stays backward compatible. Off byte-identical (3 seeds, both
  modes). Flip bar: scout picks, 20 paired seeds, both modes, counter on vs off: wave-5 clear share >= 0.75 of
  entrants; median death wave >= 7; waves 1-4 mean HP lost within +-2; greedy's median death wave not lower. Flip
  the default only on a pass.
- CL-09, start: project/features/economy/run_purse.gd (RunPurse: add/spend, no Events per change) +
  project/data/tables/run_economy.json + schema with the plan's starting values. Credit on a clear from
  GauntletLiveWave.members at finish; an unfinished wave pays nothing.

Day 5:
- CL-09, finish: result "scrap" per wave and top-level "purse" {earned, spent, left} + schema; the HUD scrap line in
  GauntletHud and YardHud. Wave 1's 13 patrol cops pay exactly 19. Off byte-identical; on equals off with the new
  fields stripped.
- CL-10: GauntletWaves.reroll() / buy_extra(); two priced buttons on the pick view; two input actions in
  input_actions.json (pad + keys; ask area 06 via NEED director if they object); GauntletPilot.spend() and
  features/gauntlet/bot/bot_spend.gd (greedy buys a second card above spend.extra_min_value; scout re-rolls before a
  boss when it has no counter); pick entries gain rerolls/paid in the schema and in tools/gauntlet/contract.mjs.
  Everything under --purse=on.

Day 6: the CL-10 flip batch: 20 paired seeds, average + expert, scout, intel and counter on, both modes, purse
off vs on (about 160 runs). Bar: average median death wave +1 or S10 +10 points; the expert-minus-average gap grows;
waves 1-4 unchanged. A human take of a re-roll before wave 5 that finds the chainsaw. Play both modes yourself with
everything on and write how the rest feels: too many choices? Too rich? Too poor?

Write set: project/features/gauntlet/{gauntlet_draw,gauntlet_waves,gauntlet_pilot}.gd, bot/bot_spend.gd (new),
bot/gauntlet_bot.gd (spend wiring only); project/features/survival/{survival_waves,survival_yard}.gd;
project/features/economy/run_purse.gd (new); project/data/tables/{run_economy (new), gauntlet, survival,
test_player}.json + their schemas; project/data/schemas/gauntlet_run.schema.json; dev/gauntlet/{gauntlet_pick_view,
gauntlet_pick_card,gauntlet_hud}.gd, gauntlet_offers_layout.tscn; dev/survival/survival.gd (the YardHud inner class
and flag appends only); dev/gauntlet/gauntlet.gd (flag appends only); data/loc/en.po (append);
data/tables/input_actions.json (two rows); tools/gauntlet/contract.mjs (pick fields); tests; evidence/wk1201/rest/**.

Not yours: boss_intel.gd, bot_pick.gd, tools/gauntlet batch/judge code (lane pace); the death path in the entries,
core/save, features/progression (lane ledger); enemies.json and weapon numbers (area 03); HUD overlays from n36-hudfx.

Gates:
- node tools/tests/run_unit.mjs --changed
- node tools/lint/lint.mjs
- node tools/tests/run_scenarios.mjs before the day-4 and day-6 merges
- mutate gauntlet_draw.gd (the counter lines), run_purse.gd, and gauntlet_waves.gd (the reroll and extra lines)
- the judge (pacing.mjs) on every batch

decisions.md lines: DECISION survival encounter, schema and overrides; DECISION boss intel (and the flip after the
take); MEASURE + DECISION boss counter (flip or not); DECISION run economy table; MEASURE + DECISION purse and spend
(flip or not). Each flag's line names its retire trigger.
```

### 8.3 Lane ledger (C): days 2-6

```text
# Lane LEDGER: a death ends the run, not the game; progress that survives runs and builds

Goal: the between-run loop. A progress store in its own rotating GTSV pair (the autosave slots hold build-bound
replay checkpoints, features/save/checkpoint_slot.gd:27-31), a ledger with salvage, a run summary with Retry /
Workshop / Menu instead of quitting, a bounded unlock ladder, the run_ended event, and quest 1's unlocks persisted.

Read: plan items CL-11 to CL-14 and owner calls 1-3 (if unanswered on day 3, implement the recommended options
behind --meta=off); core/save/{save,save_slots,save_worker,save_loader,save_meta,save_migrations,gtsv_container,
slot_file}.gd and core/save/README.md; features/save/README.md; tests/unit/test_save_slots.gd and tests/support/
(SaveKit, TestTmp); STANDARDS.md section 10 (SAV); dev/gauntlet/gauntlet.gd and dev/survival/survival.gd (death path);
n36-testmenu's handoff (briefed as TestModeLaunch); features/quest/quest_runner.gd:206-212; boot/quest1_game.gd;
data/schemas/events.json; STANDARDS ARC-02/03/06/08.

Day 2: CL-11 part 1 (independent of the owner calls).
- project/core/save/progress_store.gd: SaveSlots at <profile root>/progress (reuse the class unchanged), its own
  SaveWorker and SaveLoader; body gtai.progress/1 with save_version 1 and a ProgressMigrations chain; accept()
  validates the body. Save.progress() (lazy) on the Save autoload; use_root re-roots it; reset() and flush() cover it.
- SAV-09 cold paths on the progress root with SaveKit: truncated, flipped byte, newer version refused and never
  overwritten, missing slot, zero length, leftover tmp, both corrupt (quarantine + notice + fresh), and 1,000
  alternating writes leaving exactly two slot files.
- Fixture tests/saves/progress_v1.sav loaded by a test.
- Write the DEVIATION SAV-06 line (text in plan section 6).

Day 3: CL-11 part 2, then start CL-12.
- project/features/progression/progress_ledger.gd: salvage (the one setter), runs, best_wave, bosses (per mode),
  owned, known_weapons, campaign_unlocks; bank(mode, result) with progression.json salvage
  {per_wave_cleared: 3, per_boss: 10}.
- --meta=on|off (default off; off touches no file) and --meta-fixture=<abs json> (read-only).
- Fixtures tools/gauntlet/fixtures/progress/{fresh,mid,max}.json.
- Bar: --meta=on with an empty ledger is byte-identical to off (2 seeds); exact banking math;
  node tools/tests/release_compile.mjs passes.

Day 4: CL-12. Human path only (no --bot): on waves.done the world stops and dev/gauntlet/run_summary.gd/.tscn shows
the wave reached, the killer, waves cleared, scrap (if the purse is on), salvage banked and best wave (if meta is on),
and the buttons Retry (next seed, through the n36 handoff + reload_current_scene), Workshop, Menu, Quit. Model:
features/progression/run_summary.gd (no UI). Flag --run-summary=on|off (off = today's quit). Bar: windowed at
--position 0,1440, die in wave 1, the summary within 1.5 s, Retry starts wave 1 of seed+1 in the same process (two
screenshots); a --pick-view --bot run still exits 0.

Day 5: CL-13. project/data/tables/progression.json + schema (rows: reroll_token 1-2, intel_wave, loadout_slot,
hull 1-3, ghost_start; starting costs in the plan); features/progression/unlock_ladder.gd (validates refs);
features/progression/run_meta.gd (applies owned rows at run start: RunLoadout from lane pace, free re-roll tokens into
RunPurse from lane rest, hull through GauntletBonusApply stat rows recorded in mods); dev/gauntlet/workshop_panel.gd/
.tscn (buy, owned, the loadout chooser over known_weapons). If lane rest's CL-10 has not merged, leave the token rows
inert and say so.

Day 6: CL-14 + takes.
- run_ended(mode, wave, cause) in events.json + core/events/events.gd, emitted from a new
  features/gauntlet/run_end_hook.gd (an ArenaHook; do not edit gauntlet_waves.gd).
- ProgressLedger.grant_campaign(ids) and Unlocks.has(id).
- One line in boot/quest1_game.gd _end(): grant runner.granted_unlocks when save_path != "".
- Bars: the events lint; exactly one run_ended per run; scenario_quest1_input's final hash unchanged.
- Takes: summary -> workshop -> buy the loadout -> the next run starts with it. Play three runs in a row in survival
  and write whether you wanted a fourth.

Write set: project/core/save/{progress_store,progress_migrations}.gd (new), save.gd (progress accessor, reset,
use_root); project/features/progression/** (new feature folder with README); project/features/gauntlet/run_end_hook.gd
(new); project/data/tables/progression.json + schema (new); project/data/schemas/events.json;
project/core/events/events.gd; dev/gauntlet/{run_summary,workshop_panel}.gd/.tscn (new); dev/gauntlet/gauntlet.gd and
dev/survival/survival.gd (_process/_physics_process death path and flag appends only); boot/quest1_game.gd (one line);
tests/saves/progress_v1.sav; tools/gauntlet/fixtures/progress/*.json; data/loc/en.po (append); tests;
evidence/wk1201/ledger/**.

Not yours: gauntlet_waves.gd, gauntlet_draw.gd, the pick view, RunPurse (lane rest); boss_intel.gd, run_loadout.gd,
tools/gauntlet code (lane pace); the test menu scene (area 06: ask for a Workshop button with a NEED director line);
quest content (area 01).

Gates:
- node tools/tests/run_unit.mjs --changed
- node tools/lint/lint.mjs (layers: features and core never name a dev/ class)
- node tools/tests/release_compile.mjs
- node tools/tests/run_scenarios.mjs (the quest1 and autosave scenarios must not move)
- mutate progress_store.gd, progress_ledger.gd, unlock_ladder.gd and run_meta.gd

decisions.md lines: DEVIATION SAV-06 (progress pair); DECISION progress ledger and --meta; DECISION run summary (and
its default); DECISION unlock ladder (costs and the power cap); DECISION run_ended event and campaign unlocks.
```

### 8.4 Lane heat (D): days 4-6

```text
# Lane HEAT: a chase escalates with what you did and ends when you get away, not when you duck behind a wall

Goal: in the city sandbox, heat from crime points (a run-over is not a cop kill), graded decay (level 3 cools slower
than level 1), and a search zone around where Rivet was last seen. He cools only once he leaves it unseen; hiding
next to the scene keeps him hot. Measured by a headless escape probe, felt in a windowed take. Quest 1 is untouched:
its stage meter path must not change.

Read: plan items CL-15 and CL-16 and owner call 6; project/features/police/*.gd (city_heat, heat_meter,
city_heat_tune; read city_dispatch, city_patrol and city_roadblock but do not edit them, they are area 04's);
project/data/tables/heat.json + data/schemas/heat.schema.json; tests/unit/{test_city_heat,test_heat_meter,
test_city_dispatch}.gd (the CityWallMap harness); dev/sim/heat_clip.gd and heat_cost.gd; evidence/n18-police/;
boot/collect_call/stage_police.gd (read only).

Day 4: CL-15.
- project/features/police/heat_ladder.gd (HeatLadder). heat.json "ladder": crimes {ped_struck 3, ped_killed 10,
  cop_killed 30, hijack_seen 5, shot_seen 2}, level_at [1, 20, 50], drain_s [_, 10, 15, 20] (city); when a level
  drains, points fall to that level's threshold; the act cap = max_level. HeatMeter.set_level stays the only writer
  of the level.
- --heat-ladder=on|off (off = today's +1 per witnessed tick and the flat 25 s). CityHeat reports crimes from
  pedestrian_struck, actor_killed and vehicle_hijacked when seen. If the sim cannot tell you a victim was a cop,
  drop cop_killed this week and say so.
- Tests on CityWallMap with exact levels per crime sequence, the drain per level and the cap. Off: every existing
  heat test unchanged; the city replay scenarios identical.

Day 5: CL-16.
- project/features/police/heat_zone.gd (HeatZone): centre = CityHeat.last_seen (re-centred on each sighting),
  ladder.search_r_m [_, 40, 70, 110] m, ladder.inside_k 0.25 (drain rate while unseen inside the zone).
  CityHeat.zone() read API. --heat-zone=on|off.
- Probe dev/sim/heat_escape.gd/.tscn: headless, declares KNOWN_FLAGS and RUN_TICKS, builds the sandbox city as
  heat_clip.gd does without the view; forces a witnessed kill at A, then scripts Rivet three ways (hide 20 m away
  behind a building, inside the zone; walk away at 4 m/s; drive away at 15 m/s on the road graph), at heat 1/2/3,
  seeds 1-5. Writes gtai.heat-escape/1 (seconds to heat 0, re-sightings, cops engaged).

Day 6: measure and film.
- Before (both flags off) | after (both on) table. Bars: hiding inside the zone cools >= 2x slower than driving
  out at heat 2 and 3; driving out from heat 3 reaches 0 in <= 60 s (today a flat 75 s); re-sightings while fleeing
  not lower than before; flags off -> the sandbox replay identical.
- A 32 px/m windowed take of a heat-3 car escape, before | after, and how it feels. Also play quest 1's hot walk
  once to confirm nothing there changed.

Write set: project/features/police/{heat_ladder,heat_zone}.gd (new), heat_meter.gd, city_heat.gd, city_heat_tune.gd;
project/data/tables/heat.json (the top-level "ladder" and the city ladder keys only) + data/schemas/heat.schema.json;
project/boot/launch_args.gd (two flag appends); project/dev/sim/heat_escape.gd/.tscn (new); tests;
evidence/wk1201/heat/**.

Not yours: city_dispatch.gd, city_patrol.gd, city_roadblock.gd and the heat.json city AI keys (search_s, arrive_m,
walk_mps, crew, car_stop_m, bail_s, squad, squad_looks, patrol_cops: area 04); boot/collect_call/** and quest 1's
heat (area 01); the HUD (area 06).

Native: the sandbox needs the CitySim DLLs. In a fresh worktree copy godot-cpp from an existing worktree, build
template_debug and template_release with scons, then --import. Never copy old DLLs.

Gates:
- node tools/tests/run_unit.mjs --changed
- node tools/lint/lint.mjs
- node tools/tests/run_scenarios.mjs (the city and quest1 scenarios must not move with the flags off)
- mutate heat_ladder.gd and heat_zone.gd

decisions.md lines: DECISION heat ladder v2 (values, flag); MEASURE escape probe (before | after per scenario and
level); DECISION search zone (flip in the sandbox or not, with the bar). Each flag's line names its retire trigger.
```
