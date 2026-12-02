# Area 04 AI: builder report (sessions 1-2, 2026-12-01/02)

The director saved this report from the builder's final message, because the harness refused the write. Session 1's builder stalled for about 7 hours inside one tool call and was stopped. Session 2 committed the uncommitted AI-12 work, merged int-week, gated the branch and wrote this report.

**Branch:** `wk-04-ai`, last commit `e6143435b` (the third merge of int-week). The city is re-baked at generator v39.

**Evidence:** `evidence/week/04-ai/`.

**Gate** (`node tools/evidence/run.mjs --no-bench` at `e6143435b`): every check passes.
- lint 22/22;
- unit 5849 passed, 0 failed, 2 skipped (77 leak scripts allowlisted);
- scenarios 71/71;
- parity exact over 1200 steps, with the planted mutation caught;
- selftest passes;
- export audit: 1207 loaded, 0 failed.

**Flags:** every new behaviour is behind a registry flag at its off "before" value. None was flipped, because every bar measured this week missed.

**For 05:** 05's branch carries this branch up to `2728b2337` (AI-02). Nothing after that changes what 05 draws.

## How it feels
Quest 1 and the gauntlet `--pick-view` were not played this session; these are measurements only.

- **Close-range answer (`--foe-close=answer`):** cops give away fewer free kills.
  - A gunman Rivet charges now dies without hurting him in 34.7 % of rushes, down from 54.6 % (rush bot).
  - The cost: Rivet loses 33 % more HP over waves 1-4 (81.5 → 108.2) against a +10 % bar.
  - It stays off until owner call C1.
- **SWAT legs (`--foe-legs=commit`):** legs run a little longer, but they don't produce flanking. It stays off.

## Items

| Item | Status | Commits | Flag (default / before) |
|---|---|---|---|
| Flags: the nine week AI flags as registry rows | DONE | `ba163e2e3` | see Flags |
| AI-01 close-range and rush metrics | DONE | `d07432c58`, `4dec5b759` | none |
| AI-02 close-range answer | PARTIAL: built and measured, bars missed | `80d14204f`, `2728b2337` | `--foe-close` (run / run) |
| AI-03 SWAT legs that finish | PARTIAL: built and measured, bars missed; no take | `1b1eb4aed` | `--foe-legs` (cancel / cancel) |
| AI-07 headless police probe | DONE | `0c0411f2a`, `52f9ea313` | none (dev tool) |
| AI-11 bot play styles | PARTIAL: styles and unit tests | `c8a2f0fb5` | `--bot-style` (brawl / brawl) |
| AI-12 street probes | PARTIAL: crowd and traffic probes with baselines | `8956f5597` | none (dev tools) |
| AI-04, 05, 06, 08, 09, 10, 13, 14, 15, 16 | NOT STARTED | | flags already registered for 08, 09, 10, 13, 14, 15 |

What the partial items still lack:
- **AI-02:** takes, the mutation run, and the squad-cost and press bars.
- **AI-11:** the per-style signature bar, the 20 × 10 baselines, and a check of the Node `--bot-style` plumbing.
- **AI-12:** the ghost probe (part 3).

## Measured (bar → result)

### AI-01 baselines
Files: `evidence/week/04-ai/ai01/kinds/kinds.md` (20 × 10, average bot) and `evidence/week/04-ai/ai01/waiting/waiting.md` (20 × 4).

| kind | rush n | answered % | free kill % | back near % |
|---|---|---|---|---|
| patrol_cop | 613 | 3 | 57 | 7 |
| swat | 102 | 5 | 47 | 7 |
| contractor | 124 | 10 | 35 | 8 |
| robot_gunner | 11 | 9 | 45 | 4 |

The counter does not change the runs: `evidence/week/04-ai/ai01/parity/` holds plain and counted runs on 3 seeds.

### AI-02 close-range answer (`--foe-close=run` vs `answer`)
Tick-exact phases from the strike's start (60 Hz), pinned by `test_foe_close.gd`:

| Ticks | Phase | Sim |
|---|---|---|
| 0-8 | cocking | aim tracks to tick 5, locked from tick 6 |
| 9-17 | cocked | aim locked |
| 18-23 | blow | hit and knockback on tick 18 |
| 24-35 | recovery | no round before tick 36 |

Runs: rush bot, kinds, 20 × 6 (`evidence/week/04-ai/ai02/rush-run/`, `rush-answer/`); brawl bot, waiting, 20 × 4 (`waiting-answer/`).

| Bar | Target | run → answer | |
|---|---|---|---|
| free kill % | ≤ 0.7 × run | 54.6 → 34.7 % (0.64 ×) | met |
| answered % | ≥ run + 15 pts | 6.2 → 35.8 % (+29.6) | met |
| back near % | ≤ 0.5 × run | 8.0 → 5.6 % (0.70 ×) | missed |
| wind-up | ≥ 18 ticks | 18 (unit test) | met |
| HP lost, waves 1-4 | ≤ +10 % | 81.5 → 108.2 (+33 %) | missed |
| press, scenarios, squad cost | | not measured | |
| takes | | not made | |

### AI-03 SWAT legs (`--foe-legs=cancel` vs `commit`; pair probe, 10 × 10)
Files: `evidence/week/04-ai/ai03/pair-cancel/`, `pair-commit/`, `pair-commit-cover/`.

