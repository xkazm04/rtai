# RTAI n35 riot kit

The riot cop carries his pale-blue planted-walk shield from approach through wind-up, strike and block-hit. Both pitch-specific portraits carry the same shield wherever its face is visible. The audit found one more costume swap in the p55 rifle-burst death.

Branch `n35-riotkit`, based on `int-n35` at `1b7b33297`. Builder GPT-6.2 Astra (Codex). 04:40–05:35 CET, about 55 minutes.

## K1 · Attack, portrait and sheet audit

Commit `6369ae261` changes the riot attack and card PNGs at p55 and p70. The attack retains five facings and four 240 × 256 rows. Each portrait retains its five original crops, 158 × 128 at p55 and 139 × 128 at p70. Front-facing portraits show only the visor and are pixel-identical to base. The other eight portraits expose the new plate. Existing import settings and anchor tables still apply.

I packed the original poses with the swatriot plate tool and used each pitch’s planted walk as the reference. The first attack pass made the shield too short when the baton went up. A second fit enlarged the plate. A dedicated portrait pass kept the visor separate from the shield. I ran the navy tone pass against the original sheets, masked the shield area and kept the original baton and boot registration. Seven of the ten allowed images were generated. All seven source plates and four shipped hashes are recorded in `steam/ai-provenance/2026-12.jsonl`. [Jobs, reference plates, fit plans and compositors](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/art)

| Measurement | p55 | p70 |
| --- | ---: | ---: |
| Attack cells with a connected pale-blue face, base → shipped | 0/20 → 20/20 | 0/20 → 20/20 |
| Original sole row retained | 20/20 | 20/20 |
| Down-right shield face height, first fit → shipped, with walk reference | 97 → 118 px (walk 126) | 86 → 117 px (walk 142) |
| Mean navy hue, attack / portrait | 213.08° / 214.74° | 210.35° / 211.59° |
| Opaque green or magenta key pixels, both sheets | 0 | 0 |

I traced the card sets and signature-kill grids and inspected all 16 p55 and 26 p70 riot-prefixed sheets. Both pitches have armed walk, planted walk, attack, card, block-hit, fall, long fall, rifle burst, baton overload, claw throw, Gatling shred and scraps, Molotov torch, nail pin, pistol snap and SMG stitch. The ten additional p70 sheets are between-fall, burn-hit, char-hit, flail-burn-hit, heavy-hit, hit, jab-hit, shock-hit, gib and headgear tumble. I also checked the unpitched head card and both separately drawn riot shield cards. [Audit contact sheets](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/art/audit)

**NEED director** — `project/data/tables/signature_kills.json:2789` selects `project/features/characters/art/view/p55/cop_riot_rifle_burst.png`. All 20 cells (columns 0–4, rows 0–3) still draw the curved grey shield. Assign a p55 redraw using the planted walk and p70 rifle-burst slab as references. This sheet falls outside the four named PNGs.

## K2 · Matched game captures

At 64 px/m the raised baton remains clear above the helmet. At 32 px/m I can follow the same blue face while the cop closes, swings and recoils. In the before take the grey face appears only for the swing. The live tell still starts at tick 30 and strikes at tick 63 (0.55 s). At 32 px/m, idle to mid-tell changed 1,398 pixels before and 1,239 after. The shipped silhouette grows from 40 × 47 to 42 × 55 px. [64 px/m idle, mid-tell and strike](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/riot_tell_pair_64.png)

The 32 px/m take uses the actual gauntlet with wheel controls, combo view and seed 9. A capture script places one riot cop within approach range and fires a pistol after his first AI swing. Cop 1 walks at tick 67, raises the baton at 127, strikes at 146 and takes a hit at 168 (1.0 → 0.5 HP). The before and after frame/rig/position/health tracks match byte-for-byte. Both full films are 1,920 × 1,080, 960 frames at 60 fps. The 392 × 288 crop is unscaled and covers the first 225 frames. Encodes verified with ffprobe and raw AVIs removed. [Gauntlet crop](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/gauntlet_crop_32.mp4) · [Matched frames](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/gauntlet_cells_32.png) · [Full takes and manifest](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/frames.json)

