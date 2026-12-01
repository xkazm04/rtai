# RTAI n36, lane soften: report (2026-12-01)

Branch `n36-soften`, slot `gtai-wt/n23-street`, head `415d2f465` (5 commits on `28ab137b1`). Builder: Claude sub-agent (Opus), about 3 h 45 min.
The builder could not write this file; the director saved its final message here, condensed. Films `C:\Users\kazda\kiro\gtai-masters\n36\soften\`.

**Status:** S1-S4 landed; `--light-floor` defaults on. All 42 TTK bars pass. Survival late waves cleared 9 -> 12 (the bar). Street unchanged
from n35. Full unit 5239 passed, 0 failed (1 known flaky); scenarios 68/68; no digest moved.

## What a player feels
A light gun held on an armoured robot front now kills it in about 10-11 s instead of never (the pistol timed out on the shield robot and war
machine). Survival seed 3 wave 5, pistol held, same ticks: n35 the war machine dies to the pistol 24.8 s into the wave; n36 after 16.4 s
(`still_pistol_t22_n35_left_n36_right_BEST.png`). The wheel pip says NORMAL for the pistol on the war machine, still POOR on the sentry and shield
robot. Counters untouched (3-15x faster).

## S2 a light floor, not a pierce retune
`DamageResist.light_floor`: a robot row's `light_floor` in `enemies.json` is the least whole factor (plate x resist) a light round takes ("light" =
`hit_class: light` in `weapons.json`: pistol, machine pistol, Gloria, shotgun; plus the quest assault rifle `QUEST_LIGHT`). Sentry 0.32 (was 0.125),
shield robot 0.42 (0.12), war machine 1.0 (0.375). `TypeHint` reads it; schema field; `type_ttk --floor=on|off`. Rejected retyping pierce (a ~1.0
factor on the war machine would put the gatling level with the chainsaw counter, speed up rears, and read EFFECTIVE / stagger at k >= 1.5).

| robot front (types off / n35 / n36, s) | pistol | machine pistol | Gloria |
|---|---|---|---|
| sentry | 13.92 / 28.82 / 11.12 | 9.43 / 18.83 / 6.53 | 12.57 / 25.37 / 9.77 |
| shield robot | 22.93 / timeout / 10.03 | 14.65 / 24.45 / 6.35 | 20.17 / timeout / 9.37 |
| war machine | 23.33 / timeout / 11.53 | 14.93 / 19.95 / 6.73 | 20.57 / 27.77 / 10.17 |

Counters unchanged (shield plasma 0.68 s, war machine chainsaw 3.58 s, sentry chainsaw 1.18 s); ttk_band passes every robot and face; only these
9 rows moved (humans and rears identical to n35).

## S3 waves batch (average bot, greedy, wheel, seeds 1-20, waves to 10; late = 6-10)
| | street off | street n35 | street n36 | survival off | survival n35 | survival n36 |
|---|---:|---:|---:|---:|---:|---:|
| late waves cleared | 16 | 13 | 13 | 18 | 9 | 12 |
| HP taken per late wave | 39.5 | 43.3 | 43.3 | 38.2 | 23.1 | 23.9 |
Street identical to n35 (the bot holds a light gun in only 4 of 20 seeds). `--light-floor=off` reproduces n35 byte for byte (street seeds 1-3).

## S4 takes
`survival_s3_w5_pistol_{n35,n36}_32.mp4`, natural play `survival_s3_w5_{n35,n36}_32.mp4`, `still_pistol_war_machine_n36_64.png`. Tools
`project/dev/survival/light_gun_take.tscn`, `evidence/n36/soften/take.mjs`.

## Checks
New `test_light_floor` (9); `test_foe_armor_types` expects 0.42 for the pistol on the shield front. Mutation `damage_resist.gd` new lines 18/20 (2
equivalent). Flags `--light-floor` (launch_args, gauntlet KNOWN_FLAGS + ON_OFF, survival KNOWN_FLAGS). Debt accepted twice. DECISION lines
"n36 soften S2", "n36 soften S3 flip".

## NEED director
Register `ttk_band` source -> `evidence/n36/soften/ttk.json`. `BotTypePick` (`--bot-switch`, off) does not read the floor.

## Calls for the owner
1. The machine pistol now beats the gatling on all three armoured fronts (war machine 6.7 vs 8.4 s; shield robot 6.4 vs 9.9 s): the gatling is a
   medium round left at n35. Should the gatling also lose less on armour, or stay worse there?
2. The pistol kills a war machine front in 11.5 s, faster than before types (23 s). Soft enough, or too soft for the tier-5 heavy?
