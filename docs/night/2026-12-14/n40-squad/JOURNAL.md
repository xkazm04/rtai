# n40 squad: JOURNAL

Lane: group tactics for the existing street kinds and the police. Flag `--squad-n40` (row `squad_n40`,
lane n40-squad, off, sim true); also on under `--n40=on`; an explicit `--squad-n40=off` wins. Worktree
`gtai-wt/n40-squad`, branch `n40-squad`, cut from `int-n40` (`af74b436e`).

## Design note (00:50)

What I saw (gauntlet, bot `average`, seed 39, `--n40=on`, wave 2 take `build/n40/base_w2_s39.mp4`):
- The parked street cars (sedan at the south kerb, taxi at the plaza's north-east corner) are scenery.
  Over 20 s of wave 2 no cop goes near either car. The wave fights on the plaza round the kiosk and
  the barricades. A car is a `cover_low` prop like a crate row, and a cop seeks cover only within 8 m,
  so a car at the kerb 10 m off is never picked. If one were picked, a cop behind it could not shoot:
  a low car stops rounds both ways, so "cover" means hiding and walking out to peek.
- n39's still-weak list stands: the turtle's east front knots at the barricades; the turret stands and
  sweeps; the riot wall's wait is silent.
- Free roam: the city cops are native sim bodies; the roam lane opens a fight pocket tonight. Any
  `ArenaSquad` it builds already gets `SquadTactics` under `--n40=on` (n39 is implied).

Worst three a player would notice: (1) the cars do nothing in a fight; (2) the turtle knot; (3) the
foot cops in roam (depends on what the roam lane lands; checked later from its branch, read only).

Approaches weighed for the cars. (a) Treat every low prop as fire-over cover: changes the barricade
fights everywhere (the turtle, quest 1), too wide for one night. (b) Corner peeks (stand at the
bonnet's corner with a clear line): no wall change, but reads like the generic peek. (c) Chosen: the
car is special cover. A cover seeker reaches a car from farther (14 m), two men per car at the bonnet
and boot ends of the far side; a man hugging his car sees Rivet over it and his rounds pass over that
one car (Rivet's rounds at him still stop at the car); the token holder at a car stays and fires over
the bonnet instead of walking out; when Rivet comes round the car the holder keeps the car between
them and his car-mate comes round the other end. All behind the flag, new files in my row, one-line
hooks in `arena_squad.gd` (sight) and `arena_dodges.gd` (the round passes over the car it was fired
over).

## Cycle 1 (00:50-01:50): the parked cars as cover

What the code said (verified before building, and it named a different cause than I assumed):
- Cover seeking is rare in a gauntlet wave: n34 lets ~90 % of the gunmen hold a token, and a token
  holder never seeks cover. A hook in `SquadMind._plan`'s cover pick ran 44 times in 4 waves (1 car).
  Reverted; the car became a squad ORDER instead (`SquadCars.order`, after the n39 orders).
- The patrol cop's own peek signature is off by default (`squad.signature` lists other kinds), so a
  hook in `FoeSigPeek.pick` did nothing. Reverted.
- The kerb cars stand flush with the street's walkable edge (pit bounds y +-5.55, car to 5.65): the
  far long side is the wall. Only the far END of a car hides a man, from a Rivet up or down the
  street. My first spot rule offered the end only when Rivet was more than 11 m along; now the far
  long side's two spots and the far end's one are all offered and the street keeps what hides.
- A man at the end spot after separation stood 1.0 m off the box; HUG_M 0.9 -> 1.2, and the line's
  restart past the car 0.45 -> 0.6 m (the route map's slab is the box grown 0.44).
- A man who walked there in COVER motion got the generic cover peek: his token ended after 0.8 s,
  before the gun's next round (one per ~90 armed ticks). He now walks there as FLANK and fights from
  the spot as ENGAGE; his token runs out as a strafer's does.

Gauge (seed 39, bot average, 4 waves, `--n40=on`): car takes 1 -> 9, ticks standing at a car 0 -> 373,
rounds fired over a car 0 -> 10. Modest: cars are 2 per 30 m segment and the fight moves fast.

## Cycle 2 (01:30-): the turtle answered by feet (SquadTurtle)

Cause, from the code: round a Rivet who stands behind his guard, the patrol cops sit at the
barricades in front of it (sticky cover) and their rounds go into the guard's arc (the guard is
directional: `PlayerGuard._in_arc`, GuardTuning.arc_deg). n39 round 3 released those holds and the
men stood a few metres out at the same bearings (their brain re-picked the nearest cover). So this is
an ORDER, not a release: once he has stood 0.8 s with the guard up, up to two gunmen at a time that
stand in front of the guard (half arc + 25 degrees) within 16 m run round him on their own side to a
spot 35 degrees off straight behind him, 9 m out, by the arc (never through him). Traced and fixed:
the back read every tick ran away from the runner (the guard turns to the nearest man, often the
runner): the back is now fixed when he is sent; a back 9 m out across the street was the wall: the
goal is pulled into the street; runs of 5 s were too short for a half circle: 8 s, arc cut in to 9-11 m.
Seed 39 turtle gauge (4 waves): foes on both sides while he stands 9 / 14 / 19 m 0.522 / 0.729 / 0.920
-> 0.615 / 0.737 / 0.949 (first look; three seeds A/B next).

Turtle A/B, 3 seeds (39, 7, 2026) x 4 waves, `--turtle=stand --rivet-floor=30`, `--n40=on` with
`--squad-n40=off` (n39) against on (cars + turtle runs together; the runs part at wave 1):
- foes on both sides while he stands, 9 / 14 / 19 m: 0.444 / 0.713 / 0.894 -> 0.510 / 0.682 / 0.890;
- new column (`dev/n40_squad/gauge_behind.gd`): of the armed foes within 14 m that see him, the share
  outside his guard's 120 degree arc: 0.562 -> 0.602; turtle ticks with anyone behind: 0.769 -> 0.761;
- runs sent 117, arrived 5 (the pilot turns to the nearest man every 0.4 s, and a runner on his arc
  is often the nearest: he turns to the runner, the knot is then behind him).
Per seed it swings both ways (seed 39 behind 0.620 -> 0.577, seed 7 0.561 -> 0.646). Modest and
inside the scatter of diverging runs. The film decides (below).

Film (seed 39, wave 1, `--turtle=stand`, the same 18 s from tick 330, n39 | n40):
`gtai-masters/n40/squad/02_turtle_before_after_s39.mp4`, still `02_turtle_before_after_13s.png`. Before:
at 14 s three men west of him, a knot of eight east at the barricade. After: at 14 s three or four west
behind the barrels and the sedan, one close north-west, the east knot five. A visible split, not a
circle; he loses health faster while he stands (45 against 55 at 14 s). Kept.

## Cycle 3 (02:05-): the rocket waits for a mate to clear its flight (SquadRocketHold)

n39's next item: rockets crossed a living mate in flight 43 % of the time. Cause (verified): the lane is
checked only when the windup starts (`FoeRocket.step`), the windup is long and the rocket slow; nothing
checks at the launch. Now at the end of the windup the trooper keeps aiming one tick at a time while a
mate is on the ray or walks into it before the rocket passes (`SquadLanes.on_ray`, the turret's lead);
after 0.75 s he lowers the launcher (no round) and the token goes. One hook line in `foe_rocket.gd`.
