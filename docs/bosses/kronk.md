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
  Under `--cult-walk-n45` (view only) they are bodies of their own (`KronkCult`, painted parts in
  `art/cultist_parts.png`): boots that stand while he passes over them, the hook high and back for the
  last 22 ticks before the blow, low after it, a heap where he was beaten. All sides at once:
  `node tools/dev/run.mjs project/dev/cult_walk/cult_walk.tscn --windowed`.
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
| `magnet_slam` | heavy | 1.15 s | ring 2.7 m, dropped 3.2-12 m out, led 0.8 s | 22 | breaks a guard | turtle, hug, roll spam; punishes a broken guard | 0.9 s recovery with the magnet in the ground: the punish, and the magnet itself can be hit (n37) |
| `magnet_slam_slow` | heavy | 1.7 s | the slam's ring, led 0.35 s | 22 | breaks a guard | roll spam, hug | n37: the delayed beat; the ring fills more slowly |
| `magnet_slam_twin` | heavy | 1.0 s | ring 2.7 m | 18 | breaks a guard | roll spam | phase 2 only, follows the slam: catches a roll's end |
| `crane_sweep` | heavy | 1.05 s | fan 200 deg, 9.5 m, led 0.5 s | 17 | parry (a held guard breaks) | hug, orbit, rush | leads a circle, clears his feet; behind him is safe |
| `stomp` | heavy | 0.9 s | ring 4.8 m round him, 0.4 s quake | 14 | block | hug, roll spam | lasts longer than a roll: leave the ring or block |
| `scrap_hurl` | heavy | 1.0 s | fan 40 deg, 34 m, 0.6 s hail | 16 | block | kite, hide | spends the halo; over cover; lasts longer than a roll |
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

## n37 (2026-12-10 night): weight, the magnet, the look (all under `--boss-brain`)

**How he moves** (`KronkStride`, `kronk.json weight`). His walk gets up to 3.8 m/s at 9 m/s2 and brakes at 14,
and heads for where Rivet will be in 0.35 s (he cuts a circler off). The lurch is three beats: a 0.2 s crouch
in which no blow starts (it is the lurch's tell), a 5 m push at 11 m/s along a line fixed when it starts, and a
0.15 s landing after which the next blow comes with no gap. He lurches only with 3 m to cover beyond his keep
distance. A stun shorter than 0.4 s does not daze him (`shrugs`): a pistol round's 6-tick shove hold used to
stop him and cancel his tell; Ohm's bolt still dazes.

**The magnet is a thing Rivet works on** (`KronkMagnet`, `kronk.json magnet`). Through a slam's active window and
the first 0.8 s of its recovery the magnet is in the ground at the ring as a body every weapon hits (radius
1.3 m). What it takes goes on to Kronk's own hp at `hp_k` 1 through the arena's chokepoint, so the punish
window's 1.5 and his stance count it like a hit on him: a slam dodged 10 m from him is still an opening. After
20 hp on it the magnet is **jammed** for 7 s: it hangs dark and sparking on its cable, the slams, the pull and
the hurl are off, and he lurches in from any distance worth a lurch to fight with the claw, the sweep and his
feet. The duel bot strikes a stuck magnet in reach first (`BossMoves.strike_first`).

**Feet and weight on screen** (`KronkGait`, `KronkTrunk`, `KronkSteps`, `KronkWeight`, `KronkSway`, `KronkBoom`).
One walk frame per stride measured on the sheet (0.775 / 0.88 / 0.965 m by column; it was 0.55 m), the legs
sheared inside a frame so the stance foot stays where it was put down, steps while he turns in place, a stop
that settles on two feet, a shadow, a dent, dust and a camera kick per footfall, a heavy one when the lurch
lands, a trunk that hangs back on a start and carries on at a stop. The crane is drawn as machinery: a
two-part lattice jib over a raised elbow, a cable, the magnet as a striped disc seen from above that trails
his turns on its cable and settles, a claw arm with three fingers that spread in a tell.

**He learns the player** (`KronkAdapt`, `kronk.json adapt`). When a blow's recovery ends its row's weight is
scaled: +0.2 if it cost Rivet hp, -0.15 if he got out of it or parried it, between 0.6 and 1.5 times the table
weight. What works on this player comes back, what he reads is dropped; no row ever leaves the fight.

**The delayed slam** (`magnet_slam_slow`, both phases). The slam's ring, told 1.55 s instead of 1.0 s: the ring
is on the floor from the first tick and fills more slowly, so a roll thrown on the slam's rhythm ends inside
it. Weight 1 (3 more per level of `roll_spam`), cooldown 7 s.

**The storm is a different fight** (`kronk.json storm`, phase 2). His lurch lands as a quake: 4.6 m round his
feet for 8 hp, told by a vermilion ring on the landing spot from the crouch's first tick (0.65 s for a full
lurch), answered by a roll or a step out, not by the guard. The landing spot is fixed when he crouches (it is
in phase 1 too: the lurch commits). The lurch's cooldown is 0.6 times as long and the halo turns twice as
fast. So the yard is the giant who reaches for you, and the storm is the giant who comes at you.

