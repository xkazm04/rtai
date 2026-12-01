# 05 graphics-art: week plan, 2026-12-02 to 2026-12-08

Area 05 covers the characters (Rivet and the twelve enemy kinds), weapon art, FX art and the city
look (prop readability, the print, light). City generation (07), HUD widgets (06), the sim, AI and
balance (03, 04) belong to other areas; section 5 lists the seams. Robot hit reactions and
blade-kill openings now belong to 03 (its CB-04 and CB-05). Area 05 contributes the impact weight
table and the blind judging for them.

**Base.** This plan starts from `int-n36` (head `502fba491`). That branch adds 92 commits over
`main` from the eleven n36 lanes, awaits the owner's n36 verdict, and is expected on `main` before
Day 1. The n36 reports are under `docs/day/2026-12-01/n36-<lane>/REPORT.md` on that branch (worktree
`C:\Users\kazda\kiro\gtai-wt\int-n24`). Citations of `docs/decisions.md:<n>` from line 1867 on refer
to `int-n36`'s copy. The run id is written `<run>` (the director names it). "Measured today" means
computed read-only on 2026-12-01 from tracked files, with no Godot run.

## 1. Summary

**n36 already did most of what this plan first proposed.**
- **Contractor:** carries his rifle on his right shoulder on every moving sheet, and unshoulders
  it as his tell (n36-shapes C1, `3bf0fd81b`).
- **Gunner:** has 320-texel cells and a long upright barrel with a muzzle brake (C2).
- **Mulroney:** wears a tall peaked cap and carries a longer shotgun across his body (C3).
- **Silhouette pack:** no longer punches holes in pale art (C4, `4d9209219`).
- **Human tells:** all five human kinds show their wind-up; 91 of 92 bursts warned (n36-tells,
  `docs/decisions.md:1882`).
- **Robot reactions:** robots answer every surviving hit; weak react cells fell from 83 to 14 of
  168 (n36-react, `docs/decisions.md:1869`).
- **Feet and facings:** the shield robot and war machine plant their feet, and the warden's
  facings pass (n36-feet).
- **HUD:** enemy bars, damage numbers and the hit tone are built (n36-hudfx,
  `docs/decisions.md:1888-1890`).

The register is down from 41 waivers to 22 (`int-n36:docs/enemies/register.md:6`). Area 05's direct
stake is now the four silhouette waivers. The week's five outcomes, in the director's order of play
value:

1. **Drawn close-range strikes for 04's new answers.** 04's AI-02 gives the patrol cop a pistol
   whip, and SWAT and the contractor a rifle butt, each after an 18-tick wind-up
   (`docs/week/2026-12-01/04-ai/PLAN.md`, AI-02). Without drawn cells, a cop's strike drops his
   whole-figure card to the flat cut parts, because `strip_of` returns "" on `strike_arm`
   (`project/features/characters/street_cop_walk.gd:135-142`, int-n36). That is the look the riot
   baton lost in n35 (`docs/decisions.md:1805-1806`). The contractor's card has no strike row at all
   (`project/features/characters/cast_card_pose.gd:63-77`). **GA-19.**
2. **Rivet's melee asks, in the view the game plays.**
   - The plasma sword becomes an energy blade on Rivet's p70 and p55 sheets, which still draw a
     flat amber plank. n7's asset reached only the top view (`docs/decisions.md:745`). **GA-05.**
   - Melee reach is measured and fitted at the boss pitch p55. n34 and n35 fitted p70 only
     (`docs/decisions.md:1787-1790`, `:1800`; `tools/melee/blade_volume.mjs:126`). **GA-06.**
3. **What blocks, in the streamed city.** The n31 rule puts a dark base the size of its footprint
   under everything that blocks (`docs/decisions.md:1641`). It runs only in the yard and the gauntlet
   street; the city's 92 solid props have none. 07's `--city-cover` makes those props stop rounds on
   quest 1's stage too (07 VC-15), so the base now marks cover as well. **GA-08.**
4. **Car combat art for 07.** 07's cars burn for a 4 s fuse, then blow, and their wrecks linger and
   fade (07 VC-04, VC-05). They ship v1 on the wreck flame and the card wear. 05 draws:
   - a fuse that escalates on an intact card, so "this car is about to blow" reads at 32 px/m;
   - the ink-out of the wreck and its scorch;
   - the knocked-prop debris decals. **GA-21.**
5. **The long-gun silhouettes.** The n36 redraws missed the flat-black bar: contractor 11/24, gunner
   10/24, Mulroney 3/24. The rocket trooper fell from 17/24 to 9/24 because four long-gun kinds took
   each other's names (`docs/decisions.md:1877`). The owner's n36 verdict answers the shapes call:
   (a) gunner barrel, (b) contractor rifle, (c) accept. Whatever the answer, Day 1 judges each roster
   apart: Mulroney fights only in the prologue and never meets a rocket trooper. **GA-07,
   reduced.**

Around them:
- the enablers: an in-game before for every sheet swap, `--art-<id>=off` (GA-10), and a sheet census
  (GA-11);
- the judging service, including 03's blind confirmations (GA-18);
- icons for 02's run economy (GA-22);
- the texture residuals that wait for 08's OC-2: a BC7 reader guard, DEVIATION lines and the art
  gate (GA-09).

## 2. Current state (int-n36)

### 2.1 What exists, with figures

| Area | State | Source |
|---|---|---|
| Register | 12 kinds, 22 waivers, 0 issues: behaviour 5, dots 5, hit_react 8, silhouette 4. The silhouette stage stays on the n35 pack (the n36 pack would fail the rocket trooper) | `int-n36:docs/enemies/register.md:6`, `tools/enemy/waivers.json`, `docs/decisions.md:1883` |
| Silhouettes (n36 pack, 24 blind judges, fixed matte) | Contractor 11, gunner 10, Mulroney 3, rocket trooper 9 (was 17). Patrol, riot and turret 23; shield and warden 22; SWAT 21; thug and war machine 16 (Sonnet swaps only). The four long-gun kinds swap names among themselves | `docs/decisions.md:1877`, `evidence/n36/shapes/silhouette/after_v1` |
| Rosters | Gauntlet and survival: ten kinds. Prologue: warden, patrol, riot, Mulroney, SWAT. Mulroney never shares a fight with the rocket trooper, gunner or contractor | `int-n36:docs/enemies/register.md` Spawners |
| Human tells | idle → mid at 32 px/m, p70/p55: patrol 593/756, SWAT 752/761, contractor 1,504/2,050, Mulroney 1,956/1,859, warden 1,512/1,468 px. Patrol and SWAT brace on the planted row with a vermilion glint; no sheet drawn; `--ranged-tell` on | n36-tells REPORT, `docs/decisions.md:1882` |
| Close-range strikes | 04's AI-02 adds `pistol_whip` and `rifle_butt` with an 18-tick wind-up (owner call 04-C1). Today a cop strike draws the cut parts (`street_cop_walk.gd:141-142`); only the riot cop keeps his card (`RiotAttackCard`, `street_cop_walk.gd:138`); the contractor card has no strike row | `04-ai/PLAN.md` AI-02; code |
| Robot reactions | `RobotHitAnswer`: a plate kick, a ring-back on resisted hits, a held compression on TypeStagger. Weak cells 83 → 14: 11 blade openings and 3 baton locks (thug, gunner, rocket trooper), now 03's | `project/features/combat/react/robot_hit_answer.gd`, `docs/decisions.md:1869`, n36-react H3 |
| Cell headroom | `CastCardKinds.tall` (320-texel cells) covers the gunner's standing sheets only. The gunner's fall clips the muzzle brake. The anchor tools still assume 256-texel cells | `project/features/characters/cast_card_kinds.gd:12,135-151` (int-n36), n36-shapes NEED 2 |
| Contractor carry | Walk, run and four-drawing armed walk at both pitches. Attack cells stay level (hip fire). Not covered: `contractor_card.png` (the quest standing strip) | `git diff --name-status main int-n36` (art) |
| Rivet | Equipped sheets for 18 weapons at both pitches. Own walk and run grids at p70 for all 18, at p55 for 5. Every gun keeps the stride while firing (n36-armedrun) | file list, n36-armedrun |
| Melee reach | p70: all five weapons within 10 % on 8 of 8 facings; p55: never measured | `docs/decisions.md:1787-1790`, `:1800` |
| Plasma sword | Top-view part (n7). In play, a flat amber blade on Rivet's cards. The `--plasma-wide` glow is built and off | `docs/decisions.md:745`, `:1707`, `:1724` |
| HUD colour rulings | Bars: ink frame, cream track, gunmetal fill, vermilion under 30 %. Numbers: bright cream (effective), cream, grey (resisted), ink outline. A blood-red edge tone on Rivet's hits (the owner's exception). `palette.json` does not record these uses | `docs/decisions.md:1888-1890`; `project/data/tables/palette.json` unchanged by n36 |
| Review room | The test menu and the shooting range: all 12 kinds as dummies, readouts, the HUD overlays mounted | `docs/decisions.md:1881`, `res://dev/range/range.tscn` |
| Textures | <ul><li>Importer default: lossless (`project/project.godot:57`). 499 character and 72 city imports are lossless against the owner's BC7 pick (`docs/decisions.md:1026`): 3.29 GB of RGBA8 if all were resident, 0.82 GB as BC7.</li><li>`rivet_guard.png` (4,320 px) and `tonnage_walk8_diag.png` (6,840 px) break AST-05.</li><li>08's PF-10 lint (`textures`) lands Day 1, and OC-2 decides the conversion.</li><li>`cover_upper_card.gd:64` reads `get_image().get_region()` without the `is_compressed()` guard of `kill_cell_body.gd:30`. Rivet's equipped sheets are already BC7 (`rivet_eq_pistol.png.import`), so this reader can meet a BC7 card today.</li></ul> | measured today; `08-performance/PLAN.md` PF-10, OC-2 |
| What blocks | PropBase runs in the yard and the gauntlet street only. The streamed city has 92 solid and 49 passable textures, with cards and cast shadows but no base. 07 splits `chunk_view.gd` for its knocked props (VC-16) this week | `project/features/gauntlet/prop_base.gd:1-17`, `data/tables/city_textures.json`, `07-vehicles-city/PLAN.md` VC-15, VC-16 |
| Car fire | `VehicleFire` burns a wreck: a standing flame on the bonnet from the pitch's `fx_fire.png`. The card's `wear` state 3 is the burnt wreck | `project/features/vehicles/vehicle_fire.gd:1-38`, `vehicle_cards.gd:94-96` |
| City look | Three zones (mixed, docks, downtown) with one print profile. LookZone is used only by the alley. Night grade only in the prologue yard and selftests | `core/render/look_zone.gd:16,26`, `features/alley/alley_hook.gd:85`, `lights.json` |

