# Week plan, area 03: combat balance (2026-12-02 to 2026-12-08)

Planner: area-03 planning lead (Claude sub-agent, Opus), 2026-12-01, revised the same day against `int-n36` (`502fba491`,
92 commits over `main` `28ab137b1`: the 11 n36 lanes, awaiting the owner's n36 verdict and expected on `main` before Day 1).
Read-only analysis; no Godot run was made, so every figure cites the evidence it came from. Paths under `evidence/n36/`,
`docs/day/2026-12-01/n36-*/` and `docs/decisions.md` lines 1867-1893 are int-n36's: read them with `git show int-n36:<path>`
until the merge. Scope: weapons, the enemy roster's numbers, the register's waiver burn-down, TTK, and boss fight tuning
(King, Servo). Lane names, slots and branches are suggestions; the director assigns them.

**This revision.** n36 already did four items of the first plan (CB-02 soften, CB-06 register routes, CB-07 war machine
deaths, CB-10 human tells) and most of CB-04 (robot hit answers). Five items shrink to what is left. The director's
cross-area decisions are folded in:
- 03 alone owns robot hit reactions and blade-kill openings (05's GA-03 and GA-04 are withdrawn; their design is in CB-04
  and CB-05).
- 06 owns the range scene and the `RangeLog` read-out; 03 keeps `DamageReadout` and signs off `gtai.range-log/1` by Day 4.
- CB-03 runs as an arm of 02's CL-05, and the war machine call is merged with 02's call 4.
- 09 moves `KNOWN_FLAGS` out of `boot/launch_args.gd` on Day 1.

The freed capacity goes to threat bands, melee registration and the bosses. Section 3.1 gives every item's status. If the
n36 verdict rejects a lane, its DONE item reopens and the director re-plans it from that lane's REPORT.

## 1. Summary

1. **The wave-5 war machine is still the wall; 03's encounter arm runs inside 02's CL-05 (CB-03).** On int-n36, with the
   light floor on, the street is identical to n35: 9 of 20 average-bot seeds die at wave 5, all to the stomp, after losing a
   median 95.8 of Rivet's 100 HP; the yard loses 8 of 20 there (6 stomp, 2 cannon; median 99.7 HP)
   (`evidence/n36/soften/waves/runs-gauntlet.json`, `runs-survival.json`). The machine deals 232 HP per living minute against
   59 or less for any other kind (`evidence/n35/coverage/kinds/base/kinds.md:21`). Its stomp (48 HP, full damage anywhere in
   3.5 m, `project/features/combat/squad/foe_walker.gd:110-114`) and cannon (56) are over the 30 % boss floor
   (`docs/bosses/king.md:33`), and the stomp's 0.8 s tell (`enemies.json:413`) is under the 1.0 s boss tell
   (`docs/bosses/king.md:23`). n36 added a new hole: a pistol now kills its front in 11.53 s from range, while its cannon
   lands where Rivet stood (`foe_walker.gd:76,88`), so a walking player is never hit. `--war-stomp=floor` and
   `--war-lead=on` land by Day 2 so CL-05 can run them on Day 3 next to 02's loop arms; one combined owner call decides.
2. **Execution openings: the last weak react cells and 8 of the 22 waivers (CB-05, with 05's GA-04 design).** n36-react took
   the matrix from 83 to 14 weak cells of 168, and every cell left is a first-contact execution: 11 blade kills on humans and
   3 electro-baton locks (`docs/day/2026-12-01/n36-react/REPORT.md` H3; `evidence/n36/register/scores_n36.json`). The halves
   stand upright through the hit samples (`project/features/combat/kills/kill_split_halves.gd:29-38`) and the electric lock
   holds the body rigid (`kill_shock_fx.gd:71-78`). Re-measured first, because n36-routes2 W3 reframed lethal melee takes
   after react scored them (`docs/decisions.md:1886`); fixed in the view; waivers 22 to 14.
3. **Robot hit answers that say what the hit did (CB-04 reduced, with 05's GA-03 design).** n36-react's plate recoil
   (`--hit-answer`) makes every surviving robot hit read, but an effective hit peaks at 0.19 against a resisted 0.13 (1.46x),
   and an effective hit inside TypeStagger's grace kicks the same 0.13 (`project/features/combat/react/robot_hit_answer.gd:56-66,90`).
   Every round restarts the kick at full, so a Gatling strobes (`:44`). The answer reads resist k only (`:43`): a pistol into
   the shield robot's front kicks "plain" while its damage number is the small grey POOR one (k 0.42). The war machine and
   sentry still swap to a hit cell (`foe_war_card_view.gd:63-64`). Fix: `robot_jolt.json`, the whole factor from
   `CombatArena.damaged.k`, a per-robot per-tick cap, and an effective hit moving the robot at least 2x a resisted one.
4. **One damage factor for the game, the wheel, the range, the numbers and the cars (CB-13 reduced).** The range recomputes
   the factor and misses the light floor (`project/dev/range/range_read.gd:20-27`). It rates a pistol on the war machine's
   front POOR (0.375), while the wheel pip (`type_hint.gd:56-61`) and the damage number (`damaged` k) say NORMAL (1.0). 07's
   car rows need the same path (VC-03). A public pure seam in `damage_resist.gd` (Day 1), `DamageReadout`, and 03's sign-off
   of `gtai.range-log/1` (Day 4) give all of them one formula.
5. **Threat, melee and bosses take the freed capacity (CB-09, CB-14, CB-12).**
   - Threat: what each kind does to a brawling, an expert and a kiting player (04's `--bot-style=kite`), plus the final
     numbers for 04's new close strikes and city round damage.
   - Melee registration both ways: drawn blades that hit nothing (n34 base: claw 2, chainsaw 3, baton 1 of 14 movers), and
     the riot baton's 10.71 % hits on a sidestepping Rivet against a 10 % bar (`docs/decisions.md:1759`).
   - King and Servo re-baselined and tuned. Servo ran 157.9 s against a 150 s envelope, and its drones landed 0 of 214
     tries (`evidence/servo/numbers-it22-repair30/boss-numbers.json`).

## 2. Current state (int-n36)

### 2.1 What n36 did in this area

| first-plan item | n36 lane | what landed | evidence | here |
|---|---|---|---|---|
| CB-02 soften light guns | n36-soften | `--light-floor` on: a light round's whole factor is at least the row's `light_floor` (sentry 0.32, shield robot 0.42, war machine 1.0; `enemies.json:316,370,424`); pistol fronts 11.12 / 10.03 / 11.53 s, counters unchanged, 42 of 42 bars; yard late waves 9 to 12 of the types-off 18 | `docs/decisions.md:1878-1879`, `evidence/n36/soften/` | DONE |
| CB-04 robot hit reaction | n36-react | `--hit-answer` on: plate recoil on every machine card, resisted ring-back, the TypeStagger hold drawn, Mulroney and the warden flinch, the rocket flash prints its target; robot weak cells 52 to 2 | `docs/decisions.md:1869`, `evidence/n36/react/scores.json` | REDUCED |
| CB-05 execution openings | n36-react (diagnosis) | the 14 weak cells left are executions | n36-react REPORT H3 | KEPT |
| CB-06 register reads robot deaths | n36-routes R1 | `robot_deaths.json` (`gtai.robot_deaths/1`); the register's routes read it | `docs/decisions.md:1867` | DONE |
| CB-07 war machine deaths | n36-routes R2, n36-routes2 W1-W3 | blade fatality (`--war-fatality`), chainsaw core pop (`--war-saw-pop`), electric overload death (`--war-overload`), all on; matrix framing | `docs/decisions.md:1868,1884-1886` | DONE (the first plan's call C4 is moot) |
| CB-10 human tells | n36-tells | `--ranged-tell` on: the wind-up on the figure and a muzzle glint; all five kinds pass at both pitches; 91 of 92 opening bursts warned | `docs/decisions.md:1882`, `evidence/n36/tells/tells.json` | DONE (the contractor needs a re-measure, CB-08) |
| CB-13 range contract | n36-testmenu, n36-hudfx | the range (`project/dev/range/`: `RangeSquad`, `RangePost`, `RangeRead`), `TestModeLaunch`; `CombatArena.damaged(victim, amount, weapon, at, k)` | `docs/decisions.md:1880-1881,1890` | REDUCED |
| register | director | waivers 41 to 22; stages read the n36 evidence | `docs/decisions.md:1883` | 2.3 |

### 2.2 Instruments

| instrument | state on int-n36 |
|---|---|
| TTK matrix `node tools/dev/run.mjs type_ttk [--floor=on|off]` (`FoeTtkTrial`: guns at 8 m, melee at its shortest reach, held trigger, 30 s limit) | `evidence/n36/soften/ttk.json` is the register's source; the S2 bars live in an evidence script (`evidence/n36/soften/bars.mjs`), the T4 subset in `project/dev/enemy_ai/type_ttk_bars.gd`, light guns hardcoded there (`:11`) |
| Waves batch with flag arms | three copies in `evidence/` (n35 types, n35 types2, n36 soften). 02's CL-01 adds `--entry-flags` to `tools/gauntlet/batch.mjs` and CL-02 the judge `tools/gauntlet/pacing.mjs` (02 PLAN). 03 uses them and builds no batch tool of its own |
| Kinds table `node tools/gauntlet/kinds.mjs` | the newest table is n35's base (average only); 04's AI-11 adds `--bot-style=brawl|kite|rush|camp` on Day 1 (04 PLAN) |
| React matrix `node tools/fight_n33/react_matrix.mjs` | 168 cells; routes2 W3 reframed lethal melee takes (`--matrix-frame=line` is the before) |
| Register `node tools/enemy/register.mjs [--check / --kind=]` | 12 kinds, 22 waivers, 0 issues |
| Range `node tools/dev/run.mjs test_menu --windowed` (Shooting range) | all 12 kinds as dummies with a per-dummy readout; no machine-readable log yet (06's UX-11) |
| Boss numbers `evidence/{king,servo}/boss_numbers.mjs` | n7-era scripts that spawn Godot directly with a hardcoded path |
| Melee `tools/melee/blade_volume.mjs`, `reach_table.mjs`; foe dodge `tools/gauntlet/foe_sidestep.mjs` + `project/dev/foes_n32/foe_sidestep.gd` | last runs: n34 base (blades), n33 (dodge table) |
| Keep-alive for late-wave samples and takes | none (types2 Y5, `docs/decisions.md:1864`) |

### 2.3 Measured figures

**Light guns against armoured fronts on int-n36** (median s over 5 seeds, front / rear; `evidence/n36/soften/ttk.json`)

| robot (hp) | light floor | pistol | machine pistol | Gloria | Gatling | fastest counter |
|---|---:|---:|---:|---:|---:|---|
| sentry_turret (8) | 0.32 | 11.12 / 6.82 | 6.53 / 4.73 | 9.77 / 6.17 | 7.48 / 2.23 | chainsaw 1.18 |
| shield_robot (10) | 0.42 | 10.03 / 7.23 | 6.35 / 4.93 | 9.37 / 6.57 | 9.90 / 2.40 | plasma rifle 0.58, plasma sword 0.68 |
| war_machine (26) | 1.0 | 11.53 / 10.03 | 6.73 / 6.23 | 10.17 / 9.37 | 8.35 / 3.10 | chainsaw 3.58 |

Two side effects reach the owner through soften's own calls on the n36 verdict page (`docs/day/2026-12-01/n36-soften/REPORT.md`).
With a floor of 1.0 the war machine no longer rewards flanking with a light gun (pistol rear 10.03 s against front 11.53 s;
the sentry 0.61, the shield robot 0.72). The machine pistol now kills it from range in 6.73 s, 1.9x the chainsaw's 3.58 s in
stomp range. A floor of about 0.6 would give a pistol front of about 19.7 s (the rear stays 10.0 s) and a machine pistol of
about 12.7 s (3.6x the chainsaw). The machine pistol also beats the Gatling on all three armoured fronts.

**The curve on int-n36** (average bot, greedy, wheel, seeds 1-20, `--waves=10`, `--light-floor` on; medians over the runs
that started the wave; `evidence/n36/soften/waves/runs-*.json`, arm `n36`)

| wave | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| street: runs / HP lost / clear s | 20 / 12.0 / 14.9 | 20 / 15.0 / 14.5 | 20 / 13.8 / 12.7 | 19 / 15.2 / 16.2 | 17 / **95.8** / 26.6 | 8 / 81.7 / 31.1 | 4 / 12.5 / 22.3 | 4 / 67.4 / 21.4 |
| yard: runs / HP lost / clear s | 20 / 16.2 / 25.5 | 20 / 20.4 / 25.3 | 20 / 21.6 / 24.1 | 18 / 18.8 / 20.1 | 15 / **99.7** / 25.9 | 7 / 46.4 / 27.1 | 6 / 8.9 / 21.4 | 5 / 69.6 / 36.4 |

- Deaths by wave: street w3 1, w4 2, **w5 9** (all stomp), w6 4, w8 1, w9 1, w10 2. Yard w3 2, w4 3, **w5 8** (6 stomp,
  2 cannon), w6 1, w7 1, w8 1, w9 4. The median death wave is 5 in both, against the average target of 12.
- The street equals n35 in every wave: the bot holds a light gun in only 4 of 20 seeds, and the claw makes most of its kills
  (414 of 694 patrol cops, 23 of 32 sentries, 6 of 11 war machines; `kinds.md`).
- Clear times are on target (ordinary waves 12.7-16.2 s against 15; wave 5 26.6 s against 25-30). The curve fails on HP: flat
  at 12-15 per wave, then one fight that costs a whole Rivet.

**Per kind** (average bot, 20 seeds, waves to 10; n35 base `evidence/n35/coverage/kinds/base/kinds.md:13-22`; re-measured on
the merged tree in CB-09)

| kind | dmg/min | life p50 s | note |
|---|---:|---:|---|
| war_machine | **232.16** | 24.1 | the bot's median distance 4.3 m, a step outside the 3.5 m stomp ring |
| sentry_turret | 58.81 | 15.7 | killed mostly by the claw (23 of 32) |
| rocket_trooper | 22.70 | 7.7 | |
| swat, contractor, robot_gunner, riot_cop | 11.6-13.4 | 5.8-13.7 | |
| robot_thug, patrol_cop | 9.11, 7.63 | 9.5, 8.6 | |
| shield_robot | 0.00 (6 spawned, 0 releases) | 17.4 | too few late-wave samples to trust |

**Register** (`tools/enemy/waivers.json`, `docs/enemies/register.md`): 22 waivers.

| owner | waivers |
|---|---|
| 03, CB-05 this week | hit_react: patrol_cop, contractor, swat, riot_cop, rocket_trooper, appliance_warden (blade openings), robot_thug, robot_gunner (baton locks) |
| 04 | dots: contractor, patrol_cop, swat, sergeant_mulroney, appliance_warden; behaviour: sergeant_mulroney, appliance_warden (no signature) |
| 05 | silhouette: contractor, patrol_cop, robot_gunner, sergeant_mulroney (n36 shapes re-judged and still fails; the register stays on the n35 pack, n36-shapes REPORT NEED 1) |
| decided (call C2) | behaviour: patrol_cop (peek parked, `docs/decisions.md:1746`), rocket_trooper (still kept off, `:1761`), war_machine (siege off, `:1866`) |

**Weak react cells** (14 of 168, all with reaction 1): katana on patrol, contractor, SWAT, rocket trooper and warden; plasma
sword on those five and the riot cop; electro baton on the robot thug, robot gunner and rocket trooper.

**Robot hit answer on int-n36** (`robot_hit_answer.gd`): the kick is direction x extent x `recoil(age, read, hold)`.
- Extent: 0.19 with a TypeStagger hold, else 0.13 (`:90`). A resisted read peaks at 1.0 and then rings back to -0.35;
  an effective read without a hold, like a plain one, peaks at 1.0.
- Read: `TypeStagger.read` (resist k only, `:43`). Each wound replaces the blow, so the kick restarts every round (`:44`).
- Mount heights 0.72 (sentry) and 0.90 (`:97`).
- `MachineJolt` (n33) still transforms the thug, gunner and shield robot cards on top (`cast_far_card.gd:50,109`).
- The war machine and sentry views swap to their hit cell for 12 ticks (`foe_war_card_view.gd:9,63-64`,
  `foe_turret_card_view.gd:10,70-71`).

**Range read on int-n36**: `RangePost` settles the hp actually lost, which is right. Its rating comes from `RangeRead.k` =
plate along the hit x resist (`range_read.gd:20-27`), without the light floor, `damage_k`, the Tonnage crack or an ally's
cover. The wheel reads the floor (`type_hint.gd:56-61`), and so does the `damaged` k behind the damage numbers.

**Bosses** (n7 it22, human-like bot, n = 10, CONTENDED):
- King, at repair delay 20 (the owner's "fair"): 9 of 10 downed, mean 88 s, 3 deaths. Hit rates: ram 0.43, press slam
  0.33, coin fan 0.25, charge 0 (`evidence/king/numbers-it22-delay20/boss-numbers.json`).
- Servo, at repair delay 30 (the owner's "harder"): mean 157.9 s against the 60-150 s envelope (`docs/bosses/servo.md:123`).
  Its drone attacks (scan drop, package carpet, kamikaze) landed 0 of 214 tries; the rotor dash landed 0.39.
- Both predate cadence, armed run, damage types, the light floor, hit answers and Kerf's 10 % cap. n36 did not touch the
  bosses.
- King's gang (`bosses.json` `king_gang`, thug-shaped robots) sits outside the register and the type system.

**Weapon niches** (gauntlet grants against the five robots, TTK only):
- The plasma rifle is the fastest gun on every robot.
- The electro baton is slower than the claw on every robot cell.
- After n36 the machine pistol beats the Gatling on the three armoured fronts.
- The flamethrower is anti-human by design.

**Melee registration**
- Player blades: of 14 moving targets, drawn without a hit: baton 1, plasma sword 0, claw 2, chainsaw 3; katana not measured
  (n34 base, `evidence/n34-reach/n34-base/table.md`, before the n34/n35 art edits).
- Enemy melee on a sidestepping Rivet (n33 dodge table): robot thug 0 of 11 (pass), riot baton 3 of 28 = 10.71 % (bar 10 %:
  miss). The shield robot's shove, the warden's pole and the stomp have never been measured.

**Human hp in data vs play**: `riot_cop`, `swat` and `sergeant_mulroney` carry `hp: 2`, but a squad member takes the row's
hp only if it is a robot (`project/features/combat/squad/arena_squad.gd:43-45`); squad humans play at 1 hp. This is
hudfx's call 3 (bars over 2-hp humans) on the n36 page.

### 2.4 The 2026-11-04 combat backlog (`docs/backlog/combat-notes-2026-11-04.md`)

| item | status |
|---|---|
| 1 electro gun / plasma rifle human reaction | done: `docs/decisions.md:464-466`, react2, and n36-react for Mulroney and the warden; only the baton execution on the rocket trooper is left (CB-05) |
| 2 melee holds and swings | reach done, 8 of 8 facings on all five weapons; registration in CB-14; hold art is 05's |
| 3 plasma sword asset | 05 |
| 4 homing shard delay | done (`docs/decisions.md:463`); close it |
| 5 Gatling | shipped (`:580`); its robot reactions done by n36-react; its armour niche is soften's call 1 on the n36 page |
| 6 city block lag | 08 |

### 2.5 Gaps, ranked by player value

1. **G1** the wave-5 cliff: one kind, 40-55 % of all deaths, hits over the boss floor, now kitable for free.
2. **G2** 14 execution openings and the 8 waivers they hold.
3. **G3** robot answers that do not say what the hit did (1.46x contrast; resist-only read; restart strobe; hit-cell pop).
4. **G4** three formulas for one factor (game, wheel, range), with cars about to make a fourth.
5. **G5** no threat table for a player who moves; 04's new attacks need final numbers.
6. **G6** melee registration both ways (drawn-no-hit movers; riot baton over the dodge bar; three foe melees never measured).
7. **G7** bosses 25 days unmeasured; Servo over envelope, drones inert.
8. **G8** small tooling: bars in evidence scripts, no keep-alive, no niche table.
9. **G9** file size: `project/dev/gauntlet/gauntlet.gd` is 288 lines (stop 300); `boot/launch_args.gd` 276 until 09's Day-1
   move.

## 3. Work items

### 3.1 Status of every item

| item | status | lane | one line |
|---|---|---|---|
| CB-01 balance tooling | REDUCED | A | batch arms and the paired judge are 02's CL-01/CL-02; left: the TTK bars and the niche table in the tool (the keep-alive moves to CB-09) |
| CB-02 soften light guns | DONE by n36-soften | - | follow-up only if the n36 verdict asks (war machine floor, a Gatling floor), Lane A |
| CB-03 war machine encounter arm | KEPT, as CL-05's arm | A | `--war-stomp`, `--war-lead` by Day 2; measured in CL-05 on Day 3; combined call C1 |
| CB-04 robot hit reaction | REDUCED | C | `robot_jolt.json`, typed 2x contrast, per-tick cap, `damaged.k`, no hit-cell pop |
| CB-05 execution openings | KEPT | C | 14 cells, 8 waivers; 05's GA-04 design |
| CB-06 register reads robot deaths | DONE by n36-routes | - | - |
| CB-07 war machine deaths | DONE by n36-routes, n36-routes2 | - | its blunt death still reads like the pierce topple (one cell at 2): art, later |
| CB-08 register upkeep | REDUCED | B | contractor tell re-measure, the decided state (C2), the CB-05 sync |
| CB-09 threat bands | KEPT, expanded | B | keep-alive, brawl/expert/kite tables, bands, final numbers for 04's new attacks |
| CB-10 human tells | DONE by n36-tells | - | - |
| CB-11 difficulty curve page | REDUCED, merged into 02's CL-05 | A | 03 gives CB-03's arm and CB-09's table to 02's page |
| CB-12 bosses | KEPT, expanded | D | baseline, tuning, boss hit read, King's gang |
| CB-13 range contract | REDUCED | A (seam), E | one damage factor; `DamageReadout`; `gtai.range-log/1` sign-off; `FoeDummy` dropped |
| CB-14 melee registration | KEPT, expanded | E | blades and enemy melee, both ways |
| CB-15 weapon niches | conditional (C4) | A | - |
| CB-16 bosses typed | conditional (C3) | D, A | - |

Sizes are builder-hours (a builder day is 6-8 h). Every behaviour change has a before arm that reproduces the merged tree.
Bars are fixed here; a builder reports MISS rather than moving one.

**New flags this week** (added where 09's Day-1 split puts `KNOWN_FLAGS`, and to the dev entries' lists)

| flag | item | values | default this week | before arm | kind |
|---|---|---|---|---|---|
| `--war-stomp` | CB-03 | `off`, `floor` | `off` | `off` | data, sim |
| `--war-lead` | CB-03 | `off`, `on` | `off` | `off` | sim |
| `--execution-open` | CB-05 | `on`, `off` | `off` | `off` | view (05 called it `--blade-open`) |
| `--robot-jolt` | CB-04 | `on`, `off` | `off` | `off` = the n36 hit answer | view |
| `--threat-tune` | CB-09 | `on`, `off` | `off` | `off` | data, only if a band fix is needed |
| `--foe-dodge` | CB-14 | `fit`, `off` | `off` | `off` | data, sim |
| `--boss-tune` | CB-12 | `on`, `off` | `off` | `off` | data presets, sim |
| `--rivet-floor=<hp>` | CB-09 | a number | absent | absent | dev entries only, never shipped |

### CB-01 TTK bars and niches in the tool (REDUCED; Lane A, Day 1)

- **Why.** The T4 and S2 bars live in two places, one of them an evidence script; the light-gun list is hardcoded; nobody
  can print the weapon niches. 02's CL-01 (`--entry-flags`) and CL-02 (`pacing.mjs`) replace the batch work of the first
  plan.
- **Change.** `TypeTtkBars` v2 (`project/dev/enemy_ai/type_ttk_bars.gd`):
  - prints the n35 T4 bars and the n36 S2 bars from one `ttk.json` and an optional base;
  - light guns come from `weapons.json` `hit_class` `light`; the counter is the fastest gauntlet grant on that face;
  - two report-only checks: light-gun rear at most 0.6 x front (flanking pays), and fastest light gun at least 3x the
    counter;
  - a niche table: the best grant per robot and face, and the grants dominated on every robot cell.
- **Bar.** On `evidence/n36/soften/ttk.json` and `base-ttk.json` it prints the same 42 PASS lines as
  `evidence/n36/soften/bars.md`. The two report-only checks show the war machine's flank and counter figures of 2.3.
- **Tests.** `test_type_ttk_bars.gd`. **Size** 3 h. **Risk** dev tool only.

### CB-02 follow-up (only if the n36 verdict asks; Lane A)

- Soften's two calls are on the n36 page: should the Gatling lose less on armour, and is 11.53 s on the war machine's front
  too soft? If the owner asks for a change:
  - the war machine's `light_floor` moves (about 0.6 gives a pistol front of about 19.7 s and a rear of 10.0 s);
  - and/or the Gatling gets a medium floor.
- **Bar.** Soften's S2 bars plus CB-01's two checks pass.
- Lands on Day 1-2, so CL-05's base includes it. **Size** 3 h.

### CB-03 War machine encounter arm for CL-05 (KEPT; Lane A, Days 1-2, analysis Day 4)

- **Why.** G1. The owner keeps it "the close-range stomper (siege built, off)". Inside that role:
  - one stomp costs 48 % of Rivet with no falloff after a 0.8 s tell, and the stomp is the killing blow in all 9 street
    wave-5 deaths;
  - the bot fights it at a median 4.3 m for its median 24.1 s of life, so it meets many stomps;
  - since n36, a pistol kills its front from range in 11.53 s while the cannon aims where Rivet stood, so kiting is free.
  02's CL-05 decides whether the wall is the loop (intel, picks) or the encounter. This is the encounter arm.
- **Change.**
  - A `boss_floor` block in `enemies.json` (`max_hit_hp` 30, `min_tell_s` 1.0) that `--war-stomp=floor` applies to the war
    machine's stomp and cannon (stomp `splash_damage` 48 to 30, `alt_telegraph_s` 0.8 to 1.0; cannon `damage` 56 to 30).
  - `--war-lead=on`: the cannon's landing leads a moving Rivet with `RocketLead.orbit` (`rocket_lead.gd:18-26`) at a new
    `war_cannon.aim_lead` of 0.5, locked like the rocket trooper's.
  - Merged by Day 2 evening. From then until CL-05's runs end (Day 3 night), `enemies.json` stays frozen, or the change is
    named in the manifest (02's condition).
  - CL-05 adds arm F (`--entry-flags="--war-stomp=floor"`) and arm G (`"--war-stomp=floor --war-lead=on"`) beside its A-E,
    on the same base commit: 80 runs. If CL-05's slot is full, Lane A runs F and G with 02's tools.
- **Bar (fixed now; CL-05's arms judged by `pacing.mjs --baseline=A`, plus kinds tables).**
  - B1: at least 80 % of the runs that reach wave 5 clear it, in both modes (today 8 of 17 on the street, 7 of 15 in the
    yard). 02's S(5) target of 0.85 rides on its call 5.
  - B2: wave-5 mean HP lost 35-60 (02's boss rail is 60 or less; 35 or more keeps it the hardest wave).
  - B3: the war machine's dmg/min against the average bot at 120 or less (today 232), and still the highest of any kind.
  - B4: against 04's kite style, its dmg/min with the lead is at least 1.5x without it (the lead is what makes it threaten a
    mover).
  - B5: its share of all average-bot deaths at 35 % or less (today 11 of 20 on the street, 8 of 20 in the yard).
  - Boss floor (unit tests): no war machine hit over 30 HP, no war machine tell under 1.0 s, under `floor`.
- **Takes.** The average bot at wave 5 (seeds 1 and 6) per arm, and a kite take with and without the lead, 32 px/m.
- **Tests.** `test_war_stomp_floor.gd`, `test_foe_walker_lead.gd`; `test_foe_walker.gd`, `test_tonnage_crack.gd` and
  `test_kerf_boss_cap.gd` keep their meaning with the flags off.
- **Size** 8 h + 3 h. **Deps** 04's kite style for B4. **Risk** a sim change behind flags; `foe_walker.gd` is 04's walker
  file too (03 touches only the cannon's landing point). Rollback: flags off. Combined owner call C1.

### CB-04 Robot hit answers that say what the hit did (REDUCED; Lane C, Days 3-5; 05's GA-03 design)

- **Why.** G3. n36-react's answers pass the matrix (all 70 robot cells at 2 or more except the two baton locks, which are
  CB-05's). But on the body an effective hit and a resisted one still differ by 1.46x at best and 1.0x inside TypeStagger's
  grace. The read ignores the plate and the floor; a Gatling restarts the kick 20 times a second; the war machine and sentry
  still pop to a hit cell; and two layers (MachineJolt and the plate shader) keep their weights in code.
- **Change (`--robot-jolt`, `off` = the n36 answer).**
  1. `project/data/tables/robot_jolt.json` and schema (`gtai.robot_jolt/1`):
     - a weight per weapon class (light, medium, heavy, blast, blade);
     - a mass per kind (from the card's `body_scale`);
     - multipliers on the hit's whole factor: 0.5 or less pings and rings back, 1.5 or more rocks;
     - ring-back, hold and release ticks, mount heights, and the per-robot cap.
     `RobotHitAnswer` and `MachineJolt` read it.
  2. Listen to `CombatArena.damaged` (amount, k) instead of `wounded` + `TypeStagger.read`, so the body, the wheel pip and
     the damage number agree.
  3. Per-robot per-tick cap: the hits of one tick sum into one blow; a hit within the cap window raises the current kick
     toward its cap instead of restarting it.
  4. Under the flag, the war machine and sentry keep their drawing through a surviving hit (no 12-tick cell swap).
- **Bar.**
  1. An effective hit (whole factor 1.5 or more) peaks at least 2x a resisted one (0.5 or less) on the same face of the
     same robot: chainsaw vs pistol on the sentry's front (the pistol's floored factor is 0.32), plasma sword vs pistol on
     the shield robot's front (0.42), chainsaw vs flamethrower on the war machine's front (0.25; its light floor makes the
     pistol 1.0, so the pistol is not a resisted hit there). The thug and gunner resist nothing below 0.5: there an effective
     hit peaks at least 1.5x a plain one (chainsaw vs pistol). Measured by a probe over scripted hits from the drawn values
     (shader kick plus MachineJolt transform, screen px at 64 px/m), and confirmed on strips.
  2. A held Gatling never exceeds the cap and never restarts inside the window.
  3. React matrix robot rows: hit, reaction and death stay at 2 or more in all 70 cells, and any changed cell is
     blind-confirmed.
  4. `node tools/perf/fight_gate.mjs --arms=off:--robot-jolt=off,on:--robot-jolt=on`: p99 delta inside its A/A floor.
  5. Digests unchanged.
- **Tests.** `test_robot_hit_jolt.gd`:
  - offset monotonic in delivered damage;
  - zero after the decay;
  - effective at least 2x resisted, and at least 1.5x plain;
  - the cap;
  - the flag off reproduces the n36 answer;
  - the turret's base never moves.
  Mutation on the changed logic.
- **Size** 10 h. **Deps** none (`damaged` exists). **Risk** view only. Rollback `--robot-jolt=off`.

### CB-05 Execution openings (KEPT; Lane C, Days 1-3; 05's GA-04 design)

- **Why.** G2. The 14 weak cells and the 8 waivers they hold.
- **Re-measure first (Day 1).** Capture the 8 kinds x {katana, plasma_sword, electro_baton} on the merged tree.
  n36-routes2 W3 changed the lethal melee framing after n36-react scored these cells.
- **Change (render only, `--execution-open`).**
  - Blade halves part 0.08-0.15 m along the cut normal on contact ticks 0-2, inside the hit-stop.
  - The topple easing is linear for its first third.
  - Both are new optional view keys on the `katana_split` and `plasma_sword_split` rows. GibSim never reads them: human
    split rows feed GibSim, so a key that reaches it moves digests (stop and keep it view-only).
  - The electric lock: the rocket trooper drops the shouldered launcher in the first lock ticks; the thug and gunner get a
    rigid arc jolt with the fold starting inside the lock.
- **Bar.** The 14 cells reach reaction 2 or more, blind-confirmed; all 168 death cells stay at 2 or more; the 8 waivers
  retire (22 to 14); the 68 scenarios, the replay and the quest 1 pilot keep their digests.
- **Tests.** `test_kill_split_halves.gd` (separation above 0 at tick 1 with the flag, 0 without; the schema accepts the
  keys), `test_kill_shock_fx.gd`, a shutdown-opening test.
- **Size** 10 h. **Risk** the split and gore looks are owner-approved: move only the timing. Rollback flag off. Fallback (a
  director call): exclude first-contact executions from the stage, as react2's gate did (`docs/decisions.md:1837`).

### CB-08 Register upkeep (REDUCED; Lane B, Days 2, 5, 6)

- Re-run `tell_stills` for the contractor on the merged tree. n36-tells asked for this: its `tells.json` predates the
  shoulder carry.
- If C2 is B, add a `decided` stage state: it must cite a dated decision line, `--check` refuses it without one, and the
  burn-down counts debt only.
- After CB-05 merges: the scores overlay, then `register.mjs --sync` and `--update`, with the director.
- **Bar.** `--check` 0 issues; 22 to 14 waivers (11 debt + 3 decided if C2 is B).
- **Tests.** `tools/enemy/merge.test.mjs`, `stages.test.mjs`. **Size** 3 h.

### CB-09 Threat bands: what each kind does to a player who moves (KEPT, expanded; Lane B)

- **Why.** G5 and the owner's rule that enemies threaten a moving player. The newest kinds table is n35's, average only, with
  thin late waves. 04 ships new attacks whose final damage is 03's.
- **Change.**
  1. Day 1, keep-alive (moved from CB-01): `Fighter.hp_floor` (default 0), applied in `Fighter.take`. Only the gauntlet and
     survival dev entries set it, from `--rivet-floor=<hp>`, and the result says so. Use it for kinds tables and takes
     only, never for death-wave or HP bars. `gauntlet.gd` is 288 lines: the wiring goes into a small helper.
  2. Days 1-2 (nights): `kinds.mjs` on the merged tree, 20 seeds, waves 10, for the average bot (brawl), the expert, and
     04's `--bot-style=kite` once AI-11 lands. Run with and without `--game-flag=--rivet-floor=1`. Per kind: dmg/min, first
     release, life, tell share, and kite/brawl ratio.
  3. Day 3: bands proposed in `docs/enemies/pipeline.md`: every kind 5-120 dmg/min against brawl, and kite/brawl at least
     0.2. Out-of-band behaviour goes to 04 with the numbers.
  4. Days 4-5: final numbers for 04's AI-02 `pistol_whip` and `rifle_butt` (starting at 2.0 Rivet HP) and AI-08
     `heat.json city.round_damage`. Measure brawl and kite once 04 lands them; keep them in scale with the squad's own
     rounds (`enemies.json` `squad.own_weapon_damage`, 1.2) and the riot baton (2.4).
  5. Days 4-5, after CL-05's freeze: numeric fixes in 03's fields for out-of-band kinds, behind `--threat-tune`, then
     re-measured.
  6. Report the human hp fact (2.3) with numbers; no change without the owner (hudfx's call 3).
- **Bar.** The tables are committed (`evidence/cb/threat/`). Every kind is inside its band, or handed to 04 with numbers. 04's
  three new damage values are set before the integration gate, and each leaves its kind inside the band.
- **Size** 12 h. **Deps** 04's AI-11 (kite), AI-02, AI-08.

### CB-11 03's part of the curve page (REDUCED, merged into CL-05; Lane A, Days 4-5)

- 02's CL-05 and `pacing.mjs` make the curve page. 03 supplies CB-03's arms F and G with B1-B5, and CB-09's per-kind table
  (killer, dmg/min, brawl and kite). 03 runs no batch of its own. **Size** 2 h.

### CB-12 Bosses: King and Servo (KEPT, expanded; Lane D, Days 1-6)

- **Why.** G7.
- **Change.**
  1. Promote both boss-number scripts to `tools/bosses/numbers.mjs --boss=king|servo --seeds= --bots= --jobs=<=2 --out=
     [--game-flag=]` through `tools/lib/godot.mjs`.
  2. Baseline seeds 1-10 x bots dodge, human and stand at the shipped repair delays (King 20, Servo 30;
     `project/data/tables/bosses.json:206,455`); count SCRIPT ERRORs. Anything broken is fixed and reported before tuning.
  3. Tune behind `--boss-tune=on`, as data rows in `bosses.json` and `servo.json`:
     - Servo's drones land on a human-like player sometimes (ring timing, marker size, drones per wave);
     - its length goes back under 150 s;
     - the rotor dash is kept;
     - King's per-attack shares stay inside the envelope, with no hit over 30 HP.
  4. Boss hit read (new): strips of pistol, machine pistol, chainsaw, katana and rocket on King and Servo at 64 px/m, scored
     0-3 like the matrix. A cell under 2 gets the robot answer on the boss body: lane C extends `robot_hit_answer.gd` to
     boss bodies (it answers `machine` fighters only today), lane D hooks it into the boss views.
  5. King's gang (new): report their TTK by weapon. If C3 is B or C, they take the thug's resist row (data reuse).
- **Bar.**
  - 60 fights run clean.
  - King, human bot: 60-120 s; 6-8 of 10 survive; every damaging attack's hit rate under 0.35 against the dodging bot and
    over 0.6 against the standing bot (`docs/bosses/king.md:95-98`).
  - Servo, human bot: mean 150 s or less; each phase 20-60 s; no 4 s dead zone; drone attacks at 0.10-0.30 against the human
    bot and 0.25 or less against the dodging bot; the standing bot loses; fights with a death 6 +- 2 of 10
    (`docs/decisions.md:727`, `docs/bosses/servo.md:121-126`).
  - Boss hit read: every cell at 2 or more.
  - Tables go into the docs' "Measured" sections.
- **Tests.** `test_boss_fight.gd` and the Servo tests keep their meaning with the flag off; a preset test.
- **Size** 18 h. **Risk** 25 days unrun. `boss_fight.gd` is 269 lines: tuning goes into data. Rollback flag off.

### CB-13 One damage factor: seam, readout, range read, range log, cars (REDUCED; Lane A Day 1, Lane E Days 3-4)

- **Why.** G4.
- **Change.**
  1. Lane A, Day 1: a public pure seam in `damage_resist.gd`, `factor(row, weapon, plate)`: the type from
     `resisted_type`, the plate skip, the resist clamp and the light floor. `scale()` calls it, 07's VC-03 car rows call it,
     and a grid test proves `scale()` unchanged. This is 03's consent to 07's ask.
  2. Lane E: `DamageReadout` (`project/features/combat/damage/damage_readout.gd`): per (weapon, kind, bearing), the factor
     through the seam with `FoeArmor.k`'s plate (pure: no Tonnage or block side effects), the hp per hit, the hits to kill
     and the `TypeHint` rating.
  3. `RangeRead.k` and `RangeRead.rate` delegate to `DamageReadout` (06's file: one line each, in its UX-11a or by 03 with
     06's OK).
  4. Sign off `gtai.range-log/1` (06's UX-11) by Day 4, on these conditions:
     - `k` is `CombatArena.damaged`'s k, and `rating` is derived from it;
     - a hit row carries `light` and `floor` (whether the floor raised k);
     - a kill row carries `death_route` (the robot death id or the signature row);
     - a summary row carries `n` and the matching `type_ttk` median.
     03 writes the range plans under `evidence/cb/range/`: the five robot counters, the three light guns on the three
     armoured fronts (front and rear), and the Gatling.
  5. `FoeDummy` is dropped: `RangeSquad` holds the dummies. The only thing `RangePost` lacks for balance is the
     floor-correct rating, which (3) fixes.
- **Bar.**
  - `DamageReadout` equals `DamageResist.scale` over the TTK grid, floor included.
  - The range rating equals the wheel's on every front cell: a pistol on the war machine's front reads NORMAL in both.
  - The seam moves no digest.
- **Tests.** `test_damage_readout.gd`, a grid test in `test_damage_resist.gd`. **Size** 6 h (2 A + 4 E).

### CB-14 Melee registration, both ways (KEPT, expanded; Lane E, Days 1-6)

- **Why.** G6. Melee hit reach was the owner's 11-25 complaint (`docs/decisions.md:1633`). Reach is done; registration was
  last measured before the n34/n35 art edits; and the enemy side has an open miss.
- **Change.**
  1. Player blades: `node tools/melee/blade_volume.mjs --label=cb-base --weapons=hands,katana,chainsaw,electro_baton,plasma_sword
     --facings=0,45,90,135,180,225,270,315` and `reach_table.mjs`. Fix the remaining drawn-no-hit movers through the swing
     rows' `sweep_arc_deg` / `sweep_reach_m` (`melee_weapons.json`, `rivet_melee.json`) or the sweep window, behind a flag
     named in the DECISION line if the hit test changes.
  2. Enemy melee: the dodge table (`tools/gauntlet/foe_sidestep.mjs`, `project/dev/foes_n32/foe_sidestep.gd`) for the
     thug's claw, the riot baton, the shield robot's shove and lunge, the warden's pole, and the stomp ring. Fix out-of-bar
     ones in 03's numbers (`hit_half_width_m`, reach, lunge, stomp radius) behind `--foe-dodge=fit`.
- **Bar.**
  - Blades: drawn-no-hit movers 0 of 14 for each weapon; hit-not-drawn not above base; reach 8 of 8 within +-10 % kept; kills
    per swing within +-15 % of base (`evidence/n31-melee/02-sweep/guard-2.md` method).
  - Enemy: sidestep-after-lock hits 10 % or less for every enemy melee (riot today 10.71 %), and no unfair hits (Rivet's body
    outside the drawn weapon).
- **Size** 14 h. **Risk** a hit-test change moves melee replays: behind flags, re-pins only at the flip.

### CB-15 Weapon niches (only if call C4 is B or C; Lane A)

- B: `resist.electric` 1.5 on thug, gunner, sentry and war machine. C: `resist.plasma` 1.2 to 1.0 on gunner and war
  machine.
- **Bar.** B: the baton beats the claw on 3 robots or more. C: the plasma rifle stops being fastest on 2 robots or more; the
  shield robot's plasma counter is untouched. Soften's bars still pass. **Size** 4 h.

### CB-16 Bosses in the damage-type system (only if call C3 is B or C; Lane D data, Lane A reader)

- `bosses.json` rows get an optional `resist`; `DamageResist.read` reads them through the CB-13 seam; the pips show it.
- **Bar.** The weak type's TTK on the boss body is 0.7 or less of the next type's (boss blade bot, fixed loadout); CB-12's
  envelopes hold. **Size** 4 h.

## 4. Schedule

Day 1 is Wed 2026-12-02. It starts from `main` after the n36 merge; lanes that add flags rebase on 09's `KNOWN_FLAGS` move
(Day 1 morning) before adding them. Five lanes.
- Godot-heavy: C (matrix captures, GPU) and E (blade volume, windowed). C captures in the mornings, E in the afternoons.
- Headless: D (boss fights at 1-2 jobs) and B (kinds runs at night).
- Light: A (type_ttk, unit-level work).

| lane | items | write set (only these files) |
|---|---|---|
| A `cb-armour` | CB-01, CB-13 seam, CB-03, CB-11, conditional CB-02 follow-up / CB-15 / CB-16 reader | `project/dev/enemy_ai/type_ttk*.gd`; `project/features/combat/damage/damage_resist.gd`; `project/data/tables/enemies.json` (`boss_floor`, war machine weapon rows, `light_floor` if the verdict asks, resist only for CB-15) and its schema; `project/features/combat/squad/foe_walker.gd` (the cannon's landing point only); flag entries; the item tests; `evidence/cb/armour/**` |
| B `cb-threat` | CB-09, CB-08 | `project/features/combat/fighter.gd` (`hp_floor`); a small keep-alive helper in `project/dev/gauntlet/` and its wiring in `gauntlet.gd` / `project/dev/survival/survival.gd`; `tools/gauntlet/kinds_agg.mjs` + test (only for a new column); `project/data/tables/enemies.json` (`--threat-tune` preset, after Day 3); `project/data/tables/heat.json` (`city.round_damage`, 04's row); `tools/enemy/**`; `project/data/tables/enemy_register.json`; `tools/enemy/waivers.json`; `docs/enemies/{register,pipeline}.md`; `project/dev/foes_n33/tell_stills.gd`; `evidence/cb/threat/**` |
| C `cb-react` | CB-05, CB-04 | `project/features/combat/kills/{kill_split_halves,kill_shock_fx,electric_chassis}.gd`; `project/data/tables/signature_kills.json` (view keys of `katana_split` / `plasma_sword_split`); `project/features/combat/react/{robot_hit_answer,machine_jolt}.gd` and new `robot_hit_jolt.gd`; `project/data/tables/robot_jolt.json` + schema; `project/features/combat/squad/{foe_war_card_view,foe_turret_card_view}.gd`; `project/features/characters/cast_far_card.gd`; `project/features/arena/arena_robot_rigs.gd` (hook); `project/dev/fight_n33/matrix/react_matrix.gd` (flag allowlist); `evidence/cb/react/**` |
| D `cb-bosses` | CB-12, CB-16 data | `project/data/tables/{bosses,servo}.json` (numeric fields; one row 01 may append is theirs) + schemas; `project/features/bosses/**` (only where data cannot express it); `tools/bosses/**`; `docs/bosses/{king,servo}.md` (Measured sections); `evidence/cb/bosses/**` |
| E `cb-melee` | CB-14, CB-13 readout | `project/features/combat/damage/damage_readout.gd`; `project/data/tables/{melee_weapons,rivet_melee}.json` (sweep fields); `project/features/player/melee_*.gd` (only if the window must change); `project/data/tables/enemies.json` `weapons` melee fields (`--foe-dodge`, after Day 3); `tools/melee/**`; `tools/gauntlet/foe_sidestep.mjs`; `project/dev/foes_n32/foe_sidestep.gd`; `evidence/cb/range/**`; `evidence/cb/melee/**` |

| day | A cb-armour | B cb-threat | C cb-react | D cb-bosses | E cb-melee | owner, director, other areas |
|---|---|---|---|---|---|---|
| 1 Wed 12-02 | CB-13 seam (07 unblocked) and CB-01. **Lands:** the seam with its grid test; bars reprinted (42 PASS) | keep-alive; kinds brawl + expert (night) | CB-05 re-measure: the 14 cells on the merged tree. **Lands:** the measured list | CB-12 (1)-(2): runner, 60-fight baseline. **Lands:** the baseline table | CB-14 baselines: blade volume (afternoon), dodge table (headless) | 09 moves `KNOWN_FLAGS`; the n36 verdict (CB-02 follow-up if asked) |
| 2 Thu 12-03 | CB-03 flags + tests, merged by evening; `enemies.json` frozen | kinds kite (after 04's AI-11); CB-08 contractor tell | CB-05 blade opening and electric lock | CB-12 analysis; tuning candidates | CB-14 part 1 fixes | 04 AI-11 kite lands |
| 3 Fri 12-04 | (CL-05 runs A-G at night, 02) | CB-09 bands proposal | CB-05 capture + score; CB-04 table and hooks | CB-12 (3) `--boss-tune`, re-measure | CB-13 `DamageReadout`; range plans | 02 CL-05 runs; mid-week page: C2, C3 |
| 4 Sat 12-05 | CB-03 analysis (B1-B5); CB-11 hand-off to 02 | CB-09 (5) `--threat-tune` if needed | CB-04 contrast, cap, `damaged.k`; robot strips | CB-12 (4) boss hit read | **CB-13 sign-off of `gtai.range-log/1`**; CB-14 part 2 fixes | 06 UX-11b schema to 03 |
| 5 Sun 12-06 | conditional CB-15 / CB-16 reader | CB-09 (4) final numbers for 04's attacks | blind judges on every flipped cell; register handoff | CB-12 (5) King's gang; CB-16 data if C3 | CB-14 measure after fixes | 02's curve page with 03's columns |
| 6 Mon 12-07 | buffer; final `type_ttk` on the integrated tree | CB-08 sync (22 to 14) | fight gate; takes for the page | CB-12 final tables into the docs | CB-14 finish | integration gate; final page: C1, C4 with takes |
| 7 Tue 12-08 | report; flips the owner approves (director) | report | report | report | report | owner verdict; director flips defaults, cleans `AppData\Local\Temp` |

- **Merge order each day.** A first (the seam, the flags), then C, D and E, and B last (it records what the others'
  evidence retires). Rebase on the integration branch every morning.
- **Freeze.** From A's CB-03 merge (Day 2) to the end of CL-05's runs (Day 3 night), `enemies.json` changes wait or go into
  a commit the CL-05 manifests name. That covers B's `--threat-tune`, E's `--foe-dodge` and A's CB-15.
- **Shared files.**
  - The flag registry after 09's move, and the dev entries' lists: insert next to related flags; the director union-merges.
  - `enemies.json`: A, B and E write different keys, and 04 writes its own. Rebase before merging.
  - `signature_kills.json`: C writes view keys in two blade rows only.
  - `tools/debt/baseline.json`: `node tools/debt/merge_baseline.mjs`.

## 5. Cross-area interfaces

| area | 03 needs | 03 gives | shared files and the rule |
|---|---|---|---|
| 01 narrative-quests | which acts and quests host King and Servo; the difficulty per act | measured boss numbers and envelopes (CB-12); the mission weapon stays a strong counter on robots (01's ask, consistent with the n35 verdict) | `bosses.json`: 01 may append one row; 03 edits numeric fields of existing rows; `rivet_repair_delay_s` stays the owner's |
| 02 core-loop-economy | CL-01 `--entry-flags` and CL-02 `pacing.mjs` (03 builds no batch tool); CL-05 running arms F and G on Day 3; the target curve (call 5) | CB-03's arms by Day 2 evening; the `enemies.json` freeze for CL-05; CB-09's kinds table for pricing (`gauntlet.json` `cost`); 03's columns for the curve page | `tools/gauntlet/*` are 02's; `gauntlet.json`, `survival.json`, `targets.json` are 02's |
| 04 ai | AI-11 `--bot-style=kite` (Day 1); behaviour fixes for kinds outside the bands; the 7 dots and signature waivers | threat bands and tables (CB-09); final damage for `pistol_whip`, `rifle_butt` and `city.round_damage` (by Day 5) | `enemies.json`: 03 owns `hp`, `resist`, `plate_ignore`, `light_floor`, `shield_front_mult`, `rear_mult`, `boss_floor`, telegraph times and the `weapons` numbers; 04 owns `signature`, `squad`, the movement fields and its new melee rows (03 sets their damage). `foe_walker.gd`: 03 only the cannon's landing point |
| 05 graphics-art | silhouettes (4); the war machine's blunt-death crumple (one death cell at 2) when it has a slot | GA-03 and GA-04 are 03's this week (director): `robot_jolt.json` and the blade-opening view keys in `signature_kills.json` are 03's, superseding 05's section-5 line on those keys; jolt weights freeze on Day 4 | character sheets are 05's; 03 changes view code, never PNGs |
| 06 frontend-ux | UX-11 `RangeLog` and the plan runner; `RangeRead` delegating to `DamageReadout` | `DamageReadout`; the `gtai.range-log/1` sign-off with its conditions (CB-13) by Day 4; the range plans; whether human hp changes (no change this week without the owner; hudfx's call 3) | `project/dev/range/*` is 06's; the `damaged` signal keeps its 5 arguments |
| 07 vehicles-city | the car rows on the CB-13 seam | 03's consent to the seam (lands Day 1); the time-to-wreck envelope as proposed (pistol 12-20 rounds, machine pistol and Gatling 2-4 s, shotgun 5-9 shells, plasma 3-6 bolts, one rocket); `car_blast` and `car_ram` untyped for resist like ghost moves, read as blast and blunt for deaths; no car `light_floor` (pierce 0.5 already gives the 16-round pistol) | `damage_resist.gd` is 03's; `vehicle_combat.json` is 07's, numbers editable by 03 |
| 08 performance | the fight-gate method | per-hit view work inside the fight gate's A/A floor (CB-04); new kill keys registered in tables (FightWarm) | none |
| 09 code-health | the `KNOWN_FLAGS` move on Day 1; a home for the dev entries' lists (`gauntlet.gd` 288 lines) | each new flag with a retirement trigger; the bars moved out of `evidence/` (CB-01) | the flag registry |
| 10 audio-feel | a resisted-hit cue keyed on `damaged.k` of 0.5 or less; the stomp tell cue at 1.0 s if C1 picks the floor | stable signals: no rename of `damaged`, `wounded`, `kill_landed`, `struck`, `deflected` | `StageAudio`, `HitCues` are 10's |

## 6. Calls for the owner

Not repeated here: the n36 verdict page already carries several calls this plan feeds.
- Soften's two calls: the Gatling on armour, and whether 11.53 s on the war machine's front is too soft. 03's figures for
  them are in 2.3; CB-02's follow-up applies the answer.
- hudfx's call 3: bars over 2-hp humans, which touches the hp fact in 2.3.
- n36-tells' minimum dodge window.

| # | call | options | recommendation | show on the page |
|---|---|---|---|---|
| C1 | **The wave-5 war machine (one call with 02's call 4).** On int-n36, 9 of 20 street and 8 of 20 yard seeds die at wave 5; its hits exceed the 30 % boss floor; since n36 a pistol kills its front from range in 11.5 s while its cannon never hits a walking player | a) Fix the loop first (02): boss intel and a guaranteed counter card before boss waves; the machine as tuned. b) a) plus 03's encounter arm: stomp and cannon at the boss floor (30 HP, 1.0 s tell) and a cannon that leads a moving Rivet. c) Space the bosses: the first war machine at wave 7 (02's arm D). d) Keep the wall and lower the average target to about 7 | **a), plus the lead from b)**. Take the floor too if CL-05 finds the encounter over the rail, by 02's decision rule. The lead answers a hole n36 opened, whichever way the loop goes | CL-05's per-arm table (S(5), wave-5 HP, killers), kinds dmg/min per arm, a wave-5 take per arm, a kite take with and without the lead |
| C2 | Register: decisions apart from debt | A: one waiver count. B: a `decided` state citing its decision line (patrol peek parked, rocket still off, siege off); the burn-down counts debt only | **B** | the three lines and their decisions |
| C3 | Bosses in the damage-type system | A: no; the punish windows are the counterplay. B: one weakness each, no resistances, shown by the pips; King's gang takes the thug's row. C: full rows like the armoured robots | **B**, after the CB-12 baseline | the baseline table and the boss hit-read strips |
| C4 | Weapon niches beyond soften's Gatling call | A: no change this week (report only). B: robots weak to electric (the baton and electro gun become the anti-machine tools; today the baton is slower than the claw on every robot). C: trim the plasma rifle's lead on robots | **A** this week, B next | CB-01's niche table |

## 7. Out of scope / later

- Silhouettes and the war machine's blunt-death crumple art (05). Signatures, dots, the siege, the shield robot's movement and
  `--bot-switch` (owner: off) (04).
- The range scene and its shell, menus, bars, numbers, settings (06); Rivet's hit tone and shake (10).
- The batch, pacing and economy tools and targets (02); the city block lag (08); flag retirement (09); placing King and Servo
  in quests (01).
- New enemy kinds, humongous enemies (the owner's say), Mulroney's fight design, any 3D.

## 8. Builder briefs

Paste the common block, then the lane block. Replace `<...>` with what the director assigns.

### Common block (every lane)

```text
You are a builder (Opus) for RTAI: Uprising, repo C:\Users\kazda\kiro\gtai (internal id gtai), in your own git worktree
<SLOT> on branch <BRANCH> from <BASE> (main after the n36 merge). Your items are CB-xx in
docs/week/2026-12-01/03-combat-balance/PLAN.md: read section 3 for each (why, change, bar, tests, risk) and section 4 for
your write set. Read AGENTS.md and STANDARDS.md sections 5 (DAT), 7 (SIM) and 15 (TST); STANDARDS wins. Read the n36
reports your items cite (docs/day/2026-12-01/n36-*/REPORT.md).

Setup. A fresh worktree has no native DLLs and no godot-cpp: copy godot-cpp from the integration worktree, run
`cd native && scons platform=windows arch=x86_64 target=template_debug`, then `--import` once. Never copy old DLLs. Set
GODOT_BIN. 09 moves KNOWN_FLAGS out of boot/launch_args.gd on Day 1 morning: rebase on that before adding a flag, and add
it where the move puts the registry and to the dev entries' lists.

Rules. Stage per path and commit with `git commit -- <paths>`; never `git add -A/./-u`, `git stash` or `reset --hard`.
Commit each item as it lands, each new .gd with its .uid. Type everything; Log, not print; no global RNG; sim code steps on
SimClock.TICK_DT. Files about 200 lines (hard stop 300; gauntlet.gd is at 288), functions 40 lines or fewer. JSON tables keep
sorted keys and the canonical format; never .tres balance data. Every behaviour change ships behind a launch flag whose
before arm reproduces the merged tree; a default flips only after the bar passes and the owner agrees (the director flips
it). The bars in the plan are fixed: never move one; report MISS with the numbers. Windowed Godot runs on the secondary
screen (`--position 0,1440`); one Godot at a time from your lane; long batches honour their pause file. Delete raw .avi files
after encoding; takes go to C:\Users\kazda\kiro\gtai-masters\cb\<lane>\ with a frames.json. Write only inside your write
set; anything else goes under NEED director.

Gates. Every commit: `node tools/lint/lint.mjs` and `node tools/tests/run_unit.mjs --changed`. Before handover: the full
`node tools/tests/run_unit.mjs`, `node tools/tests/run_scenarios.mjs`, `node tools/enemy/register.mjs --check` (when you
touched enemies, the register, kills or reactions), `node tools/mutate/mutate.mjs --file=<each new or changed logic .gd>
--max=20` (quote killed/(killed+survived), list survivors), and `node tools/evidence/cites.mjs <your REPORT.md>`. Name every
re-pinned test and why.

Blind judges. Any react cell or judged stage you claim as retired is confirmed by at least 2 of 3 fresh blind judges on the
before/after pair, each in its own shuffled order (the n35 judges protocol). If you cannot start judges, list the cells
under NEED director.

Play. Before reporting, run quest 1 (res://boot/quest1.tscn), the gauntlet with --pick-view
(`node tools/dev/run.mjs gauntlet --windowed --pick-view --seed=<n>`) and the shooting range
(`node tools/dev/run.mjs test_menu --windowed`, Shooting range) on both arms of your flag, and say in 3-5 sentences how it
FEELS. Gameplay first; colour and small FX values are the director's call.

Report. docs/day/<YYYY-MM-DD>/cb-<lane>/REPORT.md; if the harness blocks the write, return the whole text as your final
message and the director saves it. Sections: header (branch, slot, base, builder, hours, commits); In short; What a player
feels; one section per item with its measured table, each bar PASS or MISS, evidence paths; Takes; Tests, lint, mutation;
Flags (name, default, before arm, retirement trigger); DECISION and MEASURE lines added; Register handoff; NEED director;
Calls for the owner (options, recommendation, the still or take to show); Next steps.

Decisions. Append to docs/decisions.md only, never edit older lines:
`- [YYYY-MM-DD] DECISION cb <lane> CB-xx: what was chosen, why, what was rejected.` and
`- [YYYY-MM-DD] MEASURE cb <lane> CB-xx: arms, seeds, numbers, evidence path.`
```

### Lane A, `cb-armour` (CB-01, CB-13 seam, CB-03, CB-11; conditional CB-02 follow-up, CB-15, CB-16 reader)

```text
Goal. One damage factor seam on Day 1, the TTK bars in the tool, and the war machine's encounter arm ready for 02's CL-05
by Day 2 evening.

Read first. docs/day/2026-12-01/n36-soften/REPORT.md, evidence/n36/soften/README.md, bars.md and ttk.json;
project/features/combat/damage/{damage_resist,type_hint}.gd; project/dev/enemy_ai/type_ttk*.gd;
project/features/combat/squad/{foe_walker,rocket_lead}.gd; docs/bosses/king.md lines 20-35; 02's PLAN CL-01, CL-02, CL-05;
07's PLAN VC-03.

Day 1. CB-13 seam: DamageResist.factor(row, weapon, plate), pure, called by scale(); a grid test shows scale() unchanged
over 18 weapons x 12 kinds x front/rear, floor on and off; tell 07 it is in. CB-01: TypeTtkBars v2 reprints the 42 S2 PASS
lines from evidence/n36/soften/ttk.json + base-ttk.json, plus the flank and counter-ratio checks and the niche table.
If the n36 verdict changed soften, apply CB-02's follow-up now so CL-05's base has it.
Day 2. CB-03: boss_floor block + --war-stomp=floor, war_cannon.aim_lead + --war-lead=on, tests; merge by evening; from then
until CL-05's runs end, no enemies.json change. Give 02 the exact --entry-flags strings for arms F and G.
Day 4. Read arms F and G with pacing.mjs --baseline=A and kinds tables (average, kite): bars B1-B5; takes.
Day 5. CB-11: hand 02 your columns. Conditional CB-15 (call C4), CB-16 reader (call C3).
Never: change the humans', thug's or gunner's rows, siege, --bot-switch, or where the pip is shown.
```

### Lane B, `cb-threat` (CB-09, CB-08)

```text
Goal. Know what every kind does to a brawling, an expert and a kiting player; set the final damage of 04's new attacks;
keep the register honest (22 to 14 with lane C's evidence).

Read first. evidence/n35/coverage/kinds/base/kinds.md; tools/gauntlet/kinds.mjs and kinds_agg.mjs; 04's PLAN AI-02, AI-08,
AI-11; docs/day/2026-12-01/n36-tells/REPORT.md (contractor re-measure); tools/enemy/{stages,merge,register}.mjs;
docs/enemies/pipeline.md.

Day 1. Keep-alive: Fighter.hp_floor + --rivet-floor in the gauntlet and survival dev entries (through a small helper:
gauntlet.gd is 288 lines); the result names it; a test. At night: kinds brawl and expert, with and without the floor.
Day 2. Kinds kite (after 04's AI-11 lands). Contractor tell_stills re-run (CB-08).
Day 3. Bands proposal in docs/enemies/pipeline.md; out-of-band list for 04 with numbers.
Days 4-5. Final damage for pistol_whip, rifle_butt and city.round_damage once 04 lands them (brawl + kite measured);
--threat-tune for out-of-band kinds in 03's fields (after CL-05's freeze), re-measured.
Day 6. After lane C's scores merge: overlay, --sync, --update; the decided state if C2 is B. Report the human hp fact.
Never: add a waiver, loosen a stage bar, or use keep-alive runs for death-wave or HP bars.
```

### Lane C, `cb-react` (CB-05, then CB-04)

```text
Goal. The 14 execution openings read (8 waivers), then robot hit answers that say what the hit did (effective at least 2x
resisted, one cap, one factor).

Read first. docs/day/2026-12-01/n36-react/REPORT.md, n36-routes2/REPORT.md (W3 framing); evidence/n36/register/scores_n36.json;
project/features/combat/kills/{kill_split_halves,kill_shock_fx,electric_chassis,brutality_hook}.gd;
project/features/combat/react/{robot_hit_answer,machine_jolt}.gd; project/features/characters/cast_far_card.gd;
project/features/combat/squad/{foe_war_card_view,foe_turret_card_view}.gd; 05's PLAN GA-03 and GA-04 (withdrawn; their
design is yours).

Day 1. Re-measure the 14 cells on the merged tree:
  node tools/fight_n33/react_matrix.mjs --label=cb-exec-before --ppm=64
    --kinds=patrol_cop,contractor,swat,riot_cop,rocket_trooper,appliance_warden,robot_thug,robot_gunner
    --weapons=katana,plasma_sword,electro_baton --out=build/cb/react/exec-before
Days 1-3. CB-05 --execution-open: view keys on the two blade rows (never GibSim inputs), the electric lock breaks; capture
the same set with --game-flags=--execution-open=on; score; blind-confirm; scenarios show quest 1, the prologue pilot and the
replay unmoved.
Days 3-5. CB-04 --robot-jolt: robot_jolt.json + schema, RobotHitAnswer and MachineJolt read it, listen to damaged (amount,
k), the per-robot per-tick cap, no hit-cell swap for the war machine and sentry under the flag; the peak-displacement probe
(effective at least 2x resisted on sentry, shield robot and war machine with the pairs in CB-04, at least 1.5x plain on
thug and gunner); robot matrix rows re-run (no cell below 2); fight_gate on the flag. If lane D's boss hit-read strips show
a cell under 2, extend robot_hit_answer.gd to boss bodies (it answers machine fighters only today).
Register handoff: every waiver your scores retire, with the scores path; lane B syncs the register.
```

### Lane D, `cb-bosses` (CB-12; CB-16 data if C3 is B or C)

```text
Goal. Know where King and Servo stand on the merged tree, bring both inside their envelopes behind --boss-tune, and make
every hit on a boss read.

Read first. docs/bosses/king.md and servo.md; docs/decisions.md lines 726-728 and 784-787; evidence/{king,servo}/
boss_numbers.mjs and the it22 boss-numbers.json files; project/data/tables/{bosses,servo}.json;
project/features/bosses/{boss_fight,boss_bot,boss_bot_read}.gd; project/dev/arena/arena_game.gd (--bot=boss).

Day 1. tools/bosses/numbers.mjs through tools/lib/godot.mjs; the 60-fight baseline at 1-2 jobs; SCRIPT ERROR count; a table
against the envelopes. Anything broken: report it and fix it before tuning.
Days 2-3. Tuning candidates as data rows under --boss-tune=on; n = 10 per bot per candidate; stop at the first candidate
inside every bar.
Day 4. Boss hit read strips (pistol, machine pistol, chainsaw, katana, rocket on King and Servo, 64 px/m, scored 0-3);
under-2 cells get the robot answer on the boss body with lane C.
Days 5-6. King's gang TTK; CB-16 data if C3 is B or C; final tables into the docs' Measured sections.
Never: lift the 30-HP floor, change a repair delay (the owner's n7 picks), or touch quest staging (01).
```

### Lane E, `cb-melee` (CB-14; CB-13 readout and sign-off)

```text
Goal. Close melee registration both ways, and give 06's range one damage factor and a signed-off log schema.

Read first. tools/melee/blade_volume.mjs (header), evidence/n34-reach/n34-base/table.md, evidence/n31-melee/02-sweep/
guard-2.md, docs/decisions.md lines 1662-1669, 1701 and 1759; tools/gauntlet/foe_sidestep.mjs; project/dev/foes_n32/
foe_sidestep.gd; project/dev/range/{range_post,range_read,range_squad}.gd; 06's PLAN UX-11.

Day 1. Baselines: blade_volume, five weapons x 8 facings (afternoon GPU slot); the dodge table for claw, riot baton, shield
shove and lunge, warden pole and stomp ring (headless).
Day 2. Player-blade fixes (a flag if the hit test changes).
Days 3-4. DamageReadout through lane A's seam, its grid test; the range plans under evidence/cb/range/; RangeRead
delegating (06's file: with 06's OK); sign off gtai.range-log/1 by Day 4 with the conditions in CB-13.
Days 4-6. Enemy-melee fixes behind --foe-dodge=fit (enemies.json changes only after CL-05's freeze); re-measure; guard rail.
```
