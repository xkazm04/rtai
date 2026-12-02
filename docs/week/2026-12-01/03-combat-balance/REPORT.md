# Week 2026-12-02..08, area 03 combat balance: builder report (session 1)

The director saved this report from the builder's final message, because the harness refused the write. Branch `wk-03-combat`, last commit `e7cd0a21a`. The base is `int-week` `046385f62`, re-merged at `34b599e9f`. No owner picks have arrived, so every call builds its recommended option behind a flag that is off by default.

**Gate at `e7cd0a21a`:** lint, unit (5407, 0 failures), scenarios 68/68 with no digest changes, parity, selftest and the export audit all pass. Not done for any item: mutation testing, blind judges, fight_gate, takes, play sessions.

## Status

| item | status | commits | bar → measured |
|---|---|---|---|
| CB-13 damage-factor seam | DONE | `b8a0b55b3` | `DamageResist.factor` matches the n36 inline formula on 8640 cells (12 kinds × 18 weapons × 5 plates × 2 damage_k × types on/off × floor on/off). The `damaged` k equals `factor(plate met)` on 672 front and rear hits. 68/68 scenarios, no digest change. |
| CB-13 `DamageReadout` | DONE (range sign-off pending) | `912ce4d19` | Equals the `damaged` k on every TTK weapon × 12 kinds × front/rear, light floor on and off, blasts included. The wheel pip reads it, so the range and the wheel agree on every robot front. |
| CB-01 TTK bars in the tool | DONE | `69909ff6c` | Reprints soften's 42 PASS lines, 42 of 42 identical. War machine pistol, flank rear vs front: 0.87× (bar 0.6). Machine pistol vs the chainsaw counter: 1.88× (bar 3). Evidence: `evidence/week/03-combat-balance/cb01/bars.md` |
| CB-03 war machine arms | DONE as arms; B1-B5 waiting on 02's CL-05 | `4d82f8910`, `9fa76ac60` | Under the floor, no hit over 30 HP and no tell under 1.0 s; a floored stomp costs 30 HP after a 60-tick tell. With the lead, a walker at 6 m/s is hit; without it, he is not. |
| CB-04 robot hit answers | PARTIAL | `b71f6c9f4` | An effective hit gives at least 2× the kick of a resisted one, and at least 1.5× a plain hit on the thug and gunner (PASS, kick value in unit tests only). A held Gatling stays one blow under the cap. Not done: the pixel probe, strips, matrix rows, fight gate; MachineJolt does not read the table yet. |
| CB-05 execution openings | PARTIAL | `c0ee9d7f4` | Blade halves part by 0.12 m on contact ticks 0-2, then topple linearly. Off = n36. GibSim never reads the new keys. Not done: the electric-lock half, the 14-cell capture and judges. No waiver retired. |
| CB-08 register upkeep | PARTIAL | `357a9989e` | The `decided` state (call C2 B) is built; `register --check` reports 0 issues. Not done: the contractor `tell_stills` re-run and the 22 → 14 waiver sync. |
| CB-09 threat bands | PARTIAL | `77342134b` | `Fighter.hp_floor` and `--rivet-floor` work in the gauntlet and survival entries, and the result records the floor. The kinds tables are not run. |
| CB-12 bosses | PARTIAL | `78a88ce4d`, `7a7e09639`, `e7cd0a21a` | Runner, two bot fixes and the baseline below. |
| CB-14 melee registration | NOT STARTED | | |
| CB-11, CB-02, CB-15, CB-16 | NOT STARTED / conditional | | |

## Findings

**The boss bot was broken in two ways, both fixed in `boss_bot.gd`:**
- **It never drew a gun.** a01c1e530's holstered start added the tick-0 sidearm press to the other bots but not to BossBot. Before the fix it fired 0 shots, and King stayed at 0.904 of his health.
- **It deadlocked in phase 2.** After a respawn, rounding cover pushed it toward the edge and the edge rule pushed it back, forever. It now rounds cover on the inward side near the edge.
- **After the fix:** King, seed 1, human bot: downed at 92 s after 194 shots.

