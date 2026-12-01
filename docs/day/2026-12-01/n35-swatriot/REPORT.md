# RTAI n35, lane swatriot: report (2026-12-01)

Branch `n35-swatriot`, slot `gtai-wt/n25-yard`, base `int-n35` `ddb2e38d5`. Builder: Claude sub-agent (Opus), about 130 min (23:08-01:15).
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed.
15 commits `ef7a68e08`..`2241f0989`. 32 of 40 Codex images (2 helmet rounds, 29 plate edits, 1 shield card); rounds in
`C:\Users\kazda\kiro\gtai-art\swatriot-n35`. Films/stills `gtai-masters/n35/swatriot/` (`frames.json`); evidence `evidence/n35/swatriot/`.

**In short:** the SWAT and riot cop wear one kit on every sheet the game draws, both pitches (54 PNGs). Riot meets the flat-black silhouette
bar (4/6 judges); SWAT misses it (3/6, every miss named him contractor, whose own flat cutout the pack breaks). In play both now read at once.

## What landed
- S1: the n34 p70 SWAT rifle walk/run, riot slab walk and anchors restored (checked out from `86de84295` / `b6008cc21`; main had reverted them
  in `f8e7741f0`, so a cherry-pick was empty).
- S2: one kit. SWAT: matte black high-cut helmet with flipped-up twin night-vision tubes and ear cups (was a round navy dome like the riot cop's),
  the n34 long rifle at high ready on an upright walk; the run keeps its crouched sprint. Riot cop: the n34 flat slab with a pale cool-blue
  polycarbonate face, darker rim and view slot on walks, all seven hit sheets, falls and the loose `riot_shield_card.png` (the plate the rig and
  the katana/chainsaw kill halves use); domed navy helmet kept.
  p70: SWAT planted8 walk + run, four-row walk, 7 hit sheets, between-fall, fall, long fall, gib, headgear tumble, head card, 7 death strips;
  riot planted8 walk, four-row walk, 7 hit sheets, between-fall, fall, long fall, shield card. p55: SWAT planted8 walk + run, four-row walk, fall,
  long fall, head card, 7 death strips; riot planted8 walk, four-row walk, fall, long fall, shield card. Checked and unchanged: riot death strips
  (no shield drawn), `cop_riot_card`, riot headgear tumble and gib, gatling scrap sheets.
- Method `tools/art/kit_redraw.py` (selftest): shipped cells packed on a chroma-green plate, Codex redraws only the kit, each figure keyed and
  fitted back into its cell (slide <= 4 px; fit shifts 0-1 px; body overlap 0.86-0.96, 0.66 on the one pose change). Hand fixes: one riot jab-hit
  cell's leftover curved shield erased; two p55 SMG-death cells' added rifle removed; second edits for the rifle barrel on the run up column and the
  walk down column; 13 between-fall cells scaled 0.93-0.99 for `test_dead_body_size` caps, one SWAT cell moved 2 px.
- Colour (DECISION lines): SWAT blacks cooled r-3 / b+9 (`tools/art/kit_cool_black.py`; the silhouette cut ate a neutral black helmet); riot hit
  sheets that drifted to teal (souls) put back on the shipped navy (`tools/art/kit_tone.py`, teal share 0.31 -> 0.02); slab blue, not grey (a
  neutral pale slab vanished against the lineup paper).
- Anchors regenerated (riot down/up soles ignore the slab rim). WALK_STEP_M riot 0.2180 -> 0.1855, SWAT walk 0.2437 -> 0.2556, SWAT run
  0.4720 -> 0.4964.

## How it feels
Take seed 3, waves 3-4, tick-matched (`take_s3w3_before_over_after_32ppm.mp4`, `take_s3w3_t12_before_over_after.png`). On main the riot cop,
SWAT and patrol cop are three navy figures with round blue heads and the riot shield is a pale curl. After: the blue slabs are the first thing you
see in a crowd, a dropped slab lies on the street as a blue plate, SWATs are the dark-helmeted riflemen with the barrel up and read apart from
patrol cops before you aim. SWAT is the weaker read at 32 px/m. Lineup 64 px/m `lineup_64ppm_patrol_riot_swat_before_after.png`: SWAT
101 -> 106 px front, 109 -> 121 back; riot 102 -> 105; Rivet 154.

## S3 bar
Flat-black judges (same pack as n34, seed 33, 32 px/m, fresh blind judges, same model each state): main 6 judges SWAT 1/6 riot 1/6; n34 sheets
2/3, 2/3; black helmet on the crouched walk 0/3 (all said rocket trooper), 3/3; shipped 6 judges SWAT 3/6, riot 4/6. The same image judged twice
moved SWAT 3/3 -> 0/3 and riot 1/3 -> 3/3: one round of three cannot separate these states. Grey sheet 12/12 from all three judges.
Cast checklist: grid, pitches, facings kept; cut 0 green/magenta-leading pixels; 54 provenance lines; feet (`evidence/n35/swatriot/feet.md`)
sole travel after <= main in 11 of 12 rows (SWAT p70 walk right 7.43 -> 0, both p70 runs now pass; the four down-right walk rows fail on main and
after; one worse row SWAT p55 25.25 -> 25.75). Ink and rim not re-measured.

## Checks
`run_unit --changed` 528 passed (2 `test_dead_body_size` failures fixed by the cell scaling); lint 19/19; scenarios 68; no digest moved; no
flags; no GDScript logic changed, so no mutation run. DECISION lines: `swatriot n35 kit`, `swatriot n35 silhouettes`, `swatriot n35 dead-body caps`.

## What did not work
SWAT strict flat-black bar (3/6). A box helmet design read as a television set. The crouched walk with the new helmet read as a kneeling rocket
trooper. Codex copy stalled on 6 jobs; `gtai-art/swatriot-n35/autocopy.py` matched new images to their plates by layout and copied them.

## Follow-up for lane humans
`p70/swat_rifle_burst.png` (round dome + pistol -> black NVG helmet + rifle) and `p70/cop_riot_rifle_burst.png` (curved grey shield -> pale blue
slab), one plate each: `kit_redraw.py pack --sheet=<png>:5:4`, `mkjob.py <name> swat|riot`, `gen.mjs`, `kit_redraw.py unpack`,
`kit_cool_black.py` (SWAT) or `kit_tone.py` (riot).

## NEED director
- `tools/art/silhouette_pack.py`: its shadow cut breaks any neutral-grey or white edge touching the paper (wrecks the contractor's cutout, which
  decides the SWAT/contractor confusion); pack `cast_lineup.gd`'s shadow-free `body` exposure instead; use 6+ judges per state.
- Down-right walk feet fail on main and after (outside this lane).

## Calls for the owner
- SWAT walks upright with the rifle at high ready (was crouched, low ready); the run stays crouched. Keep the upright walk?
- Riot shield pale blue polycarbonate rather than grey steel. Keep it?
