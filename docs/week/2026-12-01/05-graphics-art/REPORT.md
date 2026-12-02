# 05 Graphics, art: week report (sessions 1-7)

The builder could not write this file itself, so the director saved it from the builder's final message. Branch `wk-05-graphics`, last commit `cd12ee965`.

No item is finished end to end:
- The end-of-lane gate and reels were not run. The machine was above 80 % CPU, so the builder ran lint and the unit tests for each changed file instead.
- 09's flag registry reached `int-week` only after the session ended.
- 04's AI-02 strike timing has not landed.

## Session 7 (07's breakable props merged)

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| Toppled / debris art for the 12 breakables (07 VC-16 ask) | DONE under `--props-break` | `552299732` | `features/city/art/props/fallen_props.png` (Codex, a 4 × 3 sheet in `city_textures`' breakable order, keyed, BC7 + mips): each prop on its side with a few broken bits (the lamp's cracked globe, the hydrant's splash, spilled trash, letters, a snapped bench slat, the smashed signal head, a bent sign, a snapped bollard, broken barrier legs, scattered newspapers). `CityFallenArt.draw` replaces 07's flattened, dimmed copy through one hook line in 07's `chunk_view_marks.gd`. Poles lie at their height (lamp 4.2 m, signal 4.0 m); smalls draw a little wider than they stood. The bollard draws the stump and the fallen post from its cell. Unit: `test_city_fallen_art` (each breakable has art, a non-breakable keeps the placeholder) |
| Cast shadow of a knocked prop | DONE | `552299732` | The cause: the bake pushes a prop's shadow command 0.18 m down-right of the prop (`ChunkBuild.add`), but `CityEdits.knock` marks only commands at the prop's exact spot, so the shadow was never marked. `CityFallenArt.knocked` also counts the knocked prop's offset shadow command (cached per chunk and knock count); 07's `chunk_view.gd` knock line calls it instead of `is_knocked` (same line count). View only: the sim ledger and cells are unchanged |
| Light of a knocked lamp | DONE | `552299732` | `CityPropLights` skips knocked lamps when it reads the heads, and re-reads when the knock count moves. Unit: two lamps at night hold 2 lights, then 1 after one is knocked |
| Stills, 48 px/m, combo | DONE | `552299732` | `dev/showcase/city_frame.tscn --props-break=on --knock=14`, standing / 07's placeholder (`--fallen-art=off`, a dev A/B switch) / drawn, day and night (`--grade=night`): `evidence/week/05-graphics-art/props_break/`. In the placeholder the knocked lamps keep their cast stroke and their light at night; in the drawn arm both are gone |
| Corner / court parapets through 07's roof hook | DONE behind `--city-parapets` | `d973b7e23` | `CityParapets` is attached to `ChunkLift.roof_hook` (07's `RoofOverlay`, on int-week since this session) from one line in `city_view.gd`. On every exposed side of a lifted roof (`sides_open`: block corners get two, court and alley faces get theirs) it draws roof_edge_tone's coping band (the cap tiles and the hatched line, 0.9 m), world-aligned with the caps facing out, over the roof art. Tilted views only (the flat `top` view never calls the hook); a side across a chunk edge reads closed (07's rule). Stills, 48 px/m combo, off left / on right: `evidence/week/05-graphics-art/city_parapets/`. Unit: `test_city_parapets` (one band per open side, none on a closed roof). Seen in the stills: the band can cover roof gear right at the edge |

`city_frame.gd` gains `--fallen-art=off` and `--grade=<id>` in its own `_art_arg`, which keeps 07's functions under 40 lines.

**Session 7 gates** (`tools/evidence/run.mjs --no-bench`): at `a7556cd9d` (props-break art) all PASS; after the int-week merge with 07's roof hook and the parapets, re-baked, at `d795bb09f` all PASS: lint 22/22; unit 5,867 passed, 0 failed, 2 skipped; scenarios 71/71; parity bit-exact; selftest, 0 placeholders; release-compile 1,212/0.

### Session 7 decision lines
- [2026-12-02] DECISION 05 wk city parapets: drawn ON the lifted roof through 07's RoofOverlay hook, one coping band per exposed side, behind `--city-parapets` (default off); the flat view keeps none (the hook is tilt-only).
- [2026-12-02] DECISION 05 wk props-break art: a knocked breakable draws a drawn toppled-and-debris cell (`fallen_props.png`), not a squashed copy; its offset shadow command is hidden from the view (the ledger is untouched); a knocked lamp gives no light. All only under `--props-break`.

