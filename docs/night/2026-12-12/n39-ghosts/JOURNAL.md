# JOURNAL - n39 lane ghosts (branch `n39-ghosts`)

## Design note (22:25, after the base runs and four filmed takes)

What I ran: the gauntlet with the `average` bot, seed 3, six waves, one soul per run
(`--start-loadout=ghost_<id> --pick-filter=ghost`), through a new dev entry `soul_take` that logs
every soul press and release. In the gauntlet a soul is a one-press "drop" (keys 1-4): the soul
stands in for under a second, strikes once and goes on cooldown (8-10 s). The full transformation
needs mastery and is rare. So "the four powers in a real fight" are the four drops.

Base numbers (kills per press, seed 3, waves 1-6, headless):
- Tonnage (7 m dump, 8 s): 4, 3, 9, 10, 3, 0 = 29 kills in 6 presses. It ends waves.
- Ohm (5 m discharge, 8 s; the bot only casts it on machines, so `--soul-eager`): 3, 4, 9, 0, 4, 1, 1 = 22 in 7.
- Dent (8 m ram lane, 8 s): 2, 3, 2, 0, 2, 2, 2, 0 = 13 in 8.
- Kerf (one cut, 10 s; `--soul-eager`): 1 per press, 6 in 6, and the bot died in wave 3.

What a player would notice first, worst first:
1. Kerf is a 10 s cooldown for one cop the claw also kills in one swing. In the take the cut cop
   stands in a knot of four; the other three walk on and keep shooting as if nothing happened.
   The brief describes Kerf as "blinks through up to three targets in a line"; the drop cuts one.
2. Nobody reacts to a soul. A robot three times Rivet's height lands among six cops with the
   ground cracking under them and they keep their stride until the dump kills them; the cops next
   to Kerf's victim do not flinch.
3. Defence and the souls do not talk to each other: a soul comes back on a clock, whatever the
   player does. The parry and the roll earn nothing a soul player wants.

Approaches weighed: (a) raise Kerf's damage or cut his cooldown - that is table tuning and leaves
him a button; (b) let the cut carry on through bodies standing in a line - that is his own idea,
it rewards where the player stands and whom he picks, and a lone target stays one cut; (c) fear as
a new brain state - the `squad` lane owns the brains; (d) fear as a short recoil plus the squad
mind's existing stun, written from my side - small hook, visible, safe.
Chosen: (b) for Kerf, (d) for the reaction, then the defence mechanic on top (a perfect parry or
dodge pays the souls). Tonnage's size is a call for the owner, not a table I touch tonight.

## Ranking before (weakest first, as mechanics)

| # | Soul | Ready / what it hits | Feels powerful | Enemies react | Reason to pick | Skill |
|---|---|---|---|---|---|---|
| 1 | Kerf | bracket + thin line on one body: clear | no: one small split | no | none over the claw, except a far shooter | picking the target |
| 2 | Dent | no preview; the lane is where you aim | a shove, 2 kills | the shoved stagger | a file of cops down a street | lining the lane |
| 3 | Ohm | no preview of the 5 m ring | yes: ring, X-ray kills | machines short out | machines, knots | where to drop it |
| 4 | Tonnage | cracks spread in the charge | yes: the screen shakes | no (they die) | always | none: a button |

## Cycle 1 (22:05-22:50): Kerf's chain, and enemies that answer a soul

Worst thing: Kerf (see the design note). Cause checked in the code, not the brief:
`GhostDeployStrike._kerf` hits exactly one `Fighter` (the lock) and nothing after it; no code
anywhere makes a hostile react to a soul except Dent's stagger on the bodies he shoves.

Built (all behind `--souls-n39`, table `ghost_n39.json`):
- `KerfChain`: after the first cut Kerf blinks on through up to 2 more bodies standing within
  1.2 m of the line from his wind-up spot through the first victim, at most 5 m past it, one
  every 7 ticks. A lone target is still one cut. Bosses are never chained into.
