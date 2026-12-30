class_name VehiclePursuitRoom
extends RefCounted
## n45 (sim, --cruiser-loose-n45): a police car that stands is solid for a hunting cruiser. The pack
## keeps its distance to its own (VehiclePursuitGap) and the street's police cars keep theirs
## (chase-clean's CruiserRoom), but a hunter knew nothing of a street police car, and what it hits
## there does not push it out again: it drove into the gap beside one and stood in it. Here it
## looks along the arc its wheel takes, as far as it needs to stop, and brakes while there is still
## air between the two; it never brakes on its way out. Then it goes round (VehiclePursuitBack).
## Sums, products and roots only: a replay reproduces it.

## Half a cruiser as it is drawn, and the air left between two.
const HALF: Vector2 = Vector2(2.43, 1.05)
const AIR_M: float = 0.25
const STANDS_MPS: float = 2.0
const BRAKE_MPS2: float = 12.0
const LAG_S: float = 0.1
const STEP_M: float = 0.5
const CREEP_MPS: float = 0.4


## The stick in `d` for cruiser `b`, braked in time for a police car that stands in its way.
static func ease(d: VehiclePursuitDrive, b: VehicleBody, svc: VehicleService) -> void:
	var vf: float = b.vel.dot(b.head)
	var way: float = signf(vf) if absf(vf) > CREEP_MPS else signf(d.throttle)
	if way == 0.0 or d.handbrake:
		return
	var v: float = absf(vf)
	var reach: float = v * v / (2.0 * BRAKE_MPS2) + v * LAG_S + STEP_M
	var stood: PackedVector2Array = standing(b, svc, reach + HALF.x * 2.0 + 1.0)
	if stood.is_empty() or not _shut(b, stood, reach, way, _yaw(b, d.steer, v)):
		return
	d.throttle = -way if v > CREEP_MPS else 0.0


## The police cars near `b` that stand: place and heading, two entries a car.
static func standing(b: VehicleBody, svc: VehicleService, near: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, near)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5 and recs[r + 6] < STANDS_MPS:
			out.append_array([Vector2(recs[r + 2], recs[r + 3]), Vector2(recs[r + 4], recs[r + 5])])
	for o: VehicleBody in svc.cars:
		var police: bool = o != b and o != svc.driving and o.art == VehiclePursuit.ART
		if police and o.speed() < STANDS_MPS and o.pos.distance_to(b.pos) < near:
			out.append_array([o.pos, o.head])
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


## Within `reach` metres on this arc it comes nearer than AIR_M to one of `stood`, and nearer than
## it is now.
static func _shut(
	b: VehicleBody, stood: PackedVector2Array, reach: float, way: float, yaw: float
) -> bool:
	for k: int in range(0, stood.size(), 2):
		var now: float = air(b.pos, b.head, stood[k], stood[k + 1])
		var at: Vector2 = b.pos
		var head: Vector2 = b.head
		var gone: float = 0.0
		while gone < reach and now < reach + AIR_M:
			gone += STEP_M
			head = (head + Vector2(-head.y, head.x) * yaw * STEP_M * way).normalized()
			at += head * STEP_M * way
			var left: float = air(at, head, stood[k], stood[k + 1])
			if left < AIR_M and left < now - 0.02:
				return true
	return false
