class_name VehiclePursuitGap
extends RefCounted
## d40 (sim, under CarsN40.on()): a hunting cruiser does not drive into the back of another. With
## the side-street flank the pack runs two cruisers on his line more often, and cruiser-on-cruiser
## losses rose from 4 to 25 hp a chase (ten bot chases each): the one behind closed at 5-9 m/s on
## the one ahead (braking for a corner, or crashed) and the avoid swerved instead of braking. Here,
## with another hunting cruiser ahead in its lane and nearer than Rivet, it keeps GAP_M plus HEAD_S
## of its speed as headway while it closes: inside that, no throttle; inside half of it, full brake.
## Sums and products only: a replay reproduces it.

const LANE_M: float = 2.4
const GAP_M: float = 7.0
const HEAD_S: float = 0.7
const LOOK_M: float = 40.0
const LINE_M: float = 6.5  ## n45: two that stop in a line: centre to centre


## `throttle` for cruiser `b`, capped by the cruiser ahead of it (unchanged without the flag).
static func ease(b: VehicleBody, pu: VehiclePursuit, svc: VehicleService, throttle: float) -> float:
	if not CarsN40.on():
		return throttle
	var vf: float = b.vel.dot(b.head)
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var him: float = INF if svc.driving == null else (svc.driving.pos - b.pos).dot(b.head)
	var out: float = throttle
	for id: int in pu.cars:
		var o: VehicleBody = VehiclePursuit.body(svc, id) if id != b.id else null
		if o == null:
			continue
		var rel: Vector2 = o.pos - b.pos
		var a: float = rel.dot(b.head)
		if a <= 0.0 or a > minf(LOOK_M, him) or absf(rel.dot(right)) > LANE_M:
			continue
		if vf - o.vel.dot(b.head) <= 0.0:
			continue  # it is not closing
		var want: float = GAP_M + vf * HEAD_S
		if a < want * 0.5:
			out = -1.0
		elif a < want:
			out = minf(out, 0.0)
	return out


## n45 (--they-come-n45): the most `b` may drive to stop behind the hunting car ahead of it in its
## lane, on `brake` m/s2. One that has got stuck far from `goal` does not count: it goes round it.
static func most_mps(
	b: VehicleBody, pu: VehiclePursuit, svc: VehicleService, goal: Vector2, brake: float
) -> float:
	var most: float = INF
	for id: int in pu.cars:
		var o: VehicleBody = VehiclePursuit.body(svc, id) if id != b.id else null
		if o == null:
			continue
		var rel: Vector2 = o.pos - b.pos
		var a: float = rel.dot(b.head)
		var stuck: bool = o.speed() < 1.0 and o.pos.distance_to(goal) > VehiclePursuitCrew.FOOT_M
		if stuck or a <= 0.0 or a > LOOK_M or absf(rel.cross(b.head)) > LANE_M:
			continue
		var v: float = maxf(o.vel.dot(b.head), 0.0)
		most = minf(most, sqrt(v * v + 2.0 * brake * maxf(a - LINE_M, 0.0)))
	return most


## n45 (--they-come-n45): the hunting cars that are near `goal`: another stops behind them.
static func in_line(pu: VehiclePursuit, svc: VehicleService, goal: Vector2) -> Array[int]:
	return pu.cars.filter(
		func(id: int) -> bool:
			var o: VehicleBody = VehiclePursuit.body(svc, id)
			return o != null and o.pos.distance_to(goal) <= VehiclePursuitCrew.FOOT_M
	)
