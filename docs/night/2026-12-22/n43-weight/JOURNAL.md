# n43 weight: journal

## Design note (00:40)

**What is there now.** Every boss and machine is a small book of finished drawings. Night 39 gave each blow its own wind-up,
strike and recovery, so the tells are easy to tell apart. But the change from one drawing to the next happens inside one tick.
King goes from "arms straight up" to "bent double with the arms in the floor" in 16 ms, and Torque's gun arm crosses his body with no travel.
A parry is the same: the recoil is at its full distance on the tick it happens and then only fades.

**The worst things a player notices**
1. A blow has no path. The fist is up, then it is down; there is nothing to follow, so the hit has no mass.
2. A parried boss is teleported back and slides home. He is not thrown.
3. The robot thug's claw jumps about 70 px across his body in one tick (night 42 measured it).

**Prediction.** By morning the largest change of outline in one tick falls by at least half on King, Torque and Krump, while the
wind-ups stay as far apart as today and every tell and strike begins on the same tick. One can tell by stepping a parried slam
frame by frame: the arms have a path, the body goes past its rest and comes back.

**Two rivals.**
- A, *carry the card*: at a change of drawing, fit the new card (move, turn, stretch, shear) to the outline of the old one and let that fit decay.
- B, *carry the limbs*: nine to eleven marks per drawing (head, hands, shoulders, hem, feet). At a change every mark keeps its place and speed and is
  pulled to its place in the new drawing by a damped spring, and one drawing at a time is bent through the marks.

## Cycle 1 (00:45 - 01:25): the King, and what the first picture taught

First run in the game (travel lab, King, 5 blows, facings east and south): into a tell 0.29 -> 0.10
of the outline a tick, back to rest 0.29 -> 0.14. The worst thing was the parry: carried mark by
mark from bent double to thrown back, his marks changed order on the way and he was drawn as a
sliver for three ticks. Cause: a big turn of the whole body cannot be made out of eleven points
that each go straight.

Fix, and the end of the "two rivals" question in the form it was asked: the body now turns as
ONE stiff piece (rival A, the best fit of turn, shift and part of the scale), and each limb pulls
away from that piece on a leash (rival B), the feet on a longer one. A bend that would fold the
paper is eased back to the stiff piece. An arm swung across the body hardly counts in the fit, or
the winch fell over backwards after its own claw. `tests/unit/test_pose_carry.gd` proves that no
change between any two drawings of the King's blows or the suit's acts folds.

Marks are now on every drawing of the King, Torque, the suit, the general, the thug (55 degree
view), the winch, the lobber, the snapper and the pouncer: 26 sheets, read off by hand on a ruled
view and checked by drawing them back on the sheets.

State at this commit: 25 unit tests green over the carry, the suit's sheet and the King's footing.
Seen in the game: the King only, with the first version of the bend. Torque, Krump and the street
machines are wired and their in-betweens looked at offline, not yet in the game.

01:46: commit a3f138f22 did not parse: I took a line out of `krump_general.gd` to stay under the
size cap and committed on a green lint while the unit run was still in the queue. Lint does not
compile scripts. The next commit repairs it (25 tests green on the exact files). From here on the
unit run comes back before a commit, not after.

## Cycle 2 (01:50 - 02:15): the rivals measured, the street machines seen

Rival A (the card carried as one stiff piece) against the kept one (stiff piece plus limbs on a
leash), offline on every facing of five bodies, the same drawings and ticks, mean of the largest
one-tick outline change:

| body | change | today | A, whole card | kept |
|---|---|---|---|---|
| King | strike | 0.401 | 0.373 | 0.320 |
| Torque | strike | 0.467 | 0.400 | 0.364 |
| suit | strike | 0.427 | 0.372 | 0.328 |
| suit | thrown | 0.388 | 0.397 | 0.299 |
| machines | recovery | 0.437 | 0.342 | 0.287 |

A loses because a fist that crosses the body is not a move of the body: the card slides and the
fist still jumps. The free form of B (no stiff piece) measures a little better than the kept one
and looks worse: it is the one that drew the King as a sliver.

In the game (acting lab, 70 degrees, 13 bodies, strike on frame 76 in both arms): the strike
drawing is up on the same frame with the flag on and off. The winch, lobber, snapper, pouncer and
thug set out, land and settle without a torn drawing. Worst thing seen: the thug's hand still
jumped from behind his back to the fold, because the fold and the setting out began on the same
tick; and the setting out itself was over in one tick and then stood. Fixed: he sets out for the
fold three ticks earlier (the raised claw is up for all but the last six ticks), and the setting
out grows over its three ticks.

## Cycle 3 (02:15 - 02:32): the door carrier and the pile driver

