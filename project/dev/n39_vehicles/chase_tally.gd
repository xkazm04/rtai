class_name CarChaseTally
extends RefCounted
## What one chase came to (dev, read once a tick by the escape driver before it steers): who
## took the driven car's hp (the nearest thing at the tick it was lost: a hunting cruiser, a sim
## police car, traffic, a parked or wrecked service car, else a wall), the rams, the spins, the
## pins (under PIN_MPS with a police car within PIN_M for PIN_TICKS), the cruisers' losses (near
## him, alone, fires; n40: `trace`, the second before each), what Rivet's answers paid (the hunter
## PAID_M further off PAID_TICKS later) and the end: wrecked, caught, escaped (heat gone), running.

const RAM_GAP_TICKS: int = 30
const PIN_MPS: float = 2.0
const PIN_M: float = 7.0
const PIN_TICKS: int = 90
const CAUGHT_TICKS: int = 300
const NEAR_M: float = 15.0
const PAID_TICKS: int = 120
const PAID_M: float = 6.0
const HITS_CAP: int = 16

## Returns the wanted level (the probe binds it to the city's heat).
var heat: Callable = Callable()
var hp_by: Dictionary[String, float] = {}
var rams: int = 0
var spins: int = 0
var pins: int = 0
var first_pin_tick: int = -1
var outcome: String = "running"
var end_tick: int = -1
var dist_m: float = 0.0
var top_mps: float = 0.0
var drive_ticks: int = 0
var near_ticks: int = 0
var cruiser_hp_near: float = 0.0
var cruiser_hp_alone: float = 0.0
var cruisers_lit: Dictionary[int, bool] = {}
var paid: Dictionary[String, int] = {"dodge": 0, "brake_check": 0, "ram": 0}
var peak_heat: int = 0
## The first HITS_CAP hp losses: [second, hp, cause, speed before, x, y] (reading a run).
var hits: Array[Array] = []
## What the driver was doing last tick (it writes this; a hit keeps it).
var note: String = ""
var trace: CarCruiserTrace = CarCruiserTrace.new()
## The cruisers' first HITS_CAP losses of 4 hp or more: [id, hp, near (him) or what it hit away from
## him (cruiser, parked, sim_police, traffic, wall), speed, x, y].
var cruiser_hits: Array[Array] = []
var _was_v: float = 0.0
var _cruiser_v: Dictionary[int, float] = {}
var _hp: Dictionary[int, float] = {}
var _car: VehicleBody = null
var _last_ram: int = -1000
var _spinning: bool = false
var _pinned: int = 0
var _pending: Array[Vector3] = []  # tick, answer, gap then
var _logged: int = 0


func observe(tick: int, svc: VehicleService, threat: CarEscapeThreat) -> void:
	var level: int = heat.call() if heat.is_valid() else 0
	peak_heat = maxi(peak_heat, level)
	if outcome != "running":
		return
	if peak_heat > 0 and level == 0:
		_end("escaped", tick)
	var car: VehicleBody = svc.driving
	if car == null:
		if _car != null:
			_end("wrecked", tick)
		return
	_car = car
	trace.observe(tick, svc, car)
	drive_ticks += 1
	dist_m += car.speed() * SimClock.TICK_DT
	top_mps = maxf(top_mps, car.speed())
	var hunters: PackedVector2Array = CarEscapeThreat.hunters(svc, car.pos)
	var gap: float = _nearest(hunters, car.pos)
	near_ticks += 1 if gap < NEAR_M else 0
	_hurt(tick, svc, car)
	_cruisers(svc, car)
	if absf(car.spin) > 2.0 and not _spinning:
		spins += 1
	_spinning = absf(car.spin) > 2.0
	_pinned = _pinned + 1 if car.speed() < PIN_MPS and gap < PIN_M else 0
	if _pinned == PIN_TICKS:
		pins += 1
		first_pin_tick = tick if first_pin_tick < 0 else first_pin_tick
	if _pinned >= CAUGHT_TICKS:
		_end("caught", tick)
	if car.fire_t >= 0.0:
		_end("wrecked", tick)
	_answers(tick, threat, gap)


