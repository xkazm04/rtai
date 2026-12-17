class_name SilentDeck06
extends RefCounted
## A horizontal metre grid shared by crew and porters. The Y component is +Z.
const EDGE := Rect2(-10.25, -14.45, 24.38, 24.8)
const WALK := Rect2(-9.68, -13.96, 23.19, 23.76)
const CLEARANCE: float = .43
var cover: Array[SilentCover06] = []
var marks: Array[SilentMark06] = []
var patrols: Array[PackedVector2Array] = []
var entry: Vector2
var alternate: Vector2
var _grid := AStarGrid2D.new()


func solid(type: SilentCover06.Kind, p: Vector2, size: Vector2, levels: int = 1) -> void:
	cover.append(SilentCover06.new(type, p, size, levels))


func crates(x: float, z: float, width: float, depth: float, n: int = 1) -> void:
	solid(SilentCover06.Kind.CASES, Vector2(x, z), Vector2(width, depth), n)


func post(kind: SilentMark06.Kind, x: float, z: float, duration: int) -> void:
	marks.append(SilentMark06.new(kind, Vector2(x, z), duration))


func index_grid() -> void:
	_grid.region = Rect2i(-20, -28, 48, 49)
	_grid.cell_size = Vector2(.5, .5)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	for x: int in range(-20, 28):
		for z: int in range(-28, 21):
			var cell := Vector2i(x, z)
			_grid.set_point_solid(cell, not accessible(Vector2(cell) * .5))


func accessible(p: Vector2) -> bool:
	if not WALK.has_point(p):
		return false
	for block: SilentCover06 in cover:
		if block.rect.grow(CLEARANCE).has_point(p):
			return false
	return true


## Cargo only screens an incoming hit on the sheltered side. A shot
## through the crate is already impossible under clear().
func screened(at: Vector2, enemy: Vector2 = Vector2.INF) -> bool:
	for prop: SilentCover06 in cover:
		var r: Rect2 = prop.rect
		if not r.grow(1.02).has_point(at):
			continue
		var edge: Vector2 = at.clamp(r.position, r.end)
		if not enemy.is_finite() or at.direction_to(edge).dot(at.direction_to(enemy)) >= -.036:
			return true
	return false


func slide(p: Vector2, offset: Vector2) -> Vector2:
	if accessible(p + Vector2(offset.x, 0.)):
		p.x += offset.x
	if accessible(p + Vector2(0., offset.y)):
		p.y += offset.y
	return p


func distance(at: Vector2, heading: Vector2, limit: float, pad: float = .0) -> float:
	var x: float = heading.x if absf(heading.x) > .00001 else .00001
	var z: float = heading.y if absf(heading.y) > .00001 else .00001
	var inv := Vector2(1. / x, 1. / z)
	for part: SilentCover06 in cover:
		var r: Rect2 = part.rect.grow(pad) if pad > 0. else part.rect
		var a: Vector2 = (r.position - at) * inv
		var b: Vector2 = (r.end - at) * inv
		var near: float = maxf(minf(a.x, b.x), minf(a.y, b.y))
		var far: float = minf(maxf(a.x, b.x), maxf(a.y, b.y))
		if near <= far and far >= 0.:
			limit = minf(limit, maxf(0., near))
	return limit


func clear(a: Vector2, b: Vector2, padding: float = .0) -> bool:
	var n: float = a.distance_to(b)
	return n < .01 or distance(a, a.direction_to(b), n, padding) >= n


func path(start: Vector2, goal: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	if not accessible(goal):
		return points
	if clear(start, goal, CLEARANCE):
		@warning_ignore("return_value_discarded")
		points.append(goal)
		return points
	var a: Vector2i = _cell(start)
	var b: Vector2i = _cell(goal)
	if a.x < -20 or b.x < -20:
		return points
	var raw: PackedVector2Array = _grid.get_point_path(a, b)
	if raw.is_empty():
		return points
	@warning_ignore("return_value_discarded")
	raw.append(goal)
	var i: int = 0
	var last: Vector2 = start
	while i < raw.size():
		var j: int = raw.size() - 1
		while j > i and not clear(last, raw[j], CLEARANCE):
			j -= 1
		last = raw[j]
		@warning_ignore("return_value_discarded")
		points.append(last)
		i = j + 1
	return points


func nearest(p: Vector2, reach: float = 1.28) -> int:
	var index: int = -1
	for i: int in marks.size():
		var mark: SilentMark06 = marks[i]
		var d: float = p.distance_to(mark.at)
		if d <= reach and not mark.done and mark.online:
			reach = d
			index = i
	return index


func _cell(p: Vector2) -> Vector2i:
	var cell := Vector2i((p * 2.).round())
	var found := Vector2i(-100, -100)
	var best: float = INF
	for x: int in range(-1, 2):
		for z: int in range(-1, 2):
			var n := cell + Vector2i(x, z)
			if not _grid.is_in_boundsv(n) or _grid.is_point_solid(n):
				continue
			var q: Vector2 = Vector2(n) * .5
			var d: float = q.distance_squared_to(p)
			if d < best and clear(p, q, CLEARANCE):
				found = n
				best = d
	return found


# Forgive a click on the narrow margin where a parcel leaves too little
# room for Rivet. A click deep inside a stack never replaces a pending order.
func landing(at: Vector2) -> Vector2:
	if not at.is_finite() or accessible(at):
		return at
	var anchor: Vector2 = (at * 2.).round() * .5
	var candidate := Vector2.INF
	var best_gap: float = .787
	for x: int in range(-2, 3):
		for z: int in range(-2, 3):
			var p := anchor + Vector2(x, z) * .5
			var d: float = p.distance_to(at)
			if d < best_gap and accessible(p):
				candidate = p
				best_gap = d
	return candidate