## Session 6 (int-week merged twice: city v36, then v39)

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| GA-05 pronged emitter | DONE (owner C1 pending) | `6aa7b2f6e`, `54b690937` | A drawn hilt edit on all 18 `plasma_blade` variant files. The sheets are packed into plates (`tools/art/kit_redraw.py`). Codex draws two curved dark-metal prongs clasping the glow (11 plates: strips p70/p55, run8 ×4, walk ×2, kit ×1). Each plate is fitted back by body IoU (min 0.934). Then `tools/melee/art/emitter_paste.py` pastes only the pixels inside a hilt mask: on Rivet, a disk of radius about 1.3 × the blade width at the blade's grip end, the end with more of his dark hand pixels around it; for the item drawings (`--kit`), the 12 % column window holding the most edit. Every pixel outside the mask, alpha included, stays byte-exact, so anchors, soles and reach tables hold (`test_art_variants` 9/9). Same paths as before, so no new texture-policy line was needed; 18 provenance lines. Crops, shipped left and edit right: `evidence/week/05-graphics-art/plasma/emitter/`. Weak spots: on the back-facing walk rows the edit mostly drew plain metal; a few p55 hilts show a white notch where the mask cuts the glow core |
| Alley ground art (07 VC-13 ask) | DONE behind `--city-openings-art` | `e5392a951`, `03204d355` | `features/city/art/ground/alley_ground.png` (Codex, 768 px, cross-faded to tile east-west, BC7 + mips) is drawn over the baked plain asphalt on every alley tile, turned half a turn on odd columns. View only: `CityOpeningArt`, one hook line in 07's `chunk_view.gd` and one bind line in `city_view.gd`; the bake and its goldens are untouched. Stills (city v39, combo, 32/48 px/m, off left / on right): `evidence/week/05-graphics-art/city_openings/{downtown,dock}_alley_*` |
| Corner / court parapets (07 VC-13 ask) | NOT DONE here (tried, dropped; done in session 7 through 07's hook) | `03204d355` | I drew roof_edge_tone's parapet band on each roof tile's bare faces (block corners, court inner faces). The roof plates cover the whole roof ground, in `top` as well as in `combo`, so the band never shows (`city_openings/downtown_court_top_48ppm_parapet_band_hidden.jpg`). I removed the code rather than ship dead code. A parapet has to be drawn in the roof pass (07's `ChunkLift` under a tilt, the roof band flat), at the lifted roof's edge |
| Turf art for `turf_a` (07 VC-14 ask) | DONE behind `--turf-art` | `03204d355` | `features/city/art/decals/turf_tags.png`: six hand-painted territory marks (crown, struck circle, arrow, tallies, skull with wrench, smear), Codex, keyed and recoloured to a dull oxblood (strict-red share 0.0). `CityTurfArt` puts one mark on 35 % of a turf's street, kerb and plaza tiles. The mark, its spot and its turn come from the tile's own hash, and it stays inside the tile. Any zone with a `faction` gets them, so 01's real faction inherits them. The world grade draws the marks as dark ink paint on both cream pavement and asphalt. Stills: `city_openings/turf_a_{32,48}ppm_off_left_on_right.jpg`. Unit: `test_city_turf_art` (share 0.35 ± 0.1, stable, none off-turf, off draws nothing) |
| Seated Rivet still | WAITS | | for 01's `seat_cars` (see Needs) |
| GA-15, GA-16 | NOT DONE | | out of time |

Also: `city_frame.gd` lost its registry-row fallback in 07's `--places` merge; restored, so `--city-bases`, `--city-openings-art` and `--turf-art` pass again. Each int-week merge was followed by a re-bake per BULLETIN (v36, then v39).

**Session 6 gate** (`tools/evidence/run.mjs --no-bench` at `54b690937`, city v39 re-baked): all PASS. Lint 22/22; unit 5,843 passed, 0 failed, 2 skipped; scenarios 71/71; parity bit-exact; selftest goldens 11/11 and 5/5, 0 placeholders; release-compile 1,205/0.

