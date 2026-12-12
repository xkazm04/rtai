# Torque, Act 3's boss: the pure duellist

Target: `pof/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_torque.jpg`. The
fever-brained riveter: a wiry sprinter on reverse-knee legs, rivet-gun forearms, a small olive
cooling pack venting steam. He stands UNDER Rivet's height (radius 0.5 m against Rivet's 0.6).
Built on the reactive-boss engine (`docs/bosses/brain.md`): play him with
`--boss-brain=on --duel-kit=on --stance=on`. With `--boss-brain` off he still fights (the old
picker over the same rows), but nothing reacts and no blow can be blocked.

Rows: `project/data/tables/bosses.json` `bosses.torque`. His own numbers:
`project/data/tables/torque.json`. Code: `project/features/bosses/torque/`.

## Play it

```
node tools/dev/run.mjs arena --windowed --boss=torque --boss-brain=on --duel-kit=on --stance=on
```

## The fight in one paragraph

He is in Rivet's face from the first second, in bursts: two or three chained blows, then a short
breath in which he circles at the edge of Rivet's reach (see Rhythm). He opens with a jab, chains a
cross, and can end the combo with a heavy rivet punch or a spin. His shoulders track Rivet
until he plants. Parry the jab, take the cross and the spin on the guard or get out of
them (no parry turns those two), side-step or parry the punch and hit him while he
recovers. Swing a blade in his face too long and he
hops back out of its reach and lunges in on the whiff. Back off and he zigzags in (rounds miss a
weaving body), lunges down a lane locked ahead of where Rivet runs, or levels both forearms for a
short rivet burst. Circle him or hide behind a car and he kicks off the nearest car and comes
down on a ring ahead of Rivet. As he works he heats up: overheated he is faster and his gaps
halve, but every hit and parry drains his stance much faster, and when the fever runs out he
stands venting steam. Break his stance and finish him.

## Reading the body with the floor bare (n38)

With `--boss-brain=on`, watch the outside hand. A jab tucks it close. A cross stretches
it out behind him. The heavy sinks onto both heels. He winds the spin in the opposite
direction to the kick. The live spin slows through one full turn and ends with
his arm low. At the plant his shoulders drop sharply. Now his aim is fixed.
The metal catches the light for eight ticks. A single cream glint means a parry
can turn the blow. Two vermilion sparks mean a parry will fail. His feint drops the
hand early. Neither a feint nor a pulled strike catches the light.
Move on the plant, or wait for the hand to start forward to parry. Raising the guard
right at the plant is too early for the eight-tick parry. A lunge still has to reach you.

To practise the timing, watch one jab and one heavy punch from close up.
On the jab he tucks the hand, plants ten ticks in and strikes 17 ticks later.
On the heavy his whole body sinks for 30 ticks and he has another 24 ticks
after planting. On both, the shoulder starts driving forward in the last seven
ticks. Pick the answer as he loads up. Step when he plants or time a parry to
the forward drive. If he stretches the arm back for a cross, guard or step away.
The cross shares the jab's timing, but parrying it will fail.

In the straight-down camera TorqueRigPose moves the existing cutout arms. Look
for the right arm cocked behind the pack on a cross, the left hand tucked on a jab,
both back on a punch, both out to the sides on a spin. His hands close together
during the held beat. The glint follows the actual hand joint.

The rows below give ticks of **fixed aim left** after the plant, at 60 ticks/s.
TorqueAim restores the authored `aim_lock_s` on this fight's instance at phase entry.
It leads the four travelling or ranged moves while he tracks, capping Rivet's projected
speed at Torque's 6 m/s walk so a roll cannot throw the line across the screen.
BossFight locks the target once. The wall-kick plants on the car when one is in reach.
Legacy fights keep the global lock rule. `--tell-zones=on` shows the optional floor read.

## Attacks (tells: quick 0.45-0.6 s, heavy 0.9 s or more)

| Row | Tier | Shape | Answer it | He uses it against |
|---|---|---|---|---|
| `jab` | quick | cone 2.6 m, 17 ticks | parry or block | opener, circling close, a whiff or reload |
| `cross` | quick | cone 2.9 m, 17 ticks | block or step back | chains from the jab |
| `rivet_punch` | heavy | lane 3.8 m, 24 ticks | parry or side-step, breaks guard | a turtle, a roller, a broken guard |
| `spin_kick` | quick | ring 2.7 m, darts up to 5 m, 20 ticks, live 0.4 s | block or roll OUT | back, flank, roller, kiter, circler |
| `lunge` | quick | charge 11 m, 19 ticks | parry, block or side-step | kiter, circler, distant whiff, reload |
| `rivet_burst` | quick | lane 18 m, 19 ticks | block or find cover | kiter, phases 1–2 |
| `wall_kick` | heavy | ring 2.3 m, leaps up to 13 m, 28 ticks | step out | circler, hider from phase 2 |
| `feint` | - | 14 ticks, no blow | hand drops early, save the roll | roller, turtle from phase 2 |
| `hook` | quick | wide cone 2.8 m, 0.6 s tell, 17 ticks | wait for the high hand, parry or block | opens against a parrier from phase 2 |