| Bar | Target | cancel → commit | |
|---|---|---|---|
| flank share | ≥ 20 % | 16.92 → 19.17 % | missed |
| median leg | ≥ 1.2 s | 0.88 → 1.15 s | missed |
| legs that arrive | ≥ 40 % | 31.5 → 29.9 % | missed |
| HP lost, waves 1-4 | ≤ +10 % | +13 % | missed |
| `cover` on top | ≥ +2 flank pts | adds nothing | dropped |

The plan's bases (12.67 %, 1.08 s, 17 %) came from n34. On this tree the cancel arm already scores above two of them.

### AI-07 police probe
Files: `evidence/week/04-ai/ai07/`. Native equals the reference on 2 seeds at heat 1. Baselines, 10 seeds each:

| mode | heat | rounds fired | through Rivet (%) | peds killed (heat > 0) | police car within 15 m (%) | runs to heat 0 |
|---|---|---|---|---|---|---|
| foot | 1 | 84 | 30 (35.7) | 18 | 8.5 | 10 |
| foot | 2 | 110 | 35 (31.8) | 36 | 7.1 | 7 |
| foot | 3 | 146 | 51 (34.9) | 50 | 8.2 | 1 |
| car | 2 | 110 | 9 (8.2) | 19 | 6.8 | 4 |
| car | 3 | 122 | 13 (10.7) | 34 | 7.0 | 1 |

The plan expected the car arm's "police car within 15 m" share to be near 0. It is 6.8-7 %.

### AI-12 street probes (befores for AI-13 and AI-14)
Both probes are deterministic: seed 1 run twice gives identical JSON.

**Crowd** (`project/dev/sim/crowd_fear_probe.gd`, 420 peds, range bot, 20 s fight + 10 s, seeds 1-10; `evidence/week/04-ai/ai12/crowd/`):
- Peds within 20 m at +10 s: 6-19 per seed, 109 in total.
- Flights ended: 129. Of these, 3 came back within 9 m of a bang inside 10 s.
- With only 3 re-entries in the base, AI-13's "down 70 %" bar can barely be measured, so the near-after bar (-40 %) decides it.

**Traffic** (`project/dev/sim/traffic_jam_probe.gd`, sandbox, 120 s, native, seeds 1-10 and 18; `evidence/week/04-ai/ai12/traffic/`):
- Cars that vanished after standing for 7.5 s or more: 270-355 per 10 minutes.
- Standstill p99: 80-115 s.
- Junction entries: 274-340 per minute.
- `stuck_gone` is an upper bound, because the probe can't tell a stuck despawn from a cull at the bubble's edge.

## Flags (registry rows, area 04, `sim: false`)

| Flag | Values | Default / before | Item |
|---|---|---|---|
| `--foe-close` | run, answer | run | AI-02 |
| `--foe-legs` | cancel, commit | cancel | AI-03 |
| `--bot-style` | brawl, kite, rush, camp | brawl (dev) | AI-11 |
| `--cop-fire` | off, stop, on | off | AI-08 |
| `--cop-pursuit` | off, on | off | AI-09 |
| `--siren-yield` | off, on | off | AI-10 |
| `--crowd-fear` | off, on | off | AI-13 |
| `--jam-break` | off, on | off | AI-14 |
| `--witness` | off, on | off | AI-15 |

## Decision lines
- [2026-12-02] DECISION ai: `--foe-close` stays `run`. `answer` cuts rush free kills from 54.6 to 34.7 % and lifts the answered share from 6.2 to 35.8 %. But back-near falls only to 0.70 × (bar 0.5 ×), and HP lost over waves 1-4 rises from 81.5 to 108.2 (+33 %, bar +10 %). The numbers go to owner call C1.
- [2026-12-02] DECISION ai: `--foe-legs` stays `cancel`. With `commit`:
  - flank share 16.92 → 19.17 % (bar 20);
  - median leg 0.88 → 1.15 s (bar 1.2);
  - legs that arrive 31.5 → 29.9 % (bar 40);
  - HP lost over waves 1-4 +13 %.

  Adding `--foe-flank=cover` on top changed nothing, so it was dropped.
- [2026-12-02] DECISION ai: the AI-12 street probes are the befores for AI-13 and AI-14.
  - Crowd: 3 re-entries out of 129 flights, and 109 peds near after, over 10 seeds.
  - Traffic: `stuck_gone` 270-355 per 10 min, an upper bound that includes bubble culls.

  With a base of only 3 re-entries, AI-13 is judged on near-after.
- [2026-12-02] DECISION debt: `dev_loc` for `project/dev/sim` is accepted at 2160 → 2876 (the AI-07 and AI-12 probes). Session 1's AI-01, AI-02 and AI-07 commits edited `tools/debt/baseline.json` before ratchet v2 made it append-only, so the director should check those hunks at merge.

## Needs
- **05:** the AI-02 strike cells, following the tick table above. 04 still owes the 64 px/m rush take.
- **Director:** merge this branch, then 05.

## Open requests (next session)
- **03:** the kite bot style.
- **02:** cop search around `CityHeat.zone()`.
- **07:** a wave-request and roster API for `VehicleArrival`.
- **AI-16:** guard sight through `StageCells.first_solid`, before `--city-cover` turns on.
- **05:** the 64 px/m rush take.

## For the owner
- **C1, close-range answer:** with `answer`, cops strike back at a charging Rivet, and free kills fall by about a third. The cost is 33 % more HP lost over waves 1-4. Options:
  - keep `run`;
  - ship `answer` with the harder waves;
  - ship `answer` with a smaller hit (03 owns the 2.0 HP number).
