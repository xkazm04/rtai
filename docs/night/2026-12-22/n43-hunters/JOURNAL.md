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
