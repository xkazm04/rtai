# Week plan 2026-12-02 to 2026-12-08: index

Ten area plans, written on 2026-12-01 by ten Opus planning leads in parallel (read-only analysis, nothing run in
Godot). Builders take one lane each from a plan's **section 8 (Builder briefs)**. This page holds the rules that span
plans: what must land first, who owns each piece two plans both proposed, which files are shared, and the order to
start lanes in. Where this page and a plan disagree, this page wins. Each affected plan carries a short
"Director note" under its title that points here.

## Day 0 preconditions (before any lane starts)

1. **n36 merges to main.** `int-n36` (`502fba491`) holds 11 lanes and 92 commits: soften, tells, react, routes,
   routes2, pieces, feet, shapes, testmenu, hudfx and armedrun. It is waiting on the owner's n36 verdict. Every
   plan is based on int-n36 and cites its reports in `docs/day/2026-12-01/n36-*/REPORT.md`. If part of n36 is
   rejected, re-read the items those plans list as "DONE by n36" or "REDUCED".
2. **09 CH-05 lint plug-ins merge by 10:00 on Day 1.** Areas 05, 06, 08 and 10 then each add a lint check as a
   file in the plug-in folder, not as an edit to `tools/lint/lint.mjs`.
3. **09 CH-01 flag registry merges by 12:00 on Day 1.** After n36, `boot/launch_args.gd` is 276 lines, already over
   the 270-line debt cap, and the gauntlet entry is 288 of its 300 lines. The plans add about 30+ flags this week.
   - No lane adds a flag to `launch_args.gd` or to an entry's copied list.
   - Flags go into `project/data/tables/launch_flags.json`. A lane that branched before noon runs
     `node tools/flags/migrate.mjs --adopt`.
   - Every new flag's DECISION line follows protocol **09 FP-0..FP-11**: kind, the before value, whether replays
     depend on it, and the retire trigger.
4. **08 PF-14 perf window and reservation** (owner call 08 OC-3). No lane outside 08 quotes a contended wall-clock
   ms as a result. A timing claim waits for a slot in the window. From Day 5, every lane runs the per-lane count
   check `node tools/perf/check.mjs` (PF-05).

## The ten plans

