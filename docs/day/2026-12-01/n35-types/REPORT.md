# RTAI n35, lane types: report (2026-12-01)

Branch `n35-types`, slot `gtai-wt/n23-street`, head `6598b600f` (includes a merge of int-n35, `7284a7e3a`). Builder: Claude sub-agent (Opus),
about 290 min (23:06-03:57). The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final
message here, condensed. Takes `C:\Users\kazda\kiro\gtai-masters\n35\types\` (`frames.json`); TTK `evidence/n35/types/ttk.json` + `ttk.md`.

**Status:** T1-T5 landed; `--damage-types` defaults on. All 19 TTK bars pass, re-measured after the merge with the shipped cadence. Full unit after
the merge 5160 passed, 0 failed; scenarios 68 ran and passed (rig_stress timing CONTENDED, not judged). No digest moved; quest 1, native sim and
parity unchanged.

## What a player feels
The right weapon kills a robot several times faster: shield robot front, plasma sword 8.93 -> 0.68 s (two swings; types off the same two swings
take 1.2 of its 10 hp); war machine front, chainsaw 20.5 -> 3.6 s; sentry front, chainsaw 12.8 -> 1.2 s; thug, chainsaw 2.5 -> 0.9 s; gunner,
katana 1.0 -> 0.6 s. Light guns on armoured fronts get worse: pistol on a sentry front 13.9 -> 28.8 s; the pistol times out on shield robot and
war machine fronts. The starting claw keeps its old time on the thug and the war machine. No strong melee weapon got weaker.

## Items
- T1 `damage_type` on every row in `weapons.json`, `melee_weapons.json`, `rivet_melee.json` (claw slash, claw shock electric), `combat.json`
  (assault-rifle pierce); schemas. `DamageTypes.of_weapon` reads the tables (contract kept; stub `MAP` removed). Hand cannon blunt; `burn` is
  fire. Ghost moves typed (stomp, stomp_wave, ram, deploy_tonnage blunt; dent_blast blast) for deaths, but never resisted
  (`resisted_type` returns none for them). `assault-rifle` is the id its rounds carry.
- T2 `resist` / `plate_ignore` on `enemies.json` rows; `DamageResist.scale` replaces `MeleeLethal.damage_scale` at the one damage entry point;
  applied once, clamped 0.1-4.0, amount taken = amount reported. Final: thug rend 3; gunner slash 1.5; sentry and war machine rend 3 with rend
  skipping the plate; shield robot plasma 2.5 with plasma skipping the plate. Humans have no row (identical off and on). The brief's starting
  values (claw slash 0.3-0.8) made the wave-5 war machine unkillable with the starting claw (4 of 5 average-bot seeds that beat it off died on);
  retuned.
- T3 `TypeStagger`: an effective hit (k >= 1.5) holds a robot 12 ticks (0.2 s) with the physical hold; the next stagger waits for the robot's full
  attack tell + 18 ticks (a held saw never cancels every wind-up). `TypeSparks`: resisted (k <= 0.5) a thin cream-and-ink ping 0.4 m; effective
  a cream starburst with ink rim and three chips 1.0 m. **The sparks draw at the sim contact point (on Rivet's blade/hands), not on the robot**
  (the drawn figures are wider than sim radii); they read at 64 px/m, small at 32. The stagger is not visible in the staged take (robots pinned).
- T4 `type_ttk`: every weapon x every kind, front and rear, 5 seeds, off and on -> `ttk.json` (`gtai.ttk/1`, `rows` on, `rows_off` before,
  face front|rear). Gauntlet average bot, 20 paired seeds (before the cadence merge): waves 1-5 unchanged (+0.57 HP, +0.06 s over 84 paired
  waves); waves 6-10 +3.4 HP and +2.5 s per cleared wave (13 pairs); late waves cleared 22 -> 14. The bot mostly holds the claw and light guns.
- T5 `--bot-switch` (default off): picks the carried weapon with the best k (double when the type skips the plate); a blade 2x the best gun wins
  even at range, so the bot closes in. First version: no change in 19 of 20 seeds; closing version -2.3 s but +8.3 HP per wave over 12 pairs and
  one extra death. Only 2 of 20 seeds carried two weapons into late waves, so this measures little. Off so other lanes' baselines do not move.

## Takes
`staged_saw_plasma_robots_{on,off}_32.mp4` (best: chainsaw on a thug, plasma on thug / gunner / shield robot / war machine; the shield robot dying
in two plasma swings is the clearest difference); `still_saw_thug_64_off_top_on_bottom.png` (the bite star reads, at the saw grip);
`w10_s2_{on,off}_32.mp4` (gauntlet seed 2 wave 10; the bot fights mostly in untyped ghost forms, so on and off look alike). `gauntlet_take.mjs`
stops at 7620 frames (127 s, recording exactly 4.85 GB every time, likely a size cap), before wave 6; no pistol-pinging-a-sentry shot.

## Tests, lint, mutation
New `test_damage_resist`, `test_type_stagger`, `test_type_sparks`, `test_bot_type_pick`; `test_damage_types` extended (exact numbers, a resisted
and a weak case, the clamp). Lint on every commit. Mutation: `damage_resist.gd` 20/20, `type_stagger.gd` 19/20, `damage_types.gd` 6/6,
`bot_type_pick.gd` 19/20, `type_sparks.gd` 1/20 -> 10/19 (later tests not re-scored).

## Re-pins, flags, DECISION lines
11 armour test files set damage types off in `before_all` to keep testing armour (`test_arena_squad`, `test_claw_rake`, `test_foe_shield`,
`test_foe_turret`, `test_foe_walker`, `test_gauntlet_bonus_apply`, `test_kerf_boss_cap`, `test_melee_lethal`, `test_ohm_short_circuit`,
`test_overkill_carry`, `test_tonnage_crack`). Flags `--damage-types` (on), `--bot-switch` (off). DECISION lines T1, T2, T3, T4 flip, T5, ghost types.

## NEED director
- `project/features/combat/squad/foe_armor.gd` `impact()`, the `mind.shield.block_tick = arena.tick` line (~:24): skip it when
  `DamageResist.on() and DamageResist.ignores_plate(h.archetype, DamageTypes.resisted_type(weapon))` (a plasma hit goes through the shield
  robot's plate but it still plays its block).
- `project/features/player/melee_lethal.gd:95-101` `damage_scale` has no callers now.
- `project/dev/fight_n33/gauntlet_take.gd:67` `_track_rivet` dereferences the session after the gauntlet exits (nil), failing takes with `--from>0`.

## Calls for the owner
1. Waves 6-10 are harder for a player who never switches (about +3.4 HP and +2.5 s per wave, fewer late waves cleared): the advantage you want,
   or should light guns lose less against armoured robots?
2. Should the gauntlet bot switch by default (`--bot-switch`)?

## Next steps
Anchor the sparks on the drawn robot card; a seed with two weapons early to re-measure switching; re-run the waves batch after the cadence merge;
re-score `type_sparks.gd`.
