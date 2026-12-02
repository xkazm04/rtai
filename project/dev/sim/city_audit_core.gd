class_name CityAuditCore
extends RefCounted
## The arena audit's measures over a CityAuditMap region (w07 VC-12): walkable m2 by kind, solid
## cover pieces (4-connected C_PROP components), parked cars, straight open sight lines over walk
## cells (clipped to the region) and the enclosed spaces (plaza, yard, alley or court tiles joined
## into one walk component) with their entrances. Pure: same map, same numbers.

const KINDS: Array[String] = ["sidewalk", "plaza", "yard_quay", "alley", "court"]


## Every measure of one region (a 64 m street period window in the city run).
static func region(m: CityAuditMap, r: Rect2i) -> Dictionary:
	var walk: Dictionary = {}
	for k: String in KINDS:
		walk[k] = 0
	var kerb_tiles: int = 0
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			if m.cell(x, y) == SimConst.C_WALK:
				walk[kind_of(m, x, y)] += 1
	for ty: int in range(floori(r.position.y / SimConst.TILE_M), ceili(r.end.y / SimConst.TILE_M)):
		for tx: int in range(
			floori(r.position.x / SimConst.TILE_M), ceili(r.end.x / SimConst.TILE_M)
		):
			if m.tiles[ty * m.tiles_w() + tx] == SimConst.T_CURB:
				kerb_tiles += 1
	var total: int = 0
	for k: String in KINDS:
		total += walk[k]
	var lines: PackedInt32Array = sight_lines(m, r)
	return {
		"walk_m2": walk,
		"walk_total_m2": total,
		"cover": cover_pieces(m, r),
		"parked": parked_in(m, r),
		"kerb_m": kerb_tiles * int(SimConst.TILE_M),
		"sidewalk_m": walk["sidewalk"] / CityGen.WALK_M,
		"sight": stats(lines),
		"spaces": CityAuditSpaces.of(m, r),
	}


## The walk kind of a C_WALK cell: its tile's open-space tag first, then the tile code.
static func kind_of(m: CityAuditMap, x: int, y: int) -> String:
	var space: int = m.space_at(x, y)
	if space == CityAuditMap.SPACE_ALLEY:
		return "alley"
	if space == CityAuditMap.SPACE_COURT:
		return "court"
	if m.tile_at(x, y) == SimConst.T_PLAZA:
		return "yard_quay" if m.zone_at(x, y) == &"docks" else "plaza"
	return "sidewalk"


## C_PROP components (4-connected) whose first cell in scan order lies in r; a piece reaching out
## of r is counted whole, once, in the region holding its first cell.
static func cover_pieces(m: CityAuditMap, r: Rect2i) -> int:
	var seen: Dictionary[int, bool] = {}
	var n: int = 0
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			if m.cell(x, y) != SimConst.C_PROP or seen.has(y * m.w + x):
				continue
			var first: Vector2i = flood(m, Vector2i(x, y), seen)
			if r.has_point(first):
				n += 1
	return n


## Fills the component at `at` into seen; returns its first cell in scan order (y, then x).
static func flood(m: CityAuditMap, at: Vector2i, seen: Dictionary[int, bool]) -> Vector2i:
	var todo: Array[Vector2i] = [at]
	seen[at.y * m.w + at.x] = true
	var first: Vector2i = at
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if c.y < first.y or (c.y == first.y and c.x < first.x):
			first = c
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			if m.cell(q.x, q.y) == SimConst.C_PROP and not seen.has(q.y * m.w + q.x):
				seen[q.y * m.w + q.x] = true
				todo.append(q)
	return first


static func parked_in(m: CityAuditMap, r: Rect2i) -> int:
	var n: int = 0
	for p: Vector2 in m.parked:
		if r.has_point(Vector2i(floori(p.x), floori(p.y))):
			n += 1
	return n


## Per walk cell in r: the longest straight open run (lane, kerb asphalt or walk cells) through it,
## along x or y, clipped to r, in m.
static func sight_lines(
	m: CityAuditMap, r: Rect2i, only: Callable = Callable()
) -> PackedInt32Array:
	var rw: int = r.size.x
	var horiz: PackedInt32Array = _runs(m, r, true)
	var vert: PackedInt32Array = _runs(m, r, false)
	var out: PackedInt32Array = PackedInt32Array()
	for y: int in r.size.y:
		for x: int in rw:
			var gx: int = r.position.x + x
			var gy: int = r.position.y + y
			if m.cell(gx, gy) != SimConst.C_WALK:
				continue
			if only.is_valid() and not only.call(gx, gy):
				continue
			@warning_ignore("return_value_discarded")
			out.append(maxi(horiz[y * rw + x], vert[y * rw + x]))
	return out


## The open run length through each cell of r along one axis (0 on solid cells).
static func _runs(m: CityAuditMap, r: Rect2i, along_x: bool) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	@warning_ignore("return_value_discarded")
	out.resize(r.size.x * r.size.y)
	var lines: int = r.size.y if along_x else r.size.x
	var span: int = r.size.x if along_x else r.size.y
	for l: int in lines:
		var start: int = 0
		for k: int in span + 1:
			var x: int = k if along_x else l
			var y: int = l if along_x else k
			var is_open: bool = (
				k < span and CityAuditMap.open(m.cell(r.position.x + x, r.position.y + y))
			)
			if is_open:
				continue
			for j: int in range(start, k):
				var jx: int = j if along_x else l
				var jy: int = l if along_x else j
				out[jy * r.size.x + jx] = k - start
			start = k + 1
	return out


## p50 / p95 / max of a list of lengths (nearest rank); zeros for an empty list.
static func stats(v: PackedInt32Array) -> Dictionary:
	if v.is_empty():
		return {"n": 0, "p50": 0, "p95": 0, "max": 0}
	var s: PackedInt32Array = v.duplicate()
	s.sort()
	return {
		"n": s.size(),
		"p50": s[clampi(ceili(s.size() * 0.5) - 1, 0, s.size() - 1)],
		"p95": s[clampi(ceili(s.size() * 0.95) - 1, 0, s.size() - 1)],
		"max": s[s.size() - 1],
	}
