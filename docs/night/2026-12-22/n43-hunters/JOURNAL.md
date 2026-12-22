# n43-hunters journal

## 00:30 Design note

**What I saw.** `EnemyPit.rivet_pos` is read in about a hundred places by every enemy brain, and it
is always Rivet's true position. `SquadSight` (n39) covers one of those readers: a member with no
line that has nothing else to do walks to the last seen spot, from tick 45 to second 8. Before and
after that it walks to where he really is. Cover spots, flank spots, the lobber's shell, the
winch's ground, the war machine's facing and the riot wall use the true position the whole time.
Nothing in the squad records how the player fights.

**The worst three things a player notices**
1. Stepping behind a van buys nothing: they come round the correct side of it, every time.
2. When the squad does "search", four men turn on a two-second clock round one point. It does not
   look like looking for somebody.
3. Camp, turtle, kite or rush: the same wave does the same thing.

**What I will build**
- One gate in front of `rivet_pos` (`squad/memory/`): a member that sees him gets the truth; one
  that does not gets a mate's last radio report, or the place it is searching itself.
- Ears: a shot draws them, a thrown bottle is heard where it lands (a decoy), sprinting is heard
  close by, walking is silent. After six quiet seconds a rough guess that narrows, so no fight stalls.
- Habits: four running shares (turtle, camp, rush, kite) from what the squad saw. A named habit
  picks another of the tactics that already exist, called out by one man. Never more attackers.

**Rivals.** Search A: the old four spots round the last place, now fed by the belief. Search B: the
places where he can be hiding, box by box, each man his own, ticked off when somebody has looked.

**Prediction.** By morning a player who breaks the line and walks off sideways is lost for two
seconds or more in most cases, and the men can be seen checking boxes he is not behind. One can
tell by (a) a test with an unseen Rivet in two different places and identical bodies, (b) the
distance between the spot the squad works from and Rivet, 0 m on main while he is lost before
second 8 ends and after it, several metres here, (c) different plan shares per bot style, which
swap within about ten seconds of a style change, (d) attacks per minute within ten percent of main.

## 00:50 The gate

`tests/unit/test_squad_memory.gd` puts all fifteen kinds round a closed court, moves the unseen
Rivet from one corner to the other and compares every body for six seconds. Main fails it (the
control). The first version of the gate passed at once for the cops; the test then caught bodies
that had drifted into a wall in the fixture and saw him from there, so the fixture now pushes
bodies out of props as the stage does.

## 01:20 Habits and plans, first cut, and what the bots said

Conductor landed early and is merged: its plan names (press, cage, flush, cut_off, meet) were made
for this layer, `SquadPlaybook._brief` feeds them and hints the man who ran round as FOLLOW.

Main, 3 seeds a style, 4 waves (`hunt_gauge`): the squad has lost him 0 to 6 % of the time, and in
such an episode the spot it works from lies 0.0 (kite) to 3.5 m from him. It never loses him.

First cut on the same seeds, and it was wrong in two ways:
- **The camper was read as a rusher** (62 % "give", 4 % "flush"). A cop walking up to him counted as
  him rushing, and the time behind his box did not count at all because nobody saw it. A camper is
  the man who is still there when they look again. That has to be the measure.
- **"Give ground" took the guns out of the fight**: attacks per minute fell from 112 to 90 for the
  brawler. Every gunman stepped back, so a rush bought a quieter fight. Now only the man he runs
  at gives ground and his mates stay.

Also: `scratchpad/ci.sh` is shared by the lanes' agents; mine was overwritten by another lane's and
ran in their tree once (nothing staged, nothing committed). My scripts moved to their own folder.

## 02:20 Search rivals, habits on the bots, a staged scene

Same seeds, slip bot (fights 4.5 s, then walks from one hidden spot to the next), 6 seeds:

| search | times lost | median ticks lost | belief off by | longest quiet | waves |
|---|---|---|---|---|---|
| main | 13 | 71 | 1.2 m | 725 | 3.0 |
| fan (4 spots, 2 s turn) | 21 | 73 | 2.0 m | 1105 | 2.8 |
| places (box by box) | 20 | 102 | 2.4 m | 627 | 3.2 |

Places wins: men lose him for longer, yet the longest stretch without a hit is the shortest. The
fan either stands on him by luck or walks past for 18 seconds. The fan goes.

Habits, tuned on two seeds and to be judged on others: the camper is now read by his place (the
slow middle of where they saw him, 4 m wide), a lunge out of it is no charge, and the time he sat
unseen counts once they find him still there. Plan shares (of the ticks he is seen):
brawl give .56 flush .09, camp give .47 flush .21, rush give .83, turtle behind .71, slip flush .29.
The camp bot really does charge out of its box every three seconds, so half "give" is fair.