### Session 6 decision lines
- [2026-12-02] DECISION 05 wk GA-05 emitter: a drawn hilt edit (Codex plate edit pasted through a hilt mask, `tools/melee/art/emitter_paste.py`), not procedural prongs; body pixels byte-exact; the 18 files stay at their paths inside `plasma_blade`.
- [2026-12-02] DECISION 05 wk city openings art: the alley ground is drawn by the view over the baked asphalt behind `--city-openings-art` (default off), not baked, so 07's goldens do not move; the parapet half is dropped because a ground band hides under the roof plates.
- [2026-12-02] DECISION 05 wk turf art: territory marks drawn by the view on any zone with a `faction`, behind `--turf-art` (default off); oxblood paint outside the strict signal red; the faction-specific mark waits for 01's call 9 b.

## Session 5

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| GA-08 stills | DONE | `3227bff14` | `dev/showcase/city_frame.tscn` under `--view=combo` (p70), 32 and 64 px/m, `--city-bases=off` left / `on` right: `evidence/week/05-graphics-art/city_bases/focus{1,2,11}_{32,64}ppm_off_left_on_right.jpg`. At 64 px/m the base reads (focus 11: the plaza planters and bins); at 32 px/m it is faint. The base sits on the collision footprint, so it shows a little north of a card's foot where the art stands south of its box. `city_frame.gd` (05's) now accepts registry rows |
| GA-21 (d) seated Rivet | PARTIAL | `58c54abba` | His held gun and reload magazine hide with his rig while seated (any node in his rig layer carrying his `rivet_id`); unit-tested. **No still:** no scene seats him without 01's `seat_cars` row or an input script, and none was built |
| GA-19 real fight | DONE (measured) | evidence only | Gauntlet seed 1, rush bot, `--foe-close=answer`, windowed: per drawn frame of a striking figure (`evidence/week/05-graphics-art/strikes/rush/frame_counts.json`). `--strike-cards=on`: patrol 485 strike-card frames, 0 cut parts; SWAT 222, 0 cut parts; contractor 371 strike-sheet frames, 0 fallbacks (no far-card frames: his rig existed before every strike). `off`: patrol 485 and SWAT 222 cut-parts frames; the contractor 372 frames on his walk or shot sheet. The studio's contractor fallback was the studio's late rig only. No 64 px/m film was cut (the counts came from the same run; both arms hit the 1,200 s runner timeout under the governor) |
| GA-05 pronged emitter | NOT DONE (rejected attempt) | | Procedural prongs splayed from the guard end, painted only over transparent or blade pixels, read as scratches at play size (`evidence/week/05-graphics-art/plasma/prongs_procedural_rejected.png`); not shipped. It needs a drawn hilt edit (a Codex cell edit pasted back through a hilt mask so his body stays byte-exact) |
| GA-15, GA-16 | NOT DONE | | |

**Session 5 gate** (`tools/evidence/run.mjs --no-bench` at `12779afe4`): all PASS. Lint 22/22; unit 5,778 passed, 0 failed, 2 skipped; scenarios 71/71; parity bit-exact; selftest goldens; release-compile 1,197/0.

### Session 5 decision lines
- [2026-12-02] DECISION 05 wk GA-19 flip evidence: in a gauntlet fight under `--foe-close=answer`, `--strike-cards=on` drew the strike card on 485/485 patrol, 222/222 SWAT and 371/371 contractor strike frames (0 cut parts, 0 fallbacks); off drew the cut parts on every cop strike frame. The flag can flip with 04's answer.
- [2026-12-02] DECISION 05 wk GA-05 emitter: procedural prongs rejected (they read as scratches at 32 px/m); the emitter waits for a drawn hilt edit.

## Session 4 (07 merged; 02's icon list)