### 2.2 The asset pipeline as it really works

1. **Census.** Done by hand. shapes2 and n36 shapes listed sheets per kind; riotkit K1 found a missed
   p55 sheet by audit. GA-11 makes it a tool.
2. **Design.** One Codex image_gen design per kind, prompted by an Opus builder.
   - References: a shipped cell, the camera guides (`gtai-art/library/refs/camera_guide_70.png`,
     `_55`) and Rivet for scale.
   - Weapon nouns trip moderation (`docs/art/weapons.md`, Pipeline step 1).
3. **Plates.** `tools/art/kit_redraw.py pack/unpack` (`tools/art/kit_redraw.py:1-20`). Shipped cells
   are shelf-packed onto a #00B140 plate and edited by Codex with the design as Ref 2. Each figure is
   fitted back by body IoU on its bottom 75 %; the boots are pasted back byte-exact.
4. **Registration and caps.**
   - `cast_foe_soles.py` and the step-sole tools; these still assume 256-texel cells.
   - `cast_feet.mjs`: planted sole at most 2 px, body jump at most 12 px.
   - `test_human_flinch_size` and `test_dead_body_size`.
   - Rivet's muzzle and seat tables.
5. **Provenance.** One line per shipped AI-derived PNG in `steam/ai-provenance/2026-12.jsonl`.
6. **Judges.** `cast_lineup.mjs`, then `*_body.png`, then `silhouette_pack.py --cut=body`. The matte
   is fixed (n36 C4); each judge gets an own shuffle, and the bar is 2/3 of at least 3 judges
   (`tools/enemy/stages.mjs:15-17`). Since n36, the range is the review room for reactions.
7. **Register.** Lanes hand over evidence, and the director syncs.
8. **Proof in play.** `gauntlet_take.mjs`, survival takes, `react_matrix.mjs`, the range; raw AVIs
   deleted.

**Where it is slow, after n36:**
- **The lineup.** One 12-kind sheet makes judges separate kinds that never meet in a fight. Part of
  the rocket trooper's drop is such a swap: Mulroney's levelled shotgun takes its launcher read, yet
  the two never share a fight. The gunner's barrel takes the rest, and that pair does meet
  (`docs/decisions.md:1877`).
- **Late judging.** Designs are judged only after plating (gunner v2, `docs/decisions.md:1842`).
- **No in-game before** for a sheet swap.
- **Headroom per kind:** `tall()` is hard-wired to the gunner.
- **Codex queueing** when several lanes generate on the same day.

### 2.3 What happened to each original item

| ID | Item | Status | Where |
|---|---|---|---|
| GA-01 | Contractor shoulder carry, unshouldered for the tell | **DONE** by n36-shapes C1 (`3bf0fd81b`); tell measured by n36-tells. Residual (quest standing card, silhouette) moves into GA-07 | `docs/decisions.md:1874`, `:1882` |
| GA-02 | Human shooter tells | **DONE** by n36-tells (`5afa8dacd`, `a5e6e5746`, `6da8470d3`); tells waivers 5 → 0 | `docs/decisions.md:1882` |
| GA-03 | Robot hit jolt | **DONE** in substance by n36-react (`38c149064`, `158b26288`). Residual **MOVED** to 03 CB-04; 05 keeps the weight-table design and blind judging (GA-18) | `docs/decisions.md:1869` |
| GA-04 | Blade first contact, baton break | **MOVED** to 03 CB-05; 05 keeps the blind judging (GA-18) | director |
| GA-05 | Plasma sword energy blade | **KEPT** | section 3 |
| GA-06 | Melee reach at p55 | **KEPT** | section 3 |
| GA-07 | Gunner barrel, Mulroney kit | Art **DONE** by n36-shapes C2/C3 (`b82cd09fc`, `ed611dc79`, `ee693f005`); **REDUCED** to the long-gun separation | `docs/decisions.md:1875-1877` |
| GA-08 | What blocks, in the city | **KEPT** (07 seams added) | section 3 |
| GA-09 | Texture hygiene | **REDUCED**: the lint is 08's PF-10, and the conversion waits for OC-2. Kept: the reader guard, DEVIATION lines, the OC-2 art gate | `08-performance/PLAN.md` |
| GA-10 | Art variants (`--art-<id>`) | **KEPT** | section 3 |
| GA-11 | Sheet census | **KEPT** | section 3 |
| GA-12 | Cell headroom | **DONE** for the gunner by n36-shapes C2 (`CastCardKinds.tall`). Residual (other kinds, his fall, the tools) moves into GA-07 | `docs/decisions.md:1875` |
| GA-13 | Colour rulings for the HUD asks | **DONE** by n36-hudfx (U1-U3); **REDUCED** to recording the uses in `palette.json` | `docs/decisions.md:1888-1890` |
| GA-14 | Warden facings audit | **DONE** by n36-feet F3 (`aa03bae48`) | n36-feet REPORT |
| GA-15 | District look | **KEPT**, P3, droppable | section 3 |
| GA-16 | Night-grade stills | **KEPT**, P3, droppable | section 3 |
| GA-17 | Card minification probe | **MOVED** to later; offered to 08's OC-2 study | section 7 |
| GA-18 | Consolidated judging | **REDUCED**: GA-18a (matte) DONE by n36-shapes C4 (`4d9209219`). Kept: per-roster packs, 03's confirmations, read tests, the register package | section 3 |
| GA-19 | Close-range strike cells (04 AI-02) | **NEW** | section 3 |
| GA-21 | Car combat art (07) | **NEW** | section 3 |
| GA-22 | Run-economy icons (02) | **NEW** | section 3 |

### 2.4 Gaps ranked by play value

