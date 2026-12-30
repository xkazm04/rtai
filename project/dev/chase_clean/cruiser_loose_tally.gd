class_name CruiserLooseTally
extends RefCounted
## The hunting cruisers of one chase (dev, CruiserLooseProbe): how long they hunted, and their
## `stays`: a time in which one, able to drive and with him at the wheel, kept within STAY_M of
## one place for STAY_TICKS and more. Every CUT_TICKS of a stay CruiserLooseHands asks whether any
## stick would free it; `held` = once none did. `own`: Rivet's car instead (to try the count on the
## 13 held stays car_loose_probe found with --car-loose-n45=off).

const STAY_M: float = 1.5
const STAY_TICKS: int = 150
const CUT_TICKS: int = 120

var own: bool = false
var hunted: int = 0  ## ticks, summed over the cruisers
var stays: Array[Dictionary] = []
## Times two police cars began to stand in each other: from which tick, for how many, who.
var pairs: Array[Dictionary] = []
var pair_ticks: int = 0
var ends: Dictionary[String, int] = {}
var jump: float = 0.0
var turn: float = 0.0
var _place: Dictionary[int, Vector2] = {}
var _from: Dictionary[int, int] = {}
var _note: Dictionary[int, Dictionary] = {}
var _held: Dictionary[int, bool] = {}
var _was: Dictionary[int, Transform2D] = {}
var _was_v: Dictionary[int, float] = {}
var _in: Dictionary[Vector2i, Dictionary] = {}

@warning_ignore_start("return_value_discarded")


func see(chase: CarChase, tick: int) -> void:
	var pu: VehiclePursuit = chase.cars.night.pursuit
	for id: int in _place.keys():
		if not (own or pu.cursor.has(id)) or chase.own() == null:
			_leave(chase, id, tick)
	if chase.own() == null:
		return
	if own:
		hunted += 1
		_stay(chase, chase.own(), tick)
		return
	for id: int in pu.cars:
		var b: VehicleBody = VehiclePursuit.body(chase.cars, id)
		if b == null or b.fire_t >= 0.0:
			_end(id, tick)
			continue
		hunted += 1
		_moved(b)
		_stay(chase, b, tick)
	_pairs(chase.cars, tick)


func close(tick: int) -> void:
	for id: int in _place.keys():
		_end(id, tick)


func to_dict() -> Dictionary:
	var out: Dictionary = {"hunted_s": snappedf(hunted / 60.0, 0.1), "stays": stays, "ends": ends}
	out["in_each_other"] = pairs.size()
	out["pairs"] = pairs
	out["in_each_other_s"] = snappedf(pair_ticks / 60.0, 0.1)
	out["jump_m"] = snappedf(jump, 0.001)
	out["turn_deg"] = snappedf(turn, 0.1)
	return out


func _stay(chase: CarChase, b: VehicleBody, tick: int) -> void:
	if not _place.has(b.id) or b.pos.distance_to(_place[b.id]) > STAY_M:
		_end(b.id, tick)
		_place[b.id] = b.pos
		_from[b.id] = tick
	var stood: int = tick - _from[b.id]
	if stood == 0 or stood % CUT_TICKS != 0 or _held.has(b.id):
		return
	var note: Dictionary = CarLooseScene.about(chase, b)
	var far: PackedFloat32Array = CruiserLooseHands.far(chase.cars, b)
	var best: float = 0.0
	for f: float in far:
		best = maxf(best, f)
	note["held"] = best < CruiserLooseHands.FREE_M
	if note["held"]:
		_held[b.id] = true
	note["best_m"] = snappedf(best, 0.1)
	note["to_him"] = snappedf(b.pos.distance_to(chase.own().pos), 0.1)
	note["his_v"] = snappedf(chase.own().speed(), 0.1)
	_note[b.id] = note


func _end(id: int, tick: int) -> void:
	if _place.has(id) and tick - _from[id] >= STAY_TICKS:
		var stay: Dictionary = {"id": id, "from": _from[id], "ticks": tick - _from[id]}
		if _note.has(id):
			stay.merge(_note[id])
		stays.append(stay)
	_place.erase(id)
	_from.erase(id)
	_note.erase(id)
	_held.erase(id)


func _leave(chase: CarChase, id: int, tick: int) -> void:
	var b: VehicleBody = VehiclePursuit.body(chase.cars, id)
	var how: String = "over"
	if chase.own() != null:
		how = "dropped" if b == null else "crew out"
		how = "wrecked" if b != null and b.state == VehicleBody.State.WRECK else how
	ends[how] = ends.get(how, 0) + 1
	_end(id, tick)


## The furthest a cruiser got in one tick over its speed, and the most it turned when nearly still.
func _moved(b: VehicleBody) -> void:
	if _was.has(b.id):
		var fast: float = maxf(_was_v[b.id], b.speed())
		jump = maxf(jump, b.pos.distance_to(_was[b.id].origin) - fast * SimClock.TICK_DT)
		if fast < 1.0:
			turn = maxf(turn, absf(rad_to_deg(_was[b.id].x.angle_to(b.head))))
	_was[b.id] = VehicleHull.pose(b)
	_was_v[b.id] = b.speed()


func _pairs(svc: VehicleService, tick: int) -> void:
	for i: int in svc.cars.size():
		for j: int in range(i + 1, svc.cars.size()):
			var a: VehicleBody = svc.cars[i]
			var b: VehicleBody = svc.cars[j]
			if a.art != VehiclePursuit.ART or b.art != VehiclePursuit.ART:
				continue
			var key: Vector2i = Vector2i(a.id, b.id)
			if not CruiserLooseTally.inside(a, b):
				_in.erase(key)
				continue
			pair_ticks += 1
			if not _in.has(key):
				_in[key] = {
					"tick": tick, "ticks": 0, "who": "%s, %s" % [_said(svc, a), _said(svc, b)]
				}
				pairs.append(_in[key])
			_in[key]["ticks"] += 1


static func _said(svc: VehicleService, b: VehicleBody) -> String:
	var pu: VehiclePursuit = svc.night.pursuit
	var does: String = "hunts" if pu.cursor.has(b.id) else "left"
	does = "stalled" if pu.stalled(b.id) else does
	does = "wreck" if b.state == VehicleBody.State.WRECK else does
	if pu.way_back != null and pu.way_back._legs.has(b.id):
		does = "rounds" if pu.way_back._legs[b.id].round_it else "backs"
	return "%d %s %.1f m/s" % [b.id, does, b.vel.dot(b.head)]


## Two hulls share ground deeper than a quarter of a metre on every axis.
static func inside(a: VehicleBody, b: VehicleBody) -> bool:
	var d: Vector2 = b.pos - a.pos
	var c: float = absf(a.head.dot(b.head))
	var s: float = absf(a.head.cross(b.head))
	var l: float = VehicleHull.HALF.x
	var w: float = VehicleHull.HALF.y
	var deep: float = l + l * c + w * s - absf(d.dot(a.head))
	deep = minf(deep, w + l * s + w * c - absf(d.cross(a.head)))
	deep = minf(deep, l + l * c + w * s - absf(d.dot(b.head)))
	return minf(deep, w + l * s + w * c - absf(d.cross(b.head))) > 0.25