Merged `int-week` twice (07's car combat and its REPORT; then 02's merge). Two conflicts resolved at the
second merge, both by keeping both sides: `bot_profile.gd` (04 AI-11's `style` from the carried 04
merge, 02 CL-10's `spend_rules`) and `arena_car_seat.gd` (07's `riding` rename and `near_car`/`in_car`,
my `SEATED` meta and `show_rivet`).

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| GA-21 (a) fuse on an intact card | DONE (behind `--car-combat`) | `2f360ec64` | `VehicleFuseLook` draws the fuse from the pitch's fire sheet: smoke and a low lick for the first 35 % of `fuse_s`, a bonnet flame growing 0.5 -> 0.95, a flare in the last 0.5 s pulsing 2 times a second (budget 3). On a combat stage a `VehicleFire` is attached under the stage cards (car combat only); before, a stage drew no fire on a fuse at all. Stills `evidence/week/05-graphics-art/cars/car_fuse_*_off_top_on_bottom.jpg` (p70/p55, 32/64 px/m) |
| GA-21 (b) wreck ink-out | DONE | `2f360ec64` | Wreck cards take `VehicleWrecks.alpha(id)` on the stage cards and in `VehicleView`. Soot scorch not drawn (it would need a floor layer under the card) |
| GA-21 (c) debris | PARTIAL | `2f360ec64` | A blown car's glass and parts: 9 flat ink-and-paper chips dealt from the car id, fading with the wreck. Knocked-prop debris waits for 07's VC-16 (not started) |
| GA-21 (d) Rivet seated | DONE (behind `--car-seat`) | `2f360ec64` | `ArenaCarSeat` marks Rivet `SEATED`; `ArenaRigs._rivet_clips` hides his rig while seated. His held gun (`RivetHeldView`) is a separate node and is not hidden yet. No still (no seat scene in the dev tools) |
| GA-08 city bases | DONE (behind `--city-bases`) | `282ac3bb8` | `PropBase` moved to `core/render` (draws at any px/m). `CityPropBases` keys off city_textures `prop` + `solid` (the flag `first_solid` reads); drawn into the prop card's own item just before the card. Audit test over the table: all 44 solid props get a base, no passable prop does, the rim stays within 0.25 m. Stills not made: `zone_frame` renders top-down here and the prop cards only stand under a tilt |
| GA-19 contractor | PARTIAL | `e3b08819f` | Probe: in the tell studio the contractor is pooled about 21 ticks into his strike, so his near card met the clip already in recovery (row 3) and his far card had no strike row; the far card now draws the wind-up from `h.swing_left` (cocking, cocked). The studio still shows row 3 at mid and the shot sheet on the strike tick (it photographs the later shot tell); a fight take where his rig is pooled before the strike is the real check |
| GA-22 icons | DONE (02's names and sizes) | `4412ae639` | `icon_reroll`, `icon_second_card` 32; `icon_scrap`, `icon_salvage` 24; workshop rows `reroll_token`, `intel_wave`, `loadout_slot`, `hull`, `ghost_start` 32; `boss_war_machine` 48 (the walk card's front cell). Lossless, no mips |
| GA-05 pronged emitter | NOT DONE | | |
| GA-15, GA-16 | NOT DONE | | |

**Session 4 gate** (`tools/evidence/run.mjs --no-bench` at `87ad6a00e`): all PASS. Lint 22/22; unit 5,778 passed, 0 failed, 2 skipped; scenarios 71/71; parity bit-exact; selftest goldens; release-compile 1,197/0.