func to_dict() -> Dictionary:
	var out: Dictionary = {
		"outcome": outcome,
		"end_s": snappedf(end_tick * SimClock.TICK_DT, 0.1) if end_tick >= 0 else -1.0,
		"rams": rams,
		"spins": spins,
		"pins": pins,
		"first_pin_s": snappedf(first_pin_tick * SimClock.TICK_DT, 0.1),
		"dist_m": snappedf(dist_m, 1.0),
		"mean_mps": snappedf(dist_m / maxf(drive_ticks * SimClock.TICK_DT, 0.01), 0.1),
		"top_mps": snappedf(top_mps, 0.1),
		"pressure": snappedf(float(near_ticks) / maxf(drive_ticks, 1.0), 0.01),
		"hp_lost": snappedf(_car.hp_lost if _car != null else 0.0, 0.1),
		"cruiser_hp_near_rivet": snappedf(cruiser_hp_near, 0.1),
		"cruiser_hp_alone": snappedf(cruiser_hp_alone, 0.1),
		"cruisers_lit": cruisers_lit.size(),
		"answers_paid": paid,
		"peak_heat": peak_heat,
		"hits": hits,
		"cruiser_hits": cruiser_hits,
		"cruiser_trace": trace.events,
	}
	for cause: String in hp_by:
		out["hp_by_" + cause] = snappedf(hp_by[cause], 0.1)
	return out


func _end(how: String, tick: int) -> void:
	outcome = how
	end_tick = tick


func _hurt(tick: int, svc: VehicleService, car: VehicleBody) -> void:
	var lost: float = car.hp_lost - _hp.get(car.id, car.hp_lost)
	_hp[car.id] = car.hp_lost
	var was_v: float = _was_v
	_was_v = car.speed()
	if lost < 0.01:
		return
	var cause: String = _cause(svc, car)
	if hits.size() < HITS_CAP and lost >= 1.0:
		var at: Vector2 = car.pos.round()
		var when: float = snappedf(tick * SimClock.TICK_DT, 0.1)
		hits.append([when, snappedf(lost, 0.1), cause, snappedf(was_v, 0.1), at.x, at.y, note])
	hp_by[cause] = hp_by.get(cause, 0.0) + lost
	if (cause == "cruiser" or cause == "sim_police") and tick - _last_ram > RAM_GAP_TICKS:
		rams += 1
		_last_ram = tick


func _cause(svc: VehicleService, car: VehicleBody) -> String:
	var other: String = ""
	for b: VehicleBody in svc.cars:
		if b == car or b.pos.distance_to(car.pos) > 6.0:
			continue
		if svc.night != null and svc.night.pursuit.cursor.has(b.id):
			return "cruiser"
		other = "parked"
	var recs: PackedFloat64Array = svc.world.cars_near(car.pos, 6.5)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5:
			return "sim_police"
		other = "traffic"
	return other if other != "" else "wall"


func _cruisers(svc: VehicleService, car: VehicleBody) -> void:
	if svc.night == null:
		return
	for b: VehicleBody in svc.cars:
		if not svc.night.pursuit.cursor.has(b.id):
			continue
		var lost: float = b.hp_lost - _hp.get(b.id, b.hp_lost)
		_hp[b.id] = b.hp_lost
		var near: bool = b.pos.distance_to(car.pos) < 6.5
		if near:
			cruiser_hp_near += lost
		else:
			cruiser_hp_alone += lost
		if lost >= 4.0 and cruiser_hits.size() < HITS_CAP:
			var at: Vector2 = b.pos.round()
			var v_was: float = _cruiser_v.get(b.id, 0.0)
			var was: float = snappedf(v_was, 0.1)
			var why: String = _cause(svc, b)
			cruiser_hits.append(
				[b.id, snappedf(lost, 0.1), why if not near else "near", was, at.x, at.y]
			)
		_cruiser_v[b.id] = b.speed()
		if b.fire_t >= 0.0:
			cruisers_lit[b.id] = true


func _answers(tick: int, threat: CarEscapeThreat, gap: float) -> void:
	while _logged < threat.log.size():
		var e: Vector2i = threat.log[_logged]
		_pending.append(Vector3(e.x, e.y, gap))
		_logged += 1
	while not _pending.is_empty() and tick - int(_pending[0].x) >= PAID_TICKS:
		var p: Vector3 = _pending.pop_front()
		if gap - p.z >= PAID_M:
			paid[CarEscapeThreat.NAMES[int(p.y)]] += 1


static func _nearest(hunters: PackedVector2Array, at: Vector2) -> float:
	var best: float = 999.0
	for k: int in range(0, hunters.size(), 2):
		best = minf(best, hunters[k].distance_to(at))
	return best
