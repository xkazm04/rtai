# 05 Graphics, art: week report (session 1)

The builder could not write this file itself, so the director saved it from the builder's final message. Branch `wk-05-graphics`, last commit `cd12ee965`.

No item is finished end to end:
- The end-of-lane gate and reels were not run. The machine was above 80 % CPU, so the builder ran lint and the unit tests for each changed file instead.
- 09's flag registry reached `int-week` only after the session ended.
- 04's AI-02 strike timing has not landed.

## Items

| Item | State | Commits | Notes |
|---|---|---|---|
| GA-11 sheet census | DONE | `d6a10d734` | See "GA-11 census" below |
| GA-13 palette rows | DONE | `f82832ae5` | Blood is allowed on the HUD for `player_hit_tone`; vermilion gains `enemy_low_hp` |
| GA-18 weight table for 03 CB-04 | DONE (spec) | | Spearman 0.974 over the 14 ranged weapons (bar 0.8); the table is in the decision lines |
| GA-09 | PARTIAL | `572b2a7d5` | See "GA-09" below |
| GA-10 ArtVariants | PARTIAL | `9fdca266d`, `a6cdd7809` | See "GA-10" below |
| GA-06 melee reach at p55 | PARTIAL | `305890741` | See "GA-06" below |
| GA-05 plasma sword | PARTIAL | | Three concept stills for owner call C1; sheets not started |
| GA-07 / GA-18 roster packs | PARTIAL | | See "GA-07 / GA-18 roster packs" below |
| GA-19 close-range strikes | PARTIAL | `6be001d39`, `96c66dc41`, `cd12ee965` | See "GA-19" below |
| GA-22 icons | PARTIAL | | Eight drafts at 64 and 32 px; waiting on 02's icon names and sizes |
| GA-08 | NOT STARTED | | Needs a flag and 07's OK on the `PropCards` hook |
| GA-21 | NOT STARTED | | Waits for 07's Day 4 takes |
| GA-15, GA-16 | NOT STARTED | | Droppable |

### GA-11 census
- The tool is `tools/art/kind_sheets.mjs`.
- It finds 31 sheets for the contractor: n35's 30 plus n36's gib.
- The only dead art is Rivet's five old `d5/portraits` files.
- The per-lane lists are in `evidence/week/05-graphics-art/census/`.

### GA-09
- **Live bug fixed:** the cover ink drew nothing while Rivet held a gun. His equipped sheets are BC7, and Godot can't read a region of a compressed image. The fix comes with `test_cover_upper_card.gd`.
- `rivet_guard.png` is re-packed into a 5 × 4 grid with byte-exact cells.
- Still to do: the art gate on 08's OC-2 package, and the import commit.

### GA-10 ArtVariants
- Done: the class, the table and schema, and the guard.
- Mutation testing killed 14 of 20 planted faults (bar 80 %). Three tests were added for the survivors, but the run has not been repeated.
- `CastFlags` wiring and the `--art-` prefix wait for the registry.

### GA-06 melee reach at p55
- `blade_volume.mjs --pitch=55` is built, and the p55 base table is below.
- The p70 control scores 8/8 for all five weapons, so the tool is sound.
- The fits are not started.

### GA-07 / GA-18 roster packs
Each roster pack was shown to 12 blind judges, not the planned 24.

- **Prologue:** all five kinds score 12/12.
- **Gauntlet:**
  - riot cop, shield robot and turret: 12/12
  - thug and war machine: 11/12
  - patrol cop and SWAT: 10/12
  - contractor: 7/12
  - robot gunner: 5/12
  - rocket trooper: 4/12

The robot gunner and the rocket trooper swap with each other.

### GA-19 close-range strikes
- **Code:** one `RiotAttackCard` strike table now covers riot, patrol and SWAT. The new rows stay inert until `--strike-cards` is on and the sheets exist.
- **Art:**
  - `tools/fight_n33/cast_attack_fit.py` is new.
  - There are Codex designs for patrol, SWAT and contractor, and draft fits for patrol and SWAT at both pitches.
  - The p55 strike rows draw larger than the walk row; this needs a per-row scale fix before shipping.
  - The contractor's rifle came out too short in the design.
- Nothing is shipped to `project/` yet.

Images: 10 Codex images, plus 2 refused by moderation. No AI-derived PNG has shipped into `project/`. No flags added.

## p55 reach base

Drawn reach in metres by facing. The bar is within ±10 % of hit reach plus 0.45 m of body.

| weapon | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | target | within |
|---|---|---|---|---|---|---|---|---|---|---|
| claw | 1.91 | 2.08 | 2.25 | 2.55 | 2.40 | 2.43 | 2.46 | 2.11 | 1.85 | 1/8 |
| chainsaw | 2.21 | 2.19 | 2.41 | 2.13 | 2.05 | 2.09 | 2.03 | 2.17 | 2.10 | 7/8 |
| electro baton | 2.68 | 2.67 | 2.67 | 2.67 | 2.66 | 2.66 | 2.67 | 2.66 | 2.65 | 8/8 |
| katana | 2.71 | 2.74 | 3.10 | 2.50 | 2.72 | 2.71 | 3.06 | 2.69 | 2.70 | 6/8 |
| plasma sword | 3.67 | 3.69 | 2.68 | 2.68 | 2.66 | 2.66 | 3.58 | 3.76 | 2.65 | 4/8 |