**Boss baseline** (`evidence/week/03-combat-balance/cb12/`, 0 SCRIPT ERROR):

| boss, bot | downed | mean | deaths | hit rates |
|---|---|---|---|---|
| King, human | 5/5 | 86.3 s | 1 fight with a death | all attacks ≤ 0.15 |
| King, stand | 5/5 | 92 s | 10 | coin fan 0.9, ram 1.0 |
| King, dodge | 0/5 | – | 0 | – |
| Servo, human | 4/4 | 135 s | 1 | rotor dash 0.43, drones 0 of 69 |
| Servo, dodge | 5/5 | 127 s | 0 | drones 0 |
| Servo, stand | 0/5 | – | 50 | – |

- The King dodge bot never kills King. That looks like a bot bug; check it before tuning King.
- Servo's drones land 0 times.
- One Servo run (human bot, seed 3) crashed natively (0xC0000005) right after "servo defeated", so it wrote no telemetry.

**Other findings:**
- **Blast pips:** the wheel pip used to read a blast through the plate, while the game skips the plate for blasts. The pip now reads `DamageReadout`, so rocket and nuke pips on armoured fronts changed to match the game.
- **Niche table:** the ray gun, not the plasma rifle, is the fastest weapon on 6 of the 10 robot cells, and beats the plasma rifle there.

## Flags (in `launch_flags.json`, all default off)

| flag | values | sim | retire |
|---|---|---|---|
| `--war-stomp` | off, floor | true | owner verdict |
| `--war-lead` | off, on | true | owner verdict |
| `--robot-jolt` | off, on | false | owner verdict |
| `--execution-open` | off, on | false | owner verdict |
| `--rivet-floor=<hp>` | number (dev) | true | keep (dev keep-alive) |

Arms for 02's CL-05:
- F = `--entry-flags="--war-stomp=floor"`
- G = `--entry-flags="--war-stomp=floor --war-lead=on"`

## Decision lines

- [2026-12-02] DECISION cb armour CB-13: one damage-factor seam, the pure `DamageResist.factor(kind, weapon, plate, damage_k)` / `factor_row(row, ...)`. `scale()` applies FoeArmor.impact, then the factor, multiplying in the n36 order; a grid test proves the result is equal. `DamageReadout` reads through the seam with the hit's real plate and death kind. The wheel pip reads `DamageReadout`, so a blast's pip shows that the blast skips the plate. Rejected: separate formulas in the range, wheel or car code.
- [2026-12-02] DECISION cb armour CB-01: these live in `dev/enemy_ai` (`type_ttk_print`): the n36 S2 bars, the niche table, and two report-only checks:
  - flank: light rear at most 0.6 × front;
  - counter: the fastest light gun at least 3 × the fastest other weapon.

  Rejected: bars in evidence scripts.
