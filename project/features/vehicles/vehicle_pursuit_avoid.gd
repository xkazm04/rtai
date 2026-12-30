class_name VehiclePursuitAvoid
extends RefCounted
## Night n39 (sim, under CarsN39.on()): a hunting cruiser picks its way through what is on the
## road. It rates three lines (straight on, a lane's width to either side) by the seconds each
## stays free: every other car is carried forward on its own velocity with the room its turned
## hull takes, so one driving ahead at the same speed is no obstacle and a queue is; solid cells
## shut a side line too (it never swerves into a wall). It takes the wheel toward the best
## line, and brakes when the best has less time left than it needs to come down to traffic's
## speed (BRAKE_S and a second per SHED m/s above SLOW_MPS; it lifts LIFT_S before that).
## Round 1's cruisers drove into the backs of traffic (170 hp a chase on their own); the first
## round-2 build braked for every car and fell 100 m behind. Sums and products only: a replay
## reproduces it.

const LINES: Array[float] = [0.0, 2.4, -2.4]
const FREE_CAP: float = 2.5
const BRAKE_S: float = 0.4
const LIFT_S: float = 0.5
const SLOW_MPS: float = 8.0
const SHED: float = 14.0
const STRAIGHT_BONUS: float = 0.3
const SWERVE: float = 0.65
const MIN_MPS: float = 4.0
const REACH_M: float = 8.0
const STEP_S: float = 0.25


## The stick (steer, throttle) of cruiser `b` after traffic: `stick` itself when the way is clear.
static func around(b: VehicleBody, svc: VehicleService, stick: Vector2) -> Vector2:
	var v: float = b.speed()
	if v < MIN_MPS:
		return stick
	var others: PackedVector2Array = _others(b, svc, REACH_M + v * FREE_CAP)
	var kerb: bool = CarsN40.on()  # n40: props and parked cars on every line, at the hull's width
	var best: float = -1.0
	var left: float = 0.0
	var pick: float = 0.0
	for off: float in LINES:
		var bonus: float = STRAIGHT_BONUS if off == 0.0 else 0.0
		if FREE_CAP + bonus <= best:  # n45: nothing on a side line beats a clear road ahead
			continue
		var t: float = free_s(b, svc, off, others, kerb)
		if t + bonus <= best:  # and what stands on the kerb only shortens it
			continue
		if kerb and (off != 0.0 or absf(stick.x) < VehiclePursuitSense.STRAIGHT_STEER):
			t = minf(t, VehiclePursuitSense.open_m(b, svc, off, v * t) / v)
		if t + bonus > best:
			best = t + bonus
			left = t
			pick = off
	if pick != 0.0:
		stick.x = clampf(stick.x + signf(pick) * SWERVE, -1.0, 1.0)
	if left >= FREE_CAP:
		return stick
	# the faster it goes, the sooner it must brake for a road that is shut (traffic does SLOW_MPS)
	var need: float = BRAKE_S + maxf(v - SLOW_MPS, 0.0) / SHED
	if left < need:
		stick.y = minf(stick.y, -1.0)
	elif left < need + LIFT_S:
		stick.y = minf(stick.y, 0.0)
	return stick


## Seconds until the line `off` m to the right of `b`'s nose is shut (FREE_CAP = clear).
static func free_s(
	b: VehicleBody, svc: VehicleService, off: float, others: PackedVector2Array, kerb: bool = false
) -> float:
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var v: float = b.speed()
	var free: float = FREE_CAP
	for k: int in range(0, others.size(), 3):
		var rel: Vector2 = others[k] - b.pos
		var a: float = rel.dot(b.head)
		if a < 1.0:
			continue
		var h: Vector2 = others[k + 2]
		var half_a: float = absf(h.dot(b.head)) * 2.3 + absf(h.dot(right)) * 0.95 + 2.5
		var half_l: float = absf(h.dot(right)) * 2.3 + absf(h.dot(b.head)) * 0.95 + 1.1
		var da: float = others[k + 1].dot(b.head) - v
		var dl: float = others[k + 1].dot(right)
		var t: float = 0.0
		while t < free:
			if absf(a + da * t) < half_a and absf(rel.dot(right) + dl * t - off) < half_l:
				free = t
			t += STEP_S
	if off == 0.0 or kerb:
		return free  # straight on, walls are the trail's business (n40: the caller walks the hull)
	var s: float = 3.0
	while s < v * free:
		var p: Vector2 = b.pos + b.head * s + right * off
		if svc.world.solid(p.x, p.y):
			return s / v
		s += 2.5
	return free


## Every car near `b` but Rivet's and itself: pos, vel, head triples (sim traffic, then the
## service's wrecks, parked cars and other cruisers).
static func _others(b: VehicleBody, svc: VehicleService, reach: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, reach)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		out.append_array([Vector2(recs[r + 2], recs[r + 3]), head * recs[r + 6], head])
	for o: VehicleBody in svc.cars:
		if o != b and o != svc.driving and o.pos.distance_to(b.pos) < reach:
			out.append_array([o.pos, o.vel, o.head])
	return out
