# Hit-frame diagnosis

Measured on `n33-fight` at `8abc51fca` before changing gameplay or framing. Both runs used the real pistol, hit event, actor renderer and tilt70 view. A scripted input fired one round in the 32 px/m gauntlet entry with `--pick-view`. A second run used the 64 px/m reaction matrix with an independent, five-metre inspection crop.

| Pistol target | px/m | Hit +0 | +2 | +6 | Recovery +12 | Stand +24 |
|---|---:|---:|---:|---:|---:|---:|
| Patrol, live gauntlet | 32 | 45 | 44 | 45 | 47 | 46 |
| Patrol, matrix | 64 | 91 | 88 | 90 | 93 | 92 |
| Patrol, Gloria in matrix | 64 | 94 | 83 | 91 | 94 | 92 |
| Riot, matrix | 64 | 93 | 93 | 93 | 93 | 91 |
| SWAT, matrix | 64 | 102 | 107 | 104 | 92 | 92 |
| Robot thug, matrix | 64 | 143 | 142 | 142 | 146 | 146 |

Heights are the bounding box of nonzero alpha after rendering the visible figure's texture, frame, flip, offset and final canvas transform into a transparent viewport. This includes equipment on the drawing. Shadows, flashes, debris and separate gun sprites are outside that viewport. The colour photographs come from the main viewport on the same tick.

The patrol shoulder cell draws at 1.0000, and the planted stand cell draws at 1.4933 (1.12 × 256/192). The profile figures occupy 246 and 167 of the 256 source rows, respectively. The different multipliers compensate for the different sheet padding. In the live view the smallest pistol frame is 4.35% below stand. See `project/features/characters/street_walker_hit.gd:165`, `project/features/characters/street_cop_walk.gd:15`, and `project/features/characters/street_walker_cards.gd:178`.

The matrix copies a fixed 192 px square at 64 px/m, with only 134 px above the focus point for the robot thug. Its hit figure alone spans 142–143 px, and its stand spans 146 px. Both heads cross the original top edge. The hit also presents the narrow side of the robot's torso and claw. See `project/dev/fight_n33/matrix/matrix_take.gd:148`.

Gloria reproduces a real patrol pop. At +2 the whole shoulder card inherits the head socket's snap after the card has already received its own lean and shove. Its screen x-axis points 43° down and the figure contracts to 83/92 px. The same extra rotation tips SWAT's downward rifle the other way, extending its silhouette to 107/92 px. SWAT's hit and planted multipliers are 1.11 and 1.52 (1.14 × 256/192). The magnification is constant through the hit. The second rotation changes the vertical extent.

`project/features/characters/rig_head_card.gd:156` parents the card to the head. `project/features/characters/cut_rig.gd:185` places the whole body before line 189 calls `HumanReact.post`. At baseline `project/features/combat/react/human_react.gd:128` then moves the parent head. Retaining the whole body's placed transform through this step removes the extra head motion. A regression test also exposed a full side-on SWAT flinch at 93% of its planted stand. Reducing the drawn card's additional boot lean from 0.22 to 0.15 radians keeps that pose within the bar. In the final capture Gloria measures 92/94/93 px versus 92 px standing, and SWAT measures 94/89/90 px versus 92 px. Both use their original textures and draw multipliers.

The floating service pistol is drawn separately by `project/features/combat/react/shock_arcs_view.gd:103` and `project/features/combat/react/shock_arcs_view.gd:133`. The electric-stun check at line 98 now observes the visual hold set in `project/features/combat/weapons/fight_shove.gd:66`. The archived 03c patrol pistol strip shows the detached gun at +0 and +2. The 03d patrol strip already shows the correction.
