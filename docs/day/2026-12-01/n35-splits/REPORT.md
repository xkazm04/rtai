# RTAI n35 sword splits

The katana and plasma sword now cut Sergeant Mulroney and the appliance warden into two pieces that fall and settle. All four death cells rose from 1 to 3. The fix is commit `993a0c05a` on `n35-splits`, based on `09c462262`.

## S1. Why the old body read as standing

All four seed-1 baseline captures reached zero HP, fired the split and consumed the original figure. At +90 ticks, one half still showed the head, torso and a planted-looking boot. The other carried the gun or snare and a small part of the figure.

Both victims were missing from the sword variants. The lookup at `project/features/combat/kills/signature_kill_table.gd:112` returned the weapon's base row. The katana at `project/data/tables/signature_kills.json:566` and the plasma sword at `project/data/tables/signature_kills.json:754` both supplied a 0.8 m cut and an 80-degree topple. That left a tall, recognizable silhouette on these equipped cards. The blade already copied the victim's current drawing at `project/features/combat/kills/kill_split_fx.gd:63` and posed both halves at `project/features/combat/kills/kill_split_halves.gd:29`.

## S2. What changed

The four overrides in `project/data/tables/signature_kills.json` raise the cut to 1.1 m on Mulroney and 1.0 m on the warden. Both use a 115-degree topple after the existing six-tick hit-stop. The cut carries Mulroney's blue uniform and cap or the warden's ochre work clothes and snare straight out of the live frame. Image generation count was zero.

Earlier victim-specific sword rows also switched the physical throw to a screen-relative angle. The loader now records whether a variant actually supplies that angle at `project/features/combat/kills/signature_kill_table.gd:63`. The throw checks that field at `project/features/combat/kills/signature_kills.gd:73`. These four overrides inherit the original strike direction. The comparison flag is `--prologue-splits=off`. The dated default-on decision is in `docs/decisions.md`.

A shallow-cut trial separated the waist but changed the body displacement along the hit (direction cosine 0.387 to 0.912). The fitted cuts keep 0.387. A 1.2 m cut kept too little of the warden in one half at the higher pitch (16.5% of sampled opaque pixels). The shipping fit keeps at least 20% in each clip in the equipped-card regression at both pitches. The same test checks that each clip contains the actual posed texture and frame. The kill tests compare the serialized gib state, ground marks and spray on angled strikes through 90 ticks, and check reduced gore and the patrol cop's existing angle.

## S3. Seed-1 react matrix

| Weapon | Victim | Hit | Reaction | Death (before / after) | Lethal contact | Physical rest |
|---|---|---:|---:|---:|---:|---:|
| Katana | Sergeant Mulroney | 3 | 1 | 1 / 3 | 55 | +73 |
| Katana | Appliance warden | 3 | 1 | 1 / 3 | 55 | +73 |
| Plasma sword | Sergeant Mulroney | 3 | 1 | 1 / 3 | 58 | +73 |
| Plasma sword | Appliance warden | 3 | 1 | 1 / 3 | 58 | +73 |

The long edge opens on the katana hit. The plasma edge flares, then darkens. By +30 ticks the main fragment lies across the street, and both pieces are at rest by the final +90 frame. Scores use the 03s death rubric. The hit and reaction columns carry forward the coverage scores. Both of the warden's nominal hit takes kill on contact.

`evidence/n35/splits/scores.json` contains only the four requested score overlays.

Both arms of the matrix were recorded at commit `993a0c05a` with `node tools/fight_n33/react_matrix.mjs --kinds=sergeant_mulroney,appliance_warden --weapons=katana,plasma_sword`, at 64 px/m and tilt 70. One arm added `--game-flags=--prologue-splits=off`. All four off images match the pre-edit capture pixel for pixel. The two arms have identical measured hits, damage, death ticks, body travel and settle times. The recorded values are in `evidence/n35/splits/matrix.json`.

## Street take at play scale

[Watch the matched 32 px/m film](<C:/Users/kazda/kiro/gtai-masters/n35/splits/sword_splits_before_after_32.mp4>). It contains ten seconds per sword, before on the left and after on the right, at 1920 x 1080 and 60 fps. Four native-scale 64 px/m comparison stills and the full 20-second takes are listed in the [masters index](<C:/Users/kazda/kiro/gtai-masters/n35/splits/frames.json>).

The expert bot used the real gauntlet pick view, wheel controls and weapon grant at seed 1. Both kinds are excluded from normal waves, so the film used a private copy of the gauntlet table. Only these two kinds were eligible, both from wave one. With a fixed budget of 20, a cost of 10 each and a boss pick every wave, each wave spawned exactly one of each. The shipped roster was untouched.

Wave one cleared on tick 443 in all four takes. Wave two cleared on 853 for katana and 834 for plasma, the same before and after within each pair. The complete wave records matched. At play scale Rivet briefly overlaps Mulroney on contact. Once Rivet steps clear, the blue cap stays with the upper piece and the cut through the uniform is visible. The difference is easiest to see on the straight-on matrix hits. The moving bot already tipped some fragments on angled hits before the fix. Movie Maker reported resource leaks on shutdown in both arms. Every delivered movie encoded all 1,200 frames and the raw AVIs were removed.

## Checks

- Full lint passed all 20 checks, including the enemy-register check. Its two waiver messages are advisory.
- The changed-test command selected the full fast suite because LaunchArgs is an autoload. GUT reported 5,185 passed, zero failed and two skipped. The radio-action test in `project/tests/unit/test_audio_driving.gd` passed on its isolated retry.
- The final no-argument GUT run passed 5,201 tests, with zero failures and two skips.
- All 68 scenarios passed, including brutality, the prologue, Quest 1 and replay. Native parity matched GDScript over 1,200 steps and 40 snapshots. The parity control detected its planted change at step 629.
- Mutation at commit `993a0c05a` used `--scratch --max=20 --tests=test_melee_lethal_variants` and the changed logic lines. The kill row default killed 1/1 at line 69, variant selection killed 4/4 at lines 13 and 86-88, and throw direction killed 3/3 at line 73. Total killed / (killed + survived) was **8/8**, with no invalid or timed-out mutations.

## Prologue and handoff

The 25 end cards, finish ticks and SHA-256 values match the earlier five-seed, five-dressing pilot set in `evidence/n35/loop/pilot-parity.json`. The new run is in `evidence/n35/splits/prologue-pilots.json`. Default arched yard, seed 7 finished at tick **9,916** with zero player deaths and SHA-256 `19b276925cd0708be9d741a3497adced1fd4e06447067467c279a4c5c9f117b6`.

NEED director - overlay the four new death scores on `evidence/n35/register/scores_n35.json:482`, then sync the register. Lint flags `tools/enemy/waivers.json:30` and `tools/enemy/waivers.json:54` for retirement. This lane made no register or waiver edits. No owner play decision is pending.

Builder time was approximately 42 minutes, 05:18 to 06:00 local.