## Decision lines

- [2026-12-02] DECISION 05 wk GA-11 census: `tools/art/kind_sheets.mjs` lists every PNG a kind draws from the shipped scripts, scenes and data tables. It resolves constants, middle expressions and `.replace` suffixes. Each row is exact or template. The contractor has 31 sheets: n35's 30 plus n36's gib. Rejected: a runtime census per kind.
- [2026-12-02] DECISION 05 wk GA-13 palette: blood is allowed on the HUD layer for `player_hit_tone` only (the owner's exception, n36 hudfx U2), and vermilion gains `enemy_low_hp` (U1). The hurt tone keeps the blood colour `Color(0.64, 0.02, 0.035)`. Rejected: a separate HUD red.
- [2026-12-02] DECISION 05 wk GA-09 cover ink: `CoverUpperCard` decompresses a BC7 card before reading a cell. Before this, Rivet's BC7 equipped sheets gave no contour, so the cover ink drew nothing while he held a gun (`test_cover_upper_card.gd`).
- [2026-12-02] DECISION 05 wk GA-09 rivet_guard: re-packed from a 20-cell strip (p70 4,320 px, over AST-05) to a grid of 5 facings × 4 phases. Cells are byte-exact, and cell heights are padded to a multiple of 4 with 2 empty sole rows (`PlayerGuardPose.SOLE_PAD`). Rejected: a DEVIATION line.
- [2026-12-02] DEVIATION AST-05 `project/features/souls/art/view/p70/tonnage_walk8_diag.png` is 6,840 × 1,150 px lossless (31.5 MB resident). It is Tonnage's diagonal walk, souls art outside the n9 BC7 decision. Re-check when it is redrawn, when OC-2 rules on souls compression, or when a target with a 4,096 px limit is added.
- [2026-12-02] DECISION 05 wk GA-10 art variants: `ArtVariants` puts each active row's variant PNGs in the resource cache under the shipped paths, so every loader and `resource_path` comparison sees the variant. The guard keeps size (plus `tall_pad`), grid and sole rows unless the row has its own anchors. `--art-<id>=off` is the before; rows default off. Rejected: a loader indirection (38 sites compare `resource_path`).
- [2026-12-02] DECISION 05 wk GA-06 p55 base: `blade_volume.mjs --pitch=55` renders under `--view=tilt`. Facings within ±10 %:
  - claw 1/8 (up to 2.55 m against 1.85);
  - plasma sword 4/8 (3.58-3.76 m at 0/45/270/315 against 2.65);
  - katana 6/8;
  - chainsaw 7/8;
  - electro baton 8/8.

  The p70 control is 8/8 for all five.
- [2026-12-02] DECISION 05 wk GA-18 weight spec for 03 CB-04: the kick is set by hp per wound event, in five classes.
  - Stream: flamethrower, chainsaw bite.
  - Light: molotov, machine pistol, gatling, electro gun, electro baton.
  - Medium: pistols, ray gun, homing shard, plasma rifle, claw, katana.
  - Heavy: shotgun blast, rocket, plasma sword, hand cannon.
  - Massive: mini nuke.

  Per class, from stream to massive:
  - Kick: ×0.4, 0.7, 1.0 (today's 0.13), 1.4, 1.8.
  - Robot hold: 0, 0, 2, 4, 8 ticks.
  - Human flinch: 0, 4, 6, 9, 12 ticks.

  Chassis multiplier: gunner 1.0, thug 0.8, shield robot and war machine 0.6, turret 0.5. A resisted hit keeps the ring-back at 0.6× its class. Spearman 0.974 over the 14 ranged weapons. Rejected: a continuous log curve.
- [2026-12-02] DECISION 05 wk GA-07 rosters: judged per roster by 12 blind judges each. The prologue five all score 12/12. In the gauntlet the contractor scores 7/12, the robot gunner 5/12 and the rocket trooper 4/12, and the gunner and rocket trooper are mistaken for each other. Mulroney's miss in the 12-kind lineup is an artefact of that lineup; the gunner/rocket-trooper swap is the real play problem.
- [2026-12-02] DECISION 05 wk GA-19 strike table: one `RiotAttackCard` table for the riot, patrol and SWAT rows. The patrol and SWAT rows draw only with `--strike-cards` on and a shipped sheet. The riot fills move into the table.

## Needs
- **09:** the flag registry, now on `int-week`, and the `--art-` prefix rule.
- **04:** AI-02's `pistol_whip` and `rifle_butt` rows and phases, and confirmation that a strike sets `strike_arm` on cop rigs.
- **07:** an OK on the `PropCards` hook (GA-08), and the Day 4 takes (GA-21).
- **08:** the OC-2 study package.
- **02:** icon names and sizes.

## For the owner
1. **C1, the plasma sword's look:** the concepts are in `evidence/week/05-graphics-art/plasma/C1_plasma_true_scale.png`. A is recommended.
2. **The n36 shapes call:** judged per roster, Mulroney reads fine. The robot gunner and rocket trooper swap is the one that happens in play, which points to option (a), the gunner barrel.
3. **Melee reach at the boss pitch:** at p55 the claw and the plasma sword draw up to about 1 m past their hit reach.

Art masters are in `C:/Users/kazda/kiro/gtai-masters/wk05/`.
