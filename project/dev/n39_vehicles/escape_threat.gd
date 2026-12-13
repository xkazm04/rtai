class_name CarEscapeThreat
extends RefCounted
## The escape driver's eyes on the police cars near it, and Rivet's three answers (dev). It reads
## the cars `react` ticks late (a ring of what it saw: a person's reaction time) and misses a
## read now and then (`miss`). The answers, one at a time, COOLDOWN ticks apart:
##   brake-check  a car square behind and closing: full brake for CHECK_TICKS (it runs into him)
##   dodge        a car at his rear quarter and closing: a jink away from its side (the other
##                way when a wall is there: then it brakes instead)
##   ram          a car alongside: the wheel into it for RAM_TICKS, throttle down
## apply() lays the running answer over the stick.

enum Answer { NONE, DODGE, BRAKE_CHECK, RAM }

const STRIDE: int = 3  # a seen car: metres ahead, metres to the right, closing m/s
const COOLDOWN: int = 70
const MISS_COOL: int = 40
const CHECK_TICKS: int = 24
const DODGE_TICKS: int = 16
const RAM_TICKS: int = 18
const NEAR_M: float = 28.0
const NAMES: Array[String] = ["none", "dodge", "brake_check", "ram"]

var react: int = 12
var miss: float = 0.15
var answer: Answer = Answer.NONE
var side: float = 0.0
var left: int = 0
## Answers started, by name, and reads missed.
var counts: Dictionary[String, int] = {"dodge": 0, "brake_check": 0, "ram": 0, "missed": 0}
## The tick each answer started at: [tick, answer] pairs (the tally reads what it paid).
var log: Array[Vector2i] = []
var _ring: Array[PackedFloat64Array] = []
var _cool: int = 0
var _rng: RandomNumberGenerator = null


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


## The police cars on the driven car: the service's cruisers (hunting, or parked with the crew
## out) and the sim's moving ones.
static func hunters(svc: VehicleService, at: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()  # pos, vel pairs
	if svc.night != null:
		var pu: VehiclePursuit = svc.night.pursuit
		for b: VehicleBody in svc.cars:
			var police: bool = pu.cursor.has(b.id) or pu.crew.parked.has(b.id)
			if police and b.state != VehicleBody.State.WRECK:
				out.append_array([b.pos, b.vel])
	var recs: PackedFloat64Array = svc.world.cars_near(at, NEAR_M)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5 and recs[r + 6] > 3.0:
			var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
			out.append_array([Vector2(recs[r + 2], recs[r + 3]), head * recs[r + 6]])
	return out


## Once a tick: what the driver sees now goes into the ring; the answer runs on the old read.
func see(car: VehicleBody, svc: VehicleService, tick: int) -> void:
	var right: Vector2 = Vector2(-car.head.y, car.head.x)
	var now: PackedFloat64Array = PackedFloat64Array()
	var h: PackedVector2Array = hunters(svc, car.pos)
	for k: int in range(0, h.size(), 2):
		var to: Vector2 = h[k] - car.pos
		if to.length() > NEAR_M:
			continue
		var closing: float = (h[k + 1] - car.vel).dot(-to.normalized())
		now.append_array([to.dot(car.head), to.dot(right), closing])
	_ring.append(now)
	if _ring.size() > react + 1:
		_ring.remove_at(0)
	if left > 0:
		left -= 1
		if left == 0:
			answer = Answer.NONE
			_cool = COOLDOWN
		return
	if _cool > 0:
		_cool -= 1
		return
	_decide(car, svc, tick)


## A police car is close behind on the old read (the next junction is likelier a turn).
func pressed() -> bool:
	if _ring.is_empty():
		return false
	var seen: PackedFloat64Array = _ring[0]
	for r: int in range(0, seen.size(), STRIDE):
		if seen[r] < 0.0 and seen[r] > -25.0:
			return true
	return false


## The running answer over (steer, gas): the stick the driver holds this tick.
func apply(stick: Vector2) -> Vector2:
	match answer:
		Answer.BRAKE_CHECK:
			return Vector2(stick.x, -1.0)
		Answer.DODGE:
			var out: bool = left > DODGE_TICKS / 2
			return Vector2(side if out else -side * 0.6, stick.y)
		Answer.RAM:
			return Vector2(side * 0.9, 1.0)
	return stick


func _decide(car: VehicleBody, svc: VehicleService, tick: int) -> void:
	var seen: PackedFloat64Array = _ring[0]
	var v: float = car.speed()
	for r: int in range(0, seen.size(), STRIDE):
		var ahead: float = seen[r]
		var across: float = seen[r + 1]
		var closing: float = seen[r + 2]
		var pick: Answer = Answer.NONE
		if absf(ahead) < 2.6 and absf(across) > 1.5 and absf(across) < 3.8 and v > 8.0:
			pick = Answer.RAM
			side = signf(across)
		elif ahead > -13.0 and ahead < -5.0 and absf(across) < 1.3 and closing > 1.0 and v > 13.0:
			pick = Answer.BRAKE_CHECK
		elif ahead > -10.0 and ahead < -2.6 and absf(across) >= 0.7 and absf(across) < 3.2:
			if closing > 2.0:
				pick = Answer.DODGE
				side = -signf(across)
				var right: Vector2 = Vector2(-car.head.y, car.head.x)
				var room: Vector2 = car.pos + car.head * 5.0 + right * side * 3.5
				if svc.world.solid(room.x, room.y):
					pick = Answer.BRAKE_CHECK
		if pick == Answer.NONE:
			continue
		if _rng.randf() < miss:
			counts["missed"] += 1
			_cool = MISS_COOL
			return
		answer = pick
		left = [0, DODGE_TICKS, CHECK_TICKS, RAM_TICKS][pick]
		counts[NAMES[pick]] += 1
		log.append(Vector2i(tick, pick))
		return
