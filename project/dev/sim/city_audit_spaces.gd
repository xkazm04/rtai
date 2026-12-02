class_name CityAuditSpaces
extends RefCounted
## The enclosed spaces of the arena audit (w07 VC-12): walk cells of an open-space kind (plaza,
## yard_quay, alley, court) joined 4-connected into one space. Per space: its kind, m2, entrances
## (runs of open cells along each side, see _entrances: an open plaza has 4, an alley through a
## block 2, a court with one mouth 1; the cells just outside the window count, and a space cut by
## the window edge gets a door there), the solid cover pieces touching it and its
## longest straight sight line. A space with one entrance is a dead end.

const SPACE_KINDS: Array[String] = ["plaza", "yard_quay", "alley", "court"]
const GAP_M: int = 3


static func of(m: CityAuditMap, r: Rect2i) -> Array[Dictionary]:
	var seen: Dictionary[int, bool] = {}
	var out: Array[Dictionary] = []
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			if seen.has(y * m.w + x) or not _is_space(m, x, y):
				continue
			out.append(_one(m, r, Vector2i(x, y), seen))
	return out


static func _is_space(m: CityAuditMap, x: int, y: int) -> bool:
	return m.cell(x, y) == SimConst.C_WALK and SPACE_KINDS.has(CityAuditCore.kind_of(m, x, y))


static func _one(
	m: CityAuditMap, r: Rect2i, at: Vector2i, seen: Dictionary[int, bool]
) -> Dictionary:
	var kind: String = CityAuditCore.kind_of(m, at.x, at.y)
	var cells: Dictionary[int, bool] = {at.y * m.w + at.x: true}
	var todo: Array[Vector2i] = [at]
	var doors: Dictionary[int, Vector2i] = {}
	var props: Dictionary[int, bool] = {}
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			var key: int = q.y * m.w + q.x
			if cells.has(key):
				continue
			if (
				r.has_point(q)
				and _is_space(m, q.x, q.y)
				and CityAuditCore.kind_of(m, q.x, q.y) == kind
			):
				cells[key] = true
				todo.append(q)
			elif CityAuditMap.open(m.cell(q.x, q.y)):
				doors[key] = d
			elif m.cell(q.x, q.y) == SimConst.C_PROP:
				props[key] = true
	for key: int in cells:
		seen[key] = true
	var inside: Callable = func(x: int, y: int) -> bool: return cells.has(y * m.w + x)
	return {
		"kind": kind,
		"at": [at.x, at.y],
		"m2": cells.size(),
		"entrances": _entrances(m, doors),
		"cover": _prop_pieces(m, props),
		"sight_max": CityAuditCore.stats(CityAuditCore.sight_lines(m, r, inside))["max"],
	}


## Entrances: per side (the step from the space to the open cell), runs of open cells along that
## side's lines; a gap of at most GAP_M cells (a bin, a bollard, a lamp's box) does not split a
## run, a stretch of wall longer than that does.
static func _entrances(m: CityAuditMap, doors: Dictionary[int, Vector2i]) -> int:
	var lines: Dictionary[Vector3i, PackedInt32Array] = {}
	for key: int in doors:
		var d: Vector2i = doors[key]
		var c: Vector2i = Vector2i(key % m.w, floori(key / float(m.w)))
		var line: int = c.y if d.y != 0 else c.x
		var along: int = c.x if d.y != 0 else c.y
		var k: Vector3i = Vector3i(d.x, d.y, line)
		if not lines.has(k):
			lines[k] = PackedInt32Array()
		@warning_ignore("return_value_discarded")
		lines[k].append(along)
	var n: int = 0
	for k: Vector3i in lines:
		var v: PackedInt32Array = lines[k]
		v.sort()
		n += 1
		for i: int in range(1, v.size()):
			if v[i] - v[i - 1] > GAP_M + 1:
				n += 1
	return n


## Distinct C_PROP pieces among the given touching cells.
static func _prop_pieces(m: CityAuditMap, touching: Dictionary[int, bool]) -> int:
	var seen: Dictionary[int, bool] = {}
	var n: int = 0
	for key: int in touching:
		if seen.has(key):
			continue
		n += 1
		@warning_ignore("return_value_discarded")
		CityAuditCore.flood(m, Vector2i(key % m.w, floori(key / float(m.w))), seen)
	return n
