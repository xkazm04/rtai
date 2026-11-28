# n33 fight 04m: phase table of every Rivet attack (read only, no Godot)

Sources: `project/data/tables/melee_weapons.json` (`swing` rows, single_swing on), `rivet_melee.json` (claw_rake, shock),
`weapons.json` (rof_hz, spin_s), `held_classes.json` (throw), and the measured view in `evidence/n33-fight/04-moves/phases.md`,
`phase_ticks.json` (46f2690ae, east press, empty street, 60 Hz, r = ticks since the press) and `04h-cause.md`.
Nothing new was measured. 1 tick = 16.7 ms; under 3 ticks = under 50 ms = **U** (unreadable at 32 px/m).
**D** = a view phase disagrees with the sim by more than 3 ticks.

## Melee (sim windup/active/recover ticks; view = drawn anticipation, contact, follow, recovery to first rest)

| Move | Sim wind / active / recover | Sim cut ticks (r) | View anticip. | View contact | View follow | View recovery (to rest) | Hold after last cut | Flags |
|---|---|---|---|---|---|---|---|---|
| Claw rake (bare claw, shipped) | 5 / 3 / 13 (sweep recover 18) | 2-9 | 3 | 3 (sim 4) | 2 | 19 (rest r 24) | 14 (lowered hand to r 23) | U follow 2 |
| Katana cut | 7 / 4 / 16 (+0.55 m lunge in 4) | 4-11 | 0 (not drawn; blade already out) | 0 (sim 6-7) | 5 (body slide r 2-5) | 26 (rest r 31) | 19 (recover cell r 8-30) | U anticip 0; D contact 6 early; D hold |
| Electro baton crack | 4 / 3 / 14 | 1-7 | 2 | 2 (sim 3) | 0 | 17 (rest r 19) | 11 (one cell r 2-18) | U anticip 2, follow 0 |
| Plasma sword sweep | 8 / 6 / 19 | 5-15 | 6 | 6 (sim 7) | 18 (one baked image, tip moves 1.06 px) | 13 (rest r 37) | 21 | D hold 21 |
| Chainsaw drive | 12 / 4 / 18 (grind 8-16 while held) | 9-33 | 10 | 10 (sim 11) | 10 (tip moves 0.17 px) | 18 (rest r 38) | 4 (bite parks at ph.x+ph.y*0.95 while grinding) | none; follow is a static image |
| Claw shock (hold melee, release) | charge 12-54 / reach 1.6 m / recover 18 | on release | not measured | not measured | not measured | not measured | not measured | UNMEASURED |
| Robot finishers (`robot_finishers.json`: electro gun stun 30 heavy / 150 machine) | no windup/active fields (a stun, not a move) | - | - | - | - | - | - | no phases exist |
| Legacy combo hits claw_1-3, katana_1-3, baton_1-3, plasma_1-3, chainsaw_1-2 | only with `single_swing` off (not live in the gauntlet): e.g. baton_1 4/3/8, katana_1 5/3/9, plasma_2 3/3/8 | - | - | - | - | - | - | not drawn in the gauntlet; skipped |

Why the holds: after the wind-up the view draws ONE baked cell for the rest of the clip; the clip ends at wind-up + active + recover
+ 6 ticks (`HOLD_TICKS`, blades only) (04h-cause.md). The sim cut window ends well before: katana r 11, baton r 7, plasma r 15.

## Guns and throws (fire interval = 60 / rof_hz; view: kick and flash from phases.md)

| Move | Sim fire interval | Anticip. | Contact | Follow | Recovery (to rest) | Flash ticks | Recoil px / return | Flags |
|---|---|---|---|---|---|---|---|---|
| Pistol | 15 | 0 | 0 | 0 | 9 | 3 | 2.56 / 9 (kick 1.45, 2.10) | U anticip 0, follow 0; flash 3 |
| Machine pistol | 4.3 (auto) | 0 | 0 | 0 | 9 | 2 | 2.39 / 9 | U; recoil outlasts the 4-tick interval |
| Gloria | 24 | 0 | 0 | 0 | 9 | 2 | 2.90 / 9 | U |
| Gatling | 3 (20 Hz) after spin_s 0.5 = 30 ticks | 29 | 29 | 0 | 30 (rest r 59) | 2 | 2.26 / 9 | none: the only drawn wind-up; recoil 9 ticks > 3 tick interval |
| Hand cannon | 50 | 0 | 0 | 0 | 9 | 4 | 2.62 / 9 | U; heaviest gun has the same 2.6 px kick as the pistol |
| Plasma rifle | 10 (auto) | 0 | 0 | 0 | 9 | 3 | 2.60 / 9 | U |
| Flamethrower | 3 (20 Hz auto) | 0 | 0 | 0 | 9 | 7 (jet) | 2.25 / 9 | U |
| Rocket launcher | 75 | 0 | 0 | 0 | 9 | 2 | 1.69 / 9 | U; smallest kick on the biggest gun |
| Assault rifle (street pickup) | not in weapons.json | 0 | 0 | 0 | 9 | 3 | 2.72 / 9 | U |
| Electro gun, ray gun, shard, shotgun (off) | 30 / 6 / 7.5 / 48 | not measured | - | - | - | - | - | not offered in the gauntlet |
| Molotov / mini nuke throw | 50 / 200 | held_classes: ready bottle cocked 110 part px back, rises over 0.22 s (13 ticks); the throw clip draws the wind-up left over (`RigThrow.windup_left`) | on release | - | - | - | negative recoil leans the torso | the gauntlet offers no throwable; not measured |

Recoil is `RigClips.recoil` 0.4-1.6 decaying 6/s (a full kick is at most 10 ticks); every measured gun returned arm and weapon at
shot +9, the facing cell at +7. No gun has a drawn wind-up except the Gatling. No view phase of a gun differs from the sim by more than 3 ticks.

## Verdict: the worst 5 moves for a player

1. **Katana**: no drawn anticipation (the blade is fully out at the press, 7 sim wind-up ticks), the drawn strike is 6 ticks before the first cut, then the blade
   sits 19 ticks after the last cut. The player can neither read the start nor the end.
2. **Electro baton**: 2 ticks of drawn wind-up (U), the cell is the same r 2-18 although the cut lasts r 1-7, follow 0: a flick, then 11 held ticks.
3. **Plasma sword**: the wind-up reads (6 ticks), but 18 follow and 21 hold ticks are one baked image moving 1.06 px: 24 ticks of a "swing" with no motion.
4. **All single-shot guns (pistol, hand cannon, rocket, Gloria, rifle)**: 0 anticipation, 0 follow, a 2-4 tick flash and the same 2-3 px kick on a hand cannon
   (400 damage, interval 50) as on a pistol; the rocket's 1.69 px is the smallest. No weight difference is drawn.
5. **Claw rake (bare claw)**: the move the player uses most: follow 2 ticks (U), contact drawn 1 tick before the sim, then 14 ticks of the lowered hand held to r 23.

Honorable: the chainsaw is the best-phased melee (10 tick wind-up, 4 tick hold) but its follow is a static image. Rapid guns (machine pistol, Gatling, flamethrower)
have a 9-tick recoil on a 3-4 tick interval, so the kick never settles; it is a constant pose. The claw shock and thrown phases are unmeasured.