| # | Gap | Item |
|---|---|---|
| 1 | 04's close strikes will draw as flat cut parts on patrol and SWAT and not at all on the contractor | GA-19 |
| 2 | The plasma sword reads as a plank; melee reach at p55 unmeasured (owner asks) | GA-05, GA-06 |
| 3 | City props that block (and, with 07's cover, stop rounds) look like props that do not | GA-08 |
| 4 | A burning car gives no "about to blow" read on an intact card; wrecks and knocked props have no aftermath art | GA-21 |
| 5 | Four long-gun kinds swap names in flat black; the rocket trooper regressed | GA-07 |
| 6 | A BC7 reader with no guard; two AST-05 breaks without a decision line; the OC-2 art gate | GA-09 |
| 7 | Run-economy icons; palette doctrine behind what n36 shipped | GA-22, GA-13 |
| 8 | District identity and time of day | GA-15, GA-16 |

## 3. Work items

Priorities: **P1** is play readability or an owner ask, **P2** enablers and 07's art, **P3**
icons, the city look and probes. Sizes are builder-hours at the n35/n36 pace (one kit on 30 sheets
plus 36 judges took about an hour), doubled for calls and rework.

Two rules hold for every item:
- **Flags.** A code-driven visual change has a flag whose `=off` is the before. A sheet swap ships
  through GA-10's `--art-<id>=on|off`. A default flips only on its bar, with a DECISION line.
- **Textures.** New art follows 08's `textures` lint from Day 1: BC7 under the character, city and
  vehicle art folders; lossless with no mips for HUD and UI.

### GA-19 Drawn close-range strikes for 04's AI-02 (P1, new)

- **Why.** 04's AI-02 answers a rush inside 4 m.
  - The patrol cop gets a pistol whip; SWAT and the contractor get a rifle butt. Each has a 0.3 s
    (18-tick) wind-up, `h.swing_left` set, and a landing through the n32 melee volume
    (`04-ai/PLAN.md`, AI-02). The default flips after 04's bars and the owner's 04-C1.
  - On a cop rig a strike sets `strike_arm`, and `StreetCopWalk.strip_of` then returns "": the
    whole-figure card gives way to the cut parts (`street_cop_walk.gd:141-142`). Only the riot cop
    is caught first, by `RiotAttackCard` (`:138`).
  - The contractor draws a cast card whose pose picks attack rows from shots only
    (`cast_card_pose.gd:63-77`), so his swing would not draw at all.
  - 04's own risk line: "the parts draw the strike until 05 draws a cell".
- **Change.**
  1. **Art.** `cop_patrol_strike.png`, `swat_strike.png` and `contractor_strike.png` at p70 and p55,
     5 facings by 4 rows, in the `cop_riot_attack.png` layout:
     - row 0: cocking (the patrol cop turns the pistol butt-forward, the riflemen draw the stock
       back);
     - row 1: cocked;
     - row 2: the blow;
     - row 3: recovery.

     The contractor starts from his shoulder carry. Make them as Codex plate edits of each kind's
     planted walk row 1, fitted with boots byte-exact by a generalised
     `tools/fight_n33/riot_attack_fit.py`. Each kind keeps its own kit: the patrol cap, the SWAT
     NVG helmet and long rifle, the contractor's brim hat.
  2. **Code.** Generalise `RiotAttackCard` into one strike-card table (row key, sheet) for riot,
     patrol and SWAT. The hook stays the single call at `street_cop_walk.gd:138`, which is past 200
     lines, so it must not grow. For the contractor:
     - a `strike` role in `data/tables/cast_cards.json`;
     - `CastCards.Sheets.strike`;
     - a strike row in `CastCardPose` and `CastFarCard`, from the fighter's swing phase.

     Rows follow `RiotAttackCard.row_at`: first half of the wind-up 0, second half 1, active 2,
     recovery 3, using the phases of 04's `pistol_whip` and `rifle_butt` rows.
  3. **Flag.** `--strike-cards=on|off`; it is reachable only under 04's `--foe-close=answer`.
- **Bar.**
  - **Tell ruler.** Add the three strikes to `project/dev/foes_n33/tell_stills.gd` `KINDS` (44
    lines on int-n36). Idle to mid draws another cell and changes 300 px or more at 32 px/m, at both
    pitches.
  - **No cut parts.** In 04's 64 px/m rush take, frames where a striking patrol, SWAT or contractor
    shows rig parts drop to 0. Before, that is every strike frame.
  - **Read test** (GA-18): 6 fresh judges on 20 idle-or-mid pairs per kind ("who is about to
    strike?") score 80 % or better.
  - **Play.** 04's takes at 64 px/m (rush on a patrol cop) and 32 px/m (wave 2), with
    `--strike-cards=off` against `on`.
  - **Regression.** Digests unchanged (view only); `scenario_rig_stress` inside the rig budget.
- **Tests.** `test_cop_strike_card.gd`: a row per phase; flag off returns ""; throw and reload
  release the card; the riot rows are unchanged. `test_cast_card_pose.gd`: the contractor's strike
  row, with shot rows unchanged.
- **Size.** 11 h, 18 images or fewer. **Lane C.** **Depends on** 04's AI-02 weapon rows. The art
  starts from 04's spec on Day 1, and the code lands Day 3 so 04's Day 3 take draws cells.
- **Risk and rollback.** If the owner picks another 04-C1 answer, the cells stay behind the flag;
  about one lane day is spent. Rollback: `--strike-cards=off`.

### GA-05 Plasma sword: an energy blade in the view the game plays (P1, owner ask)

- **Why.** This is combat-notes item 3 (`docs/backlog/combat-notes-2026-11-04.md`). n7 fixed the
  top-view part; play uses Rivet's p70 and p55 cards, where the blade is a flat amber bar.
- **Change.**
  1. **Concepts.** Three Codex images, Opus-directed, each at true 32 and 64 px/m on asphalt and
     cream paving. This is owner call C1; A is the default by Day 3 noon.
     - A: a white-hot core with an amber halo and an ink rim, tapering from a pronged emitter.
     - B: a segmented plasma ribbon.
     - C: a flame-edged blade.
  2. **Sheets.** Draw the blade on every plasma-sword sheet the census lists for Rivet: at p70 the
     equipped strip, left, windup, left windup, left strike, walk grid and run grid; at p55 the
     equipped strip, left, windup, left windup and left strike.
     - Edits touch only the blade, and body pixels stay byte-exact, so every Rivet table (FOOT_PX,
       RivetCellFeet, RUN_ROW_K, the windup manifest) stays valid.
     - Use a deterministic re-shade along the blade axis (`tools/melee/art/cell_axis.py`) where it
       works, and Codex blade edits where it does not.
  3. **Top view and floor.** Re-derive the held part, pickup and icon from the same concept
     (`tools/art/plasma_blade_fit.py`, the `weapon_art.json` row).
  4. **Optional glow.** An emissive glow behind its own flag, with its shader on 08's prewarm list.
  5. **Flag.** The variants row `plasma_blade`.
- **Bar.**
  - **Colour law:** `PaletteTokens.classify` finds no vermilion, blood or teal pixel in an edited
    cell (amber means heat and plasma, `docs/decisions.md:1608`).
  - **Reach:** `blade_volume.mjs --weapons=plasma_sword`, 8 facings, within 2 % of the n34 figures.
  - **Weapon ID:** 12 fresh judges see a grey lineup of Rivet idle and striking with the five melee
    weapons at 32 px/m and name the plasma sword 8 or more times; the katana does not fall below its
    base.
  - **Play:** a gauntlet take at 32 px/m (seed 7), before and after, plus a range still at
    64 px/m.
- **Size.** 8 h, 16 images or fewer. **Lane D.** **Rollback:** `--art-plasma-blade=off`.

### GA-06 Rivet's melee at p55 (P1, owner ask)

- **Why.** The owner asked about "Rivet's melee holds and swing". n34 and n35 fitted the p70 cells,
  and p55 is the pitch of every boss fight (`data/tables/view.json`, combo).
- **Change.**
  1. Add `--pitch=55` to the volume tools (`blade_volume*.mjs`, `reach_table.mjs`,
     `layer_split.mjs`).
  2. Build the p55 reach table for the five melee weapons by 8 facings.
  3. Fit the outliers with the n34/n35 tools (`tools/melee/art/blade_warp.py`, `shift_tail.py`,
     `claw_windup.py`, `saw_lengthen.py`, `fit_claw_strike.py`), or with one Codex cell edit the n35
     claw way.
  4. Ship as the variants row `melee55`.
- **Bar.**
  - At p55, all five weapons fall within 10 % of target on 8 of 8 facings: claw 1.85, baton 2.65,
    plasma 2.65, saw 2.10, katana its n34 target.
  - p70 figures unchanged to the centimetre; hit reach and DPS unchanged.
  - A p55 boss-arena still at 64 px/m.
- **Size.** 5 h, 6 images or fewer. **Lane D.** **Rollback:** `--art-melee55=off`.

### GA-08 What blocks, in the streamed city (P1)

- **Why.** Quest 1 and the open city stand 92 solid props as cards with a cast shadow, like the
  passable ones. 07's `--city-cover` (VC-15) makes them stop rounds on quest 1's stage, so the base
  becomes the player's cover read too.
- **Change.**
  1. Move `PropBase` to `project/core/render/prop_base.gd`; the class name is unchanged. The city may
     not depend on the gauntlet feature (LAY-05).
  2. Draw the base of every solid prop with its card, in `PropCards`' draw path. Do not touch
     `chunk_view.gd`: 07's VC-16 splits it this week. No new canvas item per chunk (the draw row
     already runs on a deviation, `docs/decisions.md:112`).
  3. A prop that 07's `--props-break` knocks (VC-16, `CityEdits`) loses its base with it. Debris
     stays flat and baseless (GA-21).
  4. Flag `--city-bases`.
- **Bar.**
  - A unit audit over chunks generated in memory (`CityGen.from_tables`) finds every solid prop
    with a base equal to its footprint within 0.25 m, and no passable prop with a base.
  - `dev/bench/chunk_cost.gd`: frame_us p99 inside the A/A noise.
  - The block-site look golden is re-blessed only for the intended change, with evidence; the
    accent audit is unchanged.
  - 32 px/m stills at 07's VC-12 audit sites, before and after.
- **Tests.** `test_prop_base.gd` moves with the class; new `test_city_prop_bases.gd`.
- **Size.** 7 h. **Lane E.** **Depends on** 07 agreeing on the `PropCards` hook.
  **Rollback:** `--city-bases=off`.

### GA-21 Car combat art for 07 (P2, new)

- **Why.**
  - 07's VC-04: a car pushed to `burn_at` catches fire and blows `fuse_s` (4 s) later, and the fuse
    is the tell.
  - 07's VC-05: wrecks linger 90 s, then ink out over 2 s.
  - 07's VC-16: knocked props leave a debris decal.
  - v1 ships on existing art: the wreck flame (`vehicle_fire.gd:1-9`) started at the burn, the card
    `wear` for the fade, and existing decals (`07-vehicles-city/PLAN.md`, section 5, the 05 row). The
    wreck flame has no escalation, so an intact burning car does not say when it will blow.
- **Change** (after 07's Day 4 takes, at their fixed still points):
  1. **The fuse on intact cards.** Three stages over `fuse_s`:
     - smoke and a lick under the bonnet;
     - a bonnet flame;
     - a pre-blast flare in the last 0.5 s.

     Draw them as a fuse row beside each pitch's `features/vehicles/art/<p70|p55>/fx_fire.png`,
     anchored on the intact card's bonnet per view. Anchors go in a new 05 table,
     `data/tables/vehicle_fire_anchors.json` (plus schema). Danger-vermilion cores are allowed, as on
     the wreck fire (`docs/decisions.md:862`); the flare stays inside the flash budget (3 flashes a
     second or fewer).
  2. **The wreck ink-out.** The burnt card fades on the corpse decay curve (the robot wrecks' look,
     `docs/decisions.md:1846`) and leaves a flat soot scorch with no base (the n31 rule).
  3. **Debris decals.** One flat top-down decal per breakable class 07 lists (hydrant, trash can,
     mailbox, bench, bollard, barrier, litter bin, news box, pole stump), plus glass and parts
     scatter for a blown car. Ink and paper only, no accent.
  4. **Wiring.** The code is 07's (`vehicle_fire.gd`, `vehicle_cards.gd`, VC-16's chunk path). 05
     wires the fuse itself only with 07's OK after their Day 4 merge.
- **Bar.**
  - **Fuse read test** (GA-18): 6 fresh judges see 20 pairs of one car early and late in its fuse at
    32 px/m ("which blows first?") and score 80 % or better.
  - The accent audit passes; debris classifies as base tones.
  - FX go through the pools (WLD-04); new shaders go on 08's prewarm list.
  - If nodes are added per burning car, the fight gate stays inside its A/A floor.
- **Size.** 10 h, 10 images or fewer. **Lane E.** **Depends on** 07's VC-04/VC-05 takes (Day 4).
- **Rollback.** A fuse flag named with 07 (`=off` is v1); decals are additive.

### GA-07 The long-gun silhouettes after n36 (P1, reduced)

- **Why.** n36 shapes shipped the gunner barrel, the Mulroney kit and the contractor carry, but four
  long-gun kinds now swap names in flat black (2.1). The register keeps four silhouette waivers on
  the n35 pack. The owner's n36 verdict answers the shapes call:
  - (a) move the gunner's barrel to the other shoulder or up the middle (about 7 plates);
  - (b) make the contractor's shouldered rifle longer and thinner (about 6 plates);
  - (c) accept that colour and scale separate them.
- **Change.**
  1. **Day 1, whatever the answer: per-roster packs.** Build two judge packs with
     `silhouette_pack.py --columns=`: the prologue five, and the gauntlet ten. Judge each with 24
     fresh judges (GA-18 protocol). Mulroney never stands beside a rocket trooper in play, so only
     the swaps inside a roster are play problems.
  2. **If (a) and/or (b).** Plate the gunner (7) and/or the contractor (6) at both pitches.
     - Make `CastCardKinds.tall` a per-kind table and include the gunner's fall, so the muzzle brake
       stops clipping (n36 C2 known flaw).
     - Teach `cast_foe_soles.py` and the gunner tools 320-texel cells (n36-shapes NEED 2).
     - Carry the rifle on the contractor's quest standing card if the census shows it drawn.
     - Ship as variants rows.
  3. **If (c).** No plates. The per-roster packs plus a colour pack (the shipped lineup in colour at
     32 px/m) are the evidence for a register proposal: judge silhouettes per roster, or on the
     colour sheet for the four long-gun kinds. The register is the director's. The residual fixes in
     step 2 still land.
- **Bar.**
  - Gauntlet pack: contractor, gunner and rocket trooper each named by 16 or more of 24 judges.
  - Prologue pack: Mulroney named by 16 or more of 24.
  - Or the director's register rule under (c).
  - No other kind down by more than 3; feet, size caps and the prologue pilots unchanged.
- **Size.** 3 h of packs, plus 8 h of plates under (a)/(b), plus 2 h of residuals. Up to 16 images.
  **Lane B.**

### GA-22 Run-economy icons for 02 (P3, new)

- **Why.** 02 adds scrap, a re-roll, a second card, salvage and workshop rows (re-roll token,
  loadout slot, intel, hull, starting ghost), and asks 05 for icons or reuse
  (`02-core-loop-economy/PLAN.md`, section 5).
- **Change.**
  - Icons in the gauntlet effect-card language (`docs/decisions.md:1792`: one Codex image each,
    cream body, ink outline, amber only for fire or carried damage), or the weapon-icon rule (a cream
    silhouette in a 9 px ink ring, `docs/art/weapons.md`, Views).
  - Sizes come from 02's list. Lossless, no mips (PF-10's HUD rule). Provenance lines.
  - Labels follow 02's owner call 1; working names until then.
  - Stretch: 06's missing keyboard-atlas cells (06's list arrives on Day 2; 06 has a text fallback).
