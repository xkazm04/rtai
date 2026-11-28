# n33 fight 03v-cause: why the riot cop never moves when hit (read only, no Godot)

Branch `n33-fight`, read at `c403db344`. The capture under study is `after-03n` (rev `d84a73c8`, 64 px/m, tilt 70).
Sources: `after-03n/cells.json`, `after-03n/table.md`, `scores_after-03n.json`, the cells
`after-03n/cells/{pistol,gatling,katana,claw,hand_cannon,plasma_sword}_riot_cop.png`, with `pistol_patrol_cop.png` and
`before/` / `after-03h/` for comparison. Paths below are under `project/` unless they start with `evidence/` or `tools/`.

## Short answer

The riot cop in the matrix is a **full rig drawn by its whole-figure walker card**
(`StreetWalkerCards.hides_parts`, `features/characters/street_walker_cards.gd:54`). Every frontal hit picks the
`shield` wound family (`features/combat/react/react_table.gd:104`), but there is **no drawn cell for that family**.
`StreetWalkerHit.grid_of` only draws a cell for `flinch`/`stagger` (`HOLD_S`, `features/characters/street_walker_hit.gd:60,126`),
and `StreetHitClass.FAMILIES` leaves `shield` out (`features/characters/street_hit_class.gd:24`). So the figure keeps its
standing walk drawing, and the only motion is a short slide plus a small tilt of that same drawing. The sim shove is identical to
the patrol cop's. The patrol cop scores reaction 1 only because its drawing changes to the shoulder clutch.

For the melee cells there is a second cause in the capture tool: **melee crops re-centre on the victim's drawn bounds every
column** (`dev/fight_n33/matrix/matrix_crop.gd:35-40`, commit `f34c15916`). Any translation of the body is cropped out
entirely, so the katana's measured 2.0 m and the claw's 0.39 m read as zero.

## 1. The six weapons on the riot cop

All six non-lethal matrix hits are `angle: front` in `after-03n/cells.json`. The gun rounds are **not** blocked in the sim
(`blocked: false`, damage lands). The katana and claw blows **are** blocked in the sim (`blocked: true`, damage 0).

| weapon | sim | render path | why nothing moves on the drawing |
|---|---|---|---|
| pistol | hp 8 -> 7, FightShove 0.20 m, 6-tick hold (`features/combat/weapons/fight_areas.gd:162-164`, `features/combat/weapons/fight_shove.gd:42-59`, `data/tables/hit_feel.json` `shove`). This is the same 0.20 m as the patrol cop and the SWAT. | `ReactLink._on_struck` (`react_link.gd:286`). `card_shield.blocks` is false because the rig exists (`riot_card_shield.gd:38`). Then `apply` -> `_wound` (`react_link.gd:122-128,139-146`) -> `slab` true -> `shield` family -> `blocked.emit` -> the white face spray (`shield_sparks.gd:43-51`). | The `shield` family (`human_reactions.json` row `shield`: len 0.4 s, travel 0.3 m) only slides the rig (`ReactPose._shield`, `react_pose.gd:111-115`, `r.carry = 1.0` at `react_link.gd:128`). It eases back by +24 ticks (`snap`, `react_pose.gd:169-172`). The drawing tilts by at most `LEAN` 0.15 rad (`StreetWalkerHit.shield_pose`, `street_walker_hit.gd:193-200`; applied in `human_react.gd:125-136`). There is no hit cell, so the same standing figure is shifted about 13 px (sim) plus up to 19 px (drawn) and then drifts back. The scorer reads that as "no motion". |
| gatling | hp -0.5, shove 0.19 m (shove_scale 0.56), 6-tick hold | same as the pistol | same as the pistol |
| hand_cannon | `knockback_mps` 6 >= `KNOCKDOWN_MPS` 4 (`fight_areas.gd:13,156-158`, `weapons.json:318`): `down_ticks`. FightShove is skipped (`fight_shove.gd:34`). Stagger is 82 ticks. | It is a frontal shield wound with a white spark, but then `_hold_states` -> `state_family` = `knockdown` (`react_link.gd:195,198-212`) plays the knockdown family. Once down, the walker card swaps to the fall sheet. | It does move: it is the only weapon that sets an area state that has its own drawing. |
| katana | `vs_shield: blocked` (`data/tables/melee_weapons.json:253`) -> `MeleeLethal._blocks` (`features/player/melee_lethal.gd:48-56`) -> `Contact.BLOCKED`: 0 damage, `wounded(BLOCK)` (`melee_contact.gd:17-18`), slide 0.4 m (`player_melee.gd:161,195-209`). The matrix measures 2.0 m. | `_on_wounded` (`react_link.gd:278`) -> `MeleeWound.hit_class_of` = BLOCK (`melee_wound.gd:31-33`, no gap gate at `:56`) -> `_wound` -> `shield` family -> `blocked` -> the white puff. | The same missing cell as the pistol, plus the capture: the melee crop follows the drawn body (`matrix_crop.gd:35-40`), so the 2.0 m of travel is invisible in every column. The tile moves with him (Rivet leaves the frame in columns 3-5). |
| claw | `rivet_melee.json:65` `vs_shield: blocked` -> BLOCKED, 0 damage, 0.39 m (`claw_rake` knockback 0.4) | as the katana | As the katana. The scorer also saw no block spark on this cell this time, although `before/` drew one. This read did not establish why (the graze path in `claw_graze.gd` is behind the `--claw-graze` flag, `claw_graze.gd:16-17`). It needs a one-cell check on film. |
| plasma_sword | `vs_shield: through` (`melee_weapons.json:341`) -> `Contact.LETHAL`: 8 -> 0, an instant kill (`melee_lethal.gd:53`, `melee_contact.gd:22-23`) | There is no non-lethal sample. The "hit" strip is the kill. | It is not a block at all: see 3. |

