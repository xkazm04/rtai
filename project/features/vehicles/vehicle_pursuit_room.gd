class_name VehiclePursuitRoom
extends RefCounted
## n45 (sim, --cruiser-loose-n45): a police car that stands is solid for a hunting cruiser. The pack
## keeps its distance to its own (VehiclePursuitGap) and the street's police cars keep theirs
## (chase-clean's CruiserRoom), but a hunter knew nothing of a street police car, and what it hits
## there does not push it out again: it drove into the gap beside one and stood in it. Here it
## looks along the arc its wheel takes, as far as it needs to stop, and brakes while there is still
## air between the two; it never brakes on its way out. One of the street's that drives slowly
## counts where it will be by then. Then it goes round (VehiclePursuitBack).
## Sums, products and roots only: a replay reproduces it.

## Half a cruiser as it is drawn, and the air left between two.
const HALF: Vector2 = Vector2(2.43, 1.05)
const AIR_M: float = 0.25
const STANDS_MPS: float = 2.0
const REST_MPS: float = 0.5  ## any other car counts only while it stands
const SLOW_MPS: float = 8.0  ## a street police car slower than this counts too, as it drives
## This near it looks straight ahead as well: along a kerb a car does not go where its wheel says.
const BESIDE_M: float = 0.6
const BRAKE_MPS2: float = 12.0
const LAG_S: float = 0.1
const STEP_M: float = 0.5
const CREEP_MPS: float = 0.4


## The stick in `d` for cruiser `b`, braked in time for a police car that stands in its way; `all`:
## for any car that does (--chase-bites-n45, on its way to a place round Rivet).
static func ease(
	d: VehiclePursuitDrive, b: VehicleBody, svc: VehicleService, all: bool = false
) -> void:
	var vf: float = b.vel.dot(b.head)
	var way: float = signf(vf) if absf(vf) > CREEP_MPS else signf(d.throttle)
	if way == 0.0 or d.handbrake:
		return
	var v: float = absf(vf)
	var reach: float = v * v / (2.0 * BRAKE_MPS2) + v * LAG_S + STEP_M
	var near: PackedVector2Array = _near(b, svc, reach + HALF.x * 2.0 + SLOW_MPS, all)
	if near.is_empty():
		return
	var turn: float = _yaw(b, d.steer, v) * way
	for k: int in range(0, near.size(), 3):
		var car: PackedVector2Array = near.slice(k, k + 3)
		var on: Vector3 = Vector3(reach, way, air(b.pos, b.head, car[0], car[1]))
		if _shut(b, car, on, turn) or (on.z < BESIDE_M and _shut(b, car, on, 0.0)):
			d.throttle = -way if v > CREEP_MPS else 0.0
			return


## The police cars near `b` that stand, and the street's slow ones: place, heading and velocity,
## three entries a car. `all`: every car that does, but Rivet's.
static func _near(
	b: VehicleBody, svc: VehicleService, reach: float, all: bool = false
) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, reach)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var least: float = SLOW_MPS if recs[r + 1] > 0.5 else (REST_MPS if all else 0.0)
		if recs[r + 6] < least:
			var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
			out.append_array([Vector2(recs[r + 2], recs[r + 3]), head, head * recs[r + 6]])
	for o: VehicleBody in svc.cars:
		var counts: bool = o != b and o != svc.driving and (all or o.art == VehiclePursuit.ART)
		if counts and o.speed() < STANDS_MPS and o.pos.distance_to(b.pos) < reach:
			out.append_array([o.pos, o.head, Vector2.ZERO])
	return out


## Metres of air between two cars that stand so (under 0: how deep they are in each other).
static func air(at: Vector2, head: Vector2, o_at: Vector2, o_head: Vector2) -> float:
	var to: Vector2 = o_at - at
	var c: float = absf(head.dot(o_head))
	var s: float = absf(head.cross(o_head))
	var along: float = HALF.x + HALF.x * c + HALF.y * s
	var across: float = HALF.y + HALF.x * s + HALF.y * c
	var out: float = maxf(absf(to.dot(head)) - along, absf(to.cross(head)) - across)
	out = maxf(out, absf(to.dot(o_head)) - along)
	return maxf(out, absf(to.cross(o_head)) - across)


## The turn (radians, clockwise) a metre of road brings with the wheel at `steer`.
static func _yaw(b: VehicleBody, steer: float, v: float) -> float:
	var tu: VehicleTuning = VehicleTuning.active()
	var rate: float = b.profile.steer_rate * minf(1.0, v / tu.steer_full_v)
	rate = minf(rate, tu.grip_yaw * b.profile.grip / maxf(v, 1.0))
	return (steer + b.wheel) * 0.5 * rate / maxf(v, 1.0)


## Within `on`.x metres, driving `on`.y (1 on, -1 back) and turning `turn` a metre, it comes nearer
## to `car` than AIR_M, and nearer than the `on`.z it has now.
static func _shut(b: VehicleBody, car: PackedVector2Array, on: Vector3, turn: float) -> bool:
	var at: Vector2 = b.pos
	var head: Vector2 = b.head
	var step: Vector2 = car[2] * (STEP_M / maxf(b.speed(), 1.0))
	var gone: float = 0.0
	while gone < on.x:
		gone += STEP_M
		head = (head + Vector2(-head.y, head.x) * turn * STEP_M).normalized()
		at += head * STEP_M * on.y
		var left: float = air(at, head, car[0] + step * (gone / STEP_M), car[1])
		if left < AIR_M and left < on.z - 0.02:
			return true
	return false
