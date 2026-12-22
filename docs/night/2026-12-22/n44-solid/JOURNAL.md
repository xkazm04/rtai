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