- [2026-12-02] DECISION cb armour CB-03, war machine arms (flags `--war-stomp` and `--war-lead`: kind arm, before off, sim true, retire on the owner's verdict):
  - `--war-stomp=floor` applies enemies.json `war_machine.boss_floor` (no hit over 30 HP, no tell under 1.0 s) to floored copies of its weapons at roster load.
  - `--war-lead=on` makes the cannon lead a moving Rivet with RocketLead.orbit at `war_cannon.aim_lead` 0.5, locked for the squad's aim-lock ticks.

  Rejected: editing the shared stomp and war_cannon rows; a linear lead.
- [2026-12-02] DECISION cb react CB-04: `robot_jolt.json` (`gtai.robot-jolt/1`).
  - **Kick:** extent × weapon-class weight × factor multiplier ÷ mass, capped at 0.26.
  - **Factor multiplier:** a resisted hit (k ≤ 0.5) gives 0.55, an effective hit (k ≥ 1.5) gives 1.25, a plain hit gives 0.85.
  - **Merging:** hits within 6 ticks add into one blow.
  - **Input:** the answer reads the `damaged` k.
  - **Drawing:** the war machine and the sentry keep their current drawing under the flag.

  Flag `--robot-jolt`: kind arm, before off, sim false, retire on the owner's verdict.
- [2026-12-02] DECISION cb react CB-05: the katana and plasma sword split rows gain the view keys `split_open_m` 0.12 and `split_topple_linear` 0.33. Only KillSplitHalves reads them, never GibSim. Flag `--execution-open`: kind arm, before off, sim false, retire on the owner's verdict.
- [2026-12-02] DECISION cb threat CB-08: the register gains a `decided` stage state. It must cite a dated decision line, is never counted as a waiver, and `--check` refuses one without its line.
- [2026-12-02] DECISION cb threat CB-09: a keep-alive `Fighter.hp_floor`, set by `--rivet-floor` (dev flag, sim true, kept as a dev keep-alive). It exists only in the gauntlet and survival entries, the result names it, and it is never used for death-wave or HP bars.
- [2026-12-02] DECISION cb bosses CB-12: `tools/bosses/numbers.mjs` replaces the evidence scripts. BossBot now draws its sidearm on tick 0 and rounds cover on the inward side near the floor's edge. Before: 0 shots and a phase-2 deadlock. After: King, seed 1, human bot, downed at 92 s.

## Needs
- **09:** confirm the `test_flag_registry` change: it now checks that every int-n36 sim row is still a sim row, instead of matching an exact list. Debt ledger lines were added for `boss_bot.gd` (+3) and `dev_loc` (+320, CB-01's three new dev files).
- **06:** make `RangeRead.k` and `rate` delegate to `DamageReadout.read(...)`. The `gtai.range-log/1` sign-off is pending until then.
- **07:** the seam is ready for the car rows: `DamageResist.factor_row(row, weapon, plate)`.
- **02:** run CL-05 arms F and G.

## For the owner
- **King:** the dodge bot never downs him (0 of 5). Check that before tuning King.
- **Servo:** his drones never land, in any run.

## Next
1. CB-04: the on-screen probe, the reaction matrix and the fight gate.
2. CB-05: the electric lock, the capture and the judges.
3. CB-14 baselines.
4. CB-09 kinds tables.
5. CB-12 tuning.
6. Mutation runs.
7. Plays on both arms.


# Session 2 (saved by the director from the builder's final message)

The full gate passes at `4c703d949`: lint, unit (5628, 0 failed), scenarios 70/70, parity, selftest and the export audit.

| item | status | result |
|---|---|---|
| CB-04 robot hit answers | MISS on the judged bar; flag stays off | See "CB-04" below |
| CB-05 execution openings | MISS; flag stays off | See "CB-05" below |
| King dodge bot | FIXED (`eb1ce86c4`) | See "King dodge bot" below |
| CB-14 baselines | DONE (baseline only) | See "CB-14 baselines" below |
| CB-09 kinds tables | PARTIAL | See "CB-09 kinds tables" below |
| CB-12 tuning | NOT DONE (diagnosis only) | See "CB-12 Servo" below |
| Mutation (10 sampled per file) | DONE | See "Mutation" below |
| 07 cars | DONE (`f0b50717b`) | Cars read armour through `DamageResist.row_from` and get their factors from `factor_row`. The private `_row` call and the duplicated clamp/floor are gone |

### CB-04
- `MachineJolt` now reads `robot_jolt.json`.
- **Probe:** the probe passes. At 64 px/m the card top moves (on vs off):
  - sentry: 38.5 vs 9.7 px;
  - shield robot: 36.8 vs 9.3 px;
  - war machine: 28.3 vs 6.2 px;
  - thug and gunner: 41.9 vs 16.5 px.
- **Judges:** 3 blind judges were shown both arms of 70 cells and marked 196 of 210 rows "same". Of the rest, 13 picked on and 16 picked off, and every pick was the right-hand take, which is position bias.
- Evidence: `cb04/judges.json`.

### CB-05
- **Baton lock:** a lock for the thug and gunner was added: a rigid jolt, then the fold starts halfway through the lock.
- **Blade cells:** the 11 blade cells read the same on both arms. With the flag off, all 11 already score reaction 2 from 2 of 3 judges, so routes2 W3 likely fixed them. Their waivers can be retired on the owner's call.
- **Baton cells:** 2 of 3 judges prefer the new take, but only 1 of 3 scores reaction 2.
- **Not built:** the rocket trooper's launcher drop.

### King dodge bot
- **Cause:** in phase 3, the bot pressed into a low cover box that ran parallel to its line of sight and fired into the box.
- **Fix:** the bot now steps round the box on its open side.
- **King, seeds 1-5:**

  | Bot | Downed | Time |
  |---|---|---|
  | dodge | 5/5 | 81.4 s |
  | human | 5/5 | 85.1 s |
  | stand | 5/5 | 92.1 s |

### CB-14 baselines
Blade swings drawn but missing a moving target, out of 14:

| Blade | Missed |
|---|---|
| claw | 2 |
| katana | 0 |
| chainsaw | 3 |
| baton | 1 |
| plasma sword | 0 |

Enemy melee hits against a sidestepping Rivet:

| Enemy attack | Hits |
|---|---|
| riot baton | 9/36 |
| thug claw | 13/51 |
| shield robot shove | 0/51 |
| warden shove | 9/36 |

- **Warden:** 5 of its hits are unfair, because its shove has no drawn width.
- **Shield robot:** its shove never lands, even on a Rivet standing still (0/34).

### CB-09 kinds tables
Damage per minute against the average bot (10 seeds):
- **War machine:** 157.8, still over the 120 band (it was 232).
- **Robot thug:** 4.92, just under the band's floor of 5.
- **Everything else:** inside the band.

With `--rivet-floor=1`, 3 of 20 runs tripped the freeze guard. The kite table is not built, because 04's kite style is not on int-week yet.

### CB-12 Servo
"Servo's drones land 0 times" was a counting bug: the drone hits land after the attack window closes. `numbers.mjs` now reports them on their own row.

Late drone hits over 5 fights per bot:

| Bot | Hits |
|---|---|
| dodge | 5 |
| human | 2 |
| stand | 147 |

A trial made the human bot miss 30 % of drone rings: drone hits rose to 72, but the fights ran 201.7 s with 17 deaths. The trial was reverted.

### Mutation

| File | Killed |
|---|---|
| `damage_resist` | 10/10 |
| `war_stomp_floor` | 6/9 |
| `war_cannon_lead` | 8/10 |
| `robot_hit_jolt` | 7/10 |
| `damage_readout` | 4/9 |

The surviving mutants are fallback defaults, a boundary case and field initial values. Evidence: `evidence/week/03-combat-balance/mutation/`.

## 07's questions
- **Typed blasts and rams:** `car_blast` and `car_ram` stay untyped for resistance, and are read as blast and blunt only for deaths. Typing `car_blast` as blast would double the explosion damage on any robot with a 2× blast weakness.
- **Gatling vs cars:** the gatling's 1.6 s to wreck a sedan is too fast. Recommendation, for 07 to apply: car pierce 0.5 → 0.4, which takes 40 rounds (2.0 s once spun up, 2.5 s from cold). The light guns don't move, because the light floor is 0.5. `test_vehicle_damage_types` needs an update for the pistol with the floor off.

## Decision lines (session 2)
- [2026-12-02] DECISION cb react CB-04: MachineJolt reads `robot_jolt.json` (`machine_tilt_deg` 10, `machine_push_m` 0.1 at gain 1; gain = kick / extent). 3 blind judges saw no reliable difference at 64 px/m (196/210 rows "same"), so `--robot-jolt` stays off. Rejected: flipping it on the probe result alone.
- [2026-12-02] DECISION cb react CB-05: baton-lock opening for the thug and gunner under `--execution-open`. With the flag off, the blade cells already reach reaction 2 for 2 of 3 judges; the baton cells reach it for 1 of 3. The flag stays off.
- [2026-12-02] DECISION cb bosses CB-12: BossBot's cover walk goes through `_unblock` and rounds cover on the open side. `numbers.mjs` reports late hits under the boss id on their own row. Rejected: making the human bot miss 30 % of rings, which needs the owner's call on bot fidelity.
- [2026-12-02] DECISION cb armour CB-13: 07's car armour reads `DamageResist.row_from` and `factor_row`. `car_blast` and `car_ram` stay untyped for resistance.

## Needs
- **04:** the kite bot style.
- **07:** the pierce 0.4 change.
- **Owner:** should the boss "human" bot miss Servo's drone rings?

## For the owner
- **Flags:** `--robot-jolt` and `--execution-open` both missed their judged bars and stay off.
- **Shield robot:** its shove never lands.
- **Blade waivers:** the 11 blade-kill waivers look ready to retire.


# Session 3 (saved by the director from the builder's final message)

The gate passes at `16f7c9633`: lint, unit (5791, 0 failures), scenarios 71/71, parity, selftest and the export audit.

1. **Shield robot shove: a probe bug, no game change** (`f59957d2b`).
   - The sidestep probe scored at the last wind-up tick. The slab only lands after its 15-tick lunge, so the probe recorded a miss every time.
   - The probe now steps through the lunge. Results:

     | Target | Hits |
     |---|---|
     | Standing | 17/17 |
     | Walking in | 5/17 |
     | Sidestepping | 2/51 |

   - The kinds table already showed 22.8 damage per minute against the average bot.
2. **CB-14.**
   - **Warden:** `--foe-dodge=fit` (default off) gives the warden's pole a drawn half-width of 0.2 m (`fc418e160`). Unfair hits drop from 5 to 0; sidestep hits stay at 9/36.
   - **Blade misses, re-measured** against the current hit model (`024163ebd`). Misses on moving targets, out of 14:

     | Blade | Misses |
     |---|---|
     | Claw | 2 |
     | Katana | 1 |
     | Chainsaw | 1 |
     | Baton | 0 |
     | Plasma sword | 0 |

   - **Why they miss:** every remaining miss is a target arriving 45-60 ticks late. A fix would lengthen the active window by 1-2 ticks, which changes combo timing the owner approved, so it waits on the owner.
3. **Waiver retirements, evidence only** (`92598c940`).
   - `cb05/scores_cb05.json` overlays the 11 blade cells at a median reaction of 2.
   - That retires 5 hit_react waivers: patrol_cop, contractor, swat, riot_cop and appliance_warden.
   - rocket_trooper, robot_thug and robot_gunner keep theirs.
   - The sync steps (22 → 17) are in `cb05/waiver-retirements.md`.
4. **Rocket trooper launcher drop: not built.**
   - The tube is already a separate piece, kicked at 2.7 m/s.
   - A stronger drop would move the gib-sim digests.
   - The weak read is the body's lock, not the tube.
5. **CB-12 King tuning: `--boss-tune` (default off).**
   - King's charge width goes from 2 to 2.6 m. The standing bot is now hit by the charge 0.58 of the time (was 0.25). The dodging bot is still hit 0 times. The human bot downs King in 84.7 s.
   - **Rejected:** a bigger slam leap and radius. The standing bot misses because it is dead or respawning during those attacks.
   - **Servo:** waits on the owner's call on bot fidelity.
   - **Merge note:** int-week brought back 07's private `_row` call. It is switched back to `row_from` (`2ec6e81e7`).

## Decision lines (session 3)
- [2026-12-02] DECISION cb melee CB-14: the sidestep probe now steps through the shield robot's 15-tick lunge before scoring. The shove was never inert; no game change.
- [2026-12-02] DECISION cb melee CB-14: `--foe-dodge=fit` applies enemies.json `foe_dodge_fit` at roster load, and the warden's shove row gets `hit_half_width_m` 0.2. Flag --foe-dodge (arm, before off, sim true; retire: owner verdict). Rejected: editing the shared shove row.
- [2026-12-02] DECISION cb bosses CB-12: `--boss-tune=on` applies bosses.json `boss_tune`. King's charge `width_m` goes from 2 to 2.6, which raises the standing bot's hit rate from 0.25 to 0.58 and leaves the dodging bot at 0. Flag --boss-tune (arm, before off, sim true; retire: owner verdict). Rejected: a larger slam leap and radius.

## For the owner
- **Blade active windows:** lengthen them by 1-2 ticks? Today the claw misses 2, the katana 1 and the chainsaw 1 of 14 late-arriving targets.
- **Servo:** should the human bot miss some drone rings? This is still open.
