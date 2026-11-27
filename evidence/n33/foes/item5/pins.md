# b27a pins (n33 foes item 5)

## n32 survivors (b27a1, commit 899b4cc79; proven by hand: fail on mutant, pass on HEAD)

| survivor | test | killed |
|---|---|---|
| `squad_fire_flags.gd:22` `dmg[0]` -> `dmg[1]` in the is_valid_float guard | `test_foe_shooters_flag` (bad first / bad second field leave `own_damage` alone) | yes |
| `squad_cover_hold.gd:27` `events = 0` -> 1 | `test_squad_cover_hold` (fresh hold `events == 0`) | yes |

## Mutate scores (`mut_*.json` hold the printed report)

- `squad_fire_flags.gd --lines=22 --tests=test_foe_shooters_flag`: killed 6 / (6 + 0) = 100%.
- `squad_cover_hold.gd --lines=27 --tests=test_squad_cover_hold`: killed 1 / (1 + 0) = 100%.
- `enemy_weapon.gd --max=20` (sampled 20 of 44) with test_foe_own_gun, test_foe_melee_arc, test_prologue_shotgun,
  test_foes_waiting_engaged: **killed 7 / (7 + 13) = 35.0%** (`mut_enemy_weapon.json`).

## enemy_weapon survivors

Gaps, pinned in `test_foe_melee_arc.gd` (commit c9ace6246: `test_a_row_with_only_required_keys_reads_the_optional_defaults`,
`test_body_behind_the_striker_measures_to_the_shaft_root`):

- :34 splash_damage absent default 0.0 -> 1.0; :35 `melee` default false -> true; :49 lunge_m and :51 hit_half_width_m
  absent defaults; :62 clampf floor 0.0 -> 1.0 (capsule starts at the striker). All killed on re-run
  (`mut_enemy_weapon_after.json`: those lines 8/8 killed, the :62 `* -> /` too).

Equivalent (member initializers that `read()` always overwrites for any real weapon; the table loader is the only
producer): :8 splash_damage, :10 relocate_after_shots, :11 aim_lead, :13 burst_gap_ticks, :14 cooldown_ticks (60),
:15 pellets (1; read() sets 1 when absent), :18 knockback_m, :23 lunge_mps. Hand-built `EnemyWeapon.new()` in a test
would see them, but no shipped path does; pinning them would test the initializer, not behaviour.

Re-run on survivor lines only (16 mutants, test_foe_melee_arc alone): killed 8 / (8 + 8); the 8 left are the equivalents.
Adjusted enemy_weapon score over the sampled 20: 15 killed / 20 = 75%, with the 8 equivalents excluded 15/(20-8) = 100%
of the non-equivalent mutants... (sample counted per line: 7 killed before + 8 newly killed; 5 equivalent in-sample are
a subset of the 8 above).
