# RTAI n35, lane coverage: report (2026-12-01)

Branch `n35-coverage`, slot `gtai-wt/n23-loop`, base `cfd6ba5c3`, 00:26-04:33. Builder: Claude sub-agent (Opus). The builder could not write
this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed. Codex images 4 of 8.
Commits (newest first): `9c94b5f9a` merge of int-n35, `e9bc8c11c`, `d80334b3d` (V3 scan on, siege off), `cd2b02031` (V4 matrix run),
`c13e74120`, `5c5bc277f`, `1806d5f43` (V3 code), `a92ea6102` (V1 riot wind-up + V2 war cannon glow), `e1aa437aa` (measuring-tool fixes + V4 tool).
Takes/stills `C:\Users\kazda\kiro\gtai-masters\n35\coverage\` (`frames.json`); evidence `evidence/n35/coverage/`.

**In short:** the riot cop and war machine show readable wind-ups, the sentry's new scan behaviour is on, the war machine's siege behaviour missed
its bar and stays off. The war cannon tell is re-applied on lane shapes' smokestack sheets.

## The tell measuring tool was broken (fixed in the tool only, `e1aa437aa`)
`project/dev/foes_n33/tell_stills.gd`: the photo spot lay outside the street pit's bounds (the AI never attacked; the fallback froze the view: the
"riot 0 px"); Rivet was never hidden (its class filter matched nothing); drawings matched by name (the war cannon row read a parked war machine's
fall card; never matched the riot cop's cards). Fixed, both kinds scraped past the pixel bar before any change, but only because the riot card
switched to flat cut-out parts (no baton) and the war machine's splash ring and aim line moved; judged on the drawing instead. Base `tells_base`.

## V1 riot cop baton wind-up (on by default, `--riot-tell=off` is the before)
Before: every swing turned him into a flat cut-out with no baton. After: he keeps his drawn card from a new `cop_riot_attack.png` (p70, p55):
rows 0-1 baton cocked high over the helmet, row 2 the blow forward past the shield, row 3 back to guard. Four Codex edits fitted by
`tools/fight_n33/riot_attack_fit.py`; `RiotAttackCard` picks the drawing from the swing's timing. Idle -> mid-tell 1398 px at 32 px/m (merged
tree); the figure grows 39x46 -> 43x55 px as the baton rises. Reads instantly in the stills (`riot_tell_pair_64.png`); the gauntlet take (seed 9,
wave 3) is thin because the bot rockets the riot wall. **The new sheet still draws the old curved grey shield** (NEED 2).

## V2 war machine cannon wind-up (on lane shapes' sheets, art only)
In the attack sheet's charging and locked rows the machine sinks on bent knees and its muzzle glows vermilion with a hot cream core, about doubling
when locked (`tools/fight_n33/war_cannon_tell.py`, base `d724762d4`). Vermilion px per facing at 32 px/m: p70 charging 35 -> 105, locked 48 -> 257;
p55 34 -> 92, 29 -> 202. Tell still on the merged tree 12,908 px walk -> attack. No before/after take.

## V3 behaviour signatures (rows carry `scan` / `siege`, schema + code); average bot, 20 seeds x 10 waves
| kind | measure | base | on | bar | result |
|---|---|---|---|---|---|
| sentry (scan) | time telling | 38 % | 11 % | below base | pass |
| sentry (scan) | damage/min | 58.8 | 57.2 | >= 29.4 | pass |
| sentry (scan) | first burst median | 5.45 s | 10.48 s | - | - |
| war machine (siege) | time closing in | 12 % | 19 % | >= 24 % | miss |
| war machine (siege) | time standing | 45 % | 42 % | <= 35 % | miss |
| war machine (siege) | damage/min | 232 | 222 | +-30 % | ok |
Sentry scan on by default (`squad.signature += sentry_turret`): the head sweeps 60 deg either side and aims only once Rivet is inside a 12 deg
beam; you can see when it is watching you and cross behind it; waves 1-4 damage identical; scenarios 68/68. Siege off (a 3.5 m-stop variant also
missed: the bot brawls it at ~4.3 m, inside the stop distance).

## V4 react matrix for never-scored kinds
`react_matrix.mjs --kinds=` accepts any `enemies.json` kind; output may go under `evidence/` (tests 9/9). Mulroney and the warden, 14 weapons,
64 px/m: `matrix/scores_n35_never.json`; for the register `scores_merged.json` (n34 + these). Weak reactions: chainsaw on Mulroney; katana, plasma
sword, plasma rifle on both. Weak deaths: both swords' splits leave the body standing 1.5 s on both kinds; the warden's fire and rocket deaths draw
patrol-cop pieces.

## Waivers the evidence retires (checked with a temporary repoint, restored)
riot_cop/tells and war_machine/tells (`evidence/n35/coverage/tells_merged/tells.json`); sentry_turret/behaviour (signature `scan`);
sergeant_mulroney/react_matrix, appliance_warden/react_matrix, sergeant_mulroney/deaths_by_type (`matrix/scores_merged.json`). Keep the
war_machine/behaviour waiver: the field exists but siege is off in play.

## Checks
Full unit (merged tree) 5165 passed, 0 failed (one audio flake). New `test_riot_attack_card.gd`, `test_foe_sig_scan_siege.gd`. Lint 20/20;
scenarios 68/68 before and after the merge. Mutation `foe_sig_siege.gd` 18/20, `foe_sig_scan.gd` 11/16 -> 13/16, `riot_attack_card.gd` 16/18 ->
17/18. Re-pinned (DECISION lines): `test_street_cop_walk.gd`, `test_foe_sig.gd`, `test_ohm_short_circuit.gd` (turret freeze with signatures off).
No digests moved. Flag `--riot-tell`. Debt accepted three times. `gauntlet_take.mjs` hung when `build/n31` did not exist (lock folder created).

## NEED director
1. Register: tells source -> `evidence/n35/coverage/tells_merged/tells.json`; the three react-matrix sources -> `evidence/n35/coverage/matrix/
   scores_merged.json`; `--sync`, `--update`, regenerate the page.
2. Re-skin `cop_riot_attack.png` (p70, p55) to the swatriot slab kit (`gtai-masters/n35/coverage/riot_art/jobs.json` with the new planted walk
   row 1 as reference, then `python -I tools/fight_n33/riot_attack_fit.py <out dir>`).
3. `tools/gate/staged_tree.mjs` `SKIP_EXT`: the index export drops PNGs, so the `enemy-register` lint check sees sheets as missing whenever a
   commit leaves unstaged edits.
4. `tell_stills.gd` KINDS lacks patrol, SWAT, contractor, Mulroney, warden (their ranged guns need a tell definition first).
5. The warden's fire and rocket deaths draw patrol-cop pieces; sword splits leave Mulroney and the warden standing (`matrix/n35_never/cells/`).

## Calls for the owner
- War machine: keep its distance and siege (march, stop, shell; built, on with `+war_machine` in `--foe-sig`), or stay the close stomper?
- Sentry: it now waits for its beam before aiming (first burst ~5 s later, damage/min unchanged). Keep it?
