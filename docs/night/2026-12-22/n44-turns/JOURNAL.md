# n44 turns: journal

## Design note (10:15)

**What I saw** (normal launch, night 43 on, `wait_m` 1.0; `beat_gauge` and its trace):
- Gunner: five shells in half a second, about 14 salvos a minute in a crowd with two gunners, whenever his
  gun is loaded. The phrase does not know of them, so they arrive on top of a claw or a leap.
- Hook thrower alone against the kite bot, seeds 51 to 54: **he does not miss, he catches and it does
  nothing.** 32 of 33 throws caught him, no punch landed, nobody was hurt for 34 to 50 s. The reel pulls at
  7.5 m/s and Rivet sprints at 9.3, so a hooked man who keeps running walks away on the cable until it
  lets go after 2 s. The lead note ("throws and misses") is only half of it.

**The worst things a player notices:** (1) the hook, the winch's one weapon, is a rubber band: run and it is
nothing; (2) nobody can tell when the gunner's burst comes in relation to the rest; (3) a winch 1.8 m/s slow
walks after a man who is five times as fast.

**Prediction.** A: no blow left that a cannon salvo makes unanswerable, and the gunner keeps three quarters of
his salvos. B: whoever runs from a lone winch is hit within about 15 s; whoever reads the throw (steps or
rolls across it in the lock) is caught no more often than today. One can tell by the rules below.

**Rules for "better", written before any run of the new code**
- A, waves and gunner crowd, fresh seeds 61 to 70: cannon in 0 unanswerable pairs; cannon salvos a minute at
  least 75 % of before; blows a minute (cannon included) not more than 10 % under before.
- B, lone winch against the kite bot, seeds 61 to 70: the median of the longest stretch without anybody hurt
  at most half of before, and it falls on at least 8 of 10 seeds; no stretch over 25 s. Fair: the scripted
  dodger and roller (`foe_lab --answer=dodge|roll`), five seeds each: share of throws that catch him at most
  10 points above before.

**Rivals.**
- A: `cast` (the gunner takes a part in the phrase like a claw) against `beat` (he takes no part, only a beat
  of his own that nobody else lands on).
- B: `taut` (lead the throw; the cable only gets shorter, so a runner drags the winch after him) against
  `grapple` (the winch throws at a wall ahead of the runner and hauls himself there, throw as today).

## 10:45 Goal A: the two rivals on the same nine fights

Gunner crowd (two gunners, pouncer, claw machine, riot cop, patrol cop; expert bot, two waves; seeds 51 to 59,
brawl, duel and rush in turn; `beat_gauge --run-n43=off`, because the road cards of `--run-n43` replace the crowd).

| | main | `cast` | `beat` |
|---|---|---|---|
| unanswerable pairs | 4 of 79 | 0 of 96 | 1 of 86 |
| cannon salvos a minute | 12.2 | 11.8 | 13.0 |
| blows a minute, cannon included | 15.1 | 16.4 | 16.2 |
| HP lost a minute | 94 | 77 | 108 |

`cast` stays. `beat` fires a little more, but it lands in the rest the phrase promises, so a player who has
answered a phrase is shelled while he takes his turn, and it still made one unanswerable pair.

The first version of `cast` lost 40 % of the salvos. Three causes, each found by counting why he could not start:
he waited half a second for another gun to pin (he is a gun: he may start with it), a hit during the wind-up cost
him his place in the phrase (before he just started again: now he keeps it), and a whole beat was kept free after
his fifth shell (one guard answers all five; the next blow needs only the 20 ticks a guard takes to be up again).

## 10:45 Goal B: what is wrong with the winch, and the two rivals

Trace of kite seed 52: hooked at 9.3 m, pulled to 4.9 m while the bot turns, then the distance **grows** by 1.8 m/s
until the two seconds are over. The reel pulls 7.5 m/s, Rivet sprints 9.3. The hook does nothing to a runner.

