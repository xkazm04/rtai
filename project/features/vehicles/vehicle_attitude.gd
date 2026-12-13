class_name VehicleAttitude
extends RefCounted
## Night n39 (render only, under CarsN39.on()): the drawn heading of a service car leans into its
## corner. While the tyres hold, the nose is drawn up to LEAN_RAD further into the turn (the wheel
## times the speed share), eased per drawn frame, so a gripping car shows a little attitude and
## weight instead of turning as one rigid arrow; in a slide the real slip angle shows and the
## lean eases out. The body also rides its wheels: it nods toward the nose under the brake and
## sits back when it pulls away (the card is moved, its shadow is not). The hull, the skid
## marks and the sim keep the true heading and place.

const LEAN_RAD: float = 0.105
const FULL_V: float = 14.0
const EASE: float = 0.18
const DIVE_M: float = 0.2
const SQUAT_M: float = 0.12
const DIVE_G: float = 14.0
const DIVE_EASE: float = 0.22

var _lean: Dictionary[int, float] = {}
var _drawn: Dictionary[int, Vector2] = {}
var _dive: Dictionary[int, float] = {}
var _was_vf: Dictionary[int, float] = {}


## The heading to draw `b` with this frame (advances its ease).
func head_for(b: VehicleBody) -> Vector2:
	var want: float = 0.0
	if not b.sliding and b.state != VehicleBody.State.WRECK:
		var vf: float = b.vel.dot(b.head)
		want = b.wheel * LEAN_RAD * clampf(vf / FULL_V, -1.0, 1.0)
	var a: float = _lean.get(b.id, 0.0)
	a += (want - a) * EASE
	_lean[b.id] = a
	_drawn[b.id] = b.head.rotated(a) if absf(a) > 1e-4 else b.head
	return _drawn[b.id]


## The heading head_for() last gave `b` (its own before the first).
func drawn(b: VehicleBody) -> Vector2:
	return _drawn.get(b.id, b.head)


## How far the body of `b` is drawn off its wheels this frame, in m (advances its ease): toward
## the nose under the brake (DIVE_M at DIVE_G m/s2 of slowing; a crash is a full nod), back onto
## the tail when it pulls away (SQUAT_M at most). The speed change is read per drawn frame.
func shift_for(b: VehicleBody) -> Vector2:
	var vf: float = b.vel.dot(b.head)
	var slowing: float = (_was_vf.get(b.id, vf) - vf) * SimClock.TICK_RATE
	_was_vf[b.id] = vf
	var want: float = clampf(slowing / DIVE_G, -SQUAT_M / DIVE_M, 1.0) * DIVE_M
	if b.state == VehicleBody.State.WRECK:
		want = 0.0
	var s: float = _dive.get(b.id, 0.0)
	s += (want - s) * DIVE_EASE
	_dive[b.id] = s
	return b.head * s


## The lean of car `id` in radians, and its dive in m (tests).
func lean_of(id: int) -> float:
	return _lean.get(id, 0.0)


func dive_of(id: int) -> float:
	return _dive.get(id, 0.0)