- `KerfChainView`: in the wind-up the sight line carries on through the planned victims with a
  small bracket on each; after the cuts a teal streak joins the bodies and fades.
- `SoulDread`: a living human within 3.5 m of a body a soul just struck breaks into the squad's
  own panic run (48 ticks, no shooting); the humans under a landing Tonnage or Ohm run after
  14 ticks of taking it in. Machines and bosses do not fear.
- The bot (`GhostDeployBotSpot._kerf`) now values a file: with the flag on it spends Kerf on
  ordinary cops when the cut will carry on through two more.

Tried and replaced: the first dread was a stun plus a scripted 1.3 m recoil. On film the held
cops wore the squad's yellow electric stun marks (that view belongs to Ohm's short circuit), so
it read as "electrocuted", not "afraid". Replaced by the squad's PANIC state, which has its own
flee pose. Tried and reduced: the appearance rout on the press tick let the whole rim outrun
Tonnage's dump (seed 3: his 9 and 10 kill dumps became 7 and 3). With a 14 tick reaction the
crowd breaks just before the dump and only the rim gets clear.

Numbers (average bot, seeds 3 4 5, six waves, headless; kills per soul press, waves reached):
| soul | flag off | flag on |
|---|---|---|
| Kerf, bot presses on any body | 16 kills / 16 presses = 1.0; waves 3, 3, 3 (died each time) | 32 / 20 = 1.6; waves 6, 6, 3 |
| Kerf, bot waits for a file | (never pressed on plain cops) | 35 / 14 = 2.5; waves 3, 6, 3 |
| Tonnage | 101 / 21 = 4.8; waves 5, 5, 6 | 95 / 23 = 4.1; waves 5, 5, 6 |
| Ohm, any body | 71 / 19 = 3.7; waves 5, 5, 5 | 74 / 19 = 3.9; waves 5, 5, 5 |
Routs per run with the flag on: Kerf 6-15, Tonnage 33-37, Ohm 28-29.

What I see on film (`n39-kerf.mp4`, seed 3, the press at tick 560, normal speed): the line runs
through three brackets before the cut, so it is clear which three will fall; the cut is three
beats in a quarter of a second with a teal zigzag left between the bodies; the cops beside them
turn and run instead of walking on. It reads as an assassin going through a patrol, where the
base take reads as one cop dropping for no visible reason. Not better: with a single cop in
reach Kerf is exactly as before (one cut, 10 s), and the bot shows that without a file he is
still the weakest drop.

## Cycle 2 (22:50-23:10): defence pays the souls (`SoulAnswer`)

Design question: the owner cares that defence pays; the souls come back on a clock whatever the
player does. Can a perfect parry or dodge be the way a soul comes back sooner, and can the soul
itself be the reward the player sees, without a HUD icon and without a way to farm it?

Rules as built (`ghost_n39.json` answer):
1. A perfect parry is a round deflected or a blow blocked inside the first 12 ticks of a guard
   that was down for at least 24 ticks. A perfect dodge is a round or a landing blow that
   crosses Rivet during the roll's invulnerable ticks, once per roll.
2. At most one perfect defence per 150 ticks (2.5 s) is paid.
3. Pay 1: every cooling soul comes back 150 ticks sooner.
4. Pay 2: the soul that struck last answers the attacker (the dodged shooter when known, else
   the nearest hostile within 9 m in sight) with its own short strike: Kerf one cut, Ohm a
   forked bolt, Dent a shove and stagger, Tonnage a stamp on everything within 2.6 m of Rivet.
5. Never against a boss; a held or mashed guard never opens the window (the window closes when
   the guard drops and needs 24 ticks down to open again).
Readable without an icon: a teal ring closes onto Rivet on the paid tick, and the answer is a
teal stroke from him to the struck body in the soul's own hand (cut, bolt, heavy bar, ring).

