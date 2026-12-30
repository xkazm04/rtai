# n45 together: journal

**Note, 09:24.** Seen first: with every switch on, two pieces trip the game where they meet. The boss wave of the street
(`--gauntlet-boss=on`, the only place torque-walls and street-wrecks meet) writes a script error in walk-in's code, and three
thrown wrecks with Torque in the gap hold Rivet for good. The second is the worst: a player is locked in and can do nothing.
Different afterwards: Rivet goes over a thrown wreck as he goes over a parked car. One can tell by running at it and rolling.

- 09:28 staged pockets (`pocket_probe --part=staged`): Torque held in the mouth, no way out by walking, rolling, dashing or clawing.
- 09:30 script error `squad_walk_in_berths.gd:38`, gauntlet seed 205, boss wave: Torque has no row in the roster.
- 09:36 real fights, seeds 206 to 210: no pocket closed by wrecks. The first version of the probe said "14 s shut in", which was
  its own fault: he walked 5 m meanwhile. It now takes the game's own step.
- 09:40 the vault: 18 of 18 staged pockets left in 0.55 s, turned or square, Torque in the mouth or not.
- 09:52 the hoop is void (owner, 09:38). Everything above was seen on 4e787f6f6 with the hoop on; none of it concerns the hoop.
