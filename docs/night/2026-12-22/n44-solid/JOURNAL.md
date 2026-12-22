# n44 solid: journal

## Design note (10:15)

**What I saw.** The lead said Rivet walks through street enemies and stands inside one a fifth of the
ticks. I staged it (`dev/solid_bodies/solid_lab.tscn`: enemies who stand still, a scripted stick) and
counted it in fights (`solid_gauge.tscn`). It is half true, and there is something worse:

- The two bodies do collide on main, but as circles of 0.42 and 0.35 m (the city's people, seen from
  straight above). In the lifted view he is drawn 1.3 m wide and a cop 0.9 m, so when the circles touch
  the cop is drawn inside his chest. Everything else in a street fight (walls, rounds, blows) already
  takes him as 0.6 m and a man as 0.45. By those sizes he is inside a body in 11.6 % of the ticks of
  a claw crowd (six fights), up to 21 % for the duel bot.
- A cop 0.3 m off his line is brushed aside by 0.3 m and Rivet runs on through the drawing. A cop dead
  ahead is pushed along the street in front of him, 9.6 m in two seconds.
- Claw robots count as people and are pushed along the same way; hook throwers and turrets count as
  robots and stop him dead: head on, he runs on the spot until the player lets go.
- **He can be trapped today.** Six hook throwers round him against a wall: in 2.5 s of pushing he gets
  0.23 m, and a roll gets him no further.

**Worst things a player notices:** (1) he runs through people; (2) a robot in his way is a wall he
sticks to; (3) a ring of robots is a cell, the roll included.

**Prediction.** At the end no living street enemy's body overlaps his by the fight's own sizes: from
11.6 % of ticks in a claw crowd to under 1 %. A cop in his way is shouldered aside within half a metre,
a robot is walked round without letting go of the stick, a sprint knocks a man down, and a roll leaves
any ring. One can tell in the lab's stills (two silhouettes side by side, not one in the other) and
because the ring of six is left in under a second. Hits a minute stay within 15 % of today. The risk:
fights get harder, since he can no longer slip out through bodies by walking.

**Two rivals.** *A, sizes only:* today's resolver with the fight's own sizes and robots as robots.
*B, one step at a time:* whoever walks into the other pays for it; a man is shouldered aside, a robot
is slid round, a sprint tackles, a roll passes, and leaning on a robot moves it in the end.

## Cycle 1 (10:45): both rivals built, B kept

Lab, 150 ticks a case, enemies standing still (`solid_lab.tscn -- --lab=all`), way he made:

| case | main | A, sizes only | B, one step at a time |
|---|---|---|---|
| walk at a cop | pushes him 9.6 m along | 9.8 m along | shoulders him 1.2 m aside, walks on 16.2 m |
| walk at a claw robot | pushes it 9.6 m along | stops dead | goes round, 14.8 m |
| walk at a hook thrower | stops dead, 2.1 m | stops dead, 1.9 m | goes round, 14.7 m |
| sprint at a cop | pushes him 17.7 m along | 18.1 m along | knocks him down 1.6 m on, runs over him |
| roll at a hook thrower | stops | stops | rolls through, 16.1 m |
| ring of six cops, wall | never out | never out | walked out in 62 ticks, rolled in 65 |
| ring of six robots, wall | never out, 0.23 m | never out, 0.05 m | walked out in 69 ticks, rolled in 47 |

Claw crowd (3 claw robots, riot cop, pouncer, 2 cops; expert bot, 2 waves, brawl 31/34, duel 32/35,
rush 33/36), share of fight ticks inside a body as big as it is drawn at the feet: main 18.8 %, A
0.2 %, B 1.4 %. A wins that number and loses everything else: he sticks to every robot, and both
rings hold him. B's rest were rolls that let him go inside a robot the roll then pushed along in front
of him; now the robot goes off his line and he comes out: 0.37 %, longest 9 ticks (eight fights).

