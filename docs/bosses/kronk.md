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
| `claw_jab` | quick | 0.5 s | lane 6.4 x 1.8 m | 9 | block, parry | rush; punishes a whiff, a reload | chains into the backhand or the slam |
| `claw_back` | quick | 0.45 s | fan 120 deg, 5.8 m | 8 | block, parry | hug, roll spam, orbit; punishes a roll's end, a whiff | chains into the slam |
| `magnet_slam` | heavy | 1.0 s | ring 2.7 m, dropped 3.2-12 m out, led 0.8 s | 26 | breaks a guard | turtle, hug, roll spam; punishes a broken guard | 1.1 s recovery with the magnet in the ground: the punish |
| `magnet_slam_twin` | heavy | 0.9 s | ring 2.7 m | 22 | breaks a guard | roll spam | phase 2 only, follows the slam: catches a roll's end |
| `crane_sweep` | heavy | 0.95 s | fan 200 deg, 9.5 m, led 0.5 s | 20 | parry (a held guard breaks) | hug, orbit, rush | leads a circle, clears his feet; behind him is safe |
| `stomp` | heavy | 0.9 s | ring 4.8 m round him, 0.4 s quake | 14 | block | hug, roll spam | lasts longer than a roll: leave the ring or block |
| `scrap_hurl` | heavy | 1.0 s | fan 40 deg, 34 m, 0.6 s hail | 18 | block | kite, hide | spends the halo; over cover; lasts longer than a roll |
| `magnet_pull` | heavy | 0.9 s | fan 50 deg, 30 m, on for 0.5 s | 4 + the drag | none | kite, turtle | the farther out, the wider; lasts longer than a roll; a blow follows |

Tell tiers (owner): a quick blow is told in 0.45-0.6 s, costs at most 15 % of Rivet's health and
can be blocked or parried; a heavy blow is told for at least 0.9 s; nothing takes over 30 %.
`tests/unit/test_kronk_rows.gd` walks the rows and asserts it.

**Lasting attacks** (`kronk.json lasting`: the pull, the hurl, the stomp). In the shared
framework a roll that meets the first tick of an attack eats the whole attack, however long its
window is. These three wait: while Rivet cannot be hit they have not struck, so they land the
moment his i-frames end if he is still in the zone. A roll does not answer them; leaving the
zone, cover or the guard does. The slams, the sweep and the claw can be rolled.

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
- **Hugging.** The stomp's quake covers 4.8 m round him and outlasts a roll; the sweep and the
  backhand cover his feet; the slam can drop 3.2 m from his centre, on a hugger. A blade hugger
  is answered by the chain jab, backhand, slam.
- **Rolling through everything.** The backhand and the twin slam punish a roll's end; the pull,
  the hurl and the stomp last longer than a roll.

## Phases

1. **The yard** (100-50 %): everything but the twin slam; two cultists every 30 s (four in all).
2. **The storm** (50-0 %): the slam comes in two beats; two more cultists every 30 s (four in all).

The cultist's hook swipe (5 hp, told 0.9 s, a 3 m lunge) is dodged, not parried: see "Known
limits".

400 hp. Stance (`--stance=on`): 44, a blade drains it 1.6 times its damage, a gun 0.6, a parried blow 14.
A break lays him down for 3 s (hits count 1.6 times) and opens the finisher (20 hp).

## Measured (2026-12-06, 10 seeds, 180 s cap, `tools/bosses/numbers.mjs --boss=kronk`)

`--boss-brain=on --duel-kit=on --stance=on`; no script error in any run.

| Style | Wins | Length | Dealt per min | Taken | Taken per min | Beyond 12 m | Longest idle (mean / max) | He answered with |
|---|---|---|---|---|---|---|---|---|
| duel | 9 / 10 | 111.5 s (90-149) | 54 % | 43.9 | 24 | 1 % | 1.9 / 3.3 s | 192 chains, 35 openings punished, 171 blocks, 7.7 parries, 3.6 breaks and 3.4 finishers a fight |
| kite | 0 / 10 (82 % dealt, 4 deaths) | 178 s | 28 % | 128 | 43 | 42 % | 2.2 / 4.0 s | 200 `kite` picks, 158 of 203 pulls landed, 35 of 88 hurls |
| orbit | 6 / 10 | 175 s | 33 % | 30 | 10 | 3 % | 1.8 / 2.1 s | 135 `orbit` picks, 75 of 95 pulls landed, 161 sweeps (143 rolled) |
| turtle | 0 / 10 (16 % dealt, 64 deaths) | 173 s | 6 % | 729 | 252 | 36 % | 4.0 / 4.0 s | 152 `turtle` picks, 409 guard breaks |
| hug | 9 / 10 | 164 s | 37 % | 83 | 30 | 1 % | 1.9 / 3.4 s | 330 `hug` picks, 56 of 60 stomps landed |

`--stance=off` (brain and kit on), duel: 9 / 10, 128 s, 44 % a minute, 48 taken.

Read: the duel is the fastest and safest way to fight him. Kiting never finishes him inside 180 s
and takes the most damage a minute of any style that fights back; turtling dies. Orbiting takes
less damage than the duel (the bot rolls 143 of 161 sweeps on the tick) but deals 39 % less a
minute and needs the whole cap. The idle maxima over 2.5 s are the meter, not him: see below.

## Known limits

- **Only bots have fought him.** The boss bot's reads are perfect and its rolls are frame-exact;
  a person will be hit by more of the sweeps and fewer of the stomps than the table says.
- **The cultist's swipe is `parryable: false`.** The duel bot stands still for a parryable or
  blockable blow of an ADD (`BossBotStyle.stands`) but only raises the guard for the boss's own
  (`BossBot._read`), so it ate every swipe (34 of 52 in a 3-seed run). Flip it back to
  `parryable: true` when the bot guards adds.
- **The hug bot backs out of the stomp facing Kronk** (a slow backpedal), so 56 of 60 stomps land
  on it. A player who turns and runs has 0.9 s for about 2 m.
- **The idle meter joins the idle time before and after a stance break** (`BossMeter` returns in
  DOWN without ending the streak): fights with breaks read 3-4 s, fights without stay near 2 s.
- **`hug` is measured from the boss's centre** (`boss_brain.json when.hug_max_m` 3.4): Kronk's
  radius is 2.0 m so that a Rivet at his skin still counts. A bigger body would never see `hug`.
- **The arena is the dev boulevard**, with the King's planters along the kerbs. A yard of his
  own needs an area in `arena.json`.
- **No crest and no translated name**: the bar shows `KRONK` (the bar asks `tr("KRONK")`).

## Placeholder body

`KronkBodyView`: the war machine's planted walk sheet, drawn 2.4 times its size and tinted to
rust, under a drawn crane boom whose magnet follows every tell (`KronkPoses`): over the slam's
ring and down on it, low across the sweep's fan, held out for the hurl and the pull. The halo's
chunks (doors, wheels, girders, plates: `KronkScrap`), the heaps and the cultists are first-pass
drawn shapes (`KronkDraw`). No new sprites.
