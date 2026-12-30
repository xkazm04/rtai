# n45 car-loose: journal

**Seen first** (`car_loose_probe`, 30 chases, `--n45=on`, switch off): Rivet's car kept to one spot for 2.5 s and more 23 times, 139 s
in all. Each time the chase was played again to 2 s into it, and gas and reverse were held for 2 s, each with left, straight and right.
**13 of the 23 (90 s) no stick could leave.** The other 10 were the bot's: some stick took the car 3 m and more away.

**The worst thing:** all 13 look alike, and no other vehicle holds him in any of them. His car is caught in the solid cells of a kerb car or
a prop: the nose through the metre between two parked cars, a corner sunk in one, or simply head-on into a van (seed 29), and reverse
does not bring it back.

**What will be different:** a crash stops him or turns him aside, and gas or reverse always takes him away. One can tell by the same
count: 0 held.

## The cause (the brief's guess is half right)
`VehicleContacts.hull` asks six points of the car whether they are in a solid metre and pushes each out over the *nearest* edge of that
metre. That edge can lead into the next metre of the same parked car, so the push goes deeper in; and what stands between two points is
not seen at all. Once inside, left pushes right, right pushes left, and every way out is taken for a new crash.

## The mend
`VehicleHull`: Rivet's car meets those metres as one whole box. Only an edge with open ground before it pushes, and a step that would end
inside something is not made, so the way he came always stays open. Bounce, damage and the spin off a wall are the old formulas.

Not built: parked cars that give way when rammed. They belong to the city's chunks (drawn, stamped and hashed there), outside this lane,
and after the hull no held case was left that would need it. So there was no second way to compare with on film; that is a gap.

## Did it hold
- "0 held": yes. Seeds 1 to 30: 13 to 0. Seeds 31 to 60, never looked at while building: 0 of 14 stays held.
- Not expected: the first form already gave this; the later tidying changed no state hash of the 30 chases.
- Seen in the film: a hunting cruiser wedges in the very same gap (seed 2, on). It still has the old six points, because the police were
  to stay as they are.