**A roll goes through bodies, not between them.** While he cannot be hit he cannot be held; a roll that
stopped at bodies left the ring of robots shut (rival A's row). It is carried on, at most 0.3 s, so it
never ends inside one.

## Cycle 2 (11:30): whole fights, and what still held him

First run of the wave bot: inside a body 12.3 -> 0.15 % of ticks, but the longest time held went from
102 to 191 ticks. I made the gauge name who stands at him: two turrets bolted down side by side. He
slid into the notch between them, each one sending him back to the other. Now, once stuck, he keeps the
side he took and walks round both (unit test: two bolted turrets). Same six seeds again:

| 6 fights each, off -> on | inside a body | longest stay | time held | longest held | hits/min | hp/min |
|---|---|---|---|---|---|---|
| wave bot, 6 waves, brawl 41/44, duel 42/45, rush 43/46 | 12.3 -> 0.28 % | 211 -> 43 ticks | 3.3 -> 3.5 % | 102 -> 103 | 30.1 -> 27.6 | 121 -> 119 |
| claw crowd, expert bot, 2 waves, brawl 31/34, duel 32/35, rush 33/36 | 16.1 -> 0.15 % | 56 -> 6 ticks | 0.6 -> 2.1 % | 7 -> 18 | 18.4 -> 19.1 | 175 -> 165 |

"Inside" is more than 5 cm inside the size a body has at its feet, rolls while he cannot be hit left
out. The 43 ticks are 6 cm deep in a turret with others at its side. The long holds, on and off, are the
bot walking at a turret or a war machine it means to hit: its stick turns with it.

**The hunt** (`fuzz.mjs hunt --minutes=4 --seed=1`): off 22 runs, 25.9 min of play, 0 faults; on 20
runs, 26.2 min, 0 faults. No rule broken. Takes: ring, robot, cop and sprint, each off and on, same seed
and camera, in `gtai-masters/n44/solid/`.

## Cycle 3 (14:00): the prologue gets harder

The first flag-on pass (31 green) had digests identical to flag off: `default` is read only for a row of
kind `arm`, so it was a flag-off run. Done again as an arm: `prologue_pilot` and `rivet_city_melee` fail.
Prologue bot, seeds 100-179, off -> on: runs that never end 0 -> 4 (103, 108, 131, 174), runs with a death
4 -> 11. My first guess, shield men who press him and cannot be moved, was wrong: in the two runs I
traced (108, 131) no body touches him. 108 dies again and again from a bad checkpoint; in 131 the bot
jams on a corner that a player can walk out of. No fix tried this late.

## Cycle 4 (14:35): the prologue's own switch, and a retry that is not the same walk

**Switch.** `--solid-n44=on` is now street fights only; `PrologueStage` asks `SolidBodies.make_scripted()`,
which builds the contact only for `=all`. With the row really on (kind arm, default on), `prologue_pilot`,
`prologue_checkpoint` and `prologue_handover` pass with today's pins.

**The cause.** 103, 174 and 108 are one loop: after a death he is put back where he stood when the ranged
fight began, and the pistol stays where a cop fell in the first fight. In 103 and 174 (the same run twice)
the two are 58 m apart, in 108 13 m. He walks to it unarmed and the rifles kill him on the way, every time.
131 is something else: the bot, not Rivet, jams on a corner on its way to the pistol.

**Main can get there.** Flag off, same start and same pistol: 103 never ends (11 deaths), 131 jams on the
same corner, 108 dies twice and then wins. Main does not get there by itself in these 80 seeds.

**The fix** (with the contact only, so main and its digests stay): a retry whose start is over 8 m from
the pistol starts 3.6 m from it. My first try moved him for any distance over 3.6 m: that only reshuffled
fights (170 went from 1 death to 6), so near starts stay.

## Cycle 5 (15:05): the chainsaw was losing its man

`rivet_city_melee` fails with the contact on because on its one seed the saw is drawn while nobody is near
(2 ticks within 2 m of a man; 85 on main). Over 36 seeds of that fight the saw kills as many (123 -> 122).
But it took longer: 36 ticks near a man per kill against 26.
Men did not stand off its reach. His own lunge shouldered the man sideways, out of the teeth.

Now a swing pushes a man straight back and never aside, as a robot already stood still for one. Same 24
fresh seeds, main / before / after: ticks near a man per kill 26 / 36 / 30, hits he takes 260 / 313 / 298. Better, not equal: he stands at a man's edge now, where he used to stand in him.

**Sprint as a weapon.** The wave bot floors 0.4 men a minute (15 in 39 minutes), men are down 0.1 % of
their time. A bot that does nothing but sprint at the nearest man (`--solid-ram`) floors 9.8 a minute; men
are down 2.6 % of their time, somebody is down 12 % of the fight. It clears 70 waves against 65 and dies
7 times against 8, over 12 fights.

**After the swing change**, run again: wave bot, seeds 51-74: inside 0.17 %, longest stay 33 ticks, held
2.7 %, 28.4 hits a minute, 14 deaths. Prologue bot with `=all`, 120 seeds: only 131 never ends (the bot's
jam), 17 runs with a death against 8 with the flag off. Scenarios with the row really on: 50 of 52 pass;
`rivet_city_melee` (its seed) and `quest1_input` (its hash; same length, kills and pay) do not.
A count of landed swings per kill stood here first and was wrong: the counter restarts with each weapon.