Combos (`follows`): jab -> cross / rivet punch / spin; cross -> rivet punch / spin / jab;
spin -> jab; lunge -> jab / spin; feint -> spin / rivet punch / jab; hook -> cross / spin.
Openings (`punishes`): a whiff (jab close, lunge from range), a reload (jab, lunge), a roll's end
(spin, lunge), a broken guard (rivet punch).

## His own moves (`TorqueMoves`, `torque.json`)

- **Zigzag dash.** The brain's dash in (beyond 7 m, or against a kiter) weaves side to side.
- **Back hop.** Rivet swinging inside 2 m of his skin for 0.22 s (the chain's first hit can
  land): he hops 3.2 m back, once per 2.6 s (shorter while overheated). The chain's next hit
  whiffs, and a whiff is an opening. Under `--boss-brain` four hops in ten SLIP 65 degrees
  to one side instead (`hop.side_p`): he comes down on Rivet's flank, still facing him (`TorqueHop`).
- **A roll never spends a live blow.** While Rivet rolls, a blow whose window is still open
  waits; the spin's ring stays live 0.4 s, longer than a roll's i-frames, so a roll on the spot
  ends inside it. Roll out of the ring (a roll covers 3.2 m, the ring is 2.7 m).
- **Wall-kick.** The tell's first half is the dart to the nearest parked car within 12 m, the
  second half the leap from the car to the ring. No car in reach: a plain leap.
- **Line of sight.** In a brain duel, a car or wall between the fighters stops contact.
  At the plant he pulls a hand strike or burst if he cannot see or reach Rivet. It still
  goes on cooldown. Step out after the plant and he follows through into empty space.
  A lunge, spin or wall-kick can still carry him into range. With the brain off only
  the old rules apply.
- **The cars are solid** (`solids()`): cover for Rivet, kick-off points for him.
- **Heat** (`TorqueHeat`): a state of his body, never a mark on the floor. Every tell, dash and
  hop adds heat (more in later phases); at full he is HOT for 6 s (walk x 1.3, gap x 0.5, his
  stance drains x 1.7), then he VENTS for 1.4 s standing in his own steam, and starts cold.

## The overheat is the player's to cause and to cash in (n37)

Every blow Rivet PARRIES adds heat (`heat.per_parry` 0.12, times the phase's factor), on top of the
heat of his own tells and dashes: a player who turns his blows drives him into the fever sooner.
Overheated he is faster and breathes less, but his stance drains 1.7 x. When the fever runs out he
VENTS for 1.4 s, doubled over in his own steam, and through the vent every hit on him takes 1.5 x
its damage (`heat.vent_k`). Broken (stance at zero) he sags in the same pose until he rises.
Between phases the pack blows: he rears up and two rings of steam run out across the lot.
Beaten, the pack blows out: rivets fly, three rings of steam run out, a plume stands over the
wreck and his plate cools from fever amber to cold steel over two seconds.

## Phases

The fever shows on him phase by phase (`TorqueBodyView.PHASE_GLOW`): cold steel in `cold`, a warm
cast and smoking stacks in `running_hot`, half amber in `fever` (full amber whenever he overheats).

1. `cold` (100 %): the grammar. Jab, cross, rivet punch, spin, lunge, burst.
2. `running_hot` (60 %): adds the wall-kick, the feint and the hook; phrases of 2-3; heat builds 1.5 x as fast.
3. `fever` (28 %): no more burst, phrases of 3 and breaths of 0.7-1.0 s; heat builds 2.4 x as fast.

## The opening beat (n37)

The fight opens on a beat (`phrase.intro_s` 0.9 s, `--boss-brain` only): he rears up, the pack blows
a ring of steam, and nothing starts. Then he comes.

## Rhythm: phrases and breaths (n37, `TorquePhrase`, `--boss-brain` only)

He no longer throws an even stream of blows. He fights in PHRASES and breathes between them
(`torque.json` `phrase`):

- A phrase is 2 chained blows in `cold`, 2-3 in `running_hot`, 3 in `fever` (one more while he is
  overheated). The heavy rivet punch and the wall-kick end a phrase at once.
- Then a BREATH of 1.2-1.7 s (`cold`), 1.0-1.4 s, 0.7-1.0 s (`fever`): no blow starts. He breaks off
  to 3.4 m, the edge of Rivet's reach, and circles him at a prowl (3.2 m/s, the walk cycle on his
  feet), still hopping back out of a blade swung in his face. It is the player's turn, and it is short.