| kite bot, lone winch, seeds 51 to 54 | main | `taut` | `grapple` | both |
|---|---|---|---|---|
| longest stretch with nobody hurt, s | 34 to 50 | 4.6 to 4.8 | 20 to 38 | 2.3 to 4.6 |
| HP the winch takes | 0 | all of it in 21 s | 0 | all of it in 16 to 21 s |

`grapple` (he throws at a wall ahead of the runner and pulls himself there) closes the distance and then hooks a man
who runs off on the cable as before. It cures the wrong thing, and added to `taut` it buys nothing one could see.
Dropped. `taut`: the cable never gets longer; what Rivet runs off with drags the winch after him on its heels.

**The lead made the throw unfair at first**: of the runners who turned round 0.25 s after the lock, half were still
caught, because his own legs need the time (30 m/s2). A led throw now locks 0.15 s sooner, and the glint with it.
Eighteen passes at 3.5, 5 and 6.5 m, walking and sprinting (unit test): runs on 0 -> 18 caught; stops, turns back or
rolls 0 -> 0.

## 11:50 One fight in ten where the winch stood and punched the air

First fresh-seed run (seeds 61 to 70, kite bot, lone winch, committed code 9c471f975): nine of ten bots fell in 19 to
21 s, but in seed 69 the longest stretch with nobody hurt was 57 s, longer than on main (29 s). The rule allows none
over 25 s, so the rule failed. Trace: Rivet stood still 2.34 m away and the winch punched 30 times in a row without
touching him. The kind rears back from `punch_m` (2.6 m), but the fist reaches `reach_m` + his radius (2.3 m).
So on main anybody who stands still between those two distances is safe from this kind for ever, runner or not.

Fix, flag on: he walks up to where the fist lands before he rears back, and between the hook's nearest throw and the
fist he comes closer instead of going back to his ring. No table changed. Unit test: a man standing at 2.4 m is never
touched in 5 s before, struck now.

**The measure of fairness was changed.** The rule named `foe_lab --answer=dodge`; its pilot is unarmed and walks into
the fist (1 throw, 29 punches, the same with the flag on and off), so it says nothing about the hook. Used instead:
the eighteen passes of the unit test, with a 0.25 s reaction. An answer that did **not** hold: turning 90 degrees
aside after the lock was still caught in 5 of 18 passes (0 of 18 on main), the ones where "aside" runs towards the
winch or along its line. Stopping, turning back and rolling hold in all 18. The test asserts those three only.

The machine is full: from 11:12 to 11:49 a test run waited 5 to 12 minutes for its slot. The measurements are now
queued in one chain, and the order of what is cut if time runs out is: natural waves for B first, takes last but one,
never the flag-on scenarios.

## 12:02 Fresh seeds: B holds, A fails one of its three clauses

**B**, kite bot, lone winch, seeds 61 to 70 again after the fix (so no longer unseen; 71 to 80 are queued as the unseen
set): longest unhurt 29 to 58 s -> 4.6 to 4.8 s, the bot falls in 10 of 10 (0 of 10 before), 19 to 21 s a fight.

**A**, gunner crowd, expert bot, seeds 61 to 70, one run, nothing tuned on them:

| | main | turns | rule | |
|---|---|---|---|---|
| unanswerable pairs | 1 of 100 | 0 of 86 | 0 with the cannon in it | holds |
| cannon salvos a minute | 11.8 | 10.9 (92 %) | at least 75 % | holds |
| blows a minute, cannon included | 18.1 | 14.4 (-20 %) | not over 10 % under | **fails** |

On the tuning seeds 51 to 59 the last row was 15.1 -> 16.4. Looking for a reason afterwards: split by how many foes are
still alive, the two arms are level (4 alive 20.4 -> 17.9, 5 alive 29.9 -> 30.8, 2 alive 1.7 -> 8.8 a minute); weighted to
the same mix the lane is 8 % above main. That would make it the mix of the fights and not the conductor, but it is a
reading found after the result, so it does not count as a pass.

