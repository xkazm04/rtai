# RTAI n36 · Death-piece donors

## Baseline at 64 px/m

On the merged react revision f33c393ed, six of 48 weapon/kind cells draw another fighter. Two more keep the correct fighter but revert to an earlier uniform when his burning body crumbles. The table follows the lethal strip from contact through tick +90. Each cell uses tilt 70, seed 1 and a front contact. The two thrown weapons used the same React Matrix scene and capture method as the rocket launcher and flamethrower. They are outside the default 14-weapon roster.

| Victim | Rocket launcher | Mini-nuke | Flamethrower | Molotov |
|---|---|---|---|---|
| Patrol cop | Own | Own | Own | Own |
| Riot cop | Own | Own | Own, pre-n35 shield at crumble | Own |
| SWAT | Own, n35 NVG helmet | Own | Own, pre-n35 helmet at crumble | Own |
| Contractor | **Foreign, patrol** | Own | **Foreign, patrol** | Own |
| Rocket trooper | **Foreign, SWAT** | Own | **Foreign, SWAT** | Own |
| Sergeant Mulroney | **Foreign, patrol** | Own | **Foreign, patrol** | Own |
| Appliance warden | Own | Own | Own | Own |
| Robot thug | Own | Own | Own | Own |
| Robot gunner | Own | Own | Own | Own |
| Sentry turret | Own | Own | Own | Own |
| Shield robot | Own | Own | Own | Own |
| War machine | Own | Own | Own | Own |

The contractor throws a patrol cap and navy sleeves. The trooper throws the SWAT night-vision helmet, and Mulroney loses his sergeant's sleeves. The same three men borrow the donor's upright char and collapse. Mulroney's underlying cop look can vary by actor ID. Patrol is the donor in this matrix.

The nuke prints each human's equipped silhouette on the pavement. The Molotov plays the cops' dedicated torch rows and the bound cast's own pitch-specific falls. Mechanical blast cuts the visible chassis. Mechanical fire chars that chassis under the flame. The SWAT rocket already throws the n35 helmet. The old SWAT dome and riot shield appear later in the dedicated flamethrower collapse sheets.

## Changes and matrix scores

Commit f9b0d4ca3 gives each registered cast sheet its archetype. The blast resolver now looks up that archetype when a card is bound to the rig. The contractor, trooper and sergeant each have a 576 × 96 atlas with six pieces cut along seams in their shipped p70 art. The trooper's torso carries the twin striped rockets from his rear view. Mulroney keeps the peaked cap from his walk and the rank stripes from his fall. Fire darkens their equipped cards and plays their own p55 or p70 falls, as it does for the warden.

The contractor torso contains 438 yellow pixels among 2,511 opaque pixels (17.4%). The patrol torso had zero among 3,264. This count uses alpha above 127, HSV hue from 35 to 68 degrees, saturation above 0.35 and value above 0.50. At 32 px/m the white brim and the dark work boots remain easier to follow in flight than the vest stripes.

The riot cop keeps the pale-blue slab through all three collapse drawings. SWAT keeps the flipped-up tubes on the hunched helmet and on the loose helmet beside the ash. The exposed skull in the middle frame remains visible. Both edits use the n35 char card and the existing collapse poses. Five derived assets are recorded in [provenance](../../../../steam/ai-provenance/2026-12.jsonl). Zero image generations.

The default is on after reviewing the opt-in stills. Use `--own-pieces=off` for the pooled uniforms and older collapse art. All 48 upper strips matched the control pixel for pixel. Forty lower strips also matched. Only the eight rows below changed. Across the four weapons, all recorded measurements matched except capture duration and crop dimensions, including contact tick, remaining HP, death tick, movement and settle time. All 48 archived rocket and flamethrower strips (hit and death) matched the explicit off render. All 48 opt-in strips matched the shipping default.

| Victim | Weapon | Death score, react → pieces | What reads at 64 px/m |
|---|---|---|---|
| Contractor | Rocket | 2 → 3 | Broad lamp hat, reflective vest and dark boots separate in flight. |
| Rocket trooper | Rocket | 3 → 3 | The striped rocket pack clears the flash above the goggled head. |
| Sergeant Mulroney | Rocket | 3 → 3 | The peaked cap and chevron sleeves travel on separate arcs. |
| Contractor | Flamethrower | 2 → 3 | The hat remains visible from the first ember into the sideways fall. |
| Rocket trooper | Flamethrower | 2 → 3 | The launcher silhouette folds with the navy figure under the embers. |
| Sergeant Mulroney | Flamethrower | 2 → 3 | His cap and shotgun stay with his standing silhouette until he pitches over. |
| Riot cop | Flamethrower | 2 → 2 | The blue shield survives the collapse. The weapon tell reads the same. |
| SWAT | Flamethrower | 2 → 2 | The tubes survive on the hunched helmet. Their outline is small under soot. |