The two street machines that still snapped are in: 130 more drawings marked by hand (85 of the walker, 45 of the door carrier). They keep
their own ticks (the door's lunge, the walker's shot and stomp). Seen offline only so far: the
pile driver's in-betweens are whole; the door carrier's steel door bent at its lower edge when the
feet pulled on it, so his drawings give a tenth of what a thug's do (`give` in the table) and he
turns and shifts as one piece. The film is waiting for the capture slot.

## Cycle 4 (02:36 - 02:42): a held tell loads

Measured on the first King run: a boss's outline moves a little every tick of a held wind-up (0.03
to 0.14 a tick, his own load poses). A street machine's did not move at all: one drawing, still,
then the blow. Now it draws back from the blow it is about to land (an eighth of the way, growing
over 14 ticks) and sets out from there on the last three ticks. The outline is still that tell's
own drawing. Once the load is held the body is not drawn again. To be judged in the film.

## Cycle 5 (02:50 - 03:05): the King and Torque looked at tick by tick

The travel lab, 5 King blows, facings south and east, normal and parried, the largest one-tick
outline change (mean), off, then rival A in the game, then the kept one:

| King | off | A, whole card | kept |
|---|---|---|---|
| into a tell | 0.299 | 0.086 | 0.102 |
| the strike | 0.426 | 0.401 | 0.396 |
| into the recovery | 0.334 | 0.247 | 0.240 |
| back to the stand | 0.289 | 0.229 | 0.135 |
| a parry | 0.483 | 0.409 | 0.399 |

So on the King in the game A and the kept one are close, except on the way back to the stand; the
gap measured offline was larger (0.373 against 0.320 on the strike). His plates, ring and coins are
in these pictures and dilute it. The prediction ("at least half") holds for the tell and the stand
and fails for the strike, as noted in the design: the strike's drawing is up on its own tick.

Worst thing seen on the King: after a parry the contact pose stayed up four ticks, on top of the
held frame. Now it is thrown on the next tick, coming up from where he stood.
Worst thing on Torque: his arm set out for a strike drawing that never came. The cause was the lab
(his opening pose outlived its reset, so this run's Torque tells do not count), but any blow whose
drawing does not change now lands with the limbs home, and he does not set out while squaring up.
Krump's run was stopped at the slot's ten minutes, waiting for memory; both are in the queue again.

## Cycle 6 (03:10 - 03:22): stopping short

A street machine that lunges, leaps or is shoved stopped dead and upright on one tick. Now what is
over its feet goes on: 0.6 of the lost speed goes into the upper marks, by height, the feet stay
(tested), and it is upright again within 40 ticks. Only from 3 px a tick (a walk is under 2). Not on
the bosses: King and Torque already lean when they brake. Not seen in film yet.

The machine runs three engines at a time for ten lanes tonight; a capture waits 20 to 60 minutes.

## Cycle 7 (03:27 - 03:57): the machines filmed, the tells kept apart

Acting lab, 70 degrees, same script in both arms, one cycle (tell, strike on frame 76, recovery,
hit on 121). Mean of the six largest one-tick outline changes, off then on:
thug 0.572, 0.467; door carrier 0.432, 0.349; winch 0.390, 0.312; lobber 0.485, 0.470;
snapper 0.640, 0.535; pouncer 0.592, 0.535. Largest single one: thug 0.720, 0.644; snapper 0.866,
0.612. The lobber hardly gains. The pile driver is not in that lab: still unseen in the game.

Worst thing found: on the last tick of the tell the King's five wind-ups were 6 to 9 % less far
apart than today (0.551 to 0.517 facing south, 0.459 to 0.418 facing east), because every one of
them sets out for its blow. At tick 9 they are as today (0.402, 0.398; 0.359, 0.346). A boss now
sets out 0.3 of the way instead of 0.5; offline that costs 0.02 to 0.03 on the strike. Machines
keep 0.5. To be measured again in the next run.
The lab switch for rival A is gone from the code.

## Cycle 8 (04:12 - 04:27): the King in a real fight, Krump and Torque tick by tick

King, phase 3, seed 3, 900 ticks, both arms: positions, states, health and facings are identical on
all 824 ticks. Two perfect parries. The held frame shows him crumpled at the contact, and on
release he is flung up and back over five ticks; today the finished pose stands there at once.

Worst thing seen: he was drawn twice. After a change from the standing bust to a pose card the bust
came back at full size behind him, a second crown over his shoulder (frames 708 to 736). The game
hides the bust with a scale of zero, which Godot keeps as a very small one, and a bent drawing is
laid out through the inverse. Now only the card that shows him is ever bent, and the card he leaves
is drawn again; tested.
Second: the raised wind-up came up three to four ticks after its beat began. The old drawing may
now linger two ticks, not three, and the tell's spring is faster (0.58 from 0.5).
Krump: the thrown suit was not taken for a hurt body, lingered three ticks in the blow and floated
back; now it is thrown like the others. The general's two sabre wind-ups came closer on the last
tick (0.280 to 0.204), so the set-out is now per body: general 0.08, suit 0.15, King 0.2, Torque
0.3 (his wind-ups got further apart with it: cross and hook 0.091 to 0.204), machines 0.5.
Torque: on the tick he comes back to the stand today's build flashes one wrong drawing (tick 63 of
the hook); with the lane it does not show.

