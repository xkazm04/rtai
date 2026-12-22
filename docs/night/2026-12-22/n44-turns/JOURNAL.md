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