Also, `assault-rifle` (the worst cell together with the claw) shows knockback 0 and stagger 0 on **every** human
(`after-03n/table.md` lines 10-15). The picked-up rifle never reaches `FightShove.land`. That is a separate cause from the
shield: the rifle does not go through `FightAreas._strike` in this harness. This read did not trace where it does go.

## 2. What a blocked hit should look like, what exists, what is missing

Expected read (brief item 3, the owner's "smashing through enemies and nothing happened"): the cop **and** the slab are
driven back along the blow, there is a short stagger, and both scale with weapon weight. Pistol < gatling burst < katana/claw
< hand cannon (knockdown).

Exists:
- `shield` wound family: `human_reactions.json` (len 0.4 s, `travel_m` 0.3). It is a fixed travel for every class:
  `HumanReact.play` takes `table.travel(kind)` (`human_react.gd`, `travel = table.travel(p_kind) * PX_M`).
- The braced slide and tilt of the whole-figure card (`react_pose.gd:111-115`, `human_react.gd:125-136`,
  `street_walker_hit.gd:193-200`, `LEAN` 0.15 at `:105`).
- The sim recoil for gun rounds (FightShove, by weapon and mass; riot cop mass 1.0, unlisted) and the melee block slide
  (`player_melee.gd:161`).
- The white face spray (`ShieldSparks`, `RiotCardShield.face_lift`).
- Drawn riot cells for **other** families: `cop_riot_hit.png` (thrown back), `cop_riot_jab_hit.png`,
  `cop_riot_heavy_hit.png`, `cop_riot_burn_hit.png` (`street_walker_hit.gd:16,46`, `street_hit_class.gd` GRIDS).

Missing:
- **A drawn block cell**: a braced riot cop with the shield driven into him and his weight on the back foot. No
  `cop_riot_block_hit.png` exists, and `shield` is in neither `HOLD_S` nor `FAMILIES`.
- **Weight scaling of the block**: the travel is 0.3 m and `LEAN` is 0.15 rad for a pistol and a katana alike. ReactLink does not
  pass a class into the shield family.
- **A sim stagger on a melee block**: `Contact.BLOCKED` only emits `wounded` and slides. It sets no hold, unlike FightShove's
  `_hold` for guns (`fight_shove.gd:55-70`), so the cop's AI steps straight back in.
- **A measurable capture**: the melee strip crops away all translation (`matrix_crop.gd:35-40`).

## 3. Plasma sword cuts through, katana shows a block puff

This is a data rule, not a render bug. `melee_weapons.json` gives the katana `vs_shield: "blocked"` (`:253`) and the
plasma sword `vs_shield: "through"` (`:341`). The claw is `blocked` too (`rivet_melee.json:65`).
`MeleeLethal._blocks` returns true only for `blocked` (`melee_lethal.gd:53`), so the katana gets `Contact.BLOCKED` (puff,
0 damage) and the plasma sword gets `Contact.LETHAL` (a full-hp kill on the first frontal contact). The only slab read a
`through` weapon gets is `ClawMarks._slab` (`claw_marks.gd:83-84,103-110`: an ember spit for the plasma sword, an arc for
the baton). `ShieldSparks.on_hit` gives the white slab spray to the chainsaw only (`shield_sparks.gd:134`, `SAW`). On a
one-hit kill, the ember spit sits under the split death and does not read as "went through a shield". So one weapon class
(blade) reads two ways by table design.

## 4. Claw deaths 3 -> 2 (riot cop, contractor, SWAT, rocket trooper)

**No game commit. The capture framing changed: `f34c15916` "n33 fight 03h: frame the drawn melee victim at native scale"**
(`dev/fight_n33/matrix/matrix_crop.gd:32-40`; README `tools/fight_n33/README.md:35`: "Melee crops follow the screen bounds of the
current victim drawing").

- The sim facts of the claw deaths are identical in `before/` (rev `e4927ff3`), `after-03h/` (rev `f34c15916`) and `after-03n/`
  (rev `d84a73c8`). For example, `claw/contractor` and `claw/riot_cop` both have style `rake`,
  `claw_rake_kill_<kind>`, knockback 0.39 m and settle 53 / 50 ticks in all three `cells.json`.
- `after-03h/cells/claw_contractor.png` matches `after-03n` (I read it). `before/` held the frame on the contact: the blood
  pool and the thrown shield stayed in the tile and the body left it. The body-following crop now keeps the prone body
  centred, so the pool at the kill point and the dropped riot shield are outside the tile or hidden under the corpse. That is
  "wounds and blood pool gone".
- Game commits between `e4927ff3` and `f34c15916` on `features/combat/react`, `features/combat/kills`,
  `signature_kills.json` and `blood_fx.json`: only `c7b37ed82` (gun shove; it does not touch melee) and `a820ef7b5`
  (hit frames at alive size). Neither touches the rake kill.

## 5. Levers, smallest first

| # | lever | files | owner | bar |
|---|---|---|---|---|
| 1 | Matrix: anchor the **non-lethal** melee strip on the ground point, not the drawn body. For the lethal strip, frame the union of the body bounds and the contact point, so the pool and the shield stay in. Re-score the riot and claw cells afterwards. | `dev/fight_n33/matrix/matrix_crop.gd:35-40` | fight (dev tool) | The katana/riot cop's top strip shows his sim travel (>= 25 px at +12 in the tile). The claw/contractor kill strip contains the pool. |
| 2 | Scale the block by weight: give the `shield` family a per-class travel and lean, for example light 0.12 m, melee/melee_heavy 0.35 m, heavy 0.45 m, with `LEAN` x2 on heavy. Pass the hit class through `_wound` -> `pipe.wound`. | `features/combat/react/react_link.gd:139-146`, `death_pipe.gd:42-48`, `human_react.gd` play, `street_walker_hit.gd:193-200`, `data/tables/human_reactions.json` | fight | 64 px/m: pistol block >= 8 px drawn displacement of the card's boot point by +6 ticks. Katana/claw block >= 22 px by +6 and a tilt >= 0.2 rad. Back to rest within 24 ticks. |
| 3 | A sim stagger on a melee block: in the BLOCKED branch, hold the cop for N ticks (FightShove `_hold`-style, `stun_ticks` + `hold_look_until`) scaled by the swing's knockback, so he does not walk straight back into Rivet. | `features/player/melee_contact.gd:17-18` (or `player_melee.gd:161`), using `fight_shove.gd:62-70` | fight (block). The AI response to a hold is foes' (`features/combat/ai/**`, `squad/**`) if it changes decisions. | Matrix `stagger_ticks` >= 12 on katana/claw riot cells. Today it is 0. |
| 4 | A drawn block cell: `cop_riot_block_hit.png`, 5 facings by 1 (`tools/art/street_hit.py`), the slab driven back and the weight on the rear boot. Add `shield` to `StreetWalkerHit` (a `BLOCK_GRIDS` row for `cop/head_helmet` with `HOLD_S` shield about 0.25 s), or to `StreetHitClass.FAMILIES`. | `features/characters/street_walker_hit.gd:14-28,60,112-129`, `street_hit_class.gd:24`, art | fight (block cell). The art comes from the asset lane. | Reaction >= 2 by eye on pistol/katana/claw riot cells: a drawing switch **and** displacement along the blow. |
| 5 | Optional design call (owner): the plasma sword `through` instant kill on the front. Either draw an ember burn-through on the slab across the kill's first 6 ticks (`ClawMarks._slab`, larger), or make the first frontal contact `blocked` with a `shield_break`. | `claw_marks.gd:103-110` / `melee_weapons.json:341` | fight | The kill strip shows a slab mark at +0..+6. |

Separately (not the shield): trace why the picked-up `assault-rifle` gets 0 knockback and 0 stagger on every human
(no FightShove path in the matrix). Owner fight.