| travel lab, largest one-tick change | off | on |
|---|---|---|
| Krump, strike | 0.330 | 0.317 |
| Krump, into the recovery | 0.366 | 0.243 |
| Krump, back to the stand | 0.329 | 0.283 |
| Krump, a parry | 0.551 | 0.439 |
| Torque, strike | 0.397 | 0.405 |
| Torque, into the recovery | 0.414 | 0.285 |
| Torque, back to the stand | 0.530 | 0.377 |
| Torque, a parry | 0.705 | 0.580 |

The lab's first picture is taken one tick after the tell begins, so today's jump into the tell is
not in Krump's and Torque's numbers; the tell row is left out for them.

## Cycle 9 (04:30 - 05:02): the parries in real fights, and a body let go

Krump and Torque, seed 3, both arms: positions, states, health, attacks and facings are the same
on all 760 and 755 ticks. Krump's perfect parry (frame 361) is the best picture of the lane: today
the finished sprawl stands there on the held frame; with the lane he is folded back from the fist
that was turned, and arms and boots fly out over five ticks on release. The King's second crown is
gone from the film (frames 707 to 736).
A machine that dies is now let go: its sprite is drawn as painted from then on, tested.
Unit `--changed=int-n43`: 401 passed. Hunt rounds 1 and 2 name nothing of this lane.

## Cycle 10 (05:05 - 05:24): the parry has to pay (the director's note)

The director compared the King's strip and found on and off too close: a player would not notice.
Cause, in the code and not in the sheets: BossRecoilPose is at its full on the tick of the parry
and only fades, so through the whole stagger he slid back TOWARDS Rivet; the slide moved the bust
and not the legs, so his feet never left their place; and what was held through the hit-stop was a
half crumpled in-between.
Now (`features/bosses/poses/boss_throw.gd`, King, Torque and Krump, flag on only): caught off
balance on the contact, 55 % of the way into the recoil's drawing, and that is what is held; then
his feet go back 0.75 m, two steps for the King, legs and shadow with him; after ten ticks a heel
catches (dust and a squash) and what is over it goes on; he hangs there to two thirds of the read
and steps home. The counter adds its own throw. It lasts as long as before (36 and 42 ticks), a
tell ends it within 5 ticks, and nothing in the fight reads it: hp, damage and stagger untouched.
First film: he is plainly thrown, but a shear that large smeared him and drew the crown out into an
egg; the King's bust now turns over his heels as one stiff piece. Torque's and the suit's drawings
have their feet in them, so they keep the (smaller) shear.
Sim, seed 3, off against on: identical over 824 (King), 440 (Krump) and 428 (Torque) ticks.
A street take of the arena hub was useless (no wave starts there) and is deleted.

Re-filmed with the stiff turn (05:42): the crown keeps its shape, the King tips back over his heels
and there is open street between him and Rivet for about 25 frames where main has none. Krump comes
down further away; Torque folds a step from Rivet instead of under his feet. In all three the bot
counters within a few ticks of the parry, so much of the hang is the counter's throw. Page clips
and strips remade. A second street take also missed the pit (the bot never left the armoury);
deleted, the third uses `foe_film`, which is made for the pile driver.

## Cycle 11 (05:49 - 05:56): his plates go with him

Fresh look at the King's strip: his press plates' rods were laid from the sim's place, so while he
was thrown back they hung in the air beside him (frames 273 and 280). They now start where his feet
are drawn, tested. His contact shadow already followed. Krump's shield, sparks and blade marks were
checked in the films: nothing hangs loose.

## Cycle 12 (05:57 - 06:20): the last measurements

Pile driver, in the pit with a door carrier and a thug (`foe_film`, seed 3, `--n43` off and on): his
17 beats fall on the same ticks in both arms, no script error, no torn drawing. The lane hardly
shows on him: the raised foot is a little lower before the stomp and the burst hides the landing.
Set-out halved (King 0.1, suit 0.07, general 0.04): the wind-ups had moved closer on their last
tick. Pairs under 0.25 there, main against lane: Krump 0 and 1 (it was 0 and 8 with 0.3), King 1
and 1, Torque 4 and 3. At tick 9 a few are still settling: Krump 1 and 5, King 2 and 3, Torque 0.
What it cost: the King's strike 0.406 to 0.413 (main 0.426).
The page clips were filmed before this halving; it changes only the three ticks before a blow.
The director has seen the new King parry and closed the lane at 06:20: gates, report, trim.