**Where the duel's numbers live.** `kronk.json duel` (`KronkDuel`), applied to the fight's own copy of the
rows on its first tick under `--boss-brain`: bosses.json's kronk rows and phase lists are the base's, so
with the flag off he fights exactly as before n37. The move table above shows the duel's values.

**Pacing** (n37). Heavy recoveries are 0.9 s (they were 1.1-1.4 s) and the pick after one waits 0.05 s, not the
0.35 s gap: the recovery is the player's turn, and nothing is added to it. He throws about 11 % more blows a
minute, so the heavy blows cost less (the table above) and are told 0.1-0.15 s longer: a reader who is late by
0.3-0.5 s can still leave a 2.7 m ring. A plate flies off his trunk for every twelfth of his health
(`KronkPlates`).

**His blows throw Rivet** (`kronk.json shove`, `KronkHook._throw`). A blow that cost Rivet hp throws him 3 m
(a heavy row, the lurch's quake) or 1.2 m (the claw) at 14 m/s, out of the slam's ring or away from Kronk, and
the screen takes the shared hit feel's `slam` class (the long stop, the big shake) for a heavy one. A parried
or rolled blow throws nobody. The stuck magnet shows a cream ring that runs out with the time it can be hit
and five pips that fill toward the jam.

**Reactions** (`bosses.json kronk.brain.reactions`): a swing winding up inside 6.2 m -> the jab; a sprint in
-> the slam (waits up to 1 s to be free); a shot -> the pull (1.2 s); Rivet under 35 % hp -> the pull; a
reload inside 9 m -> the sweep.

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

## Body (n37)

`KronkBodyView`: the war machine's planted walk sheet at 2.0 times its size (2.4 before n37: 9.8 m of sprite on
a body of 2 m radius), tinted rust, drawn as two quads by `KronkTrunk`: the legs (sheared so the stance foot
stays put) and the trunk (leaning, sinking). If `features/bosses/kronk/art/kronk_trunk.png` exists (five
views, 320 px cells, hip point at (160, 250)) it replaces the sheet's trunk; the painted parts of `KronkArt`
(`magnet`, `magnet_dead`, `claw_open`, `claw_closed`, `scrap_0..3`, `cultist`) replace the drawn ones the same
way. Without those files everything above the legs is the sheet's trunk plus drawn machinery (`KronkBoom`).
He keeps 8 m of headroom at the street's far edge so the body stays under the boss bar.

## n37 morning (session 2): mass against Rivet's fists, the bound, the blow after it

- **A hit's shove moves him 0.12 of what it moves another boss** (`kronk.json weight.shoved_k`, set by
  `KronkHook` into the per-fighter `FightShove.mass_k` under `--boss-brain`; the gun-round shove, HitLink's
  knock and Rivet's melee shove each scale by `FightShove.share`). Before, Rivet's melee knockback (built for
  cops) slid him about 1 m per landed blow: 61 jolts at 15 m/s and more than half of his 109.5 m of travel in
  one fight were pushes (52.6 m of travel after). Every other boss still takes the full shove.
- **The lurch is a bound** in the view: the drawn body rises up to 50 px on a sine through a push of 2 m or
  more, the legs split into the sheet column's widest frame (`KronkGait.WIDE`), the shadow shrinks under him.
  The sim's body stays on the floor.
- **His landing flows into a blow** (`weight.land_rows`: stomp, claw_jab, crane_sweep; `KronkLanding`): when
  one fits Rivet and is off its cooldown, the pick made on the landing is one of them.
- **Plates knocked off him go flat and dusty on the yard** and are gone after 9 s (6 kept), so the floating
  halo chunks (which stop shots) are the only bright scrap. **A hit flashes him cream**, not orange.

## n38 (2026-12-11 night): he keeps at you through his blows, his body tells (all under `--boss-brain`)

