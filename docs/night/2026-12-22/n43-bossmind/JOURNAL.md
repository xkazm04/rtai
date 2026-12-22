# n43 bossmind: journal

## Design note (00:45)

**What is there today** (read in the code, one fight measured):
- Five separate learners. `KingMemory` moves a row's weight by how a blow was met; `KronkAdapt` the
  same with other numbers; `TorqueRead` counts parry / block / roll over eight blows and opens a phrase
  on it; `KrumpBeat` raises or lowers the chance of a held cut; Servo has nothing.
- None knows WHEN Rivet pressed (on the count of the tell, or on the release) nor WHICH WAY he
  rolled. Each only makes a row likelier or rarer, which nobody can see in a fight of 20-40 blows.
- `BossHabits` levels halve in 2-3 s: a habit is forgotten between two phrases. A death forgets
  nothing in the same fight, a new fight forgets everything.

**The worst things a player notices**
1. One parry count works on a boss from the first blow to the last (only the general ever holds a cut).
2. Rolling to the same side every time is never answered: every blow is aimed at Rivet himself.
3. Nothing the boss does shows that he has a read, so changing the habit is never rewarded.

**Plan.** `BossMind`: one record of finished exchanges (answer, side, on the count or on the
release, which of his rows work), kept per boss for the launch. From it he places BETS, each told by
the body: the held beat (Krump's own move, now everybody's) against a parry on the count, and the
cut (he steps across and aims to the habitual side before the lock) against a one-sided roll. A bet
lost leaves him over-committed: an opening.

**Prediction.** By morning: a player with one habit is countered clearly more often after about six
exchanges than in the first six (at least +25 points of blows that get through), the rate falls back within
about three exchanges of a change, and a mixed player is bet against in under one blow in ten. Tell: the
`mind` telemetry of the habit bots, and in a clip the boss's step across before the blow.

**Two rivals** to build and compare on the same seeds: (A) *bets*: a read turns into a timing or an
aim; (B) *weights*: the same record only re-weighs which existing row comes next (what the five
learners do today, unified).

## Cycle 1 (01:30): the mind stands, both rivals measured

Built: `BossMind` (exchanges, faded counts, held beat, cut, lost bet), the learners of King, Kronk,
Torque and Krump read it when it is there, memory across deaths and retries (`RunMemory`, carried in the
tape's header), habit bots with a mid-fight switch (`dev/boss_mind`, `tools/bosses/mind.mjs`).

King phase 3, seeds 1-3, 120 s, bot that never swings. Share of blows that got through, exchanges
1-6 > 7-12 > later:

| player | off | A bets | B weights only |
|---|---|---|---|
| parries on the count | .17 > 0 > .02 | .17 > 0 > .17 | .17 > 0 > .01 |
| rolls left | .50 > .39 > .44 | .44 > .89 > .67 | .44 > .44 > .42 |

B is gone: re-weighing rows moves nothing a player could notice. A stays.

After that table: answers to blows no parry takes are counted apart, and a lost held beat halves the beat
read, not the answer. Same seeds, with a switch at 60 s: count .17 > .17 > .33, then waits for the
release: 0 of 70 get through and all 17 held beats lose. Left .44 > .61 > .75, then right .39 > .44 > .59.

All five bosses from phase 1, same seeds (before the last change below): bets get through more than plain
blows on most of them, but the size differs a lot. Weak or wrong there:
- Krump and Kronk hit a roller 70-80 % of the time anyway: the read adds little.
- Mixed player: bets on 2 % (Torque), 5 % (Kronk), 8 % (Servo), 15 % (Krump), 19 % (King) of blows. The
  prediction said under 10 %. Part of it is a real habit of the bot (it always rolls what cannot be parried).
- King phase 1, waiting player: .74 got through late. Cause: the bot rolled unparryable blows on the
  count even in its waiting habit. Bot fixed.

Last change, not measured yet: the blow after any bet is an honest one, `bet_max` .65 to .8.

Checks: learner tests, replay test and the new tests pass, including an exact replay of a fight that
began with a memory. `test_boss_bet` is not in this commit (two wrong signs in the test, being re-run). The
`--changed` unit and scenario runs have not been done yet.

## Cycle 2 (02:20): no bet on a guess, and the cut commits

Full `--changed=int-n43` run on commit 3853bb03a: 4470 unit tests and 66 scenarios pass, so nothing moves
with the flag off.

1. *A mixed player was bet against on 18 % of King's blows.* Cause: with nothing known about his timing the
   share is a half, and a half was bet on. Now a half is no read; the boss tries a held beat now and then
   and leans on it only once he has seen the press come early. The mixed bot now mixes its timing as well
   (before, it always rolled on the count, which is a habit), so the two rates are not on the same player.
   Mixed, phase 1, seeds 1-3: King 6 %, Torque 1 %, Servo 5 % of blows.
2. *Held beats are right or wrong for the right reason* (Torque, phase 1): every held jab and punch caught the
   player who parries on the count (5 of 5); every one was parried by the player who waits (5 of 5).
3. *The cut aimed at his side but missed him.* It was limited so that a Rivet who stands is still hit. Now he
   commits to where the roll ends, and a Rivet who stays or goes the other way is simply not there.
   Phase 3, seeds 1-4, bets against the left roller that got through: Torque .26 to .50, King 1.0 to .81 with
   the cut at 2.4 m. Set to 2.0 m between the two; 2.0 itself is NOT measured yet.

Not better: over a whole fight the rate for King and Servo moves only a few points against the flag off,
because most rows still land or miss for other reasons and he bets on a quarter of his blows.

## Cycle 3 (02:48): retries and a player who fights back (measurement only, cut at 2.0 m)

*Retries carry the read.* King phase 3, seeds 1-4, three tries of 45 s each, first six blows of each try that got
through (24 blows a cell):

| | try 1 | try 2 | try 3 |
|---|---|---|---|
| rolls left, off | .50 | .63 | .42 |
| rolls left, on | .46 | .75 | .83 |
| parries on the count, off | .17 | .17 | .17 |
| parries on the count, on | .17 | .25 | .46 |

*A Rivet who swings* (Torque from phase 1, seeds 1-3, 90 s): late blows that got through, off to on: mixed .24 to
.29 with 2 % bets and the boss at 94 % and 93 % hp; on the count .01 to .24, the boss left at 67 % and 87 %; rolls
left .13 to .19. The habit costs the player, the mixed player's fight is about the same length and danger.

Not done: no clip yet. The first take ended without a frame because my own time limit also counted the wait for
the shared capture slot; it is queued again without that limit.
