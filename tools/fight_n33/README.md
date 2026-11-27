# Gauntlet reaction matrix

Run from this worktree with Node and Pillow. The driver sets the fight lane's APPDATA and pinned Godot path, acquires `build/n31/godot.lock` exclusively for each launch and renders one weapon per process. Each process uses D3D12, an 800 × 480 window at (0, 1440), tilt70, and one simulation step per drawn frame during the attack.

```powershell
node tools/fight_n33/react_matrix.mjs --label=before --ppm=64 --rev=HEAD
node tools/fight_n33/react_matrix.mjs --label=play --ppm=32 --weapons=claw,pistol --kinds=riot_cop,shield_robot --out=build/fight_n33/play
node --test "tools/fight_n33/*.test.mjs"
```

The optional `--rev=<commit>` pins the current HEAD. It exports that commit's project through a private Git index under this worktree's build directory, then adds this matrix harness, the local import cache and installed extension. Other builders can edit the live project during capture. Without a pin the driver renders the working files. The default output is `evidence/n33-fight/03-matrix/<label>/`. Supply a new label for a new comparison. Edit the matching `scores_<label>.json` in the matrix evidence directory to score hit, reaction and death independently from 0 to 3. For a build-directory capture the scores file lives beside the output folder. Recompose without opening Godot:

```powershell
python tools/fight_n33/react_matrix_sheet.py evidence/n33-fight/03-matrix/before evidence/n33-fight/03-matrix/scores_before.json
```

## Coverage

| Source | IDs |
|---|---|
| Starting hands in the wheel | claw |
| Weapon cards in gauntlet_bonuses.json | chainsaw, electro_baton, flamethrower, gatling, gloria, hand_cannon, katana, machine_pistol, pistol, plasma_rifle, plasma_sword, rocket_launcher |
| Street pickup | assault-rifle |
| Human wave members | patrol_cop, riot_cop, swat, contractor, rocket_trooper |
| Machine wave members | robot_thug, robot_gunner, sentry_turret, shield_robot, war_machine |

The driver follows the weapon grants in GauntletDraw and GauntletBonusApply, checks gun IDs against weapons.json, and includes the built-in rifle carried by the production squad. CombatArena._drop leaves the rifle and StageActions.interact collects it. The data-table guns exclusive to other modes have no gauntlet grant. GauntletComposer accepts enemies.json tiers within the gauntlet unlock list, using the tier map as a fallback and dropping roster_exclude (sergeant_mulroney and appliance_warden). The war machine is the boss wave.

## Staging

Each take opens a fresh seed-1 GauntletSession with the wheel, GauntletView, ArenaRigs and the shipped signature-kill feed. The weapon is granted through the bonus path or collected through the rifle interaction. A real squad spawn faces Rivet. The dev squad holds position and fire by overriding its voluntary AI step. The hit, armour, body contacts, shoves, stun timers, burn, and signature pieces still run through the street simulation. No wound, block, projectile stop or death is emitted by the harness.

Rivet aims east and sends one primary press through StagePilot. The Gatling holds the same press until its first shot. Melee starts 1.15 m from the victim, the flamethrower 1.45 m, and other firearms 3.2 m. The closer hose placement keeps its first seeded puff inside the target despite spread and sway. The survival take starts with at least 8 HP. The lethal take starts with 0.001 HP. Where a front-facing riot shield blocks a finisher, the lethal take uses a rear attack. For a shield robot or sentry turret, a real preliminary baton strike primes overload before the measured lethal press. Those conditions are recorded per take.

Each cell PNG has five columns. The upper strip is timed from the first real contact (+0, +2, +6, +12, +24). The lower strip is timed from the actual kill (+0, +6, +15, +30, +50), including delayed saw finishes. Ranged crops span three metres in screen x and hold the first 0.35 m of displacement in view, then follow the fleeing victim or the centre of its simulated body pieces. Melee crops follow the screen bounds of the current victim drawing, including the posed body pieces after a signature kill. In sampled melee frames Rivet and his held weapon draw behind the victim so the contact pose stays visible. Each strip starts with a three-metre square and expands at native resolution when a pose or its separated body pieces need more room. The two strips share column centres, with pale padding around the narrower or shorter strip. A first-contact execution is labelled in the upper strip. The non-lethal outcome is unavailable whenever the shipped attack deals all remaining HP, at any starting HP. The table and cells.json identify each such contact, and the upper strip shows its actual frames.