**The crane hunts** (`KronkPress`, `kronk.json press`). A slam's ring follows Rivet over the floor through the
wind-up, at 9 m/s and led by his motion for the time left to the drop, until `lock_s` before the drop: slam
0.7 s, delayed slam 0.85 s, twin 0.55 s. From then on it is fixed (d8 at the lock). The magnet hangs low over
the hunting ring with its shadow exactly under it. On the lock tick it hitches 3.2 m up its cable and shudders
until it drops: that is the "move now". The jab aims at Rivet until 0.3 s before its blow; bosses.json's `aim_lock_at_windup` froze them on the first tick. (The sweep tracked too for one cycle:
it then landed 28 of 31 times on the kite bot and the orbit bot stopped winning, so it keeps its n37 led aim.) A tell whose target got 1.5 m past its
reach before the lock is dropped, and he goes on to his walk, lurch or pull. Through a tell (before its lock) he
walks on at half his pace while Rivet is beyond keep_m. In a recovery he turns to Rivet at half his rate, and
walks on once the magnet is out of the ground. Against the human bot he stood still 0.67 of his live time
before (`press.on: false`, the meter only) and 0.33 after.

**He answers what you do once he is free** (`press.fresh`: `windup`, `reload`, `sprint`). A jab or sweep trigger seen
while he is mid-blow is let go, with no miss and no cooldown. A swing still running when his recovery ends is
answered on that tick by the jab (mean latency 18 -> 1 tick, misses 58 -> 43 against the human bot). The
recovery is your window; overstaying it is told and costs you, unless you parry the jab.

**Body tells with the zones off.** The jab draws the claw straight back. The backhand winds it across his body
to the far side and swings back across the fan. The storm lurch's landing ring and the pull's 30 m fan of rings
are floor zones: with the zones off neither is drawn. The pull's rings run in round the magnet disc where it
hangs.

**His own legs** (`art/kronk_legs.png`, generated, `steam/ai-provenance/2026-12.jsonl`): heavy riveted pillars
with striped stamp feet, in the war machine sheet's layout. The planted foot is within 0.5 px of the old
sheet's, so the measured stride (`KronkGait`) still holds. They are drawn in their own colours.

**Defence pays on him** (gap 4). The duel's stance (`kronk.json duel.stance`, laid over his bosses.json row
under the brain only): a free blade hit drains 0.6 of its damage, a hit in the punish window 2.5 times that,
and a parry 22 of his 44. Two parries break him; a stream of hits wears him down slowly. A parried blow
staggers him (`press.reel_s` 0.8): his recovery is set back 0.8 s, all of it the punish window. He stumbles
0.8 m back off Rivet (`press.stumble_m`), rocks back off the blow, and neither turns nor walks while he reels.
A hit in the reel is a counter: it takes 1.6 times its hp (`press.counter_k`), then the punish window's factor.
With this the perfect duel bot beats him fastest (seeds 1-3: 62.1 s against the human bot's 69.0 s; at the
base they were 69.8 and 74.5). Tried and dropped: armour while he is free (everyone 13 s slower) and a 1.2 s
reel (only more calm).

**His reads show.** A tell picked as an instant reaction starts with his trunk snapping 26 px at Rivet over
0.2 s ("I saw that") before it draws back into the blow.

**The storm bound is told by his body.** With the floor zones off there is no landing ring. The storm's crouch
is 0.35 s (`storm.crouch_s`; the yard's is 0.2 s), and his trunk leans 34 px toward the landing spot through it.

**Rivet behind him** (`KronkXray`): the 8 m body no longer turns into a ghost when Rivet is up the floor
behind it (it faded 55 %; now 25 %). Rivet is drawn over him as the arena's occlusion silhouette (ink with a
cream rim).

**Walking on through the far blows** (`press.advance`: the pull, the hurl): he comes on at half pace through
their whole tell; the zone stays where the tell began.

**Measured** (n38-final3, `--boss-brain=on --duel-kit=on --stance=on`, cap 240 s, zones off):

| bot | downed | ttk s | taken | deaths |
|---|---|---|---|---|
| duel (seeds 1-5) | 5/5 | 64.0 | 27.6 | 0 |
| humanduel (1-5) | 5/5 | 69.4 | 169.9 | 6 |
| hug (1-2) | 2/2 | 210.4 | 455 | 8 |
| kite (1-2) | 2/2 | 229.0 | 244 | 3 |
| orbit (1-2) | 2/2 | 212.4 | 228.5 | 2 |

Known limits (n38): no person has played the hunting slam or the reel yet; per-trigger misses
(`instant_missed_by`) are now mostly sprints and low hp; the fight at his feet is cluttered at 32 px/m; at range
the boss camera still cuts him off under the bar (the core lane's drawn height).
