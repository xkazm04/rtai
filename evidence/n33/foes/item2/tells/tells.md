# n33 foes b17: tell audit at 32 px/m (measure only)

Probe: `project/dev/foes_n33/tell_stills.gd` (flags `--out`, `--pitch`, `--foe-sig`). Output: `sig_off/tells_32.png`, `sig_off/tells_64.png`
(rows top to bottom: riot_baton, thug_claw, rocket_trooper, robot_gunner, shield_lunge, turret, war_stomp, war_cannon; columns idle | mid-tell | strike),
`sig_off/tells.json`. Combo view, pitch 55, SE facing, gunner WITHOUT `--foe-sig` (the sig_on render was not run: out of time).

## Read: sim tell state and what the view draws

| kind | sim tell | drawn tell | file:line |
|---|---|---|---|
| riot baton | `swing_left`, 0.55 s | cop rig STRIKE clip (`pack_strike(swing_left,4,12,R)`), no card | `combat/squad/foe_attacks.gd:61-79`, `arena/arena_squad_looks.gd:29-37` |
| thug claw | `swing_left`, 0.8 s | NONE: card reads `tell_left` only, which melee never sets; shows the walk cell | `foe_cast_view.gd:90-104`, `foe_thug_card_view.gd:50` |
| rocket trooper | `tell_left`, 0.8 s | attack sheet row 0 (kneel + aim) then row 1 (lock), row 2 at the shot | `foe_rocket.gd:54`, `foe_cast_view.gd:104` |
| robot gunner | `tell_left` (sig plant: `plant_ticks` 0.9 s) | attack sheet row 0/1 | `foe_sig_plant.gd:68`, `foe_gunner_card_view.gd:50` |
| shield lunge | `swing_left` 0.8 s, then `lunge_left` | attack sheet row 0/1, row 2 in the lunge | `foe_shield_card_view.gd:100-107` |
| turret | `tell_left` 0.6 s | attack sheet row 1, row 2 shot, row 3 cool | `foe_turret_card_view.gd:42-49` |
| war machine stomp | `swing_left` (alt 0.8 s) + state WINDUP | stomp sheet rows 3/0 (rows 1-3 after) | `foe_war_card_view.gd:119-131` |

## Render result and what is NOT trustworthy

- The real squad AI did not start an attack from any kind except the turret within 360 ticks (token and sight true, in reach, state stayed ENGAGE; cause not found). For the others the probe SET the sim's own counter by hand (`forced_state: true` in the json) and the view drew its own response: the drawn cells in the json are real, the timing is the sim value.
- The changed-pixel numbers in `tells.json` are NOT valid: the matte is the street floor (not plain), Rivet is still drawn, and the foe's facing column changed between idle and mid. Do not use them. A re-run needs Rivet hidden, facing locked and a real matte.
- riot baton: the rig has no feed in the forced state, so it showed no change (rig STRIKE clip untested). war_stomp / war_cannon: WINDUP state was not forced, the war machine rows show walk/fall cells only: not measured.

## Verdict per kind (from cells + the contact sheet; bar not measured in pixels)

- riot baton: UNMEASURED (code says a rig STRIKE clip over 0.55 s).
- thug claw: NONE (same walk cell at idle, mid and strike in the sheet).
- rocket trooper: READS (kneel pose, row 0 -> 2; the sheet also shows a red dashed aim line, which is an overlay marker).
- robot gunner (sig off): WEAK to READS (attack row 1,0 at mid; also draws an aim line).
- shield lunge: READS by pose, but the mid frame also carries a red slab marker overlay.
- turret: READS (only kind driven by the real AI; 0.6 s, attack row 1 vs idle row 0, 826 changed px at 32 px/m, bbox +68 px wide).
- war machine stomp: UNMEASURED.
