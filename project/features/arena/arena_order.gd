class_name ArenaOrder
extends RefCounted
## n45 king-behind (render only): who is painted over whom among a boss fight's cars and bodies,
## from where they stand on the ground. Every one is a turned box on the floor (what decides) and
## a box in the picture (whether they meet there at all); all in ground metres.
## A car has two places: over the actors, or `low`, under them. A body has three: `step` 0 as it
## is, +1 over the cars, -1 under a low car. Two ways to serve a car with somebody on both sides:
## - `push` (the King: his view draws no floor): the car goes low for his body, who is behind it
##   goes under it;
## - else the car stays over the actors and whoever is before it is lifted over it.

## An axis flatter than this says who is left and right, not who is nearer.
const FLAT: float = 0.2


class Thing:
	var id: int = -1
	var frame: Transform2D = Transform2D.IDENTITY
	var half: Vector2 = Vector2.ZERO
	## Its drawing (m, up the picture = -y).
	var box: Rect2 = Rect2()

	func reach(n: Vector2) -> float:
		return absf(frame.x.dot(n)) * half.x + absf(frame.y.dot(n)) * half.y


var cars: Array[Thing] = []
## The boss's own drawing: him, then the car he left. Asked before anybody else in `push`.
var heavies: Array[Thing] = []
var bodies: Array[Thing] = []
var low: Array[bool] = []
var step: Dictionary[int, int] = {}


## A thing standing at `at` turned to `head`, `half` on the ground, drawn `tall` m up the picture.
static func thing(id: int, at: Vector2, head: Vector2, half: Vector2, tall: float) -> Thing:
	var t: Thing = Thing.new()
	t.id = id
	var x: Vector2 = head.normalized() if head != Vector2.ZERO else Vector2.RIGHT
	t.frame = Transform2D(x, x.orthogonal(), at)
	t.half = half
	var r: Vector2 = Vector2(t.reach(Vector2.RIGHT), t.reach(Vector2.DOWN))
	t.box = Rect2(at - r - Vector2(0.0, tall), r * 2.0 + Vector2(0.0, tall))
	return t


## True when `a` stands nearer the camera (south) than `b`: by the line that parts them best; two
## cars that stand in one another (no line does): by their middles.
static func nearer(a: Thing, b: Thing) -> bool:
	var d: Vector2 = a.frame.origin - b.frame.origin
	var most: float = -INF
	var south: float = d.y
	for n: Vector2 in [a.frame.x, a.frame.y, b.frame.x, b.frame.y] as Array[Vector2]:
		if absf(n.y) < FLAT:
			continue
		var gap: float = absf(d.dot(n)) - a.reach(n) - b.reach(n)
		if gap > most:
			most = gap
			south = d.dot(n) * n.y
	return south > 0.0 if most > 0.0 else d.y > 0.0


func solve(push: bool) -> void:
	low.clear()
	step.clear()
	for car: Thing in cars:
		low.append(_low(car, push))
	for b: Thing in _all(push):
		step[b.id] = _step(b)
	_carry(_all(push))


## Everyone who can be moved: under `push` the boss's own drawing stays where it is.
func _all(push: bool) -> Array[Thing]:
	return bodies if push else bodies + heavies


func _low(car: Thing, push: bool) -> bool:
	if push:
		for h: Thing in heavies:
			if h.box.intersects(car.box):
				return nearer(h, car)
	var before: bool = false
	for b: Thing in bodies + heavies:
		if b.box.intersects(car.box):
			if nearer(b, car):
				before = true
			elif not push:
				return false
	return before


func _step(b: Thing) -> int:
	var out: int = 0
	for i: int in cars.size():
		if not b.box.intersects(cars[i].box):
			continue
		if nearer(b, cars[i]):
			out = out if low[i] else 1
		elif low[i] and out == 0:
			out = -1
	return out


## A body before a lifted one is lifted too, one behind a pushed one goes down with it.
func _carry(all: Array[Thing]) -> void:
	for _pass: int in 2:
		for a: Thing in all:
			for b: Thing in all:
				if a == b or step[a.id] == step[b.id] or not a.box.intersects(b.box):
					continue
				if step[a.id] == 1 and nearer(b, a):
					step[b.id] = 1
				elif step[a.id] == -1 and step[b.id] == 0 and nearer(a, b):
					step[b.id] = -1


## The body `id`; null: none, or the boss himself.
func man(id: int) -> Thing:
	for b: Thing in bodies:
		if b.id == id:
			return b
	return null


## The car standing at `at` (m); -1: none of them.
func car_at(at: Vector2) -> int:
	var best: int = -1
	var near: float = 1.0
	for i: int in cars.size():
		var d: float = cars[i].frame.origin.distance_to(at)
		if d < near:
			near = d
			best = i
	return best
