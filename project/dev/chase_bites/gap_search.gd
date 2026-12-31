class_name GapSearch
extends RefCounted
## n45 chase-fair (dev): the way a car can drive out from between others, as someone who knows
## parking would find it: a search over places and headings, a metre at a time, gas or reverse, the
## wheel left, straight or right, at the car's own turning circle. A metre costs 1, changing gear
## CHANGE. Cars are what they are to the sim (three circles against a capsule), solid cells what
## they are to the hull. Cars that drive are gone by then. It is over OUT_M from where it began.

const OUT_M: float = 10.0
const CHANGE: int = 3
const MOST: int = 34
const NODES: int = 3500
const GOES_MPS: float = 3.0
const AIR_M: float = 0.08
const TURNS: int = 24
const LAG: float = 1.15  ## the wheel takes a moment to come round
## Where the hull is held against solid cells: along it, and across.
const ALONG: PackedFloat64Array = [2.3, 1.1, 0.0, -1.1, -2.3]
const ACROSS: PackedFloat64Array = [0.95, 0.0, -0.95]


## A car near him.
class Car:
	extends RefCounted
	var police: bool = false
	var at: Vector2 = Vector2.ZERO
	var head: Vector2 = Vector2.RIGHT
	var mps: float = 0.0
	var id: int = 0  ## under 0: a slot of the street

	static func of(p_police: bool, p_at: Vector2, p_head: Vector2, p_mps: float, p_id: int) -> Car:
		var c: Car = Car.new()
		c.police = p_police
		c.at = p_at
		c.head = p_head
		c.mps = p_mps
		c.id = p_id
		return c


## The way: gear, wheel a metre (x, y); empty: there is none. How often it changes gear.
var legs: PackedVector2Array = PackedVector2Array()
var changes: int = 0
var found: bool = false
var _svc: VehicleService = null
var _cars: PackedVector2Array = PackedVector2Array()  ## place, heading
var _pos: PackedVector2Array = PackedVector2Array()
var _head: PackedVector2Array = PackedVector2Array()
var _by: PackedVector2Array = PackedVector2Array()
var _from: PackedInt32Array = PackedInt32Array()
var _cost: PackedInt32Array = PackedInt32Array()
var _seen: Dictionary[Vector4i, int] = {}
var _rows: Array[Array] = []


## The way out for `b`. `police` / `others`: whether those cars count.
static func out_of(
	b: VehicleBody, svc: VehicleService, police: bool = true, others: bool = true
) -> GapSearch:
	var g: GapSearch = GapSearch.new()
	g._svc = svc
	for c: Car in around(b, svc):
		if c.mps < GOES_MPS and (police if c.police else others):
			g._cars.append_array([c.at, c.head])
	g._search(b)
	g._svc = null
	return g


## The one stick that takes `b` furthest, up to OUT_M, before something stops it: gear, wheel, m.
static func best_stick(b: VehicleBody, svc: VehicleService) -> Vector3:
	var g: GapSearch = GapSearch.new()
	g._svc = svc
	for c: Car in around(b, svc):
		if c.mps < GOES_MPS:
			g._cars.append_array([c.at, c.head])
	var turn: float = b.profile.steer_rate / (VehicleTuning.active().steer_full_v * LAG)
	var best: Vector3 = Vector3(-1.0, 0.0, -1.0)
	for gear: float in [1.0, -1.0]:
		for wheel: float in [0.0, -1.0, 1.0]:
			g._pos = [b.pos]
			g._head = [b.head]
			g._by = [Vector2.ZERO]
			g._cost = [0]
			g._from = [-1]
			g._seen.clear()
			while g._pos.size() <= int(OUT_M):
				var at: int = g._pos.size() - 1
				g._drive(at, Vector2(gear, wheel), turn)
				if g._pos.size() == at + 1:
					break
			if g._pos.size() - 1 > best.z:
				best = Vector3(gear, wheel, g._pos.size() - 1)
	g._svc = null
	return best


