class_name SquadSpin
extends RefCounted
## n39 squad, round 2: the turtle case. Slots hold still round a Rivet who moves, and that is
## right: he sees a ring that keeps its shape. Round a Rivet who STANDS (behind his guard, in
## a corner) a ring that holds still is a firing line he can face down, where the old id-parity
## orbit at least smeared everyone round him. So after STILL_PLANS plans of him standing the
## whole ring of slots turns round him at a cop's strafing pace: nobody stays in front of the
## guard, and the gap behind him is walked into. It stops the plan he moves again.

const STILL_MPS: float = 0.6
const STILL_PLANS: int = 4
## Radians a plan (SquadSlots.PLAN_TICKS): 1.5 m/s on a 9 m ring.
const TURN_RAD: float = 0.034

var turned: float = 0.0
var _still: int = 0


## Once a plan: `open` (SquadSlots.open_bearings) turned by the ring's angle so far.
func turn(open: PackedFloat32Array, pit: EnemyPit) -> PackedFloat32Array:
	_still = _still + 1 if pit.rivet_vel.length() < STILL_MPS else 0
	if _still > STILL_PLANS:
		turned = fposmod(turned + TURN_RAD, TAU / SquadSlots.DIRS)
	for i: int in open.size():
		open[i] += turned
	return open
