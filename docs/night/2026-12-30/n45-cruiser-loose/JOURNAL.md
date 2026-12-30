# n45 cruiser-loose: journal

**Seen first** (`cruiser_loose_probe`, 30 chases by car, `--n45=on`, this switch off): hunting cruisers kept to one spot for 2.5 s and more
48 times, 246 s of the 1360 s they hunted (18 %). In 15 of them (93 s, **6.8 %**) none of six held sticks took the car 3 m away. That is
over the brief's two in a hundred, so the work went on.

**The worst thing:** in the other 33 a stick would have freed it, but a cruiser's driver has no reverse at all. With its nose on a parked
car it stands on the gas until Rivet is 110 m away and it is taken off the street. The hull alone would not have helped much.

**What will be different:** a cruiser that has hit something steams for its 1.8 s as before, backs out, goes round and hunts on. One can tell
by the same count: 0 held, and stays hardly longer than the stall.

## Errors of mine on the way
- The first count said 0.2 % held, which would have ended the work. The probe had given the cruiser's copy Rivet's new hull. With the
  cruisers' own six points it is 6.8 %.
- I changed scripts while a run was still loading and threw that half of the count away.

## Two ways of backing out, same seeds
1. *Reverse with the wheel over until the road ahead is open for 9 m.* Seeds 1 to 15: held 6 to 0, stays 116 s to 80 s. It lost: watched
   tick by tick (seeds 4, 7, 15) it backed out well, aimed at the same point through the same parked cars, hit them at 5 m/s and stalled again.
2. *Look first* (`VehicleWayOut`): where would each of the six sticks bring the nose onto an open line, and which line is nearest to where it
   wants to go? Then it drives 7 m down that line before the hunt has the wheel again. Kept.

## Mended on the way (each seen in a cruiser watched tick by tick)
- "Stuck" was judged by speed; one ground at 1.2 m/s against another cruiser for 5 s. Now by ground covered.
- The look ahead sampled wider than a post is thick and called a shut way open. Now under a metre.
- It sometimes tried gas with its nose still on the thing. Now reverse always comes first.

## Did it hold
- "0 held": on seeds 1 to 30 yes, on 31 to 60 two were left (34, 45), both between his stopped car, a wall and the second cruiser.
- "Stays hardly longer than the stall": mostly. The longest is 5.8 s (before: 12.6 s); some crash a second time and stall again.
- The film scene with its camera on the cruiser never left Rivet. It is taken out; there is no film.

## Round two, 17:58 to 18:43
- The film scene works now: `CollectCallView.city_lean_m` moves the camera; `kick_px` is rewritten every frame.
- Seen: it turns nearly on the spot (radius 2.3 m), and the drawn view swaps in one tick (1225 to 1226).
- Tried 45 % of the lock first: a better arc on film (radius 4.2 m), 0 held on seeds 1 to 30, but my own unit test went red (two tries, not past the block). Taken back.
- Cruisers in each other: traced seeds 8 and 14. Both go in forwards, beside a standing police car. Not the reversing.

## Round three, 18:57 to 20:07
- The worst thing: all pairs of police cars in each other but the street's own are a hunter and one of the STREET's cars; the hunters' distance rule never saw those.
- Straight back, then 45 % of the wheel: my test red until the open line was made as much longer as the car had gone back; then green, first try.
- Standing cars only: 9 pairs to 3, but 27 s (seed 10, both drove into one place). With the street's slow ones and a look straight ahead when close: 1 pair, 1.4 s.
- Along a kerb a car does not go where its wheel says (seed 15): the arc alone called it free.
- Seed 2 has another course now; seeds 5 and 21 are the crashes both sides share.

## Round four, 21:10 to 21:45
- The old lamps sat at one distance behind `b.pos`; the drawing is a tilted card whose tail lies elsewhere at every heading. The lenses are amber in the art, so they are measured there.
- The taxi's paint is amber too, and an ambulance side marker was first taken for a lamp: rules tightened, looked at on an overlay.
- The glow is only drawn behind the drawing's end; the pair sits 22 px either side of the axis (30 put one glow on the flank in slanted views).
- Seed 21 did not come to the house front any more after the merge; with tonight's three new simulation switches off the hashes are round three's again.