## Every car near `b`.
static func around(b: VehicleBody, svc: VehicleService) -> Array[Car]:
	var out: Array[Car] = []
	for o: VehicleBody in svc.cars:
		if o != b and o.pos.distance_to(b.pos) < OUT_M + 6.0:
			out.append(Car.of(o.art == VehiclePursuit.ART, o.pos, o.head, o.speed(), o.id))
	var recs: PackedFloat64Array = svc.world.cars_near(b.pos, OUT_M + 6.0)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		out.append(Car.of(recs[r + 1] > 0.5, at, head, recs[r + 6], -1 - int(recs[r])))
	return out


func _search(b: VehicleBody) -> void:
	var arc: float = VehicleTuning.active().steer_full_v / b.profile.steer_rate * LAG
	var vf: float = b.vel.dot(b.head)
	_add(b.pos, b.head, Vector2(signf(vf) if absf(vf) > 0.5 else 0.0, 0.0), Vector2i(-1, 0))
	var f: int = 0
	while f < _rows.size() and _pos.size() < NODES:
		if _rows[f].is_empty():
			f += 1
			continue
		var k: int = _rows[f].pop_back()
		if _pos[k].distance_to(b.pos) >= OUT_M:
			_keep(k)
			return
		for gear: float in [1.0, -1.0]:
			for wheel: float in [0.0, -1.0, 1.0]:
				_drive(k, Vector2(gear, wheel), 1.0 / arc)


func _drive(k: int, stick: Vector2, turn: float) -> void:
	var was: float = _by[k].x
	var cost: int = _cost[k] + 1 + (CHANGE if was != 0.0 and was != stick.x else 0)
	if cost > MOST:
		return
	var head: Vector2 = _head[k]
	var at: Vector2 = _pos[k]
	var room: float = _air(at, head)
	for half: int in 2:
		head = (head + head.orthogonal() * -turn * 0.5 * stick.x * stick.y).normalized()
		at += head * 0.5 * stick.x
		var left: float = _air(at, head)
		if (left < AIR_M and left <= room) or _solid(at, head):
			return
		room = left
	_add(at, head, stick, Vector2i(k, cost))


## `by`: the place it came from, and what it cost so far.
func _add(at: Vector2, head: Vector2, stick: Vector2, by: Vector2i) -> void:
	var turn: int = posmod(roundi(head.angle() / TAU * TURNS), TURNS)
	var key: Vector4i = Vector4i(roundi(at.x * 2.0), roundi(at.y * 2.0), turn, int(stick.x))
	if _seen.get(key, 1 << 20) <= by.y:
		return
	_seen[key] = by.y
	var start: Vector2 = at if _pos.is_empty() else _pos[0]
	var f: int = by.y + ceili(maxf(OUT_M - at.distance_to(start), 0.0))
	while _rows.size() <= f:
		_rows.append([])
	_rows[f].append(_pos.size())
	@warning_ignore_start("return_value_discarded")
	_pos.append(at)
	_head.append(head)
	_by.append(stick)
	_from.append(by.x)
	_cost.append(by.y)


func _keep(k: int) -> void:
	found = true
	while _from[k] >= 0:
		legs.append(_by[k])
		k = _from[k]
	legs.reverse()
	for i: int in range(1, legs.size()):
		changes += 1 if legs[i].x != legs[i - 1].x else 0


## Metres between the hull at `at` and the nearest car (under 0: in it).
func _air(at: Vector2, head: Vector2) -> float:
	var least: float = 100.0
	var off: float = VehicleContacts.CIRCLE_OFF
	for c: int in range(0, _cars.size(), 2):
		var to: Vector2 = at - _cars[c]
		if to.length_squared() > 49.0:
			continue
		for i: int in 3:
			var d: Vector2 = to + head * off * (1 - i)
			var on: float = clampf(d.dot(_cars[c + 1]), -off, off)
			least = minf(least, (d - _cars[c + 1] * on).length())
	return least - VehicleContacts.CIRCLE_R * 2.0


func _solid(at: Vector2, head: Vector2) -> bool:
	var right: Vector2 = Vector2(-head.y, head.x)
	for a: float in ALONG:
		for s: float in ACROSS:
			var q: Vector2 = at + head * a + right * s
			if _svc.world.solid(q.x, q.y):
				return true
	return false
