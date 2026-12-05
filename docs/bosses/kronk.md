# Kronk, Act 4's boss: the giant who punishes distance

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_kronk.jpg`.
Kronk is a giant electromagnet crane-robot the scrap cult worships: a crane boom with a magnet
disc over one shoulder, a clawed arm, a halo of scrap in orbit, hooded cultists at his feet.
He is one of the rare humongous bosses, so the rule he is built on is the owner's: **a giant must
punish distance, not be walked around**. Far away is the worst place to stand; inside the halo he
is open but dangerous.

Built on the reactive-boss engine (`docs/bosses/brain.md`); play it with `--boss-brain=on
--duel-kit=on --stance=on`. Rows: `project/data/tables/bosses.json` `kronk`, `kronk_cultist`,
arena `kronk_yard`. His own numbers: `project/data/tables/kronk.json`. Code:
`project/features/bosses/kronk/`.

```
node tools/dev/run.mjs dev/arena/arena.tscn --windowed --timeout=900 -- --rigs --boss=kronk --boss-brain=on --duel-kit=on --stance=on
```

## What is his own (not the shared framework)

- **The boom's reach** (`KronkMoves.reach_spot`, `kronk.json reach`). The slam's ring is not on
  his body: the crane boom drops the magnet on a ring locked ahead of Rivet anywhere from 3.2 to
  12 m out. The body never hops. So he hits a Rivet 12 m away as hard as one at his feet, and the
  ring is fixed from the tell's first tick (a step out dodges).
- **The scrap halo** (`KronkHalo`). Six chunks of scrap orbit 6 m out. Each is an arena body
  with 3 hp: shots from outside the ring stop on them, a lost chunk regrows in 2.5 s. A dueller
  stands inside the ring, where nothing is between the blade and Kronk. The hurl spends the whole
  halo; for about 5 s nothing shields him.
- **The cult** (`kronk_cultist`, phase adds). Hooded scrap-robots walk in from the yard's
  corners. Each standing cultist adds two chunks to the halo (up to 10) and makes it regrow
  faster. Cutting them down is part of the duel: it is how the halo thins.
- **The pull** (`KronkHook.drag`, `kronk.json pull`). The magnet turns on across a fan; a Rivet
  caught in it is dragged toward Kronk at 20 m/s until he is 5.2 m from Kronk's centre, where a
  blow follows. A roll during the drag breaks the grip; solid cover (the scrap heaps) stops it.
- **The scrap heaps** (`kronk.json heaps`): four solid heaps in the yard, his own
  `BossMoves.solids()`. Cover against the pull; the hurl goes over them.

No floor hazard anywhere: every answer is his body, his boom or his halo.

## The moves

| Row | Tier | Tell | Shape | Damage | Guard | Answers | Notes |
|---|---|---|---|---|---|---|---|
| `claw_jab` | quick | 0.5 s | lane 6.4 x 1.8 m | 11 | block, parry | rush; punishes a whiff, a reload | chains into the backhand or the slam |
| `claw_back` | quick | 0.45 s | fan 120 deg, 5.8 m | 10 | block, parry | hug, roll spam, orbit; punishes a roll's end, a whiff | chains into the slam |
| `magnet_slam` | heavy | 1.0 s | ring 2.7 m, 3.2-12 m out | 26 | breaks a guard | turtle, hug, roll spam; punishes a broken guard | 1.3 s recovery with the magnet in the ground: the punish |
| `magnet_slam_twin` | heavy | 0.9 s | ring 2.7 m | 22 | breaks a guard | roll spam | phase 2 only, follows the slam: catches a roll's end |
| `crane_sweep` | heavy | 0.95 s | fan 200 deg, 8 m | 20 | parry (a held guard breaks) | hug, orbit, rush | leads a circle, clears his feet |
| `scrap_hurl` | heavy | 1.0 s | fan 40 deg, 34 m, 0.6 s hail | 18 | block | kite, hide | spends the halo; over cover |
| `magnet_pull` | heavy | 0.9 s | fan 50 deg, 30 m, on for 0.5 s | 4 + the drag | none | kite, turtle | the farther out, the wider; a blow follows |

Tell tiers (owner): a quick blow is told in 0.45-0.6 s, costs at most 15 % of Rivet's health and
can be blocked or parried; a heavy blow is told for at least 0.9 s; nothing takes over 30 %.
`tests/unit/test_kronk_rows.gd` walks the rows and asserts it.

## How he answers each way of exploiting the fight

- **Kiting / shooting from range.** The halo eats part of the fire. The pull's fan is wider the
  farther out Rivet stands (at 17 m it is 16 m across) and stays on longer than a roll's
  i-frames, so at range it catches him and drags him in; a sweep or a jab follows. The hurl
  covers a 34 m fan with a hail that also outlasts a roll. The slam reaches 12 m.
- **Circling.** The sweep covers 200 degrees out to 8 m and its fan is led by Rivet's motion;
  the backhand catches a side step. Both tells are fixed once they start.
- **Turtling.** The slam and the sweep break a held guard; the pull ignores it.
- **Hiding behind a heap.** The hurl goes over cover (its weight rises four times against
  `hide`); a slam ring can be dropped behind a heap, because the boom reaches over it.
- **Hugging.** The sweep and the backhand cover his feet; the slam can drop 3.2 m from his
  centre, on a hugger. A blade hugger is answered by the chain jab, backhand, slam.
- **Rolling through everything.** The backhand and the twin slam punish a roll's end; the pull
  and the hurl last longer than a roll.

## Phases

1. **The yard** (100-50 %): everything but the twin slam; two cultists at a time (four in all).
2. **The storm** (50-0 %): the slam comes in two beats; three cultists at a time (six in all).

Stance (`--stance=on`): 44, a blade drains it 1.6 times its damage, a gun 0.6, a parried blow 14.
A break lays him down for 3 s (hits count 1.6 times) and opens the finisher (20 hp).

## Placeholder body

`KronkBodyView`: the war machine's planted walk sheet, drawn 2.4 times its size and tinted to
rust, under a drawn crane boom whose magnet follows every tell (`KronkPoses`): over the slam's
ring and down on it, low across the sweep's fan, held out for the hurl and the pull. The halo's
chunks, the heaps and the cultists are first-pass drawn shapes (`KronkDraw`). No new sprites.
