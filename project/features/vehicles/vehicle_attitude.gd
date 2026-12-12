class_name VehicleAttitude
extends RefCounted
## Night n39 (render only, under CarsN39.on()): the drawn heading of a service car leans into its
## corner. While the tyres hold, the nose is drawn up to LEAN_RAD further into the turn (the wheel
## times the speed share), eased per drawn frame, so a gripping car shows a little attitude and
## weight instead of turning as one rigid arrow; in a slide the real slip angle shows and the
## lean eases out. The hull, the skid marks and the sim keep the true heading.

const LEAN_RAD: float = 0.105
const FULL_V: float = 14.0
const EASE: float = 0.18

var _lean: Dictionary[int, float] = {}


## The heading to draw `b` with this frame (advances its ease).
func head_for(b: VehicleBody) -> Vector2:
	var want: float = 0.0
	if not b.sliding and b.state != VehicleBody.State.WRECK:
		var vf: float = b.vel.dot(b.head)
		want = b.wheel * LEAN_RAD * clampf(vf / FULL_V, -1.0, 1.0)
	var a: float = _lean.get(b.id, 0.0)
	a += (want - a) * EASE
	_lean[b.id] = a
	return b.head.rotated(a) if absf(a) > 1e-4 else b.head


## The lean of car `id` in radians (tests).
func lean_of(id: int) -> float:
	return _lean.get(id, 0.0)