- **Bar.** 6 fresh judges match each icon to its term at HUD size, 5 of 6 or better. Colour law.
- **Size.** 4 h, 8 images or fewer. **Lane A** (lane B instead if the n36 shapes answer is (c)).

### GA-10 Art variants: every sheet swap ships with an in-game before (P2, kept)

- **Why.** The owner's rule: a visual change ships behind a flag whose `=off` is the before. Sheet
  redraws have shipped without one (the n35 kits, n36 shapes). 38 code sites compare
  `texture.resource_path` (measured today), so a loader handing back a renamed texture would break
  them.
- **Change.**
  1. New `ArtVariants` (`project/features/characters/art_variants.gd`) and
     `project/data/tables/art_variants.json` (plus schema). A row is
     `{id, default, files: {shipped path: variant path}}`.
  2. Variant files keep the shipped name in `project/features/characters/art/variants/<id>/<p70|p55>/`.
  3. At boot, in `CastFlags.apply` and before any card loads, each active row `take_over_path()`s
     its variants onto the shipped paths, so every loader and comparison sees the variant under the
     shipped name.
  4. Flags `--art-<id>=on|off`, accepted by one prefix rule in the KNOWN_FLAGS home that 09 moves out
     of `boot/launch_args.gd` on Day 1 morning.
  5. Guard: a variant keeps the shipped size (plus a tall pad), the grid and the sole-row alpha,
     unless its row names its own anchors.
- **Bar.**
  - Flag off gives shipped pixels; flag on gives the variant through both `load()` and
    `load_threaded_request()`, with the shipped `resource_path`.
  - The guard rejects a mismatch.
  - With no art flag, the build is pixel-identical (goldens, scenarios).
  - Mutation 80 % killed or better.
- **Tests.** `test_art_variants.gd`.
- **Size.** 4 h. **Lane A**, Day 1. **Rollback:** an empty table.

### GA-11 Sheet census (P2, kept)