Staged scene `dev/squad_belief/show.tscn` (loading bay, five cops, a scripted Rivet). First trace,
Rivet standing still behind the first cargo block, says more than the tables: on **main** two men
leave the group at tick 380 and walk along the back wall straight to his other side, which nobody
has seen. With the flag they all go to where he went out of sight.

## 03:10 First look at the films

- The word over a head was 12 px of grey on grey at play zoom: unreadable. It is now a scrap of
  cream paper, 24 px ink letters, a tail down to the man who says it.
- `hide` pair (same seed, camera, script): both sides look alike for the first two seconds because
  Rivet stands close behind the box they lost him at. A second case (`away`) walks him off behind
  the cargo so the wrong belief is something you see.
- Tried and taken back: a gunman who has just lost him pours the rest of his burst into the corner
  he went round. In the tests no round ever came: every rifle and pistol man has his own signature
  move that decides when he fires, so the hook was dead code.

## 03:40 The kiting bot found a minute of nothing

Kite, seed 43003, wave 4: 3600 ticks without a hit, so the run failed ("combat freeze"). First guess
wrong: I took `ro34` for a robot thug leaning on a parked car and made claw men walk round a car
they see him over. That is a real hole and has its test, but the fight played out to the same tick.
A dump of the man said rocket trooper: after two rockets he must move 3 m, he stood in the block's
corner, every other site was too near his last launch, so he stood and looked for the rest of the
fight. Main has the same code. With the flag a cornered trooper fires again from where he stands.

Together with the conductor (seeds 43003-4, attacks a minute): brawl 97 -> 99, camp 64 -> 67,
turtle 109 -> 123, slip 134 -> 88, kite 87 -> 63 (one of the two stood in the stall above).

## 04:15 Two of my own claims were wrong

- **The stall was not fixed by d4f9d0927**, whatever its message says. Kite 43003 ran again to the
  same tick (16266, 3599 quiet). The unit test I wrote passed, but I had never seen it fail without
  the fix. The trooper does find a "next site": the corner he already stands on, clamped there by
  the block's edge. He arrives, picks it again, and so on. Now four seconds of moving with Rivet in
  sight end the search, and the test first shows the stall with the flag off.
- **The orders were mostly words.** For a turtling bot "Get behind him!" stood 71 % of the time, yet
  somebody was at his back 59 % of it (main: 64 %). SquadTurtle only sends men with no signature
  move, and most kinds have one. The plan now also shapes the slots: two groups on opposite sides,
  the far one at his back (turtle), his open side (camp) or ahead of him (kite). Still to measure.
- Films: the paper plate reads. `away` shows no difference (on both sides a man follows him into the
  gap) and is thrown out. In `kite` he runs into the end wall, so nobody can cut him off: the scene
  is wrong, not only the squad.
- Free roam, chase take, 90 s: 35 kills with the flag, 34 without, no error, the fight ends.
- Mid-run switch, 2 seeds: turtle then kite gives behind .33, flush .33, ring .32; turtle alone
  behind .76; kite alone flush .75. The plan follows the change.

## 04:45 The rocket man, by trace this time

Two dead ends, not one: he keeps arriving at the corner he stands on (now four seconds of moving
with Rivet in sight and he fires from here), and with Rivet inside his 8 m minimum he can neither
fire nor back off (now he runs out of the corner past him). The test holds its own control: over
three places it shows more than 20 s without a rocket with the flag off, under 10 s with it on.

## 05:25 The split of 302b16328 did nothing; the order now sends men

- Turtle, seeds 43001-2, share of ticks with somebody at his back: main .64, first plan .59,
  302b16328 .54. Films with SWAT and contractors: off and on are the same but for the paper plate.
  Cause: SWAT take no slot, contractors walk by their own signature, and SquadTurtle refused every
  man with a signature, patrol cops too. The order now takes any gunman (it outranks a signature)
  until half of them are on the far side.
- The quiet stretch, by trace (kite 43003): nobody is idle. The last patrol cop fires over his car
  from tick 7500 to 10700 and misses; Rivet has no gun and keeps 9 m off. Later the last winch
  throws his hook from (85.1, -5.55), right on the kerb, where the wall's edge stops it.
  New: eight seconds with nobody hurt and the gunmen leave cover and walk in to 5 m (SquadStandoff).

## 06:00 What the shout promises, counted; three of my own claims corrected

New count in the gauge (`orders`): men near Rivet who are on the far side of him at the shout, and
eight seconds later.

- "Get behind him!" (turtle, seeds 43001-2, code of fefbb3451): 1.0 of 4.3 at the shout, 4.3 of 8.4
  later, up in 7 of 8 orders. Film pair: off, all five stay on his right to the end; on, a
  contractor and a SWAT man are at his left and rear within six seconds.
- "Flush him out!" (camp, same seeds): 1.3 -> 1.3, up in 2 of 7. The shout was empty. I had read the
  camp clip as working: the SWAT man who crosses there does the same with the flag off.
  Cause: a side counted only with nine clear metres inside an eleven metre street, so the "open"
  side was often the one the squad stood on. Now 4.5 m are enough, the side must be 60 degrees off
  the squad, and without one there is no plan and no shout (SquadWayRound).
