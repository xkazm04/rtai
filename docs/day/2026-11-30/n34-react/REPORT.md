# n34 react: report (builder, slot n23-controls, branch n34-react, base 2e64c1baf)

Films and stills: `C:\Users\kazda\kiro\gtai-masters\n34\react\` (`frames.json`, best first). Evidence: `evidence/n34-react/`.
Commits on `n34-react`: `7cb59fb10` (items 1-5 + probes), `1e5b7ec47` (decisions, evidence, report), `024c3188c` (saw stun stands aside), `db23db723` (test pins). Nothing pushed.

## What landed (item, before -> after)

| # | Item | Before | After | Honest read |
|---|---|---|---|---|
| 1 | Riot block weighed by weapon (`--block-weight`) | one 0.30 m slide for every weapon | pistol 0.30, shotgun 0.66, rocket 0.96 m (3 distinct, 3.2x heavy:light); gatling 0.21, gloria 0.42, katana 0.54 | Bar met on the numbers (test `test_shield_block`). Seen: katana on a riot cop now drives him back clearly harder (still, top before / bottom after). Gloria (1.4x) is only a little more; the **pistol is unchanged by design**, so a pistol block still reads weak. Hand cannon and rocket then go to the knockdown family, as before. |
| 2 | Chainsaw bite (`--chain-bite`) | star at chest, 0.84 m across; the cop stays upright aiming through the grind | star on the saw bar (1.4 gun heights, was 3.0), 0.6 size; stagger once per 36 ticks and the grind's own stun no longer redraws over it | **Seen on the matrix:** patrol cop doubles over for the whole grind, SWAT flings his arms (both 1 -> 2); riot cop leans slightly; contractor and rocket trooper do not react (foes card pose). Found on the way: the saw row's `stun_ticks 16` made `state_family` replay the stun family over every wound, so my first stagger never drew (pixel diff of the cop = 0). 3 unit tests. |
| 3 | Assault rifle shove (`--rifle-shove`) | 0 m, 0 ticks on every human (0 of 5) | 0.20 m, 6 ticks on 5 of 5 humans = the pistol's recipe | Bar met (first contact on surviving humans: 5/5 matrix cells, 100 % in `test_bare_shove`). Hook in `arena_projectiles.gd` is 2 lines + `BareShove`; `fight_shove.gd` untouched. |
| 4 | Rocket ring and shards (`--blast-ring`) | ring and slabs at the full 3.5 m splash (224 px across at 32 px/m) | 0.6 of it (134 px; 36 % of the area) | Seen in the 32 px/m take: the ring is clearly smaller, the cluster beside it reads. **The bar "hidden frames 6 -> <= 2" is NOT measured**: counting cop-blue pixels in the blast crop gave the same visible count in both arms (the bodies already draw over the ring in this take), and my ring-area pixel count broke on the scrolling camera. Do not read this item as proven beyond the geometry and the film. |
| 5 | Blocked swing on a riot cop drawn by a wave card | `apply()` skipped a victim without a rig: no sparks | sparks for the blocked melee swing (`RiotCardShield.swing_block`) | Plate probe, 10 seeds x up to 9000 ticks: **93 plate hits, all on full rigs, 93 answered with a block, 0 on cards, 0 skipped**. So the 0-skipped bar holds on organic play, but the card case was never reached; it is pinned by 2 unit tests only. |
| 6 | Reaction matrix | 86 of 140 cells under 2 (reconstructed from after-03v + 03x-a) | **69 of 140** (reaction mean 1.34 -> 1.46) | **Bar of <= 60 MISSED.** By eye: rifle on patrol/SWAT/contractor 1 -> 2 (3), thug and gunner under the 03u jolt on six light guns 1 -> 2 (12), chainsaw on patrol cop and SWAT 1 -> 2 (2). Shield robot, war machine, turret, rocket trooper and the riot cop light-gun cells stay under 2. |

Robot cells: I re-scored thug and gunner (pale flash, tip, sparks, return: 2). I did not touch the contractor/rocket trooper pop back to aim (foes' card pose; see NEED).

## Takes and how it feels
- Rocket on a cluster, gauntlet `--pick-view`, wheel controls, 32 px/m, 1080p60, seed 1, granted launcher, both arms 1800 frames, tick-matched: `rocket_32_ring_before_after.mp4` (3 s cut of two blasts, crop 2x) and the 6-frame strip. It feels lighter: the white spike ring is no longer a wall; the grey slabs still fly. The first two frames still cover the middle of the cluster.
- Stills at 64 px/m (matrix cells, before over after): katana on riot cop, gloria on riot cop, rifle on patrol cop, chainsaw on patrol cop. Riot cop vs shotgun is not shown: the shotgun is not a gauntlet weapon; the weight is proven by the test numbers only. The rifle and riot cells are lab cells, not play (the gauntlet never hands out the rifle).
- No take of the chainsaw in the gauntlet (time): chainsaw evidence is the 64 px/m matrix cell only (`chainsaw_bite_64_before_over_after.png`).
- Raw .avi deleted after encoding; the 325 MB full takes were deleted after the cut.

## Tests, lint, mutation, digests
- New tests: `test_shield_block` (7), `test_bare_shove` (5), `test_saw_bite` (5), +2 in `test_react_card_block`, +1 in `test_blast_flame`. `run_unit --changed` selected the full suite: 4931 passed, 2 flaky-then-pass (`test_audio_driving`, `test_rivet_strip_warm`), 2 failed on purpose and re-pinned (below).
- Lint: all 19 checks pass over 2574 files on the committed snapshot.
- Scenarios (all 68) pass; **quest 1, the city replay, parity digests did not move**.
- Digests moved on purpose: `test_pressure_takes` guard6 arrival gap 9 -> 8 and blade6 18 -> 17 ticks (rifle shove moves a shooter). `test_gun_knock` length assertion loosened (gloria block 0.408 s vs 0.4). No scenario, replay or golden re-pinned. DECISION lines: 6 in `docs/decisions.md` (2026-11-30, `react n34 ...`).
- Mutation (`mutate.mjs --max=20`, mapped tests, at the committed head): `shield_block.gd` first run 14/(14+3) = 82.4 % (survivors: the length clamp and `weapon_for`'s null-rig guard), pinned with 2 tests, rerun **17/17 = 100 %**; `bare_shove.gd` **12/(12+2) = 85.7 %** (1 invalid). `melee_wound.gd`, `react_limp.gd`, `blast_ring.gd`, `riot_card_shield.gd` additions not mutated (time).
- Flags added (all default ON, `=off` is the before): `--block-weight`, `--chain-bite`, `--rifle-shove`, `--blast-ring`; debt baseline moved with `--accept-regression` (launch_args, take_lab, dev loc).

## What did NOT work
- Chainsaw on contractor and rocket trooper (foes card pose), riot cop (barely leans).
- Rocket "hidden frames" metric (above).
- The riot cop's light-gun cells (pistol, gatling, mp, rifle, plasma rifle) still read 0-1: the bearer has no drawn block cell, only a slide and a small tilt.
- `plate_probe` never produced a card-path hit.

## NEED director
- `project/features/player/melee_contact.gd:18`: `arena.wounded.emit(f, MeleeLethal.BLOCK)` loses the weapon; emit `combo.table.id` (and let `MeleeWound.hit_class_of` map it) and the held-weapon lookup in `ShieldBlock.weapon_for` can go.
- `project/features/characters/street_walker_hit.gd` / `street_hit_class.gd`: a drawn block cell for the riot cop (`shield` family has none; `LEAN` 0.15 rad is independent of weight, `street_walker_hit.gd:193-200`) is what the light-gun riot cells need.
- `project/boot/launch_args.gd`: the commit hook warned this conflicts with `n34-foes` (both append KNOWN_FLAGS); keep both sides.

## Calls for the owner
- Riot block: do light guns (pistol, rifle) deserve a visibly harder block than 0.3 m, given heavy ones now go 2-3x? Raising the pistol makes every riot fight sloppier; I kept it.
- Rocket ring 0.6 of the splash: keep, or go smaller (0.45) so the ring never overlaps a cluster at 3 m?

## Next steps
1. A drawn block cell for the riot cop (Codex edit, per weight class); then re-score the five light-gun cells.
2. Contractor and rocket trooper card pose after a hit (foes), so the saw and the guns read on them.
3. Shield robot, war machine and turret reaction under guns (not covered by the jolt).
4. Pixel-true rocket occlusion measure (render the blast layer hidden, diff on the victims' silhouettes).

## Minutes spent
About 175 (probes and matrix captures about 70, code and tests about 60, takes and read about 30, report about 15).
