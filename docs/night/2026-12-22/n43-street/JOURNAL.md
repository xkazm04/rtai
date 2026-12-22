# n43 street: journal

## 00:36 Design note

**What I saw** (gauntlet seed 1, average bot, 32 px/m; city, `--drive-start=toner_room`, seed 1):
1. The gauntlet street is an empty set. Two pavements, shop fronts with black windows, a payphone, and not one person. A gunfight changes nothing on either side of the parapet, so it could happen anywhere.
2. In the city, people only pass. Nobody stands, waits, buys, talks or looks at Rivet. Shops never open and never close.
3. Gunfire empties the city street, but the street does not say so: no shutter, no dropped paper, and nobody looking out afterwards.

**Plan.** A draw-only `features/street_life/`: *places* (one shop front each) read from the gauntlet block's dressing or from the city chunk's draw commands. A place holds its wall openings (from a table of the facade sheets' windows and doors), a strip of pavement and one or two *scenes* (vendor, argument, phone call, two people under an awning, window shopper). It hears shots and landed blows, lets the news travel outward, and then: people flinch, bolt for the nearest door, awnings roll in, shutters drop from the bang outward, faces duck. After quiet the order runs backwards: a face, a shutter lifted a third, then people.

**Prediction.** By morning a still of the gauntlet between waves shows 6 to 12 people doing readable things, and a still 2 s after the first shot shows none and closed shutters. Someone shown the clip without sound can point at the frame where the shooting starts and the frame where it is safe again. Told by: people drawn per tick and shut share per tick around the first shot and the last kill; a replay hash equal on and off.

**Main problem and two rivals:** bystanders must read as life and never as targets.
- A, *colour cards*: the crowd's coloured drawings on the actors canvas, greyed and dimmed, behind the fighters.
- B, *printed people*: the same drawings on the world canvas, under the print pass, so they come out in the page's ink like the shop fronts; only fighters keep colour.

## Cycle 1, 00:55: rival A stands (people in colour, behind the fighters)

- Table, plan, alarm, people, walls and wind are in; one mount line in `gauntlet_view.gd`.
- Seed 1, average bot, one wave, counted headless every second (people out / fronts shut):
  24/0 for six seconds of calm, 16/4 one second after the first round, 10/6 a second later, 9/6 held.
- Replay of 1500 ticks with a real wave (13 kills): no divergence with the street alive or absent.
- Known: nobody has come back 25 s in; to be looked at on film.

## Cycle 2, 01:25: rivals compared, the city mounted, recovery measured

- A (colour, behind the fighters) against B (the same people under the page's print), gauntlet seed 1,
  ticks 60 to 419, same camera. B lost: the print's grain and black fills turn a 50 px body into
  noise; an argument and a man with a paper look the same. A stays readable, and since only
  fighters carry the paper rim nobody takes them for targets. A kept.
- Window faces had B's fault, so they moved to the colour canvas behind dim glass.
- The recovery "missing" in cycle 1 was the test ending too early: the fight runs to tick 1403.
  Seed 1, people out / fronts shut by second: 24/0 calm, 9/6 in the fight, last kill at 23.4 s,
  first front opens at 25 s, all open at 27 s, 13 out at 28 s, 20 at 31 s.
- City: fronts are cut from the buildings ChunkLift stands up; the openings come from the same bay
  picks FacadeStrips draws. Not seen on film yet: the capture slot has five lanes waiting.

## Cycle 3, 02:06: the city was empty, and why

- Film of the city (seed 1, toner room) with the flag on: nobody. A `Callable` to a RefCounted keeps
  nothing alive, so the object that brings places in was freed on the line that made it. It is held now.
- Counted besides: only 20 south fronts a chunk and half of them empty. Share raised, north
  pavements added clear of the lifted roofs, passers-by added: 38 -> 125 people over four chunks.
- The pavement test caught the first passer-by walking through a street prop; the lane is now the
  widest stretch with nothing standing in it.
- MISTAKE: 8ecb91e90 was committed with a cast that does not parse (a trim after the last test run;
  the hook lints but does not compile). 1b5e406cb repairs it. Every commit now runs a parse
  check and my tests first.
- Gauntlet arc on film: flinch, papers, bolt, shut, a face peeking, return: it reads. Faults seen and
  changed, not filmed yet: shutters nearly black (now pale plate), papers in one heap (spread
  further, fewer, gone in 9 s), three groups on one payphone (wider spacing), steam as a white lump
  (one ink outline, thins as it climbs).

## Cycle 4, 02:20: doorways and pigeons (headless only; nine captures are waiting for one slot)

- Somebody leans in a doorway on about half the wide fronts and is inside at the first shot.
- Pigeons peck on some pavements and go up together at the first shot or when Rivet walks into them:
  the earliest warning the street gives. Drawn in code on the world canvas, so they pass under
  every fighter. They land about 6 s after the calm.
- Seed 1: 29 people out in the calm, 10 in the fight, 25 back at 31 s. Replay still identical.

## Cycle 5, 02:40: the first full contact sheet

- The city, same seed and place as the empty film: groups, a man leaning in a door, a passer-by,
  awnings. Block types in the gauntlet each look different, with faces in the office windows.
- Rain: umbrellas go up one after another over 1.5 s as it sets in; half are pale now so they show at
  night. The city's own crowd gets them too (about two walkers in three), read from the
  snapshot, closed near Rivet and dropped by anyone who runs.
- Faults found on film and changed: my awnings covered the heads of the people under them; people
  stood in back yards (now a road must run past); in the city's fight those without a door
  crouched at the wall throughout and read as casualties (now a front borrows a door of its row,
  or nobody stands there); pigeons and lying papers too heavy under the print.
- The pavement test caught a doorman behind a street prop.

## Cycle 6, 03:25: coming back is not a loop resuming

- Six people in ten now stop a few steps from the door when they come back out, a hand at the
  mouth, looking at where the shots came from, before they go back to what they did.
- [VOID, see cycle 11: no street life existed in either run] City hash proof, seed 1, `street_city` headless with a real fight (3 officers killed on foot) and
  separately a 40 s drive: the sim's state hash at every half second is the same with the life on
  and off, 49 of 49 and 81 of 81; final 66d82406ee3189ed. A second run with it off gives the same.
- The old man no longer sweeps with a broom and his cane at once; no window face right behind a head.
- Seen in that run, the same with the life off, so not this lane's: Rivet stands in the road after
  the fight and at 19.5 s is pushed east at 17 m/s for 80 m with no damage.
- The capture queue: 50 minutes of waiting for one slot so far.

## Cycle 7, 03:45: takes for the owner, and who can be taken for a target

- The director asked for takes. Saved from the films there are: the city still pair (seed 1, tick
  460, same camera, life off and on), the gauntlet arc (interim), a gauntlet still, the rain. The
  three-phase before/after pairs are queued; an hour of waiting for the capture slot ran out
  without one, and is queued again.
- Stepped through both fights frame by frame (a clip cannot be watched at speed from here). In
  the gauntlet foes are blue, outlined and on the road; bystanders brown, without the outline,
  behind the parapet, and gone 2 s after the first shot. In the city one stood touching Rivet,
  inside the claw's reach: people now keep 2.4 m from him (was 1.35), with a test.
- 03:45, the slot came: gauntlet pair filmed on one seed and camera (life off and on). Three faults
  seen and changed: in the city an officer fought inside the knot of bystanders, because they
  only ran at a bang (now a foe within 7 m of an open pavement empties it before any shot, and with
  one within 3 m nobody freezes first); everybody who came back looked from the same door in one
  brown pile (now from his own spot); papers drawn with two edges read as broken black letters.
- Reverted: the two-edge papers. The closed outline of the first version is back.

## Cycle 8, 04:40: both pairs filmed at 4b72dca18

- The capture queue was repaired at 03:53; the three films took under a minute each.
- Gauntlet, before and after on one seed and camera: calm, flinch, shutters, peek, people out and
  spread along the pavement. City, the same fight before and after: the pavement clears within
  about a second of the officer turning on Rivet, before the claw lands. For that second he
  still stands among them. The clip ended as the first came out, so it is queued with a longer tail.
- The dead man by the bench in the city clip is in the film with the life off too: the crowd sim's.
- [VOID, see cycle 11] Hashes at this commit with --n43=on, city fight, seed 1: 40 of 40 the same with the life on and
  off, final b6256b2d3e8c2804. The other lanes' code is not in this tree, so this is not a
  test of the ten together.
- Gates so far: unit --changed=int-n43 1451 passed, 0 failed, 1 skipped; scenarios 36 passed (at
  671dba290, before the last commit).
- Seen, not this lane's: a pedestrian the sim walks at 1.4 m/s is drawn lying on the pavement, with
  the life off as well; my umbrella floats over him in the rain still.

## Cycle 9, 04:50: the way out, and the half-size walkers

- The director, on city-arc.mp4: bystanders ran to a door behind the aiming officer. Everybody now
  picks among all doors of the row and the open corners of its buildings, straight or out along
  the kerb: never within 3 m of a fighter, never over the line between Rivet and the nearest
  foe, never ending nearer to the fight. While Rivet is wanted, officers on foot count as a fight
  about to start, so the pavement clears before one of them draws. Three tests. Not filmed yet.
- The pale walkers at half size off their shadow: on main too. HumanReact.post put the top-down
  cower (0.72 x the head's 0.86, about the hidden body) on the whole-figure card that
  StreetWalkerHit.shove had already placed; its exemption named flinch, stagger and shield only.
  With this lane's flag the card keeps its place and ducks a little about the boots, for the cower
  and the trip. Not filmed yet; whether the walker drawn lying down was the trip is open.
- hunt has the 80 m push (features/roam_fight, their flag).

## Cycle 10, 05:00: the film of cycle 9 says neither fault was gone

- City, seed 1, ticks 90 to 1277, on and off. Good: the man at the stand leaves round the hydrant,
  away from both; the shutters are down for the fight; life is back on the pavement by the end.
- Still wrong: the arguing pair runs along the wall to the shop door, right behind the officer.
  Every way out broke one rule for them (they stand between the wall and the line of fire), all
  broken rules cost the same, so the shortest won. Now coming close to a fighter costs most, and
  crossing the line well away from both costs half: out by the kerb. This departs from the
  director's "never cross the line": for somebody shut in between wall and line it is the
  only other way out. One more test.
- Still wrong: the startled walker has his size back but stands off his shadow. The hop moved the
  figure and not the shadow; the card now stays on the walker's own spot.
- Too many came back at the same moment out of one door: in the city the times are spread wider.
- None of these four edits is filmed yet.

## Cycle 11, 05:30: a proof of mine that proved nothing

- CORRECTION to cycle 6 and to 4b72dca18's check with --n43=on: the city hash proofs (49 of 49, 81
  of 81, 40 of 40) are void. World builds no city view in a headless run, so there was no street
  life in either half; two runs of the same thing agreed. Found because a new counter of
  bystanders near a gun read 0 on three seeds, calm included.
- What stands: the gauntlet's replay test, which steps a live StreetLife beside the recorded run.
- In its place: the next film runs the city windowed with the life on and off and keeps both logs,
  with the state hash each half second and the count of people within 2 m of a foe or on the line.
- The cower has its test (size, spot, duck; flag off still shrinks twice, as on main).

## Cycle 12, 05:35: the city's proof made so it cannot pass empty

- The director: correct the claim wherever it stands, accept the crossing exception with a named
  distance, city life off tonight if the windowed pair differs, no new features from here on.
- The void claim stands in this journal as committed by 671dba290 (49 of 49, 81 of 81) and
  8aeeb7cb0 (40 of 40); marked above. Not in decisions.md, frames.json or any commit message.
- test_street_life_city_replay: the real CityView with the life mounted by its own hook against
  the same world with nothing drawn, ten seconds, police called at four. It fails when no
  StreetLife was built, nobody was out or nobody ran. The gauntlet's test asserts its people first.
- street_city logs an error when the flag is on and no StreetLife exists.
- StreetRoute.CROSS_PX, 2.4 m: how far from Rivet and the foe the line may be crossed; tested.

## Cycle 13, 05:50: the windowed pair, and a man on the wall

- Film of 05:33, 71e24a8ea, seed 1, windowed with the life on and off, kept logs: 42 of 42 state
  hashes at every half second the same through the fight (2 officers killed). This time the life
  was there: its counters read 146 person-ticks in the on run.
- The group now leaves along the kerb, clear of the officer: 6 person-ticks within 2 m of a foe and
  140 on the line, all between 3.0 and 4.5 s, while the officer walks up to people who are
  already going. The startled walkers keep their size and stand on their shadow.
- New fault, mine: a man who fled round the corner came back slantwise over the shop's front. Ways
  out are now entered and left by the pavement straight before them. One more test.
- The city replay test did its job on its first run: it refused to pass because nobody had run
  (its shot was wiped before anyone heard it). It now reports a landed blow, as a fight does.

## Cycle 14, 06:15: the last city take, and the gates

- The proof goes red when the city view does not mount the life (mount line taken out for one run:
  "a StreetLife was built and stepped with the sim", 0 against 300), then put back.
- Film of 2339991e2, city, seed 1: the man comes round the corner, down beside the wall and along the
  pavement. The group leaves by the kerb. 42 of 42 state hashes equal to the run with the life
  off, a StreetLife present on every line. 6 person-ticks within 2 m of a foe, 140 on the line.
- Seen and left: people come back to stand beside the dead officer as if he were not there.
- hunt, round 4 (05:47), with 71e24a8ea among the ten lanes' heads: nothing for this lane.
- Scenarios --changed=int-n43 on 2339991e2: 39 passed.
- Unit --changed=int-n43 on 2339991e2: 2597 passed, 0 failed, 1 skipped. Lint: all 23 checks.
- The gauntlet block filmed again at 2339991e2 against the approved clip, six moments side by side: the
  same arc; one bystander is indoors a little sooner. The approved clip stays in the owner's folder.
