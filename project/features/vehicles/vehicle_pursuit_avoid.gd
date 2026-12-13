class_name VehiclePursuitAvoid
extends RefCounted
## Night n39 (sim, under CarsN39.on()): a hunting cruiser and the sim traffic in its way. A sim
## car within AVOID_M + speed x AVOID_S ahead and AVOID_W across gets a little wheel away from
## it, and the brake when the cruiser is closing on it fast. Round 1's cruisers lost 170 hp a
## chase on their own, most of it into the backs of traffic.

const AVOID_M: float = 6.0
const AVOID_S: float = 0.6
const AVOID_W: float = 1.9
const MIN_MPS: float = 4.0


## The stick (steer, throttle) of cruiser `b` after traffic: `stick` itself when the way is clear.
static func around(b: VehicleBody, svc: VehicleService, stick: Vector2) -> Vector2:
	var v: float = b.speed()
	if v < MIN_MPS:
		return stick
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var reach: float = AVOID_M + v * AVOID_S
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, reach)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var rel: Vector2 = Vector2(recs[r + 2], recs[r + 3]) - b.pos
		var ahead: float = rel.dot(b.head)
		var across: float = rel.dot(right)
		if ahead < 2.0 or ahead > reach or absf(across) > AVOID_W:
			continue
		stick.x = clampf(stick.x + (-0.7 if across >= 0.0 else 0.7), -1.0, 1.0)
		var its: float = Vector2(recs[r + 4], recs[r + 5]).dot(b.head) * recs[r + 6]
		if v - its > 4.0 + ahead * 0.5:
			stick.y = minf(stick.y, -0.8)
		return stick
	return stick