- The breath is BAIT: a whiff, a reload or a roll's end inside it cuts it short and the punish comes
  (jab close, lunge from range).
- A parry does not stop the string: the next beat still comes, parry that too. But a phrase in which
  Rivet turned a blow leaves him REBUFFED: he holds his ground inside Rivet's reach for the whole
  breath (at least 1.2 s), cannot hop away and cannot punish a whiff. That is the opening a parry earns.
  His guard hangs low and three pale stars circle his head. He straightens in the
  last 12 ticks. A follow-up still flashes and shoves him. During this opening or
  recovery from a damaging attack he rocks along the hit for six ticks, keeping
  the open posture visible. The same hit elsewhere uses the regular hurt drawing.
- From `running_hot` on a string's next beat is sometimes DELAYED (25 % of them, 35 % in the fever):
  he raises his guard over four ticks and leans away. His legs can still hop.
  In the last six ticks of this 0.3–0.45 s pause he settles back down. No plant,
  no glint. The next blow gets its full wind-up. Watch for that before you parry.
- Out of a breath he STEPS IN: one bound at 14 m/s to his striking distance, and the next phrase starts.
- The vent after an overheat is his breath: he comes out of it attacking.
- In a breath he broke off for he takes TWO of Rivet's blows, then the breath is over and he answers
  (rebuffed, he takes them all). He is never a punching bag, and the player can count on it.
- A breath is a courtesy to a duellist. Rivet beyond 6 m, out of sight, or kiting / circling at range
  (the habit at its floor) gets none.

## The read: he learns this Rivet (n37, `TorqueRead`, `--boss-brain` only)

He remembers how Rivet met each of his last 8 blows: parried, blocked, rolled, or not at all. Once
4 blows are in that window, an answer that makes up half of it or more is Rivet's HABIT, and the
next phrase opens on it (`torque.json` `read.vs`):

| Rivet's habit | he opens with | why |
|---|---|---|
| parries | the feint, else the delayed hook, else the cross | a parry on the jab's rhythm meets air; no parry turns the cross |
| blocks | the rivet punch | it breaks a raised guard |
| rolls | the spin, else the feint | the ring outlasts a roll; a roll spent on a feint is punished |

A Rivet who mixes his answers shows no habit. Then the row that has been getting through (over 60 %
of its blows, after 3 tries) opens the phrase, and a row Rivet keeps beating never does. The phrase
after one opened on a read is always the picker's: he answers a habit, he does not become one.
No dice are rolled for a read, so a fight replays. Telemetry: `moves.opened` (by reason), `moves.read`.

Inside a phrase the picker chooses, but it weighs what he has learned too (`read.fade`, the shared
hook `BossMoves.pick_k`): once a row has 3 blows behind it, its pick weight is scaled from 0.15
(Rivet beats it every time: blocked, parried, rolled or dodged) up to 1 (it gets through 60 % of the
time or more), by its smoothed clean record (lands + 1) / (tries + 2). The feint is bait and keeps
no record. A spin Rivet blocks every time soon comes out at a fifth of its weight or less; a row
that starts landing again comes back.

## The ward: his forearms against a gun (n37, `TorqueWard`, `--boss-brain` only)

Between blows, on his feet and facing Rivet (70 degrees either side), a round that meets him is
turned on his forearms: it takes 0.35 of its damage, he snaps into the guard pose and a steel spark
flies. Committed (a tell, a live blow, a recovery), rebuffed, hopping, venting, down, or shot from
behind, he takes all of it; a blade is never warded. So a gun on Torque is a timing weapon: shoot
him when he has thrown something, or get behind him. Telemetry: `moves.warded`.

## Grounding (n37, `TorqueGait`, `TorqueDust`, render only)

