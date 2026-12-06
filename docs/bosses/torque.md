# Torque, Act 3's boss: the pure duellist

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_torque.jpg`. The
fever-brained riveter: a wiry sprinter on reverse-knee legs, rivet-gun forearms, a small olive
cooling pack venting steam. He stands UNDER Rivet's height (radius 0.5 m against Rivet's 0.6).
Built on the reactive-boss engine (`docs/bosses/brain.md`): play him with
`--boss-brain=on --duel-kit=on --stance=on`. With `--boss-brain` off he still fights (the old
picker over the same rows), but nothing reacts and no blow can be blocked.

Rows: `project/data/tables/bosses.json` `bosses.torque`. His own numbers:
`project/data/tables/torque.json`. Code: `project/features/bosses/torque/`.

## Play it

```
node tools/dev/run.mjs arena --windowed --boss=torque --boss-brain=on --duel-kit=on --stance=on
```

## The fight in one paragraph

He is in Rivet's face from the first second. He opens with a jab, chains a cross, and ends the
combo with a heavy rivet punch or a spin; every blow is told (a cone, a ring, a lane) and the
target is fixed when the tell starts. Parry the jab, take the cross and the spin on the guard or get out of
them (no parry turns those two: violet edge), side-step or parry the punch and hit him while he
recovers. Swing a blade in his face too long and he
hops back out of its reach and lunges in on the whiff. Back off and he zigzags in (rounds miss a
weaving body), lunges down a lane locked ahead of where Rivet runs, or levels both forearms for a
short rivet burst. Circle him or hide behind a car and he kicks off the nearest car and comes
down on a ring ahead of Rivet. As he works he heats up: overheated he is faster and his gaps
halve, but every hit and parry drains his stance much faster, and when the fever runs out he
stands venting steam. Break his stance and finish him.

## Attacks (tells: quick 0.45-0.6 s, heavy 0.9 s or more)

| Row | Tier | Shape | Answer it | He uses it against |
|---|---|---|---|---|
| `jab` | quick | cone 2.6 m, led 0.3 s | parry or block | the opener; a body circling him close; a whiff, a reload |
| `cross` | quick | cone 2.9 m, led 0.3 s | block (not parryable) or step back | chains from the jab |
| `rivet_punch` | heavy | lane 3.8 m | parry or side-step; it breaks a raised guard | a turtle, a roller (it lands late), a broken guard |
| `spin_kick` | quick | ring 2.7 m, darts up to 5 m onto it, led 0.35 s, live 0.4 s | block (not parryable), or roll OUT of the ring | a body at his back or flank, a roller, a kiter, a circler |
| `lunge` | quick | charge 11 m, led 0.45 s | parry, block or side-step | a kiter, a circler, a whiff from range, a reload |
| `rivet_burst` | quick | lane 18 m, led 0.3 s | block, or stand behind a car | a kiter (his only reach; phases 1-2) |
| `wall_kick` | heavy | ring 2.3 m, leaps up to 13 m, led 0.35 s | step out of the ring | a circler, a hider (phase 2 on) |
| `feint` | - | a jab's cone, no blow | do not roll | a roller, a turtle (phase 2 on) |

Combos (`follows`): jab -> cross / rivet punch / spin; cross -> rivet punch / spin / jab;
spin -> jab; lunge -> jab / spin; feint -> spin / rivet punch / jab.
Openings (`punishes`): a whiff (jab close, lunge from range), a reload (jab, lunge), a roll's end
(spin, lunge), a broken guard (rivet punch).

## His own moves (`TorqueMoves`, `torque.json`)

- **Zigzag dash.** The brain's dash in (beyond 7 m, or against a kiter) weaves side to side.
- **Back hop.** Rivet swinging inside 2 m of his skin for 0.22 s (the chain's first hit can
  land): he hops 3.2 m back, once per 2.6 s (shorter while overheated). The chain's next hit
  whiffs, and a whiff is an opening.
- **A roll never spends a live blow.** While Rivet rolls, a blow whose window is still open
  waits; the spin's ring stays live 0.4 s, longer than a roll's i-frames, so a roll on the spot
  ends inside it. Roll out of the ring (a roll covers 3.2 m, the ring is 2.7 m).
- **Wall-kick.** The tell's first half is the dart to the nearest parked car within 12 m, the
  second half the leap from the car to the ring. No car in reach: a plain leap.
- **Line of sight.** The rivet burst does not hit through a car.
- **The cars are solid** (`solids()`): cover for Rivet, kick-off points for him.
- **Heat** (`TorqueHeat`): a state of his body, never a mark on the floor. Every tell, dash and
  hop adds heat (more in later phases); at full he is HOT for 6 s (walk x 1.3, gap x 0.5, his
  stance drains x 1.7), then he VENTS for 1.4 s standing in his own steam, and starts cold.

## Phases

1. `cold` (100 %): the grammar. Jab, cross, rivet punch, spin, lunge, burst.
2. `running_hot` (60 %): adds the wall-kick and the feint; heat builds 1.5 x as fast.
3. `fever` (28 %): no more burst, he is on Rivet all the time; heat builds 2.4 x as fast.

## Body (placeholder)

Under a pitched view: the robot thug's facing card at 0.8 of its size, tinted toward the
sheet's rust (`TorqueCard`); straight down: the thug's cutout rig. The olive pack and its two
stacks are drawn on his back (`TorqueFx`); the stacks glow amber and steam with the heat, a
plume stands over him while he vents, a dash leaves pale ghosts of his body. No sprite of his
own yet: the reverse-knee legs and rivet-gun forearms of the sheet are not on screen.

## Measured (2026-12-06, 10 seeds, bots only, hp 380)

`--boss-brain=on --duel-kit=on --stance=on`, 160 s cap per run:

| Style | Wins | Fight (wins) | Taken / fight | Taken / min | Dealt / min | Beyond 12 m | Longest idle |
|---|---|---|---|---|---|---|---|
| duel | 9 / 10 | 59-97 s (mean 75) | 60 | 43 | 299 | 0.4 % | 2.5 s |
| kite | 0 / 10 (91 % dealt) | - | 72 | 27 | 129 | 1.7 % | 2.4 s |
| orbit | 0 / 10 (88 % dealt) | - | 70 | 26 | 126 | 0.2 % | 2.3 s |
| hug | 2 / 10 at 158 s | - | 36 | 13 | 141 | 0.2 % | 2.3 s |
| turtle | 0 / 10, 50 deaths | - | 575 | 224 | 36 | - | 2.4 s |

Duel, all ten fights: 246 blows blocked, 237 parried, 30 stance breaks, 29 finishers, 20 openings
punished, 452 chained blows, 72 back hops, 31 overheats. `--stance` off (same flags without it):
duel wins 10 / 10 in 91-110 s taking 83 a fight (lowest hp left 8-31: tight). No script error in
any run. The exploit bots dodge perfectly, so they take less per minute than the duel bot; what
they lose is damage dealt (under half) and the kill inside the cap.

Re-measure with

```
node tools/bosses/numbers.mjs --boss=torque --seeds=1-10 --styles=duel,kite,orbit,turtle,hug --quit=9600 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on
```
