# General Krump, the finale boss: moveset

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_finale_krump.jpg`. The loud,
vain human general in a powered command suit with a glass cockpit and medal-shaped armour. Built
on the reactive-boss engine (`docs/bosses/brain.md`), designed with `--boss-brain=on --duel-kit=on
--stance=on`. Rows: `project/data/tables/bosses.json` `krump`; his own numbers:
`project/data/tables/krump.json`; code: `project/features/bosses/krump/`.

Play it: `node tools/dev/run.mjs arena --windowed --timeout=900 -- --rigs --boss=krump --boss-brain=on --duel-kit=on --stance=on --boss-cam`
(`--phase=3` starts at the last stand).

## The fight in one paragraph

Two parts. The SUIT is big, and distance from it is never safe: the medal shield on its front
turns Rivet's own rounds back at him, a kiter gets a jet dash, a shield charge down a lane locked
ahead of him and airstrikes, a turtle gets the megaphone, a hugger the backhand and the stomp.
The way in is the blade, the punish window after each of his blows (the shield drops) and his
back. At 24 % he EJECTS: the suit stays on the floor as cover and the general fights on foot, small,
faster than Rivet's walk, with sabre combos and a pistol. He is a coward: he hops out of the first
swing aimed at him and lunges at the whiff. Parry the lunge and he breaks.

## What answers what (no floor hazards: every answer is a blow or a move of his body)

| Rivet does | The suit answers | The general answers |
|---|---|---|
| kites, shoots from range | the shield returns the rounds; jet dash in; `shield_charge` led down his path; `airstrike` | `sidearm` down a led lane; dash in; `sabre_lunge` |
| circles | `backhand` (170 degree sweep, led), `megaphone` cone (wide), the strafe cuts him off | `sabre_back` (wide), the strafe |
| turtles behind the guard | `megaphone` and `stomp` break the guard | `sabre_lunge` breaks it |
| hides behind cover | `airstrike` comes over it; he walks round | he runs round (7.4 m/s) |
| hugs his back | `backhand`, `stomp` (a ring round him) | `sabre_back`; he turns at once |
| rolls through everything | `fist_jab` -> `fist_cross` -> `stomp`: the stomp's ring catches the roll's end; `stomp` punishes `roll_end` | `sabre_cut` -> `sabre_back` -> `sabre_lunge`; the lunge punishes `roll_end` |
| whiffs a swing | `fist_jab` at once | he dodged it: `sabre_lunge` or `sabre_cut` at once |
| reloads | - | `sabre_lunge` at once |

## The medal shield (`KrumpShield`, krump.json `shield`)

A round of Rivet's that would meet the shield (his radius + `reach_m`, inside `arc_deg` of his
facing) never reaches him. It flies back as a small enemy round toward where Rivet is heading
(`lead_k` of his velocity over the flight), for `damage`. It is a quick blow: a roll passes it,
the raised guard deflects it (and a round the guard sent back goes through the shield), a change
of direction dodges it. The shield is DOWN during every recovery (the punish window: the medal
drops to his side and turns dark), during a stance break, and for good once he ejects. His back is
always open. `KrumpHook` (station file `arena_stations/krump.json`) steps it after the boss hook.

## Airstrikes (`airstrike`, `KrumpStrikes`, krump.json `strikes`)

A heavy told ring placed where Rivet is heading (`lead_s`), not on the suit; fixed for the whole
tell, so a step out dodges it; it ignores cover. Its weight is close to nothing until Rivet kites
or hides. In phase 2 (`barrage`) each call walks `extra` more shells along his path, `every_s`
apart, each with its own `tell_s` ring. A shell lands once and is gone: nothing stays on the floor.

## The last stand (`KrumpMoves.phase_entered`, krump.json `general`)

He lands `eject_m` behind the suit; the wreck is a solid box (`wreck_m`). His body shrinks to
`radius_m`, his brain block is swapped for `general.brain`. The dodge (`general.dodge`): when Rivet
starts a swing within `reach_m` and the dodge is off its `cd_s`, he hops `m` metres back and to a
side over `s` seconds; no blow starts during the hop. The swing whiffs (the `whiff` opening), and
`sabre_lunge` / `sabre_cut` punish it. The second swing inside the cooldown connects.

## Stance

`stance` block on the row (designed with `--stance=on`): blades drain it 1.6x, guns 0.5x, a hit in
a punish window 1.5x, a parry takes a fixed 16. A break opens the finisher (`finish_hp` 18).
With `--stance=off` nothing breaks and the fight is the same blows without parries.

## Body (placeholder, fight first)

`KrumpBodyView`: the war machine's walk sheet at suit size in parade olive, a glass dome with his
cap, the brass medal shield carried on his front (it drops and darkens when it is down, flashes
cream when it turns a round), megaphone rings down the cone; the general is the sergeant's sheet
in the same olive with a drawn sabre. Brass and olive are his own colours; every danger mark is
vermilion. The portrait crest already existed (`PortraitBook`).

## Measured

See the table at the end (filled from `tools/bosses/numbers.mjs`).