Beyond a prowl he never slides a walk pose: he BOUNDS. Sideways or backwards at a prowl (the
breath's circle) he SHUFFLES like a boxer: small quick skips in his guard pose, square to Rivet
(the walk cycle only plays when he walks the way he faces). The dash and the step-in are low bounds
(2.4 m, a footfall puff each), the hop back one arc, the spin's dart a skip, the wall-kick's second
half one high leap, the lunge a low charge; a blow that shoves him skids his soles and leaves scuffs.
The card lifts, leans into travel and squashes on landing; his contact shadow shrinks in the air; a
landing kicks up grit. The card walks at his own size (the sheet cycles in its full-size
space and is scaled about the world origin). A tell or live blow keeps its pose when Rivet hits him
(the hit sheet no longer hides the tell). The spin whirls one and a half turns over its live window.
A walk toward a far Rivet that a car or crate stops now goes round it (`TorqueFootwork.unstick`).
In a duel, `TorqueGlint` locates the tool or elbow on each of the twenty drawings of
the attack sheet. Its sockets are relative to the 380 × 256 cells before mirroring and
applying the full card transform. A heavy heats the brass. `TorqueStrikeFx` flashes at
the extended tip and sends the punch or burst down its lane. The original ground
sweep, shock, cracks and steam rings follow the optional zone setting. Scuffs and
dust puffs stay at his feet. Standing he breathes (his height swells 1.8 % every
1.1 s). Nearer the camera than Rivet he is drawn over Rivet's rig, farther he is
drawn under it. Forwards faster than 4.5 m/s he runs in low bounds.
Measure: `node tools/bosses/take.mjs --boss=torque --out=build/take/x --bot=humanduel --movie`
then `node tools/bosses/ground.mjs build/take/x`.

## Body (his own sheets, n37)

Under a pitched view he wears sheets of his own (`TorqueWardrobe`):
`project/features/bosses/torque/art/p70/` holds the thug's three p70 sheets (walk, attack, hit)
restyled cell for cell into Torque (reverse-knee legs, two rivet-gun forearms, the olive pack with
its two stacks), generated and then cut onto the thug cells' foot anchors, so they keep the thug's
file names and anchor tables. Provenance: `steam/ai-provenance/2026-12.jsonl`; the art director's
alignment log is `gtai-masters/n37/torque/art/align.txt`. There is no 55-degree set yet: under the
boss camera the 70-degree sheets stand in (`TorqueWardrobe.FALLBACK`). His frame is leaner than
the thug's bulk in the same cells, so his own sheets draw at `OWN_K` 1.25 of `card_k` and he stands
about Rivet's height. The sheets draw the pack, so `TorqueFx` adds only its steam. Beaten, he does not
switch to the thug's fall sheet (another robot's body): he rears back in his own drawing and
topples onto his side about his feet (`TorqueTopple`: 16 ticks, a 0.12 rad rebound, drawn at 0.8
of his height lying), a landing ring of dust, and the blow-out's rivets and plume leave from his pack. With no file of his own (straight down, or the folder removed) he wears the thug's card
in charcoal and hazard amber, and straight down the thug's cutout rig.

## Measured (2026-12-11, n37, bots only, hp 380, 160 s cap)

`--boss-brain=on --duel-kit=on --stance=on`, `node tools/bosses/numbers.mjs --boss=torque --quit=9600 ...`
(evidence/bosses/n37-*-torque.json). Base = the tree at 22:00 on 2026-12-10 (`n37-base`).

| Bot | Base | Now (`n37-c10` unless said) |
|---|---|---|
| humanduel (reads 70 % of tells) | 3/3, 104.5 s, taken 288, 8 deaths in 3, 47 picks/min | 6/6, 71 s (57-91), taken 171, 7 deaths in 6, 38.5 picks/min |
| duel (perfect read) | 3/3, 77 s, taken 57 | 3/3, 67 s, taken 33 |
| hug (perfect dodge, point blank, gun) | 3/3 in 155 s, taken 50 | 0/3, 90 % dealt, taken 40 (`n37-c6`) |
| kite (perfect dodge) | 0/3, taken 121 | 0/3, 82 % dealt, taken 67 (`n37-c6`) |
| orbit (perfect dodge) | 0/3, 82 % dealt, taken 105 | 0/2, 83 % dealt, taken 105 (`n37-c5b`) |
| hug, read like a person (`--bot-human`) | not measured | 0/3, 66 % dealt, taken 412, 3-4 deaths a fight |
| kite, read like a person | not measured | 0/3, 50 % dealt, taken 381, 2-4 deaths a fight |

Dead time (calm stretches < 0.5 / 0.5-1 / 1-2 / >= 2 s), humanduel: base 193/19/33/1 over 3 fights (79 % under
half a second), now 180/57/57/15 over 6 (58 %). Grounding (`tools/bosses/ground.mjs` on a filmed take): moving
ticks with no stepping pose or pose of his own 89-90 % at base, 0-2 % now.
The gauntlet boss wave (he is its candidate): evidence/bosses/n37-gauntlet-torque.json.

Re-measure with

```
node tools/bosses/numbers.mjs --boss=torque --seeds=1-10 --styles=duel,kite,orbit,turtle,hug --quit=9600 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on
```