### First contacts that cannot leave a survivor

| Weapon | Enemy kinds | Shipped contact rule |
|---|---|---|
| claw, katana | patrol_cop, swat, contractor, rocket_trooper | MeleeLethal.contact chooses a finisher on each unshielded human. The frontal riot cop blocks. |
| plasma_sword, electro_baton | patrol_cop, riot_cop, swat, contractor, rocket_trooper | These finishers go through the riot shield as well. |
| electro_baton | robot_thug, robot_gunner | RobotFinish applies immediate shutdown on light robots. |

The chainsaw's first bite can leave its victim alive. The committed grind can subsequently kill that victim. Its upper and lower strips retain their respective contact and kill clocks.

## Reading cells.json

The lethal hand-cannon strip also follows the visible body's bounds. This keeps both ends of a prone figure in frame at native resolution.

Each weapon/kind row has independent `hit` and `death` records.

| Field | Measurement |
|---|---|
| tile_px | Native width and height of each frame in this strip. |
| contact_tick, death_tick | ArenaStage tick when CombatArena.wounded or kill_landed fires, or PlayerMelee.last_land_tick advances on a silent overload. Death tick is −1 if no death occurred in the strip. |
| hp_before, hp_after, damage | Fighter.hp before the attack, HP at the end of its first contact tick, and the difference, in the arena's HP units. hp_final is HP at the last photographed frame. A saw bite or overload can make contact for zero damage. |
| hit_direction | Normalized CombatArena.hit_dir on first contact, in ground-plane x/y coordinates. |
| knockback_vector_m, knockback_m, along_hit_cos | Fighter.pos displacement from immediately before contact to the last sampled frame. Flame panic travel is removed. The cosine is the normalized displacement dotted with the actual hit direction, or null at zero displacement/direction. Burn panic movement is reported separately in burn_panic_vector_m. |
| body_travel_m, body_along_hit_cos | Ground displacement from the pre-contact fighter position to the last photographed body position (+24 for a wound, +50 for a kill). A living rig includes its drawn reaction carry. A signature kill follows the mean simulated position of the body pieces, excluding the cap and equipment. |
| stagger_ticks | Observed post-step ticks with an active SquadMind.stun_until, FighterFx stun, knockdown or rise timer on a living victim. The probe continues the sim beyond the pictures to count the full hold. A drawn flinch can therefore have zero sim stagger. |
| blocked | The real MeleeLethal.BLOCK wound or the shield carrier's FoeShield.block_tick during the contact. Directional plate damage reduction alone is recorded in HP. |
| death_style, signature_id, death_kind | SignatureKills.killed supplies SignatureKill.style and its row ID. A standard kill records generic plus the actual CombatArena.kill_landed damage kind. The standard animation itself is chosen in the view. |
| settle_ticks | Ticks from death until all pieces of that kill serial pass GibSim.at_rest, or until the last observed change of Fighter.pos for a body without simulated pieces. Zero means the physical body stayed at its death position. The post-strip observation limit is 420 ticks and an unsettled set of pieces yields null. |
| metal_spray_observed | Supplementary view observation. The gauntlet oil/sparks particle count rises above the pre-attack count on a sampled frame. The sim has no particle-emission state. |
| angle, primed_by_prior_contact, status | The staged bearing, whether the measured attack followed a real overload, and whether the first hit killed immediately. |

The table places contacts with zero knockback, zero sim stagger, no sim block and no observed metal spray first. The ordering measures these four facts even when a burn victim runs in panic. Scores remain editorial. The sheets use native crop resolution, splitting into body groups when a combined page would exceed 8,000 px.
