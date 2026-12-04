class_name BossPoolWay
extends RefCounted
## Is there still a way through? The fight's floor as 1 m cells: solid (walls, crates), wet (any
## pool at its full size) or safe. The floor is open when Rivet reaches safe floor within exit_m,
## and that floor joins up at least open_min of all the safe floor (no island to be trapped on).

const SAFE: int = 0
const WET: int = 1
const SOLID: int = 2
const STEPS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var _size: Vector2i
var _origin: Vector2
var _cells: PackedByteArray = PackedByteArray()


func _init(bounds: Rect2, solids: Array[Rect2], body_r: float) -> void:
	_size = Vector2i(maxi(int(bounds.size.x), 1), maxi(int(bounds.size.y), 1))
	_origin = bounds.position + Vector2(0.5, 0.5)
	@warning_ignore("return_value_discarded")
	_cells.resize(_size.x * _size.y)
	for s: Rect2 in solids:
		if s.intersects(bounds):
			_paint(s.grow(body_r), SOLID, Vector2.ZERO, INF)


func wet(at: Vector2, r: float) -> void:
	_paint(Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), WET, at, r)


func open(from: Vector2, exit_m: float, open_min: float) -> bool:
	var start: Vector2i = _cell(from).clamp(Vector2i.ZERO, _size - Vector2i.ONE)
	var out: Vector2i = _exit(start, exit_m)
	if out.x < 0:
		return false
	var safe: int = _cells.count(SAFE)
	return float(_flood(out)) >= float(safe) * open_min


func _paint(box: Rect2, what: int, at: Vector2, r: float) -> void:
	var a: Vector2i = _cell(box.position).clamp(Vector2i.ZERO, _size - Vector2i.ONE)
	var b: Vector2i = _cell(box.end).clamp(Vector2i.ZERO, _size - Vector2i.ONE)
	for y: int in range(a.y, b.y + 1):
		for x: int in range(a.x, b.x + 1):
			var i: int = y * _size.x + x
			var c: Vector2 = _origin + Vector2(x, y)
			if _cells[i] < what and box.has_point(c) and (r == INF or c.distance_to(at) <= r):
				_cells[i] = what


## The nearest safe cell a body can walk to (through a pool, never through a solid), or (-1, -1).
func _exit(start: Vector2i, exit_m: float) -> Vector2i:
	var far: Dictionary[Vector2i, int] = {start: 0}
	var queue: Array[Vector2i] = [start]
	var head: int = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		if _at(c) == SAFE:
			return c
		for d: Vector2i in STEPS:
			var n: Vector2i = c + d
			if not far.has(n) and _at(n) != SOLID and far[c] < int(exit_m):
				far[n] = far[c] + 1
				queue.append(n)
	return Vector2i(-1, -1)


func _flood(start: Vector2i) -> int:
	var seen: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	seen.resize(_cells.size())
	seen[start.y * _size.x + start.x] = 1
	var queue: Array[Vector2i] = [start]
	var head: int = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d: Vector2i in STEPS:
			var n: Vector2i = c + d
			if _at(n) == SAFE and seen[n.y * _size.x + n.x] == 0:
				seen[n.y * _size.x + n.x] = 1
				queue.append(n)
	return queue.size()


func _cell(p: Vector2) -> Vector2i:
	return Vector2i((p - _origin).round())


## Off the floor counts as solid: the fight's edge is never the way out.
func _at(c: Vector2i) -> int:
	if c.x < 0 or c.y < 0 or c.x >= _size.x or c.y >= _size.y:
		return SOLID
	return _cells[c.y * _size.x + c.x]
