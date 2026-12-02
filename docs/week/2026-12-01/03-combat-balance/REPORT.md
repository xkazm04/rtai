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
