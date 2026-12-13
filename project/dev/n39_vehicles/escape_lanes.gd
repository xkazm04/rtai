class_name CarEscapeLanes
extends RefCounted
## The escape driver's eyes on the road ahead (dev): which line across the road it takes. Every
## LOOK it rates the lane, the middle and the oncoming lane by the seconds each stays free, and
## a kerb strip or a sidewalk only when all three are shut (a jam). Other cars are carried
## forward on their own velocity with the room their turned hulls take, so an oncoming car
## closes fast, one driving ahead does not, and a cruiser parked across the road shuts it.

const FREE_CAP: float = 2.5
const BLOCKED_S: float = 0.9

var service: VehicleService = null
var nav: CarEscapeNav = null
## The line taken (m across from the road centre), the seconds it stays free, whether every
## line is shut, and whether the line is a kerb strip or a sidewalk.
var off: float = 0.0
var free: float = FREE_CAP
var blocked: bool = false
var strip: bool = false


func _init(svc: VehicleService, p_nav: CarEscapeNav) -> void:
	service = svc
	nav = p_nav


## The line across the road that stays free longest: the lane, the middle, the oncoming lane,
## and a kerb strip or a sidewalk only when all three are shut.
func pick(car: VehicleBody) -> void:
	var lane: float = CarEscapeNav.LANE_OFF[nav.dir]
	var v: float = maxf(car.vel.dot(CarEscapeNav.DIRS[nav.dir]), 5.0)
	var others: PackedVector2Array = _others(car, 48.0)
	var best: float = -1.0
	var best_off: float = off
	for k: float in [1.0, 0.0, -1.0, 2.4, -2.4, 3.7, -3.7]:
		if absf(k) > 2.0 and best >= BLOCKED_S:
			break  # the road is open: the kerb strips and the sidewalks are for a jam
		var line: float = lane * k
		var t: float = _free_s(car, line, others, v)
		t += 0.3 if is_equal_approx(line, off) else 0.0  # stay on the line it is on
		if t > best:
			best = t
			best_off = line
	off = best_off
	blocked = best < BLOCKED_S
	free = best
	strip = absf(best_off) > absf(lane) + 1.0


## Seconds until the line `off` m from the road centre is shut ahead of `car` (FREE_CAP = clear):
## each other car is carried forward on its own velocity in quarter seconds, with the room its
## turned hull takes along and across the road; then the solid cells on the line.
func _free_s(car: VehicleBody, line: float, others: PackedVector2Array, v: float) -> float:
	var along: Vector2 = CarEscapeNav.DIRS[nav.dir]
	var perp: Vector2 = Vector2.DOWN if nav.dir % 2 == 0 else Vector2.RIGHT
	var t_free: float = FREE_CAP
	for k: int in range(0, others.size(), 3):
		var rel: Vector2 = others[k] - car.pos
		var a: float = rel.dot(along)
		var across: float = others[k].dot(perp) - nav.road_c
		if a < -1.0:
			continue
		var h: Vector2 = others[k + 2]
		var half_a: float = absf(h.dot(along)) * 2.3 + absf(h.dot(perp)) * 0.95 + 2.5
		var half_l: float = absf(h.dot(perp)) * 2.3 + absf(h.dot(along)) * 0.95 + 1.1
		var da: float = others[k + 1].dot(along) - v
		var dl: float = others[k + 1].dot(perp)
		var t: float = 0.0
		while t < t_free:
			if absf(a + da * t) < half_a and absf(across + dl * t - line) < half_l:
				t_free = t
			t += 0.25
	var s: float = 4.0
	while s < minf(v * t_free, 32.0):
		var p: Vector2 = nav.lane_point(car.pos, s, line)
		if service.world.solid(p.x, p.y):
			return minf(t_free, s / v)
		s += 2.0
	return t_free


## Every car near but the police cars hunting from behind or beside (those are the threat's; one
## ahead, stalled or across the road, is an obstacle like any other): pos, vel, head.
func _others(car: VehicleBody, reach: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var recs: PackedFloat64Array = service.world.cars_near(car.pos, reach)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		out.append_array([Vector2(recs[r + 2], recs[r + 3]), head * recs[r + 6], head])
	for b: VehicleBody in service.cars:
		var hunter: bool = service.night != null and service.night.pursuit.cursor.has(b.id)
		var ahead: bool = (b.pos - car.pos).dot(car.head) > 3.0
		if b != car and (ahead or not hunter) and b.pos.distance_to(car.pos) < reach:
			out.append_array([b.pos, b.vel, b.head])
	return out
