class_name VehiclePursuitAvoid
extends RefCounted
## Night n39 (sim, under CarsN39.on()): a hunting cruiser and the sim traffic in its way. A sim
## car within AVOID_M + speed x AVOID_S ahead and AVOID_W across gets a little wheel away from
## it, and the brake when the cruiser is closing on it fast; the same for a service car in its
## way (a wreck, a parked car, the other cruiser). Round 1's cruisers lost 170 hp a chase on
## their own, most of it into the backs of traffic.

const AVOID_M: float = 6.0
const AVOID_S: float = 0.6
const AVOID_W: float = 1.9
const MIN_MPS: float = 4.0


## The stick (steer, throttle) of cruiser `b` after traffic: `stick` itself when the way is clear.
static func around(b: VehicleBody, svc: VehicleService, stick: Vector2) -> Vector2:
	var v: float = b.speed()
	if v < MIN_MPS:
		return stick
	var reach: float = AVOID_M + v * AVOID_S
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, reach)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var its: Vector2 = Vector2(recs[r + 4], recs[r + 5]) * recs[r + 6]
		if _in_way(b, Vector2(recs[r + 2], recs[r + 3]), reach):
			return _round(b, Vector2(recs[r + 2], recs[r + 3]), its, stick)
	for o: VehicleBody in svc.cars:  # a wreck, a parked car, another cruiser (not Rivet's car)
		if o != b and o != svc.driving and _in_way(b, o.pos, reach):
			return _round(b, o.pos, o.vel, stick)
	return stick


static func _in_way(b: VehicleBody, at: Vector2, reach: float) -> bool:
	var rel: Vector2 = at - b.pos
	var ahead: float = rel.dot(b.head)
	return (
		ahead >= 2.0 and ahead <= reach and absf(rel.dot(Vector2(-b.head.y, b.head.x))) <= AVOID_W
	)


## A little wheel away from the car at `at`, and the brake when `b` is closing on it fast.
static func _round(b: VehicleBody, at: Vector2, its_vel: Vector2, stick: Vector2) -> Vector2:
	var rel: Vector2 = at - b.pos
	var across: float = rel.dot(Vector2(-b.head.y, b.head.x))
	stick.x = clampf(stick.x + (-0.7 if across >= 0.0 else 0.7), -1.0, 1.0)
	if b.speed() - its_vel.dot(b.head) > 4.0 + rel.dot(b.head) * 0.5:
		stick.y = minf(stick.y, -0.8)
	return stick
