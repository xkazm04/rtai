class_name OrderTally
extends RefCounted
## Counts, over the doctor's list of a tick, who is drawn on the wrong side of a car (n45
## draw-order, dev). `front`: his feet are nearer the camera than the car's foot under him and the
## car covers a third of him; `behind`: his feet are past its far edge, its pixels lie over a third
## of him, and he is painted over it.

const THIRD: float = 0.33
const TALL_M: float = 1.7
const WIDE_M: float = 0.55
## A lying body: as wide as he was tall.
const LYING: Vector2 = Vector2(1.5, 0.7)

var rows: Array[Dictionary] = []
var looks: int = 0
var pairs_front: int = 0
var pairs_behind: int = 0
## slot -> the near rig that draws him, or null.
var _near: Callable = Callable()


func see(s: DoctorSample, cards: OrderCards, near_rig: Callable) -> void:
	looks += 1
	_near = near_rig
	for k: int in cards.count():
		var car: DoctorThing = _thing_at(s, cards.at(k))
		if car == null:
			continue
		for p: DoctorThing in s.people:
			if p.pos.distance_to(car.pos) < car.half.x + 2.5 and s.in_picture(p.pos, 0.0):
				_pair(s.tick, cards, k, car, p)


func _pair(tick: int, cards: OrderCards, k: int, car: DoctorThing, p: DoctorThing) -> void:
	var edge: Vector2 = edges(car, p.pos.x)
	var south: bool = p.pos.y > edge.y
	if not south and p.pos.y >= edge.x:
		return  # in the car's own footprint: another fault
	var share: float = cards.share(k, box_of(p))
	if share < THIRD:
		return
	var drawing: String = _drawing(p)
	var over_him: bool = not cards.under(k) or drawing == "bystander"
	pairs_front += int(south)
	pairs_behind += int(not south)
	if south != over_him:
		return
	(
		rows
		. append(
			{
				"tick": tick,
				"kind": "front" if south else "behind",
				"share": snappedf(share, 0.01),
				"car": car.who,
				"build": cards.art(k),
				"state": _state(car),
				"who": p.who,
				"alive": p.alive,
				"drawing": drawing,
				"dx": snappedf(p.pos.x - car.pos.x, 0.01),
				"dy": snappedf(p.pos.y - car.pos.y, 0.01),
				"foot": p.pos,
			}
		)
	)


static func box_of(p: DoctorThing) -> Rect2:
	if p.alive:
		return Rect2(p.pos - Vector2(WIDE_M * 0.5, TALL_M), Vector2(WIDE_M, TALL_M))
	return Rect2(p.pos - LYING * 0.5, LYING)


## The far (x) and near (y) edge of the car's ground outline on the line through `x`.
static func edges(car: DoctorThing, x: float) -> Vector2:
	var hull: PackedVector2Array = car.hull()
	var lo: float = minf(minf(hull[0].x, hull[1].x), minf(hull[2].x, hull[3].x)) + 0.01
	var hi: float = maxf(maxf(hull[0].x, hull[1].x), maxf(hull[2].x, hull[3].x)) - 0.01
	var at: float = clampf(x, lo, hi)
	var out: Vector2 = Vector2(INF, -INF)
	for i: int in 4:
		var u: Vector2 = hull[i]
		var v: Vector2 = hull[(i + 1) % 4]
		if minf(u.x, v.x) <= at and at <= maxf(u.x, v.x) and absf(u.x - v.x) > 0.001:
			var y: float = lerpf(u.y, v.y, (at - u.x) / (v.x - u.x))
			out = Vector2(minf(out.x, y), maxf(out.y, y))
	return out


func _drawing(p: DoctorThing) -> String:
	if p.id.begins_with("bystander"):
		return "bystander"
	if not p.alive:
		return "body"
	if not p.id.begins_with("crowd"):
		return "fighter"
	return "near" if _near.call(p.id.trim_prefix("crowd ").to_int()) != null else "far"


static func _state(car: DoctorThing) -> String:
	if car.fixed:
		return "kerb"
	return "own" if car.id.begins_with("own") else "traffic"


## The doctor's car whose card stands at `at` (a leaning card is shifted a little).
static func _thing_at(s: DoctorSample, at: Vector2) -> DoctorThing:
	var best: DoctorThing = null
	var near: float = 0.6
	for c: DoctorThing in s.cars:
		var d: float = c.pos.distance_to(at)
		if d < near:
			near = d
			best = c
	return best