## K3 · Staged enemy art

Commit `f6d9f54a1` makes `tools/gate/staged_tree.mjs` export indexed character-sheet names at both pitches. LFS smudging is disabled for this lint snapshot because the register enumerates filenames. The regression creates a real temporary index, removes an indexed PNG from disk, introduces a worktree-only PNG and stages a deletion. Before the fix the staged p55 sheet was missing. With the fix both indexed sheets appear and the other two names are absent. All 44 staged-tree tests passed. The hook also ran the real enemy register successfully against this lane’s staged snapshot with an unrelated unstaged path. [Regression test](../../../../tools/gate/staged_tree.break.test.mjs)

## K4 · Warden deaths

Commit `5753eb563` resolves the warden’s bound cast card on his pooled cop rig. Rocket deaths now draw six cuts from his existing fall artwork, including the tan cap, ochre sleeves, vest and boots. Fire keeps his standing card under soot and uses his own pitch-specific fall under the embers. His standing bounds anchor the fire until he crumbles. The flame no longer flashes to a patrol cap and all six rocket pieces use his own grid. The normal burn fade, blast impulses and hit timing still play. Commits `3bd11bda7` and `972d55199` add regression coverage for soot colours, disabled collapse and non-warden donors. [Flamethrower strip](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/flamethrower_appliance_warden_death.png) · [Rocket strip](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/rocket_launcher_appliance_warden_death.png)

Changed files are `project/features/combat/kills/gib_card_cut.gd`, `project/features/combat/kills/gib_card_pieces.gd`, `project/features/combat/kills/kill_char_cells.gd`, `project/tests/unit/test_kill_card_scale.gd` and `project/features/characters/art/view/p70/appliance_warden_gib.png` with its import and provenance.

## Verification and handoff

The changed GUT suite against the branch base passed 434 tests, with zero failed or skipped. The headless scenario suite passed 68/68. Full lint passed all 20 checks across 2,649 GDScript files. All 12 provenance hashes matched their source or shipped file. The report citation check passed.

Mutation runs used the changed lines of each committed GDScript file with a cap of 20 per file. A clean scratch export initially failed its unmutated baseline on missing texture resources. For the measured runs I restored 2,385 local LFS objects in each private snapshot, checked their SHA-256 against its index pointers and copied the import cache into that snapshot. All measured baselines passed. [Mutation results and reproduction scripts](C:/Users/kazda/kiro/gtai-masters/n35/riotkit/capture)

| Changed path | Killed / (killed + survived) | Observation |
| --- | ---: | --- |
| Gib card cut | 1/1 | Removing the piece swap fails the test. |
| Gib piece donor | 5/5 | Initial score 3/5. Adding an ordinary pedestrian and a different bound cast catches both weakened donor guards. |
| Fire tag, standing card and collapse | 18/20 | The initial run caught 17/20. The existing pedestrian-collapse suite caught a third weakened guard on retest, bringing the unique total across all three files to 24/26. |

Two representative inputs explain the remaining survivors. The figure bounds come from the standing sprite, so changing the empty-body fallback radius from 8 to 9 has no effect on a warden. The non-warden tag test also accepts weakening the existing grid-and-file guard with all the registered grid files installed.

The capture tools exited successfully. Their before and after logs both contain Godot shutdown warnings about live objects and resources. The film frames, tick tracks and matrix strips were written before shutdown.

The two dated riotkit entries in `docs/decisions.md` cover shield size and the warden’s art donors. No simulation constants, replay digests, flags, enemy register entries or waivers changed. Owner calls: none. The p55 rifle-burst redraw above is the remaining director assignment.
