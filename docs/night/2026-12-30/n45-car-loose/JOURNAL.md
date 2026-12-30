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