**Second set, fixed before running it:** crowd seeds 81 to 100 (20 fights an arm), same bot, same three clauses, reported
whatever it says, next to the failed set and never in place of it. If blows a minute is again more than 10 % under, A
goes to the owner as "calmer, by this much" and not as level.

## 12:46 Ordinary waves, and what the takes show

Ordinary waves (nine waves, average bot, `--rivet-floor=1`), seeds 61 to 69, main -> turns: 25.5 -> 26.7 minutes; blows
a minute 10.8 -> 11.2; cannon salvos 2.3 -> 2.2 a minute (96 %); unanswerable pairs 3 of 276 -> 2 of 299, with a cannon
in them 3 -> **1** (seed 63: a baton at 13934, the salvo at 13951, 17 ticks apart); HP lost 2471 -> 2415; longest
stretch with nobody hurt 37.7 -> 10.8 s. The rule asked for no cannon pair at all, so on waves that clause fails by one.
The other pair left is the winch's haul punch 12 ticks before a claw (seed 67): his punch comes when the cable is
short, and that moment is not booked in the calendar before the hook has caught. The batch hit its 20 minutes on the
twentieth fight (seed 70, turns), so seed 70 is out of both arms.

Takes looked at frame by frame. Winch, seed 62: the hook flies, the cable goes straight, he is dragged leaning back on
his heels, the ring for the punch, the blow; on main the same catch and then the cable getting longer for two seconds.
Gunner, seed 59: on main the salvo crosses the leap twice (529 and 531, 830 and 839), now they are 65 ticks apart.
**What I do not like:** the gunner's wind-up barely shows. He stops walking and holds the gun level as he does when he
walks; nothing rises or leans in those 54 ticks. This lane did not change it, and it was so on main, but now that his
salvo is a turn in the phrase it is the one turn the body hardly announces.

Not measured for lack of machine time: natural waves with the kite bot (`hunt_batch`), the unseen winch seeds 71 to 80,
and deaths over 20 seeds with a bot that can die.

## 12:58 The second crowd set says the same: the gunner's turn makes the crowd calmer

Seeds 81 to 100, 20 fights an arm, rule fixed beforehand:

| | main | turns | rule | |
|---|---|---|---|---|
| unanswerable pairs | 5 of 212 (all with a cannon) | 0 of 167 | 0 with the cannon in it | holds |
| cannon salvos a minute | 12.4 | 12.7 (102 %) | at least 75 % | holds |
| blows a minute, cannon included | 17.9 | 13.9 (-22 %) | not over 10 % under | **fails again** |
| HP lost a minute (expert bot) | 109 | 88 | no rule | |

And the explanation I had for the first set is wrong: here every group by foes alive is lower with the lane (8.2 -> 6.7,
6.4 -> 4.6, 11.8 -> 9.4, 19.3 -> 18.2, 31.5 -> 30.2, 44.0 -> 23.6). The gunner fires as often as before; the others strike
less, because his salvo with its tail now takes a place that a claw or a leap used to have on top of it. The rise on
the tuning seeds 51 to 59 (15.1 -> 16.4) was luck. In ordinary waves, where there is seldom more than one gunner, it
does not show (10.8 -> 11.2).

Not tuned further: it is 12:58, and a change now would need a third set of seeds. The next thing to try is that a
salvo counts as a part only while a third part is still free, so that it is added to the phrase and not swapped in.

## 14:01 Closing checks

- Winch, seeds 71 to 80, never seen before, final code: longest unhurt 22 to 50 s -> 4.6 to 4.8 s, the bot falls in
  10 of 10 (0 of 10 on main).
- Deaths, ordinary waves 1 to 6, average bot without a floor, seeds 71 to 91: 9 of 21 -> 9 of 21, HP lost +6 %.
- Unit `--changed=int-n44` 3300 passed. Sixteen scenarios passed with the flag off and again with the row at
  `default` on and `kind` arm (set back); only the evidence of `arena_squad` moved. The other 29 of `--changed` not run.