- a393caeff said the claw man walks round a car. With a car of the real size and kind he still
  leaned on it for 900 ticks: his signature steers him and never asked. One line in
  `foe_sig_charge.gd`; the test now uses the real car and has a flag-off control.
- d4f9d0927 said the rocket man's stall was fixed; it was not until 302b16328.

## 06:25 Two things taken back

- "Flush him out!" is gone. The rule that would have shouted it only with a side open failed its own
  test (a side opens as the men shift, and it was shouted in a full corner), so by agreement with
  the director the shout goes. The plan itself stays, unspoken.
- The last winch. Seed 43022: 47 s without a hit with the flag, 12 s on main. While he is the only
  foe left the squad's memory and playbook are put aside, so he fights by main's rules
  (SquadAside); a test compares him step for step with the flag off.
- A trial that sent the winch round cars was dropped: with the flag off he gets Rivet over a car
  anyway, and the seed it was for ended before he was alone.

## 06:38 The last winch on main's rules: no better

Kite bot, 4 waves, longest stretch without a hit (60 ticks = 1 s), code of d2e007d1e against main:
43021 20.1 s (main 45.6), 43022 51.0 s (main 11.9, but main's bot died in wave 2), 43023 9.4 s
(main 6.7). The switch to main's rules did not cure 43022. It stays, as agreed, and the seed is
reported as a known fault. Long stretches are not only ours: main has one of 45.6 s on 43021.

## 06:50 The repair that did not hold

43022 traced: a cop frozen at 4 m by my stand-off rule, and a winch who misses. Letting the cop go
inside 5 m (c6f8f96c7): 43022 51.0 -> 60.0 s, 43003 6.8 s both times. The cop moved and died, and the
winch alone, on main's rules, threw at a runner for nearly a minute. Reverted (ccfa8427c).

"Get behind him!" with a flag-off control (seeds 43001-2): share of the men near him on the far side,
at the order and 8 s later: 24 -> 59 % with the flag, 48 -> 45 % at the same moment without. The count
rises in 9 of 13 cases without any order, so my "7 of 8" from 06:00 proved little. A hint, not proof.
The turtle bot dies sooner with the flag on both seeds (104 and 90 s against 190 and 177 s).

## 07:20 The senses and the plans on two flags

`--hunters-plans` (off, needs `--hunters-n43`, not switched on by `--n43=on`). Only wiring: with both on,
kite 43003 ends on the same tick as before (13052). The first look at the halves does not settle who
costs the turtle bot his life: 43001 main 190 s, senses 113 s, both 104 s; 43002 177, 188, 90 s.

## 07:37 The turtle lab: the rule, written before the first fight

Question: is the fight harder for a turtle with the senses alone, or with senses and plans?
- Bot: average skill, turtle style, 4 waves. Ten new seeds, 43101 to 43110, never run before. Three
  settings on the code of e64c6f7d6: main (both flags off), senses alone, both.
- A life is the time from the start to his death. A run that ends with him alive (four waves done, or
  stopped by the lab) counts as longer than any death and is printed as "alive".
- A setting is HARDER when its median life over the ten seeds is more than 20 % below main's AND he dies
  earlier than on main on at least 7 of the 10 seeds. Anything else is "not shown harder", which is not
  the same as "shown to be equal".
- If time runs out, only seeds with all three fights count, and the count is given.
- Nothing is tuned on the result. No seed is dropped or replaced.
- What I expect: both HARDER, senses alone not shown harder.

## 07:51 The turtle lab: neither setting is shown harder

All 30 fights ran, no seed dropped. Median life: main 164 s, senses 156 s (5 % below, earlier on 4 of 10),
both 148 s (10 % below, earlier on 6 of 10). My expectation for "both" was wrong. Table in the REPORT.

A traced replay of 43104 with the senses alone (same last tick, 15169) shows why he lived 253 s there: he
stands in the strip between a box and the wall, and men 0.7 m away do not see him. Their eyes use the
walking line test, with boxes grown by a body. Reported as fault 2, not touched.

## 08:22 They see him against a wall

Failing test first (`test_squad_eyes.gd`): in the strip, 1.4 m apart, all 14 kinds miss him; along the wall at
9.5 m too. Cause: the wall's padding (0.44 m) reaches y -5.56, he is squeezed to -5.6. I had named the crate's
padding; it is the wall's. `SquadEyes` asks the props as they are, for the squad's knowledge only. No rule for
arm's length was needed. 43104 senses: 31.2 -> 10.7 s without a hit, dead at 91 s; 43109 both: 27.1 -> 9.0 s,
dead at 234 s. The ten-seed table is older than this. Both "on" clips filmed again: behind the crate they now
find him round the corner 0.7 s after the question. Gates green on 65dc418fa.