| Area | Plan | Items | Lead items |
|---|---|---|---|
| 01 Story, quests, missions | [01-narrative-quests/PLAN.md](01-narrative-quests/PLAN.md) | 15 | Act-1 outline for the owner by Day 2 (5 Don Fax missions, "Operation Dethrone" ending in King's fight); a data-driven mission framework on `ArenaStage`; campaign state + save v2; quest 1 picks up at the Toner Room |
| 02 Core loop, economy | [02-core-loop-economy/PLAN.md](02-core-loop-economy/PLAN.md) | 17 | Pacing table and judge; paired diagnosis of the wave-5 war machine wall; boss intel and a counter card; run scrap and rest spending; a persistent progress store; heat ladder v2 |
| 03 Combat balance | [03-combat-balance/PLAN.md](03-combat-balance/PLAN.md) | 13 | Rebased on n36 (soften, tells, routes and react did much of it): balance harness; the wave-5 war machine arm; every robot hit reads (single owner); blade executions open; melee registration; boss re-baseline |
| 04 AI | [04-ai/PLAN.md](04-ai/PLAN.md) | 16 | Close-range answer (`--foe-close`: a told strike instead of fleeing); city cop fire with an aim tell; SWAT legs that finish; patrol advance signature; police pursuit; bot play styles; witnesses |
| 05 Graphics, art | [05-graphics-art/PLAN.md](05-graphics-art/PLAN.md) | 14 | Strike cells for 04's close-range answer; plasma sword and melee reach at p55; what blocks in the city; car combat art for 07; long-gun silhouettes per roster |
| 06 Front end, HUD, input | [06-frontend-ux/PLAN.md](06-frontend-ux/PLAN.md) | 16 | Menu shell; pause in every mode; results and retry; settings on the save standard; rebinding and glyphs; range read-out for 03; Loc; Rivet's health on the HUD |
| 07 Vehicles, city | [07-vehicles-city/PLAN.md](07-vehicles-city/PLAN.md) | 18 | Cars stop rounds, take typed damage, burn, blow and stay as cover; Rivet drives in fights; a car camera that sees the road; alleys and courts; city geometry stops rounds |
| 08 Performance | [08-performance/PLAN.md](08-performance/PLAN.md) | 15 | No first-use hitch in a fight; the per-lane count check; hitch recorder v2 and the 4 s stall; nightly quiet baseline; texture lint and memory soak; the Deck without a Deck |
| 09 Code health | [09-code-health/PLAN.md](09-code-health/PLAN.md) | 12 | Flag registry by Day 1 noon; flag protocol and retirement wave 1; GUT shared-state guard; lint plug-ins; debt ratchet v2 (append-only ledger); `dev/` ownership and expiry |
| 10 Audio, feel | [10-audio-feel/PLAN.md](10-audio-feel/PLAN.md) | 20 | Impact matrix; every hit sounds like what it hit; the player's hit reaction finished; one mixer; a Rivet-first voice limiter; loudness pipeline; prologue sound; coverage 11 to 90 % |

## Director resolutions: one owner per overlap

The planners worked in parallel, so several pieces were proposed twice. Each has exactly one owner:

| Piece | Owner | The other plan's part |
|---|---|---|
| Robot hit jolt and brace, blade-kill openings | **03** CB-04, CB-05 (`--robot-react`, `--execution-open`) | 05 withdrew GA-03/GA-04; it gives the jolt-weight table design (Day 2) and blind judging (Days 3, 5) |
| `Loc`, `po-lint`, the 51 missing UI keys | **06** UX-12 (Day 1) | 01 NQ-10 is only the narrative extractor (`tools/loc/extract.mjs`), from Day 2 |
| Run-end screen (results, retry) | **06** UX-03 `ResultsPage` | 02 CL-12 is the model (`features/progression/run_summary.gd`) through `extra_rows(run)`, plus the Workshop button |
| Range read-out | **06** UX-11 `RangeLog` (`gtai.range-log/1`) on n36's `RangePost` | 03 keeps `DamageReadout` and signs off the schema by Day 4 |
| Texture lint | **08** PF-10 (check `textures`, Day 1) | 05 dropped its `art-imports` lint |
| BC7 bulk conversion | **05** lane A (GA-09, PSNR gate), once, after owner call 08 OC-2 | 08 lane C measures before/after (PF-11) |
| Wave-5 war machine | **02** CL-05 paired diagnosis | 03's CB-03 (`--war-stomp`, `--war-lead`) is one of its arms; one combined owner call |
| Player hit reaction | **10** tunes the feel (`hit_tone.gd`, `hurt_feel.json`) | 06 keeps the setting and `combat_overlays.gd`; one combined owner call |
| Flaky radio test (214 flake records) | **10** AF-01 | 09 found the cause: `tests/integration/test_cast_prologue_tracks.gd:7-9` re-installs input actions, then `test_audio_driving.gd:66` adds `radio_next` again. 09 CH-04 adds the GUT state guard |
| City geometry stops rounds | **07** VC-15 lands `StageCells.first_solid` on Day 4 | 04 AI-16 makes guards use it for sight on Day 6, before `--city-cover` defaults on |
| Close-range strike cells | **05** GA-19 | 04 AI-02 gives the tick-exact phases (0-8 cock, 9-17 cocked, 18-23 blow, 24-35 recovery) |
| Car combat art (flame, wreck fade, debris) | **05** GA-21, after 07's Day 4 takes | 07 ships on existing art and lists the gaps with stills |

## Shared files: key ownership

| File | Rule |
|---|---|
| `data/tables/enemies.json` | 03: `hp`, `resist`, plates, armour presets, `telegraph_s`, the `weapons` block. 04: `signature`, `squad`, speed, turn, accel, aggression, cover, flank, morale, new melee rows |
| `data/tables/heat.json` | 02: top-level keys and `city.drain_s_per_level`, `cars`, `roadblock_cars`, `foot_cops`. 04: the rest of the `city` block |
| `data/tables/gauntlet.json` | 02: composer keys, timeouts, repair, `boss_counter`. 03: `enemy_damage_k` |
| `data/tables/hit_feel.json` | 10: view keys (hit-stop, shake, kick, flash, trail). 03: sim keys (`knockback_scale`, `stagger_ticks`, `shove*`, `reaction`) |
| `data/loc/en.po` | Regenerate with the extractor; never hand-merge the generated block |
| `tools/debt/baseline.json` | From Day 2 noon, 09 CH-06's append-only ledger; lanes stop rewriting the baseline |
| `tools/enemy/waivers.json`, `docs/enemies/register.md` | The director syncs; lanes hand in evidence per waiver |
| `features/combat/combat_arena.gd` (267 lines) | Keep n36's 5-argument `damaged` signal; may not grow |

## Start order (gameplay first)

Lanes start in this order and stop on these dates:

- **Day 1 morning:** 09 CH-05 and CH-01 (the two enablers above), 06 UX-12 (Loc), 08 PF-02/PF-10, 10 AF-01.
- **Day 1, first lanes:**
  - 03 harness and robot reactions;
  - 04 lane A (close-range answer);
  - 10 impact lane;
  - 06 lanes A and B (settings, pause, results);
  - 02 lane pace (the wave-5 diagnosis);
  - 07 lane A (car combat).
- **Day 2-3:**
  - 01 framework lanes (the outline is shown to the owner on Day 2; content waits for owner call 01 C1);
  - 05 lanes (GA-19 after AI-02's phases, GA-05/06);
  - 07 lanes B and C;
  - 04 lanes B and C;
  - 02 lanes rest and ledger;
  - 06 lanes C and D;
  - 10 lanes mix and music.
- **From Day 3:** 02 heat; 05 city track; 09 retirement wave 1 (after owner call 09 OC-1).
- **Day 5:** the quiet point. The director runs 09 OC-7 repo maintenance, then 08's quiet bench.
- **Day 7:** integration and the week's verdict page.

The owner's calls are collected on one verdict page with every option and its recommendation (published with this
index). A lane whose call isn't answered by the needed-by day builds the recommendation behind its flag, default off.
