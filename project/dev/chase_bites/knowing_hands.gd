class_name KnowingHands
extends CarLooseHands
## n45 chase-fair (dev): a driver who knows what officers aiming at his stopped car mean. Up to that
## moment the escape driver drives; REACT ticks after the police took aim this one looks for the
## widest way out (GapSearch) and takes it, back first if need be, looking again every LOOK ticks.
## AWAY_M from there the escape driver has the wheel again. `sits`: he takes his hands off instead.
## `plain`: he has one idea and holds it, the stick that looks open furthest, until the car stands.
## Every time they took aim is one row of `holds`.

const LOOK: int = 8
const NO_WAY_LOOK: int = 24
const AWAY_M: float = 12.0
const MOST_TICKS: int = 480
const CREEP_MPS: float = 4.5

var react: int = 30
var sits: bool = false
var plain: bool = false
var svc: VehicleService = null
var holds: Array[Dictionary] = []
var _at: Vector2 = Vector2.INF
var _since: int = 0
var _way: GapSearch = null
var _halts: int = 0
var _idea: Vector3 = Vector3.ZERO  ## gear, wheel, metres (plain)
var _held: int = 0


func sample(tick: int) -> TickInput:
	var out: TickInput = super.sample(tick)
	var plan: VehiclePursuitPlan = svc.night.pursuit.plan
	if plan == null:
		return out
	var car: VehicleBody = svc.driving
	if plan.halt.halts > _halts:
		_halts = plan.halt.halts
		if _at == Vector2.INF and car != null:
			_begin(car, tick)
		elif car != null:
			var row: Dictionary = holds.back()
			row["again"] += 1
	if _at == Vector2.INF:
		return out
	_since += 1
	if _over(car, plan):
		return out
	if sits:
		return TickInput.new()
	if _since < react:
		return out
	return _plain(car) if plain else _out(car)


func _begin(car: VehicleBody, tick: int) -> void:
	_at = car.pos
	_since = 0
	_way = null
	_idea = Vector3.ZERO
	var way: GapSearch = GapSearch.out_of(car, svc)
	var row: Dictionary = {"tick": tick, "again": 0, "gap": way.found, "m": way.legs.size()}
	row["changes"] = way.changes
	row["shut_by"] = "" if way.found else _shut_by(car)
	row["cars"] = _places(car)
	row["head"] = [car.head.x, car.head.y, car.pos.x, car.pos.y]
	row["end"] = "running"
	holds.append(row)


func _shut_by(car: VehicleBody) -> String:
	if GapSearch.out_of(car, svc, false, true).found:
		return "police"
	if GapSearch.out_of(car, svc, true, false).found:
		return "other cars"
	return "both" if GapSearch.out_of(car, svc, false, false).found else "walls"


func _places(car: VehicleBody) -> Array[String]:
	var out: Array[String] = []
	var pu: VehiclePursuit = svc.night.pursuit
	for c: GapSearch.Car in GapSearch.around(car, svc):
		var to: Vector2 = c.at - car.pos
		if to.length() > 11.0:
			continue
		var who: String = "police" if c.police else "car"
		who = "hunter" if pu.cursor.has(c.id) or pu.crew.parked.has(c.id) else who
		var at: Array = [
			who, c.id, to.dot(car.head), car.head.cross(to), car.head.dot(c.head), c.mps
		]
		out.append("%s %d ahead %.1f right %.1f cos %.2f v %.1f" % at)
	return out


func _over(car: VehicleBody, plan: VehiclePursuitPlan) -> bool:
	var row: Dictionary = holds.back()
	var end: String = ""
	if car == null or svc.doors.car != null:
		end = "arrest"
	elif car.fire_t >= 0.0 or car.state == VehicleBody.State.WRECK:
		end = "wreck"
	elif car.pos.distance_to(_at) > AWAY_M:
		end = "away"
	elif _since > MOST_TICKS and not plan.halt.holding:
		end = "stands"
	if end == "":
		if car.pos.distance_to(_at) > VehiclePursuitHalt.MOVED_M and not row.has("out_s"):
			row["out_s"] = snappedf(_since / 60.0, 0.1)
		return false
	row["end"] = end
	row["s"] = snappedf(_since / 60.0, 0.1)
	row["last"] = _places(car) if car != null else []
	_at = Vector2.INF
	return true


## The stick along the way; none: he pushes on the way he looks for (gas, then back).
func _out(car: VehicleBody) -> TickInput:
	var look: int = LOOK if _way == null or _way.found else NO_WAY_LOOK
	if _way == null or (_since - react) % look == 0:
		_way = GapSearch.out_of(car, svc)
	var full: float = float(TickInput.AXIS_MAX)
	if not _way.found:
		return TickInput.new(0, 0, roundi(full if _since % 96 < 48 else -full))
	var leg: Vector2 = _way.legs[0]
	var left: int = 1
	while left < _way.legs.size() and _way.legs[left].x == leg.x:
		left += 1
	var v: float = car.vel.dot(car.head) * leg.x
	var most: float = INF if left == _way.legs.size() else minf(CREEP_MPS, 1.0 + left)
	var gas: float = leg.x if v < most else (-leg.x if v > most + 1.0 else 0.0)
	return TickInput.new(0, roundi(leg.y * full), roundi(-gas * full))


## A new idea once the last one has brought the car to a stand.
func _plain(car: VehicleBody) -> TickInput:
	_held += 1
	if _idea == Vector3.ZERO or (_held > NO_WAY_LOOK and car.speed() < 0.5):
		_idea = GapSearch.best_stick(car, svc)
		_held = 0
	var full: float = float(TickInput.AXIS_MAX)
	return TickInput.new(0, roundi(_idea.y * full), roundi(-_idea.x * full))