- **Change.** `node tools/art/kind_sheets.mjs <kind> [--pitch=70|55] [--json] [--unreached]` lists
  every PNG the game draws for a kind, with role and selector:
  - `cast_cards.json` with the anchor classes;
  - the cop walk, hit and fall tables;
  - the `signature_kills.json` grids and own pieces (n36 pieces);
  - quest cards and portraits;
  - the variants table.

  `--unreached` lists dead art. Its users this week: GA-19 (each kind's strike context), GA-07 (the
  contractor quest card, the gunner fall), GA-05 (Rivet's plasma sheets).
- **Bar.** The contractor list matches `docs/decisions.md:1849`, adjusted for n36. The riot list
  includes `p55/cop_riot_rifle_burst.png`. Node tests use fixtures.
- **Size.** 3 h. **Lane A**, Day 1.

### GA-18 Judging service and the register package (P1, reduced)

- **Change.**
  1. **Day 1-2.** The per-roster silhouette packs with lane B (GA-07).
  2. **For 03's CB-04 and CB-05.** Every react cell 03 flips from under 2 is confirmed by at least
     2 of 3 fresh judges on its before and after strip pair, in their own order (03's protocol).
     These run on the days 03's lane posts strips (its plan: Days 3 and 5).
  3. **03's weight table.** A Day 2 spec for CB-04: a table of weapon class by body class to drawn
     amplitude (the robot kick in px and the hold ticks, the human flinch hold). It is checked so the
     drawn magnitude rank-correlates with delivered damage across the 14 weapons (Spearman 0.8 or
     more). It extends `RobotHitAnswer`'s three-way read (`robot_hit_answer.gd`) with sustained fire
     and heavy classes.
  4. **Read tests.** Strikes (GA-19, Day 4), fuse (GA-21, Day 6), weapon ID (GA-05, Day 5).
  5. **Day 6 register package.** Silhouettes per roster, the tell rows including the three strikes,
     and 03's react overlays, with a table of which waiver each piece of evidence retires.
- **Bar.** Every figure carries its 95 % Wilson interval. NEED director lines for each sync.
- **Size.** 2 h on Day 2 (spec) and about 8 h across Days 1-6. **Lane A.**

### GA-09 Texture residuals (P2, reduced; the conversion waits for OC-2)

- **Settled elsewhere.**
  - The lint is 08's PF-10: check `textures`, `tools/lint/texture_policy.json`, lands Day 1.
  - The BC7 conversion of the drifted imports waits for 08's owner call OC-2. Option A (BC7 for the
    499 files) costs about +0.58 GB on disk, because BC7 blocks are not compressed in the pck, and it
    makes the EXP-02 pck split due.
  - The conversion itself is one scripted `.import` commit on Day 6, after OC-2 and right after an
    integration merge, so no lane has open art that would conflict. The director's brief keeps it in
    GA-09, and 08's plan also schedules it in its lane C. It must run exactly once: the director
    names the lane, and lane A is ready to run it.
  - If the owner picks OC-2 option C (a 2x texel-density cut), that is 05's art-pipeline work next
    week.
- **What 05 keeps.**
  1. The `is_compressed()` guard and a BC7 test in `project/features/player/cover_upper_card.gd:64`.
     Rivet's BC7 equipped sheets can reach this reader today; if the test shows the cover ink
     already failing, report it as a live fix.
  2. A DEVIATION line, or a re-pack, for `rivet_guard.png` (re-pack if `PlayerGuardPose`,
     `player_guard_pose.gd:9`, is its only reader). A `DEVIATION AST-05` line with a re-check
     trigger for `tonnage_walk8_diag.png`. PF-10's baseline otherwise freezes both without a
     decision.
  3. The art gate on 08's OC-2 study package on Day 4: PSNR of 40 dB or more at 64 px/m with the
     print on, for 12 sampled sheets, and the ink edges at 32 px/m judged against the lossless
     stills. After the verdict, the same check on the Day 6 commit.
- **Size.** 3 h. **Lane A.**

### GA-13 Palette doctrine for what n36 shipped (P3, reduced)

- **Change.** Record what n36-hudfx shipped in `palette.json`'s accent rows and doc:
  - blood, use `player_hit_tone` on the screen and HUD layer (the owner's exception);
  - vermilion, use `enemy_low_hp` (the bar under 30 %).

  Check that the accent audit agrees, and write a decision line that answers 10's sign-off request
  on the hurt tone's colour and `side_bias`.
- **Bar.** The data-tables lint and the selftest accent gate pass.
- **Size.** 1 h. **Lane A.**

### GA-15 District look through LookZone (P3, droppable)

- **Change.**
  1. `DistrictLook` (`project/features/city/view/district_look.gd`) creates one LookZone per zone
     rect, with world uniforms only (wash, hatch, grime, age; no accent, `docs/decisions.md:116`).
  2. The values come from a `districts` block in `look_profiles.json`, with a 12 m fade, and are the
     director's.
  3. Flag `--district-look`.
- **Bar.**
  - The accent audit shows 0 world accents.
  - The junction and block goldens are bit-identical.
  - Docks and downtown stills at 32 and 48 px/m.
- **Size.** 5 h. **Lane E**, Day 6, only if GA-21 is done.

### GA-16 Night-grade stills for the owner (P3, droppable)

- **Change.** Stills only: the gauntlet street and the survival yard at wave 6 at 32 px/m, under day
  and under night with combat lights, plus the accent audit at night (`city_selftest.gd
  --grade=night`). They feed owner call C2.
- **Size.** 2 h. **Lane E**, Day 6, only if GA-21 is done.

## 4. Schedule

### 4.1 Lanes and write sets

Each lane is one worktree (`gtai-wt/<slot>`) and one branch `<run>-<lane>` from `int-<run>`. The
director merges into `int-<run>` every evening, and lanes merge `int-<run>` every morning.

| Lane | Items | Days | Write set (exclusive to the lane this week) |
|---|---|---|---|
| A infra and judging | GA-10, GA-11, GA-13, GA-09, GA-18, GA-22 | D1-D7 | <ul><li>`features/characters/art_variants.gd`, `data/tables/art_variants.json` and schema (B and D add rows); the `--art-` prefix line in 09's KNOWN_FLAGS home</li><li>`tools/art/kind_sheets.mjs` and its test</li><li>`data/tables/palette.json`</li><li>`features/player/cover_upper_card.gd` and its test</li><li>`player_guard_pose.gd` and `rivet_guard.png` (if re-packed)</li><li>`tools/art/silhouette_pack.py` (roster packs)</li><li>icon PNGs in the HUD art folder 02 names</li><li>`evidence/<run>/judges/**`</li></ul> |
| B long guns | GA-07 | D1-D4 | <ul><li>variant PNGs under `features/characters/art/variants/{gunner_barrel,contractor_rifle}/`</li><li>`features/characters/cast_card_kinds.gd` (`tall` as a per-kind table)</li><li>`cast_gunner_anchors.gd` and `cast_contractor_anchors.gd` (only if a mark moves)</li><li>`tools/art/cast_foe_soles.py` and the gunner tools (320-texel cells)</li><li>`test_cast_gunner.gd`, `test_cast_contractor.gd`</li></ul> |
| C strikes | GA-19 | D1-D5 | <ul><li>`cop_patrol_strike.png`, `swat_strike.png`, `contractor_strike.png` (p70, p55)</li><li>`features/characters/riot_attack_card.gd` (generalised) or a new `cop_strike_card.gd`</li><li>`street_cop_walk.gd` (the existing hook line only)</li><li>`cast_cards.gd`, `cast_card_pose.gd`, `cast_far_card.gd`, `data/tables/cast_cards.json`</li><li>`tools/fight_n33/cast_attack_fit.py`</li><li>`dev/foes_n33/tell_stills.gd` (three rows)</li><li>tests</li></ul> |
| D Rivet's blades | GA-05, GA-06 | D1-D5 | <ul><li>variant PNGs under `features/characters/art/variants/{plasma_blade,melee55}/`</li><li>`tools/melee/**`</li><li>`data/tables/weapon_art.json` (plasma_sword row)</li><li>`features/combat/weapons/art/plasma_sword/**`</li><li>`features/characters/rivet_swipe.gd` (glow only)</li></ul> |
| E world | GA-08, GA-21, GA-15, GA-16 | D2-D6 | <ul><li>`core/render/prop_base.gd` (moved)</li><li>`features/city/view/prop_cards.gd` (base draw), `district_look.gd`</li><li>`data/tables/look_profiles.json` and schema</li><li>`features/vehicles/art/<pitch>/` fuse cells, `data/tables/vehicle_fire_anchors.json` and schema</li><li>`features/city/art/decals/` debris</li><li>tests</li></ul> |

Shared files:
- `art_variants.json`: append rows.
- The KNOWN_FLAGS home: one line per flag.
- `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`, `tools/debt/baseline.json`: the director
  merges by union.
- `cast_card_kinds.gd`: only lane B touches it this week. Lane C reads `foot_y` and does not edit it.

Capacity and ordering:
- At most 5 lanes run Godot-heavy steps at once.
- Codex-heavy days are staggered: C on D1-D2, B on D2-D3, D on D1 and D3-D4, E on D4-D5, A on D3.
- If the director caps area 05 lower, drop in this order: GA-16, GA-15, GA-22, then GA-21's debris
  (the fuse stays).

### 4.2 Day by day

| Day | A infra and judging | B long guns | C strikes | D Rivet's blades | E world |
|---|---|---|---|---|---|
| D1 Wed 12-02 | GA-10 variants with tests; GA-11 census with tests | GA-07 per-roster packs; census check of contractor and gunner sheets | GA-19 designs (3 kinds); patrol plates p70/p55, fit | GA-05 three concepts; GA-06 `--pitch=55` and p55 reach base | — |
| D2 Thu 12-03 | GA-18 roster judging (24 + 24); weight spec for 03; GA-13 palette rows; GA-09 guard and DEVIATIONs | per the n36 call: plates, or (c) the colour pack and register proposal | SWAT and contractor plates, fit | GA-06 p55 fits | GA-08 PropBase move, PropCards base, unit audit |
| D3 Fri 12-04 | GA-22 icons; 03 CB-04 blind confirmations | plates finish; `tall` table, gunner fall cells, 320-cell tools | strike cards, cast strike row, flag, tests; merge for 04's take | GA-05 blade production at p70 (C1 default at noon) | GA-08 chunk_cost A/B, stills; merge |
| D4 Sat 12-05 | OC-2 art gate (08 package); GA-19 read test | 24-judge check on int; quest card residual; report | ruler rows, takes with 04, scenarios, reels, mutation | GA-05 p55, held/pickup/icon, variants | GA-21 after 07's takes: fuse design and anchors |
| D5 Sun 12-06 | 03 CB-05 blind confirmations; GA-05 weapon-ID round; icons finish | (if (c): takes GA-22 from A) | fixes; report | takes; report | GA-21 fuse cells; wreck ink-out; debris decals |
| D6 Mon 12-07 | GA-18 register package; GA-21 fuse read test; the OC-2 import commit (run it if the director names lane A, else check it) | — | — | — | GA-21 finish; GA-15/GA-16 if time; report |
| D7 Tue 12-08 | owner page stills; gate support | on call | on call | on call | on call |

D7 is the director's day: flip review, the `int-<run>` gate (lint, unit, scenarios, parity, reels,
evidence), and the owner artifact page.

Day 1 lands something small and verifiable in every running lane:
- **A:** `ArtVariants` and `kind_sheets.mjs`, with tests.
- **B:** the two roster packs.
- **C:** the patrol strike sheet at both pitches, with boots byte-exact (pixel check).
- **D:** the p55 reach table and three concept stills.

### 4.3 Owner calls in the week

- **C1** (plasma look) is posted on Day 1 with the concept stills. Lanes use the recommendation if
  there is no answer by Day 3 noon.
- **C2** (time of day) goes on the Day 6 page only if GA-16 ran.
- Calls 05 depends on but does not ask (section 6) are read from their owners' pages: the n36 shapes
  call (before Day 1), 04-C1 (Day 3), OC-2 (Day 4-5).

## 5. Cross-area interfaces

| Area | 05 needs | 05 gives | Files both may touch |
|---|---|---|---|
| 01 narrative-quests | Notice of quest 2 cast or boss art; act-1 concept rounds after their C1 (next week unless the director re-orders) | The contractor carry on quest 1's guard card if the census finds it low; review of concept briefs; `portraits.json` rows on request | `portraits.json` (05 adds rows), `boot/collect_call/view/*` (05 reads only) |
| 02 core-loop-economy | The list of new UI elements with sizes; names per their call 1 | GA-22 icons, or reuse of existing HUD art | HUD art folder, provenance |
| 03 combat-balance | Strip pairs for each flipped react cell on the days CB-04 and CB-05 post them | The weight-table spec (D2); blind confirmations; character PNGs stay 05's (03 changes view code only) | `features/combat/react/**`, `kills/kill_split_halves.gd`, `kills/kill_shock_fx.gd` (03's this week) |
| 04 ai | AI-02 weapon rows and phases by Day 2; shared takes under `--foe-close=answer` on Day 3-4; the timing frozen once the cells land | GA-19 strike cells and their tell rows. The optional sim-cop aim pose (AI-08) waits | `data/tables/enemies.json` (04's; 05 reads), `dev/foes_n33/tell_stills.gd` (05 adds rows) |
| 06 frontend-ux | The range for reviews (n36); the missing keyboard-atlas list on Day 2 | GA-13 palette rows; icon and glyph cells (GA-22 stretch) | `features/pad_glyphs/*`, `hud_art.json` (06's) |
| 07 vehicles-city | Their Day 4 takes and still points; OK on the `PropCards` base hook; `CityEdits` for knocked props; debris rows in `city_textures.json` (07 adds them) | GA-21 art and fire anchors; GA-08 bases that leave with a knocked prop | `vehicle_fire.gd`, `vehicle_cards.gd`, `chunk_view.gd`, `city_textures.json` (07's); `prop_cards.gd` (05's this week) |
| 08 performance | PF-10 from Day 1; the OC-2 package on Day 4; the Day 6 import commit; fight-gate A/B for GA-19 and GA-21; a Deck-row still of new silhouettes | The art gate on OC-2; pck bytes and VRAM per new file in every report; shaders for the prewarm list; texel-density work if OC-2 is C (next week) | `**/*.png.import` (one scripted commit after OC-2, in the lane the director names), `tools/lint/texture_policy.json` (08's) |
| 09 code-health | The KNOWN_FLAGS home on Day 1 morning, with room for the `--art-` prefix rule | No new lane-named `dev/` folder; variants retire by renaming over the shipped file once a flip has held | the KNOWN_FLAGS home, `tools/debt/baseline.json` |
| 10 audio-feel | The drawn event ticks they align to | Strike blow ticks (row 2), the fuse stages, the plasma hum timing; a decision line on the hurt tone | `audio_cues.json` (10's) |

## 6. Calls for the owner

05's own calls this week:

- **C1 Plasma sword look** (weapon design; Day 1 concept stills).
  - **A (recommended):** a white-hot core, amber halo and ink rim, tapered from a pronged emitter.
  - B: a segmented plasma ribbon.
  - C: a flame-edged blade.
  - D: keep the current blade.
  - A sits inside the colour law and differs most from the katana in grey.
- **C2 Time of day in play** (design; Day 6 stills, only if GA-16 ran). Nothing ships before the
  pick.
  - A: day only, as now.
  - **B (recommended as a flagged trial next week):** gauntlet and survival waves 6 and later under
    the night grade with combat lights.
  - C: quest acts pick the grade.
  - D: a dusk ramp across the waves.

Calls 05 depends on but does not ask:

- **The n36 shapes call** (a gunner barrel, b contractor rifle, c accept), in the n36 verdict.
  - 05's input: the swaps that matter happen inside a roster. Mulroney never meets the rocket
    trooper, gunner or contractor, so much of his 3/24 is likely a lineup artefact; the prologue
    pack measures it.
  - If one plate pass is wanted now, (a) addresses the gunner, the thief of the rocket trooper's
    read that shares its roster.
  - GA-07 runs the per-roster packs either way.
- **04-C1** (what a gunman does when rushed): GA-19 matters only under its option (b).
- **08 OC-2** (texture memory): GA-09's conversion and art gate follow it.
- **02 call 1** (currency names): GA-22's labels follow it.

Dropped as moot:
- the contractor carry scope (built by n36 C1);
- the shooter tell style (n36 shipped brace plus glint);
- Mulroney's kit (built by n36 C3);
- the robot reaction strength (03's now).

Colour values, line weights, district print values, flame timings and icon styling are decided by
the director inside the colour law and reported as DECISION lines (`docs/decisions.md:1633`).

## 7. Out of scope / later

- 3D or Unreal work; `docs/spike3d/` is off limits.
- Robot hit reactions, blade openings and baton locks: 03 (CB-04, CB-05).
- The texture lint (08 PF-10). The import commit runs once after OC-2, in the lane the director
  names (GA-09). A texel-density cut is 05's work next week, only if OC-2 is C.
- The card minification probe (GA-17): offered to 08's OC-2 study as a third lever (mips plus a mip
  filter on the cast sheets: shimmer against VRAM).
- p55 armed walk and run grids for Rivet's other 13 weapons.
- The rear-facing patrol tell (the body hides the pistol; n36-tells T3).
- The sim-cop aim pose for 04's AI-08.
- 01's mission-floor dressing and act-1 concept rounds.
- 07's alley ground, corner parapets, turf dressing and the look below 32 px/m.
- `dots` and `behaviour` waivers (04, 03).
- BC7 for souls art (outside the n9 decision).
- New enemy kinds; humongous foes (rare by owner preference).

## 8. Builder briefs

Paste the common preamble, then the lane block. Replace `<run>`, `<slot>` and `<date>`.

### 8.0 Common preamble (every lane)

```text
You are an Opus builder for RTAI: Uprising (repo C:\Users\kazda\kiro\gtai, internal id gtai), area 05
graphics-art, run <run>, lane <lane>, worktree C:\Users\kazda\kiro\gtai-wt\<slot>, branch <run>-<lane>
from int-<run> (which contains n36). You are bound by STANDARDS.md and AGENTS.md (read its Top rules
and Commands). Read first: docs/week/2026-12-01/05-graphics-art/PLAN.md (your items, bars and write
set), the n36 lane reports docs/day/2026-12-01/n36-*/REPORT.md for your area, docs/decisions.md from
line 1800 (n35, n36 and the owner verdicts), docs/art/cast-checklist.md, docs/enemies/pipeline.md.

Setup. A fresh worktree lacks the native DLLs and godot-cpp: copy godot-cpp from an existing
worktree and build (cd native && scons platform=windows arch=x86_64 target=template_debug); never copy
old DLLs. Then import once ("$GODOT_BIN" --headless --path project --import). Art PNGs are Git LFS:
take a before sheet with node tools/film/blob.mjs <rev>:<path>, never git show. Re-import after
replacing a sheet before any lineup or take.

Rules. Stage per path and commit each task as it lands; never git add -A/./-u, stash or reset --hard.
Type everything. Files about 200 lines (300 hard stop), functions 40 lines or fewer, 5 parameters max.
Files past 200 lines must not grow: extract first (street_cop_walk.gd, foe_cast_view.gd, rivet_walk.gd,
city_view.gd). No print(): use Log. New flags go in the KNOWN_FLAGS home 09 sets up on Day 1 (sheet
swaps through ArtVariants' --art-<id>), never a raw OS.get_cmdline_user_args read. No new lane-named
dev/ folder. Art follows 08's `textures` lint (tools/lint/texture_policy.json): BC7
(compress/mode=2, high_quality=true) under features/{characters,city,vehicles}/art; lossless with no
mips for HUD and UI. Do not edit: tools/enemy/waivers.json, project/data/tables/enemy_register.json,
docs/enemies/register.md (director); enemies.json, weapons.json, melee_weapons.json (03/04);
features/combat/react/**, kills/kill_split_halves.gd, kills/kill_shock_fx.gd (03 this week);
features/city/gen, chunk_view.gd, city_district.json, city_textures.json, features/vehicles/*.gd (07).

Art. Concepts and plates are Codex image_gen images that you (Opus) prompt and direct; never
script-drawn vector sheets. Keep weapon nouns out of prompts ("scrap-built tool"); no franchise name,
real artist or GTA reference (LEG-04). Rivet wears a rigid striped hazard collar, never a scarf or
cloth. Put a Rivet inset in every design to check scale; most foes stay near Rivet's size. Colour law
(project/data/tables/palette.json): the world is ink, paper and greys; red is blood only (the player's
hit tone is the owner's one exception); vermilion is danger, objectives, pickups that matter and
Rivet's collar; teal is souls only; amber is fire, heat, plasma and electric overload; cop blue stays
on cops. Colour, line weight and small FX values are yours to decide inside the law: DECISION lines,
never owner calls. One provenance line per shipped AI-derived PNG in
steam/ai-provenance/2026-12.jsonl. Masters in C:\Users\kazda\kiro\gtai-masters\<run>\<lane>\
(frames.json, best first); working files in C:\Users\kazda\kiro\gtai-art\<lane>-<run>\.

Machine. Godot windows open on the secondary screen (--position 0,1440). The machine is shared: runs
queue through the run ledger, so label contended timings. Never taskkill Godot by image name (n36
killed another lane's run that way). Delete raw .avi after encoding. No 3D or Unreal work;
docs/spike3d/ is off limits.

Play before reporting. Run quest 1 (res://boot/quest1.tscn) and the gauntlet
(res://dev/gauntlet/gauntlet.tscn -- --pick-view) windowed, with the bot pilot, where your change shows.
Use the range (res://dev/range/range.tscn, every kind as a dummy) for close looks. Look at frames at
32 px/m and write what you saw, gameplay first.

Gates: node tools/lint/lint.mjs; node tools/tests/run_unit.mjs --changed (say when it falls back);
node --test for any Node tool you touched. For new logic, after committing:
node tools/mutate/mutate.mjs --file=<file> --max=20, quoting killed/(killed+survived). Before the
report: node tools/evidence/cites.mjs <your REPORT.md>.

Report. Write docs/day/<date>/<run>-<lane>/REPORT.md (if the harness blocks the write, put the whole
report in your final message). Include:
- what landed per item, with commits;
- every bar as before -> after with its evidence path (evidence/<run>/<lane>/...);
- images used against the budget;
- flags and defaults; pck bytes and VRAM added;
- what did not work;
- NEED director lines;
- owner calls only for play readability or design, with stills and 2-4 options;
- minutes spent.

Decisions. One line each in docs/decisions.md: "- [YYYY-MM-DD] DECISION <area> <run> <item>: what was
chosen, the numbers that chose it, what was rejected; --flag=off is the before."
```

### 8.1 Lane A: infra and judging

```text
Goal: the enablers every 05 lane uses (an in-game before for sheet swaps, a sheet census), the
week's blind judging (including 03's react confirmations), the texture residuals, icons for 02.

D1  GA-10 ArtVariants: project/features/characters/art_variants.gd + data/tables/art_variants.json
    (+ schema), rows {id, default, files}; variant files keep the shipped name under
    features/characters/art/variants/<id>/<p70|p55>/; CastFlags.apply take_over_path()s them onto the
    shipped paths before any card loads; --art-<id>=on|off through one prefix line in 09's KNOWN_FLAGS
    home; guard (size or size + tall pad, grid, sole-row alpha). Tests test_art_variants.gd (both load
    paths, shipped resource_path, guard). Mutation >= 80 %.
D1  GA-11 tools/art/kind_sheets.mjs <kind> [--pitch] [--json] [--unreached] (+ test with fixtures):
    contractor list = docs/decisions.md:1849 adjusted for n36; riot includes p55/cop_riot_rifle_burst.png.
    Publish lists for the contractor, gunner, patrol, SWAT and Rivet's plasma sword to lanes B, C, D.
D1-2 GA-18 roster packs with lane B: python -I tools/art/silhouette_pack.py --sheet=<lineup body
    sheet> --columns=<prologue five> and --columns=<gauntlet ten>, --judges=24 each; fresh blind judges
    (12 Sonnet, 12 Opus, own shuffles, only the blind folder); judge_rates.py --merge. Evidence in
    evidence/<run>/judges/rosters/.
D2  Weight-table spec for 03's CB-04 (a decision-ready note in your report and a DECISION line):
    weapon class x body class -> drawn amplitude (robot kick px and hold ticks, human flinch hold),
    with the drawn magnitude rank-correlated to delivered damage across the 14 weapons
    (Spearman >= 0.8); build it on RobotHitAnswer's read (features/combat/react/robot_hit_answer.gd).
D2  GA-13 palette.json accent rows: blood use player_hit_tone (screen/HUD, the owner's exception),
    vermilion use enemy_low_hp (the bar under 30 %); accent gate passes; a decision line signing off
    10's hurt-tone colour and side_bias question.
D2  GA-09: is_compressed() guard + BC7 test in project/features/player/cover_upper_card.gd:64 (say if
    the cover ink already fails on Rivet's BC7 sheets); rivet_guard.png re-pack (if PlayerGuardPose is
    its only reader) or DEVIATION AST-05; DEVIATION AST-05 for tonnage_walk8_diag.png with a re-check.
D3  GA-22 icons for 02 (list and sizes from 02; names per their call 1): Codex, cream body, ink
    outline, amber only for fire or carried damage; lossless, no mips; 6-judge term match >= 5/6.
    Stretch: 06's missing keyboard-atlas cells.
D3, D5 Blind confirmations for 03 (CB-04, then CB-05): each flipped cell needs >= 2 of 3 fresh judges
    on its before|after pair in their own order.
D4  The art gate on 08's OC-2 package: PSNR >= 40 dB at 64 px/m (print on, 12 sheets) and ink edges at
    32 px/m against the lossless stills; GA-19 read test (6 judges, 20 idle|mid pairs per kind).
D5  GA-05 weapon-ID round (12 judges, grey lineup of Rivet with the five melee weapons at 32 px/m).
D6  GA-21 fuse read test. The OC-2 import commit after the integration merge: run it if the director
    names lane A (tools/handheld/bc7_arm.mjs's rewrite, one scripted commit), else check 08's with the
    same PSNR sample. The register package: silhouettes per roster, tell rows incl. the three strikes,
    03's overlays, a table "evidence -> waiver it retires" with Wilson intervals; NEED director: sync.
D7  Stills for the owner page and gate support.

Gates: common, plus node tools/selftest/run.mjs (GA-13, GA-09), the 68 scenarios after GA-10
("$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd; digests must not move).
Images: <= 8. Decisions: the variants mechanism, the weight spec, the palette rows, GA-09's lines.
```

### 8.2 Lane B: long guns

```text
Goal: the four long-gun kinds stop taking each other's names where they actually meet, on the owner's
n36 shapes answer: (a) gunner barrel, (b) contractor rifle, (c) accept.

D1  With lane A: the per-roster packs (prologue five, gauntlet ten), 24 judges each. Read the census
    lists for the contractor and gunner (quest standing card, gunner fall).
D2-3 If (a) and/or (b): one Codex design each, pre-judged on a mock of the gauntlet pack (12 judges;
    drop any design that >= 3 judges give another long-gun kind's name), then plates (kit_redraw.py) at
    both pitches: the gunner's barrel moved (other shoulder or up the middle; ~7 plates) and/or the
    contractor's rifle longer and thinner (~6 plates); boots byte-exact; variants rows gunner_barrel,
    contractor_rifle.
    If (c): no plates; build a colour pack (the shipped lineup in colour at 32 px/m, same shuffles) and
    write the register proposal for the director (silhouette judged per roster, or on the colour sheet
    for the four long-gun kinds), with both packs' numbers.
D3  Residuals either way: CastCardKinds.tall becomes a per-kind table and covers the gunner's fall
    (the muzzle brake clips today); tools/art/cast_foe_soles.py and the gunner tools read 320-texel
    cells (n36-shapes NEED 2); the contractor's quest standing card carries the rifle if the census
    shows it drawn low (variant).
D4  24-judge check on int-<run> (gauntlet pack: contractor, gunner, rocket trooper >= 16/24; prologue
    pack: Mulroney >= 16/24; nobody else down > 3); feet (node tools/art/cast_feet.mjs <dir> 32
    robot_gunner,contractor), size caps, prologue pilots unchanged; report.
    If (c), hand lane A's GA-22 icons over to yourself from D4.

Gates: common, plus the 68 scenarios once, node --test "tools/art/*.test.mjs", python -I <tool>
--selftest for tools you touched. Images: <= 16. Decisions: the roster finding, the plates or the
register proposal, the tall table.
```

### 8.3 Lane C: strikes

```text
Goal: 04's close-range answers (AI-02: the patrol cop's pistol whip, the SWAT and contractor rifle
butt, an 18-tick wind-up) draw as whole figures, never as the flat cut parts.

D1  Designs (Codex; each kind's planted walk row 1 as ref, its own kit, the contractor from his
    shoulder carry): row 0 cocking, 1 cocked, 2 the blow, 3 recovery. Patrol plates at p70 and p55:
    cop_patrol_strike.png, 5 facings x 4 rows in the cop_riot_attack.png layout, fitted by
    tools/fight_n33/cast_attack_fit.py (generalise riot_attack_fit.py), boots byte-exact (pixel check).
D2  swat_strike.png and contractor_strike.png at both pitches, same method.
D3  Code: generalise RiotAttackCard into one strike-card table (riot, patrol, SWAT), keeping the single
    hook at street_cop_walk.gd:138 (the file is past 200 lines: do not grow it); the contractor: a
    `strike` role in data/tables/cast_cards.json, CastCards.Sheets.strike, a strike row in
    CastCardPose and CastFarCard from the swing phase (row_at semantics: wind-up halves 0 and 1,
    active 2, recovery 3) with the phases of 04's pistol_whip / rifle_butt rows; flag
    --strike-cards=on|off (reachable under 04's --foe-close=answer). Tests test_cop_strike_card.gd,
    test_cast_card_pose.gd. Merge by D3 evening so 04's take draws the cells.
D4  Measure: add the three strikes to dev/foes_n33/tell_stills.gd KINDS; idle -> mid >= 300 px and
    another cell at 32 px/m, both pitches; idle|mid pairs for lane A's read test; with 04's lane, the
    64 px/m rush take and the 32 px/m wave-2 take, --strike-cards=off|on, counting frames where a
    striking figure shows rig parts (bar 0); 68 scenarios (digests unchanged); node
    tools/reel/run_reels.mjs (combo at least); scenario_rig_stress in budget; mutation on the card.
    Flip on when the ruler passes and 04's answer is on.
D5  Fixes from the merge; report.

Gates: common. Images: <= 18. Decisions: the strike rows and their timing, the flip with the ruler
numbers.
```

### 8.4 Lane D: Rivet's blades

```text
Goal: the owner's melee asks in the view the game plays: the plasma sword reads as an energy blade on
Rivet's p70 and p55 sheets, and every melee weapon's drawn reach fits at p55 as it does at p70.

D1  Three plasma concepts (Codex; Rivet's p70 idle and strike cells and the katana strip as refs): A
    white-hot core + amber halo + ink rim from a pronged emitter; B segmented ribbon; C flame-edged; each
    at true 32 and 64 px/m on asphalt and cream paving; post for owner call C1 (default A by D3 noon).
D1  tools/melee: --pitch=55 for blade_volume*.mjs, reach_table.mjs, layer_split.mjs (+ tests); p55
    reach table, five weapons x 8 facings -> evidence/<run>/melee55/base/.
D2  GA-06 fits for facings outside +-10 % (claw 1.85, baton 2.65, plasma 2.65, saw 2.10, katana its n34
    target) with tools/melee/art/{blade_warp,shift_tail,claw_windup,saw_lengthen,fit_claw_strike}.py or
    one Codex cell edit; seats re-measured if a sheet height changes; variants row melee55. Bar: 8/8 at
    p55 for all five; p70 unchanged to the centimetre; hit reach and DPS unchanged.
D3-4 GA-05 the chosen blade on every plasma-sword sheet the census lists (p70: eq, eq_left, windup,
    left_windup, left_strike, walk grid, run grid; p55: eq, eq_left, windup, left_windup, left_strike):
    blade pixels only, body byte-exact; deterministic re-shade along the blade axis
    (tools/melee/art/cell_axis.py) where it works, Codex blade edits where not; held/pickup/icon from
    the same concept (tools/art/plasma_blade_fit.py, weapon_art.json row); optional glow behind its own
    flag (shader on 08's prewarm list); variants row plasma_blade.
D5  Bars: no vermilion/blood/teal pixel in edited cells; blade_volume within +-2 % of n34 on 8 facings;
    lane A's weapon-ID round (plasma >= 8/12, katana not below base); gauntlet seed 7 take at 32 px/m
    before (--art-plasma-blade=off) | after; range still at 64 px/m. Flip on when the bars pass. Report.

Gates: common, plus node --test "tools/melee/*.test.mjs". Images: <= 22. Decisions: the blade design
and colours, each p55 fit with before -> after reach, the flips.
```

### 8.5 Lane E: world

```text
Goal: in the streamed city a player tells at a glance what blocks (and, with 07's --city-cover, what
stops rounds); 07's burning cars say when they will blow, and wrecks and knocked props leave readable
aftermath. Agree hook points with area 07 before D2.

D2  Move PropBase from project/features/gauntlet/prop_base.gd to project/core/render/prop_base.gd (class
    name unchanged; LAY-05); test_prop_base.gd moves with it. Draw the base of every solid prop
    (city_textures.json solid) with its card in PropCards' draw path (prop_cards.gd); never edit
    chunk_view.gd (07's VC-16 splits it); no new canvas item per chunk; a knocked prop (07's CityEdits,
    --props-break) loses its base; flag --city-bases. Unit audit test_city_prop_bases.gd over chunks
    generated in memory (CityGen.from_tables): every solid prop has a base equal to its footprint
    within 0.25 m, no passable prop has one.
D3  "$GODOT_BIN" --path project -s res://dev/bench/chunk_cost.gd -- --arena=city --bot=rivet
    --view=combo --out=<abs> off|on (frame_us p99 inside the A/A noise); 32 px/m stills at 07's VC-12
    audit sites before|after; the block-site golden re-blessed only for the intended change, with
    evidence; accent audit unchanged. Merge.
D4  After 07's Day 4 takes (their still points): the fuse design (a Codex concept; the cells by Codex
    edits of the pitch fire sheets, or procedural the way tools/art/weapon_fx.py draws weapon FX):
    smoke and a lick under the bonnet, a bonnet flame, a pre-blast flare in the last 0.5 s; danger-vermilion cores
    allowed (docs/decisions.md:862); the flare inside the flash budget. Anchors per car art and view in
    data/tables/vehicle_fire_anchors.json (+ schema), measured from the card atlases.
D5  Fuse cells beside each pitch's features/vehicles/art/<pitch>/fx_fire.png; the wreck ink-out spec on
    the corpse decay curve plus a flat soot scorch (no base); debris decals for 07's breakable classes
    and a blown car's glass and parts, flat, ink and paper, in features/city/art/decals/. Wiring is
    07's (vehicle_fire.gd, vehicle_cards.gd); wire the fuse yourself only with 07's OK after their merge.
D6  Fuse read-test pairs for lane A (one car early and late in its fuse at 32 px/m); fight gate if
    nodes were added per burning car; GA-15 district look and GA-16 night stills only if time; report.

Gates: common, plus the 68 scenarios, node tools/selftest/run.mjs (goldens and accent gate).
Images: <= 10. Decisions: the base rule in the city, the fuse stages and colours, the debris set, the
golden re-bless with its before/after.
```
