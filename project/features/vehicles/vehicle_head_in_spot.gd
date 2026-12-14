class_name VehicleHeadInSpot
extends RefCounted
## d40 (sim, under CarsN40.on()): where VehiclePursuitHeadIn sends the flank in. A junction ahead
## is where driving asphalt (C_LANE) lies ROAD_OUT_M beside his street's centre line, past his
## carriageway and its kerb strip, read from the world's 1 m cells; its side street must be
## asphalt on its lane line out to SIDE_M, and the cruiser starting there must reach the junction
## LEAD_S before he does at his speed now. Sums and products only: a replay reproduces it.

const AHEAD_M: Vector2 = Vector2(40.0, 120.0)
const SCAN_M: float = 1.0
## A side road is driving asphalt this far beside his street's centre line (lanes 4 m, kerb strip
## 2 m); a run of asphalt WIDE_M across is no street to read a centre from.
const ROAD_OUT_M: float = 7.0
const WIDE_M: float = 12.0
const SIDE_M: float = 30.0
const LANE_M: float = 2.0  ## the right-hand lane off the road's centre (the sim's LANE_OFF)
const MIN_MPS: float = 8.0
const START_MPS: float = 12.0
const MEAN_MPS: float = 10.5  ## its mean speed down the side street (START_MPS braking to the turn)
const LEAD_S: Vector2 = Vector2(0.6, 2.2)
const CLEAR_M: float = 8.0
const VIEW_M: float = 40.0


## [junction centre, his street's axis, the spawn point, its heading], or [] when no junction
## ahead has a side street and a time that fit. A junction is where driving asphalt (C_LANE) lies
## ROAD_OUT_M beside his street's centre line, past his carriageway and its kerb strip.
static func spot(svc: VehicleService, p: VehicleBody) -> Array[Vector2]:
	var v: float = p.speed()
	if v < MIN_MPS:
		return []
	var u: Vector2 = axis(p.vel)
	var n: Vector2 = Vector2(-u.y, u.x)
	var off: float = mid(svc, p.pos, n)
	if is_nan(off):
		return []
	var c0: Vector2 = p.pos + n * off
	var s0: float = -1.0
	var s: float = AHEAD_M.x
	while s <= AHEAD_M.y:
		var q: Vector2 = c0 + u * s
		var beside: bool = lane(svc, q + n * ROAD_OUT_M) or lane(svc, q - n * ROAD_OUT_M)
		if beside and s0 < 0.0:
			s0 = s
		elif not beside and s0 >= 0.0:
			var along: float = (s0 + s - SCAN_M) * 0.5
			var slack: float = along / v - SIDE_M / MEAN_MPS
			if slack > LEAD_S.y:
				return []  # the nearest junction that fits is still too far: wait for him
			if slack >= LEAD_S.x:
				var plan: Array[Vector2] = side(svc, p, c0 + u * along, u)
				if not plan.is_empty():
					return plan
			s0 = -1.0
		s += SCAN_M
	return []


## The unit street axis nearest to `v`.
static func axis(v: Vector2) -> Vector2:
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))


## The offset along `n` from `at` to the middle of the driving asphalt across `at` (NAN when
## that run is wider than a street: a junction or open ground).
static func mid(svc: VehicleService, at: Vector2, n: Vector2) -> float:
	var lo: float = 0.0
	while lo > -WIDE_M and lane(svc, at + n * (lo - 1.0)):
		lo -= 1.0
	var hi: float = 0.0
	while hi < WIDE_M and lane(svc, at + n * (hi + 1.0)):
		hi += 1.0
	return NAN if hi - lo >= WIDE_M else (lo + hi) * 0.5


static func lane(svc: VehicleService, q: Vector2) -> bool:
	return svc.world.surface(q.x, q.y) == SimConst.C_LANE


## The plan into junction `j` from its side street on his right, else his left: driving asphalt on
## its lane line from ROAD_OUT_M out to SIDE_M, a spawn point with no car near and out of his view.
static func side(svc: VehicleService, p: VehicleBody, j: Vector2, u: Vector2) -> Array[Vector2]:
	for k: float in [1.0, -1.0]:
		var out: Vector2 = Vector2(-u.y, u.x) * k
		var head: Vector2 = -out
		var line: Vector2 = j + Vector2(-head.y, head.x) * LANE_M
		var ok: bool = true
		var d: float = ROAD_OUT_M
		while ok and d <= SIDE_M:
			ok = lane(svc, line + out * d)
			d += 2.0
		var at: Vector2 = line + out * SIDE_M
		if ok and _free(svc, p, at):
			return [j, u, at, head]
	return []


static func _free(svc: VehicleService, p: VehicleBody, at: Vector2) -> bool:
	if svc.world.solid(at.x, at.y) or at.distance_to(p.pos) < VIEW_M:
		return false
	for o: VehicleBody in svc.cars:
		if o.pos.distance_to(at) < CLEAR_M:
			return false
	return svc.world.cars_near(at, CLEAR_M).is_empty()
