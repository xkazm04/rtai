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
back. At 20 % he EJECTS: the suit stays on the floor as cover and the general fights on foot, small,
faster than Rivet's walk, with sabre combos and a pistol. He is a coward: he hops out of the first
swing aimed at him and lunges at the whiff. Parry the lunge and he breaks.

## What answers what (no floor hazards: every answer is a blow or a move of his body)

| Rivet does | The suit answers | The general answers |
|---|---|---|
| kites, shoots from range | the shield returns the rounds; jet dash in; `shield_charge` led down his path; `airstrike` | `sidearm` down a led lane; dash in; `sabre_lunge` |
| circles | `backhand` (170 degree sweep, led), `megaphone` cone (wide), the strafe cuts him off | `sabre_back` (wide), the strafe |
| turtles behind the guard | `megaphone` and `stomp` break the guard | `sabre_lunge` breaks it |
| hides behind cover | `airstrike` comes over it; he walks round | he runs round (7.4 m/s) |
| hugs his back | `backhand` (two beats: the second catches a roll's end), `stomp` (a ring round him) | `sabre_back`; he turns at once |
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

## Measured (2026-12-06, commit 164eda0f4, 10 seeds each, bots only)

`node tools/bosses/numbers.mjs --boss=krump --seeds=1-10 --styles=duel,kite,orbit,turtle,hug --quit=10800 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on`
(180 s cap; "taken" counts the returned rounds too; a win = Krump down with no death of Rivet's).

| style | wins | Krump down | length | his hp taken | Rivet hp lost / min | deaths | beyond 12 m | longest idle |
|---|---|---|---|---|---|---|---|---|
| duel | 9 / 10 | 10 / 10 | 83 s | 100 % | 59 | 0.1 | 0.6 % | 1.9 s |
| duel, `--stance=off` | 6 / 10 | 10 / 10 | 113 s | 100 % | 55 | 0.4 | 1.1 % | 1.9 s |
| kite | 0 / 10 | 0 / 10 | 180 s (cap) | 40 % | 125 | 3.2 | 17 % | 2.1 s |
| orbit | 0 / 10 | 0 / 10 | 180 s (cap) | 41 % | 115 | 3.0 | 4.5 % | 2.2 s |
| turtle | 0 / 10 | 0 / 10 | 180 s (cap) | 6 % | 423 | 10.7 | 5 % | 3.0 s |
| hug | 10 / 10 | 10 / 10 | 130 s | 100 % | 18 | 0 | 0.3 % | 1.8 s |

Duel per fight: 34 blocks, 1.6 parries, 2.7 stance breaks, 2.7 finishers, 4.9 openings punished, 21
chains, 3.5 dodges by the general. Kite per fight: 185 rounds turned back, 112 of them hit (3 hp
each); picks by habit over 10 fights: kite 90, hide 77, orbit 97. No script error in any run.

## The backhand's second beat (`KrumpEcho`, krump.json `echo`), added after the table above

The first table's hug row was the missed target: the hug bot rolled through every blow at his back
and was safer than the duel. The backhand is now one told blow with two beats: `after_s` into its
active window the arm whips back through the same cone at `reach_k` times its range (the wide cone
is outlined from the tell's first frame). A roll through the first beat ends inside the second:
its i-frames are over and no new roll is ready. Quick tier: 14 hp, the raised guard takes it for
`guard_drain` and no hp, a parry of the first beat cancels it.

Re-measured, 10 seeds each, all flags on, 180 s cap:

| style | wins | Krump down | length | his hp taken | Rivet hp lost / min | deaths |
|---|---|---|---|---|---|---|
| hug | 0 / 10 | 3 / 10 | 175 s | 81 % | 125 | 2.9 |
| duel | 5 / 10 | 10 / 10 | 111 s | 100 % | 107 | 1.3 |

The second beat lands 15.9 times a hug fight and never on the duel bot (it blocks 7.0 of them).
The hug is no longer safer than the duel. But the duel bot fell from 9 / 10 to 5 / 10, and every
death is in the last stand: once it dies there (a lunge it stood to parry and missed breaks its
guard and lands in full) it respawns at the hub and dies again every 20-25 s. Five seeds end with
no death in about 85 s, five spiral. The suit phases read the same as before in both groups (same
backhands, stomps, breaks), so the cause is the last stand's lunge against this bot, not yet
proven. Tried and thrown away: the second beat with the shared chip and drain (4 / 10) and a
blockable lunge with a 60 guard drain (0 / 3: the bot then blocks it and its guard breaks on the
second). Open: the lunge's parry timing for a charge, and a respawn that does not feed the spiral.
