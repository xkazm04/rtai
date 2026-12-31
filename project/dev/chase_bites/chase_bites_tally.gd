class_name ChaseBitesTally
extends RefCounted
## One chase as chase-bites counts it (dev, ChaseBitesProbe): how often police cars had Rivet's car
## boxed in (under PIN_MPS with one within NEAR_M) for BOXED_TICKS and more and whether he got out,
## the longest time with no police car within TAIL_M, police cars standing in each other or in solid
## ground, and officers run over. The hunters and the street's own police cars both count.

const PIN_MPS: float = 2.5
const NEAR_M: float = 7.0
const BOXED_TICKS: int = 120
const TAIL_M: float = 25.0
const AWAY_M: float = 12.0
const AFTER: int = 120  ## no count of a tail before the police had this long to come

## From which tick he was boxed in, for how many, with how many police cars, and how it ended.
var boxes: Array[Dictionary] = []
var pairs: int = 0
var pair_ticks: int = 0
var mixed: int = 0  ## a police car and one that is none, in each other
var mixed_ticks: int = 0
var mixed_by: Dictionary[String, int] = {}  ## ticks by what the police car does
var wall_ticks: int = 0
var run_over: int = 0
var alone: int = 0
var ways: PackedStringArray = []
var _alone: int = 0
var _met: bool = false
var _box: Dictionary = {}
var _at: Vector2 = Vector2.ZERO
var _in_mixed: Dictionary[Vector2i, bool] = {}
var _in: Dictionary[Vector2i, bool] = {}


func see(chase: CarChase, tick: int) -> void:
	var car: VehicleBody = chase.own()
	if car == null:
		_shut("wrecked")
		return
	var police: Array[VehicleBody] = cars(chase.cars)
	var near: int = 0
	var gap: float = INF
	for b: VehicleBody in police:
		gap = minf(gap, b.pos.distance_to(car.pos))
		near += 1 if b.pos.distance_to(car.pos) <= NEAR_M else 0
	_met = _met or gap <= TAIL_M
	_alone = 0 if gap <= TAIL_M or not _met else _alone + 1
	alone = maxi(alone, _alone)
	_boxed(car, near, tick)
	_cars(chase.cars, police)
	_mixed(chase.cars, police)


func close() -> void:
	_shut("over")


func to_dict() -> Dictionary:
	return {
		"boxes": boxes,
		"alone_s": snappedf(alone / 60.0, 0.1),
		"pairs": pairs,
		"pair_s": snappedf(pair_ticks / 60.0, 0.1),
		"mixed": mixed,
		"mixed_by": mixed_by,
		"mixed_s": snappedf(mixed_ticks / 60.0, 0.1),
		"wall_s": snappedf(wall_ticks / 60.0, 0.1),
		"run_over": run_over,
	}


## Every police car of the city: the service's (hunting or left), then the street's as bodies.
static func cars(svc: VehicleService) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	for b: VehicleBody in svc.cars:
		if b != svc.driving and b.art == VehiclePursuit.ART:
			out.append(b)
	if svc.driving == null:
		return out
	var recs: PackedFloat64Array = svc.world.cars_near(svc.driving.pos, 60.0)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5:
			var id: int = -1 - int(recs[r])
			var b_at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
			var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
			var b: VehicleBody = VehicleBody.new(id, svc.driving.profile, b_at, head)
			b.vel = head * recs[r + 6]
			out.append(b)
	return out


func _boxed(car: VehicleBody, near: int, tick: int) -> void:
	if not _box.is_empty() and car.pos.distance_to(_at) > AWAY_M:
		_shut("got out")
	if _box.is_empty():
		if car.speed() >= PIN_MPS or near == 0:
			return
		_box = {"tick": tick, "ticks": 0, "still": 0, "cars": 0}
		_at = car.pos
	_box["ticks"] += 1
	_box["still"] += 1 if car.speed() < PIN_MPS and near > 0 else 0
	var most: int = _box["cars"]
	_box["cars"] = maxi(most, near)


func _shut(how: String) -> void:
	var still: int = _box.get("still", 0)
	if still >= BOXED_TICKS:
		_box["end"] = how
		boxes.append(_box)
	_box = {}


func _cars(svc: VehicleService, police: Array[VehicleBody]) -> void:
	var now: Dictionary[Vector2i, bool] = {}
	for i: int in police.size():
		var a: VehicleBody = police[i]
		var side: Vector2 = Vector2(-a.head.y, a.head.x) * 0.5
		for q: Vector2 in [a.pos + a.head * 1.7, a.pos - a.head * 1.7, a.pos + side, a.pos - side]:
			if svc.world.solid(q.x, q.y):
				wall_ticks += 1
				break
		for j: int in range(i + 1, police.size()):
			if CruiserLooseTally.inside(a, police[j]):
				now[Vector2i(a.id, police[j].id)] = true
	for key: Vector2i in now:
		pairs += 0 if _in.has(key) else 1
	pair_ticks += now.size()
	_in = now


## Police cars standing in cars that are none, his own left out.
func _mixed(svc: VehicleService, police: Array[VehicleBody]) -> void:
	var now: Dictionary[Vector2i, bool] = {}
	if svc.driving == null:
		return
	for a: VehicleBody in police:
		for c: GapSearch.Car in GapSearch.around(a, svc):
			if c.police or c.id == svc.driving.id:
				continue
			var o: VehicleBody = VehicleBody.new(c.id, svc.driving.profile, c.at, c.head)
			if CruiserLooseTally.inside(a, o):
				now[Vector2i(a.id, o.id)] = true
				var hunts: bool = svc.night.pursuit.cursor.has(a.id)
				var who: String = "street" if a.id < 0 else ("hunts" if hunts else "stands")
				who += ", street car" if o.id < 0 else ", left car"
				who += " moves" if c.mps > 0.5 else " stands"
				who += ", by him" if a.pos.distance_to(svc.driving.pos) < 15.0 else ""
				who += ", it stands" if a.speed() < 0.5 else ""
				mixed_by[who] = mixed_by.get(who, 0) + 1
	for key: Vector2i in now:
		mixed += 0 if _in_mixed.has(key) else 1
	mixed_ticks += now.size()
	_in_mixed = now