The score file contains the eight changes in the react register's flat weapon/kind format. The numerical scale rates the weapon tell, so correcting the donor can leave a death at the same score. [Scores](../../../../evidence/n36/pieces/scores.json) · [Native contractor comparison](C:/Users/kazda/kiro/gtai-masters/n36/pieces/matrix64/rocket_launcher_contractor_pair.png) · [Eight native pairs, 96 original lethal strips and 48-cell audit](C:/Users/kazda/kiro/gtai-masters/n36/pieces/matrix64)

## Survival yard at 32 px/m

Both seed-9 takes use wheel input and combo view for 960 frames at 1920 × 1080 and 60 fps. The scripted inputs grant the rocket launcher and flamethrower and spawn four low-health targets. Rivet has 225 HP so the second half runs under return fire. A first take with standard player health ended at frame 529. The shipped takes have identical death logs, including victim, weapon, position and tick.

The contractor dies to the first rocket at frame 81. After the smoke clears, his white broad-brimmed hat is easy to follow across the paving while the vest is smaller and darker. The second rocket misses the trooper. Mulroney burns at frame 509, the trooper dies from a burn tick at 539, and the second contractor burns at 731. At frame 811 the contractor lies beside the nozzle in his work clothes. The patrol cap and kneeling cop in the same spot in the control are gone. The late trooper burn is harder to see behind the flames. His 64 px/m matrix strip shows the complete fall.

[16-second native before/after crop](C:/Users/kazda/kiro/gtai-masters/n36/pieces/survival_pair_32.mp4) · [Matched frames](C:/Users/kazda/kiro/gtai-masters/n36/pieces/survival_frames_32.png) · [Full takes and still index](C:/Users/kazda/kiro/gtai-masters/n36/pieces/frames.json)

## Verification

The donor tests exercise all twelve kinds. They check the six rocket cut regions, both cast fall pitches, standing and falling soot, the riot and SWAT collapse textures with the flag in both positions, and each robot's own chassis texture. The art checks read the file field in each monthly provenance ledger. The old weapon-art check only searched November and missed both December kit sheets. [Cast tests](../../../../project/tests/unit/test_kill_card_scale.gd) · [Uniform tests](../../../../project/tests/unit/test_kill_char_collapse.gd) · [Robot tests](../../../../project/tests/unit/test_robot_death_fx.gd)

The changed-test runner selected the full suite because LaunchArgs is an autoload. GUT reported 5,257 passed, zero failed and two skipped. The radio-action test passed on its isolated retry and was marked flaky. Full lint passed all 20 checks over 2,671 GDScript files.

The mutation runner tested the changed donor and collapse branches at commit 70f5bdccb with a green baseline for each selection. Blast caught 7/(7+0) faults. Burn caught 10/(10+0), including the missing street-row guard and all three ash colour channels. Neither selection had an invalid mutant or a timeout. [Blast results](C:/Users/kazda/kiro/gtai-masters/n36/pieces/mutation/features-combat-kills-gib_card_pieces.json) · [Burn results](C:/Users/kazda/kiro/gtai-masters/n36/pieces/mutation/features-combat-kills-kill_char_cells.json)

All 68 scenarios passed. The 60-second replay finished 3,600 ticks with 184 events, 142 input changes, 60 matching checkpoints and final digest cbeb734ff9b97c41. No digest needed a new pin. The default and its measured control are recorded in the combat/own-pieces decision. [Decisions](../../../../docs/decisions.md)

## Register handoff

Zero waivers retired. Contractor, rocket trooper, Sergeant Mulroney, riot cop and SWAT already pass the deaths_by_type stage. At integration the director can overlay the eight weapon/kind entries from the score file. Their hit and reaction values carry forward from react. No owner call is pending. [Capture inputs, art recipe and repeat commands](C:/Users/kazda/kiro/gtai-masters/n36/pieces/source/README.txt)

Lane time was about 64 minutes, including the shared mutation queue.