**For 07 (hooks in 07's files, one line each):** `vehicle_fire.gd` (the fuse look and debris calls; `_draw_cell` renamed `draw_cell` for `VehicleFuseLook`), `vehicle_stage_cards.gd` (`attach_fire` in `ensure`, the wreck fade in `refresh`), `vehicle_view.gd` (the wreck fade), `chunk_lift.gd` (the `CityPropBases.draw` call before the prop card), `arena_car_seat.gd` (the `SEATED` meta and `show_rivet`). All are no-ops with `--car-combat`, `--car-seat` and `--city-bases` off.

### Session 4 decision lines
- [2026-12-02] DECISION 05 wk GA-21 car fuse: under `--car-combat` an intact burning car shows its fuse in three stages from the pitch fire sheet (smoke and a lick to 35 % of fuse_s, a bonnet flame growing 0.5 -> 0.95, a flare in the last 0.5 s at 2 pulses a second, inside the 3-a-second budget); a combat stage now draws a `VehicleFire` under its cards (before: no flame on a stage). Wreck cards fade by the wreck ledger; a blown car leaves 9 ink-and-paper chips. Rejected: a Codex fuse sheet (the shipped fire cells already read at 32 px/m once sized by stage).
- [2026-12-02] DECISION 05 wk GA-21 seat: Rivet's rig hides while `ArenaCarSeat` seats him (`--car-seat`); the car card is his read.
- [2026-12-02] DECISION 05 wk GA-08 city bases: under `--city-bases` every solid city prop (city_textures prop + solid, the `first_solid` flag) stands on PropBase's footprint base, drawn in the prop card's own item; PropBase moves to core/render. Flag `--city-bases` (experiment, before off, sim false; retire: 7 days after default ON).
- [2026-12-02] DECISION 05 wk GA-22 icons: 02's names and HUD sizes (32 px pick buttons and workshop rows, 24 px wave clock and results/workshop salvage, a 48 px war machine boss thumbnail from its walk card).

## Session 3 (after the int-week merge with 08's texture lint)

Merged `int-week` (`59e1fb588`: the director's texture-policy exceptions for the plasma_blade
variants). Every new variant PNG gets the same exception line (`tools/lint/texture_policy.json`);
non-variant art ships as the policy wants (the contractor strike sheets were switched to BC7 before
commit). Merged `wk-04-ai` at `2728b2337` (AI-02 measured, "stays run") so the tell ruler can run the
close strikes under `--foe-close=answer`.

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| GA-06 claw p55 | PARTIAL (variant row `melee55`, default off) | `b6d9796b7` | Two Codex plate edits of `p55/rivet_strike.png`: the wind-up column (8 facings) and the strike cells at 270/315, pincer at collar/shoulder height, hose tucked; fitted by body IoU, 2 px shift to the shipped sole row, the shipped 16-row sole band pasted back byte-exact (guard passes with grid 3 x 8). Drawn reach p55, 0..315: 1.91 2.04 2.01 2.25 2.09 2.24 1.86 1.93 (before 1.91 2.08 2.25 2.55 2.40 2.43 2.46 2.11): **1/8 -> 4/8** within 10 % of 1.85. Left: 45 (+10.3 %), 135 (+22 %), 180 (+13 %), 225 (+21 %): at 135/225 the wind-up cell is already compact, so the far pixels are the planted stride boot (pasted back byte-exact by rule, as n35 found at p70 225); 180 is the strike cell. Evidence `evidence/week/05-graphics-art/melee55/claw-b/` |
| GA-05 plasma reach at p55 | PARTIAL | `bfa0fd76b` | The p55 side wind-up cell's blade 22 px shorter along its chord (`blade_warp.py`) in the `plasma_blade` variant: 0/45/270/315 = 2.69/3.07/3.15/3.20 m (was 3.67/3.69/3.58/3.76), **4/8 -> 5/8**. 30 px left a dagger (rejected). The remaining facings draw this raised wind-up cell during cut ticks 4-13 (the hit is already live while the blade is still behind him): the fix is a lower wind-up pose, or starting the strike cell earlier, which is 03's timing |
| GA-05 parts | PARTIAL | `5aa2caa9b` | Concept A also on the held part, pickup, p55 held part (+small) and both showcase cells (`plasma_core_halo.py --pale` for the n7 cream blade). HUD icon stays the cream silhouette. **Not done: the pronged emitter** (a drawn hilt edit on 18 files; body pixels must stay byte-exact) |
| GA-19 SWAT p55 | DONE (behind the flag) | `4120c3137` | Redesigned from the p55 walk alone: his own slim proportions; the stock now reads as a short club |
| GA-19 contractor | DONE (behind the flag) | `7a2e607cb` | `cast_cards.json` `strike` role, `CastCards.Sheets.strike`, `CastCardPose` draws it while `--strike-cards` is on and the rig swings (`RiotAttackCard.cast_strike`), strike rows win over a shot row; seated like `contractor_attack.png` (padded, sole 224/256). BC7 at both pitches. Far card (`CastFarCard`) not done |
| GA-19 bars | PARTIAL | GA-19 ruler commit | Ruler rows `patrol_close`, `swat_close`, `contractor_close` in `dev/foes_n33/tell_stills.gd` (+ an idle exposure before the first tick in `tell_studio.gd`), run under `--foe-close=answer` with `--strike-cards=on` against `off`, p55 and p70. **Bug found and fixed:** a cop card only got its rows when the sheet name ended `_walk/_attack/_run`, so the strike sheets drew unsliced (all 20 cells in one card); `StreetWalkerCards._build` now also slices `_strike` sheets (no line added; file stays at 202). Results below |
| GA-19 04 take | WAITING | | 04's 64 px/m rush take does not exist on `wk-04-ai`; AI-02 stays `run` there (its bars missed), so the strike only plays under `--foe-close=answer` |
| GA-22 icons | DONE (shipped, unwired) | `bfa0fd76b`, `021bd803f` | 02 has no REPORT naming them, so the plan's names: `features/hud/art/run_icons/icon_{scrap,reroll,second_card,salvage,loadout_slot,intel,hull,ghost_start}.png`, 128 px, lossless, no mips. The 6-judge term match is not run |

### GA-19 ruler (`evidence/week/05-graphics-art/strikes/ruler/`)
| run | patrol mid / strike cell | SWAT mid / strike cell | contractor mid / strike cell |
|---|---|---|---|
| `--strike-cards=off`, p55 and p70 | `cop_cap_card` / `cop_cap_card` (the head card on the cut parts) | `swat_head_card` / `swat_head_card` (cut parts) | walk / `contractor_attack` |
| `--strike-cards=on`, p55 and p70 | `cop_patrol_strike` row 0 (cocking) / row 2 (the blow) | `swat_strike` row 0 / row 2 | `contractor_strike` row 3 / `contractor_attack` |

Read: with the flag on, patrol and SWAT draw a whole figure at both pitches through the strike in the studio, and off is the cut parts (the "no cut parts" bar for these two, studio only; 04's take still to come). The rows step in order. The **contractor is not right yet**: his mid cell is the strike sheet's recovery row and the strike tick falls back to the shot sheet, so his strike clip and the shot-tell row overlap; to debug next. The 300 px idle-to-mid bar is not measured: the new idle exposure lands after the strike starts (the idle cell is already strike row 2), so the `changed_px` figures in the JSON are not a valid idle-to-mid diff.

### Session 3 decision lines
- [2026-12-02] DECISION 05 wk GA-06 claw p55: variant row `melee55` (default off): two Codex plate edits of `p55/rivet_strike.png` (the wind-up column at all 8 facings, the strike cells at 270/315: pincer at collar or shoulder height, the spike hose tucked), fitted by body IoU with the shipped 16-row sole band pasted back byte-exact; drawn reach within 10 % of 1.85 m on 1 -> 4 of 8 facings (135/225 stay +21/22 %: the planted stride boot, kept byte-exact by rule). `--art-melee55=off` is the before.
- [2026-12-02] DECISION 05 wk GA-05 plasma p55 wind-up: the side wind-up cell's blade is 22 px shorter in the `plasma_blade` variant (0/45/270/315 = 2.69/3.07/3.15/3.20 m, was 3.67/3.69/3.58/3.76; 4 -> 5 of 8 within 10 %). Rejected: 30 px (a dagger). The rest needs a lower wind-up pose or 03 starting the strike cell earlier (the cut window opens while the blade is still raised).
- [2026-12-02] DECISION 05 wk GA-19 contractor and SWAT p55: the contractor's strike card ships behind `--strike-cards` (cast_cards `strike` role; seated like `contractor_attack.png`); SWAT p55 redesigned from the p55 walk alone (his proportions). A strike sheet now gets its rows from `StreetWalkerCards._build` (before: only `_walk/_attack/_run` sheets were sliced, so a strike sheet drew whole).
- [2026-12-02] DECISION 05 wk GA-22 icons: shipped under the plan's working names in `features/hud/art/run_icons/` (128 px, lossless, no mips), unwired until 02 names them.

### Session 3 gate
`tools/evidence/run.mjs --no-bench` at `263fc51d3`: lint 22/22, scenarios 68/68, parity bit-exact, selftest goldens 11/11 and 5/5, release-compile 1,143/0 all PASS; unit tests failed once on `test_tell_studio` (it walked the new ruler rows as rounds). Fixed (`e406f1ee7`: it skips the `_close` rows), then the full unit suite at `e406f1ee7`: **5,515 passed, 0 failed, 2 skipped** (FLAKY 1: the known radio test in `test_audio_driving.gd`, 10 AF-01's).

## Session 2 (after the registry landed)

Merged `int-week` at `7bcf3d59c` (registry). Every Godot and tools run went through the governor
(`gtai-cap/gov/env.sh`), one heavy job at a time.

| Item | State | Commits | What landed / measured |
|---|---|---|---|
| GA-10 wiring | DONE | `55d71069f` | Registry rows: `--art-` (family arm, before off, sim false), `--strike-cards` and `--city-bases` (experiment, default off, before off, sim false). `CastFlags.apply` takes the variant rows over the shipped sheets and sets `RiotAttackCard.strikes`; `apply` kept under 40 lines by routing the knock/reload/recoil/armed-run befores through `_gun`. `test_cast_flags` + 40 related tests green. The merge-clash hook warns that `launch_flags.json` will conflict with `wk-02-core` (both add sorted rows): union them |
| GA-10 mutation re-run | DONE | | 80 % (bar 80 %), below |
| GA-19 p55 scale fix | DONE | `fdbd7a071` | `cast_attack_fit.py` scales each design row by the walk's body height (sole to crown, ignoring a raised arm or tool), median over the five columns. p55 SWAT rows now match the walk's height, but Codex drew him stockier than the shipped p55 walk |
| GA-19 sheets | PARTIAL (shipped behind `--strike-cards`, default off) | GA-19 sheets commit | `cop_patrol_strike.png`, `swat_strike.png` at p70 and p55 (5 x 4, the riot layout, BC7). 04's AI-02 (`80d14204f` on `wk-04-ai`): wind-up 0-17, blow on 18, recovery to 36; `ArenaSquadLooks` packs (swing_left, 4, 12), so the rows read 0-8 cocking, 9-17 cocked, 18-21 blow, 22-33 recovery. Recovery row = the walk cell; rows 0-2 are new figures seated on the walk's sole line, so boots are not byte-exact. Not measured yet: the tell ruler, the cut-parts frame count in 04's rush take, the read test. Contractor not started (cast card code + a longer-rifle redesign) |
| GA-05 sheets (concept A) | PARTIAL | `eddcb72ef` | `tools/melee/art/plasma_core_halo.py` re-shades the blade pixels of all 12 plasma-sword sheets (white-hot core, amber halo, inside the shipped ink outline; the visor told apart by its ring of helmet: blades 0.18-0.31 of a 7 px ring is air, the visor 0.00-0.04). 31,792 px changed, alpha byte-exact, 0 vermilion/blood/teal pixels. Variant row `plasma_blade` (default off, `--art-plasma-blade=on`); guard passes. No pronged emitter (needs a drawn edit); held part, pickup and icon not redone. Shape unchanged, so p70 reach is unchanged by construction (not re-measured) |
| GA-06 fits | NOT DONE | | Claw p55: the overshoot sits in the wind-up column of `p55/rivet_strike.png` (rows by `RivetFrames.BASE_OCT`: 45 -> row 1, 90 -> 0, 135 -> 5, 180 -> 6, 225 -> 7, 270 -> 4, 315 -> 3), the raised claw high over the helmet. The p70 fix took a `shift_tail` pass and then two Codex cells (n34, n35); each check is a ~10 min windowed render, and the machine stayed at 75-90 % CPU. Plasma p55: the overshoot is the wind-up cell's blade raised behind him at k5 (0/45/270/315); concept A keeps the shape, so this still needs a shorter or lower wind-up blade |
| GA-08 | BLOCKED on 07 | | `PropCards.draw(item, t, rot, foot, w)` gets no footprint, and its caller is `chunk_view.gd` (07's). Need from 07: the footprint passed into the draw, or a call to a `PropCards.base(item, t, rot, at, ext)` from VC-16's split |

### End-of-lane gate (session 2)
`node tools/evidence/run.mjs --no-bench` at `f50825811`, through the governor: **all PASS**. Lint 20/20;
unit 5,385 passed, 0 failed, 2 skipped; scenarios 68/68; parity bit-exact over 1,200 steps (planted
mutation caught at step 629); selftest look goldens 11/11 and block goldens 5/5, no new off-doctrine
accents; release-compile 1,114 loaded, 0 failed. No reels (no default changed: every new look is
behind a flag that is off).

### Mutation (ArtVariants, `--max=20`)
killed 16 / (16 + 4) = **80 %** (bar 80 %; session 1: 70 %), at `55d71069f`, 2,029 s. Survivors, all equivalent or unobservable: `:63` the log line's index, `:72` `_held.clear()` in `restore()`, `:89` the null pair in `check()` (only one can be null after `_take`'s exists guard), `:132` `and -> or` in `_image` (decompressing an uncompressed image is a no-op).

## Session 1 items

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

- [2026-12-02] DECISION 05 wk flags: Flag --art-<id> (family arm, before off, sim false; retire: per row, 7 days after default ON, then the variant is renamed over the shipped file and the row dropped); Flag --strike-cards (experiment, before off, sim false; retire: 7 days after default ON); Flag --city-bases (experiment, before off, sim false; retire: 7 days after default ON). CastFlags.apply applies the variant rows and the strike switch.
- [2026-12-02] DECISION 05 wk GA-05 plasma blade: concept A ships as the variant row `plasma_blade` (default off) on all 12 plasma-sword sheets, made by a deterministic re-shade of the blade pixels (`tools/melee/art/plasma_core_halo.py`: core #FFF8E6 under 0.38 of the half-width, a blend to #FAD678, amber #EDAB42 to #E2A030 at the edge, inside the shipped ink outline). 31,792 px changed, alpha byte-exact, 0 accent pixels. The darkest halo tone keeps r - max(g, b) = 0.26, under the vermilion gate. Rejected for now: Codex blade edits (shape changes would move the reach tables). `--art-plasma-blade=off` is the before.
- [2026-12-02] DECISION 05 wk GA-19 strike sheets: `cop_patrol_strike.png` and `swat_strike.png` at p70 and p55 ship behind `--strike-cards` (default off): Codex 5 x 4 designs ("hammer-fist pound", "shove with the blunt rear end": the plain wording was refused) fitted by `cast_attack_fit.py` with one scale per design row (the walk's body height, sole to crown without a raised arm or tool). The recovery row is the walk cell. With 04's AI-02 (wind-up 18, ArenaSquadLooks packs 4 active and 12 recovery), the rows read 0-8 cocking, 9-17 cocked, 18-21 blow, 22-33 recovery. The flag stays off until the tell ruler, the cut-parts count and the read test pass.

## Needs
- **01:** the `seat_cars` row (or a scene that seats Rivet), for the GA-21 (d) seated still; the faction for `turf_a` (call 9 b), so its marks can become that faction's.
- **07 (done):** the roof hook landed; the parapets draw through it. (Earlier ask: for corner and court parapets, a hook in the roof pass (`ChunkLift` under a tilt and the flat roof band) where 05 can draw a parapet edge on a roof's bare faces. A ground band hides under the roof plates.) Also: turn `--city-openings-art` / `--turf-art` on in your stills when you judge the alleys and the turf.
- **09:** the flag registry, now on `int-week`, and the `--art-` prefix rule.
- **04:** AI-02's `pistol_whip` and `rifle_butt` rows and phases, and confirmation that a strike sets `strike_arm` on cop rigs.
- **07 (done this session, by OK):** the GA-08 hook went into `chunk_lift.gd`; earlier note: for GA-08, `chunk_view.gd` (VC-16 split) to pass each solid prop's footprint into a `PropCards.base(item, t, rot, at, ext)` call (or into `PropCards.draw`), behind `--city-bases`; the Day 4 takes (GA-21).
- **03:** the plasma sword's cut window opens while the p55 wind-up cell still shows the raised blade; starting the strike cell at the cut would close the last three p55 reach facings.
- **04:** a 64 px/m rush take on the merged tree with `--foe-close=answer --strike-cards=on` against `=off`, for the cut-parts frame count.
- **Director:** union `launch_flags.json` rows with `wk-02-core` at merge (the merge-clash hook flagged it).
- **08:** the OC-2 study package.
- **02:** icon names and sizes.

## For the owner
1. **C1, the plasma sword's look:** the concepts are in `evidence/week/05-graphics-art/plasma/C1_plasma_true_scale.png`. A is recommended.
2. **The n36 shapes call:** judged per roster, Mulroney reads fine. The robot gunner and rocket trooper swap is the one that happens in play, which points to option (a), the gunner barrel.
3. **Melee reach at the boss pitch:** at p55 the claw and the plasma sword draw up to about 1 m past their hit reach.

Art masters are in `C:/Users/kazda/kiro/gtai-masters/wk05/`.
