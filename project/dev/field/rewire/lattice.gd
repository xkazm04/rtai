extends RefCounted
## Compact movement search with one occupied cell. A route can only
## start from the last indexed origin, regardless of who took that turn.
const STEP: int = 16
const NEIGHBORS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 1),
	Vector2i(-1, 0),
	Vector2i(0, -1),
	Vector2i(1, -1)
]
const EMPTY := Vector2i(99, 99)
var tiles: Array[Vector2i] = []
var costs: Dictionary[Vector2i,int] = {}
var _routes: Dictionary[Vector2i,Vector2i] = {}


func _init() -> void:
	for r: int in range(-2, 3):
		for q: int in range(-3, 4):
			if absi(q + r) <= 3:
				tiles.append(Vector2i(q, r))


static func distance(a: Vector2i, b: Vector2i) -> int:
	var v: Vector2i = a - b
	return maxi(absi(v.x + v.y), maxi(absi(v.x), absi(v.y)))


func _spread(start: Vector2i, blocked: Vector2i, budget: int) -> void:
	costs.clear()
	_routes.clear()
	var queue: Array[Vector2i] = [start]
	costs[start] = 0
	var at: int = 0
	while at < queue.size():
		var p: Vector2i = queue[at]
		at += 1
		if costs[p] >= budget:
			continue
		for dir: Vector2i in NEIGHBORS:
			var q: Vector2i = p + dir
			if q != blocked and not costs.has(q) and tiles.has(q):
				_routes[q] = p
				costs[q] = costs[p] + 1
				queue.append(q)


func order(target: Vector2i) -> int:
	return STEP + tiles.find(target) if _routes.has(target) else -1


func route(target: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if _routes.has(target):
		while _routes.has(target):
			path.push_front(target)
			target = _routes[target]
		path.push_front(target)
	return path