## 14:55 Second round: the salvo added, a step across the hook's line, the halves apart

**1. The salvo is added.** The director's four conditions, on the gunner crowd (expert bot), main against each try:

| | seeds 61-70: blows/min | seeds 81-100: blows/min | salvos kept | unanswerable | rests with a shell in them |
|---|---|---|---|---|---|
| main | 18.1 | 17.9 | | 6 of 312 | 11 of 251 |
| this morning: a part like a claw's | 14.4 (-20 %) | 13.9 (-22 %) | 92, 102 % | 0 | not logged |
| outside the cast, own place in the calendar | 15.6 (-14 %) | 15.6 (-13 %) | 88, 79 % | 0 | 0 of 204 |
| z: and only 28 ticks after a claw | 15.3 (-15 %) | 16.6 (-11 %, 15 of 20 fights) | 88, 76 % | **1** | 0 of 179 |
| **x: and one attack more in a phrase with a salvo** | 17.2 (-5 %) | 16.3 (-9 %) | 94, 77 % | 0 | 0 of 211 |
| x and z | 18.2 (+1 %) | 15.6 (-13 %) | 100, 88 % | 0 | 0 of 222 |

`x` is the only one that meets all four on both sets. It was picked out of four on these very seeds, so it has to be
measured again on seeds nobody has seen (101 to 120). Two faults found on the way: the rest was counted from the
moment the guard is up again and not from the last shell, so five shells of a minute fell into rests; and a salvo booked
far ahead stretched the phrase it followed. Now a salvo that comes a whole rest later opens the next phrase.

**2. A step across.** The lead does not follow anybody after the lock (asserted in the test now). The five of 18 were
men who turned away from him, along his line. What did not work was another case: sprinting straight at him, the lock
came too late to get off the line. Ten steps across (five directions, walk and sprint, 0.25 s to react): main catches 2,
9 ticks sooner 1, 10 and 11: 1, **12: 0**, 13 to 16: 1 (a sprint slanting in, who turns back and does not run on over the
line), 18: 0. So 12, and it is a narrow place: the slanting sprinter has to do the right one of two things from 13 on.

**3. The halves.** `--turns-n44=gunner`, `=winch`, `=on` for both.

## 15:24 The step across does not hold on headings I had not tuned on
The 12 ticks were picked on ten cases and only one value in a row of seven was clean, which smelled. So 32 other cases (15,
30, 60, 75, 105, 120, 150, 165 degrees; 5 and 7 m; walk and sprint): main 0 caught, lock 9: 8, **12: 7**, 13: 4, 15: 3. All seven
at 15 and 30 degrees. The claim above ("12: 0") is true of those ten and of nothing more. No time left to change the lead
and run everything again; next to try: no lead on a man who is coming at him. The sentence above that the five of 18 were
men who turned along his line was my guess and was not measured.

Kite on 71-80 and 101-110 with the final code: longest unhurt 4.6 to 4.8 s, 20 of 20 falls (main 22 to 58 s, 0). Unit 8620
passed. 16 scenarios flag off passed. The 20 unseen crowd seeds were dropped for the scenarios.

## 16:00 The last try: nobody who closes in is led
Four values of the closing speed at which the lead is gone (3, 5, 7 m/s, never) on the 32 cases of 15:22: 0, 1, 2, 2 caught, main 0.
Took 3, then read the 32 held back: 0, main 2, the version before 5. Kite unchanged, 20 of 20. The price: runs past him 18 of 18
-> 0, all runners who never look 19 -> 10 of 48 (main 3), turned back in time 0 -> 2 of 18. At the lock the man who runs past at
3.5 m and the man who slants in at 20 degrees are the same man, so no lead can catch the one and spare the other.
Gunner on 101-120: +1 % blows, 3 -> 0 pairs, 85 % of the salvos.
