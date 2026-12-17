class_name DockLanes08
extends RefCounted
## Navigation and cover share the same barricades. Low obstacles stop feet,
## not fire. Shots aimed at a fortified robot can be absorbed by the wall.
const MIN := Vector2(39, 196)
const MAX := Vector2(1241, 556)
const PUMPS: Array[Vector2] = [Vector2(638, 233), Vector2(638, 518)]
const JUNK: Array[Vector2] = [Vector2(531, 324), Vector2(747, 441)]
const STONE: Array[Vector2] = [Vector2(757, 323), Vector2(508, 455)]
const ROUTES: Array[int] = [231, 382, 527]
const CELL: float = 10.
var blocks: Array[Rect2] = []
var fixed: Array[Rect2] = []
var _grid := AStarGrid2D.new()


func _init() -> void:
	for point: Vector2 in JUNK + STONE:
		fixed.append(Rect2(point - Vector2(42, 23), Vector2(84, 46)))
	for point: Vector2 in PUMPS:
		fixed.append(Rect2(point - Vector2(20, 17), Vector2(40, 34)))
	_grid.cell_size = Vector2.ONE * CELL
	_grid.offset = MIN
	_grid.region = Rect2i(0, 0, 121, 37)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()


func rebuild(pieces: Array[DockPiece08]) -> void:
	blocks = fixed.duplicate()
	for p: DockPiece08 in pieces:
		if p.mobile() or p.hp <= 0:
			continue
		var size := Vector2(p.radius() + 8, p.radius() * .73 + 7)
		if p.role == DockPiece08.Role.WALL:
			size = Vector2(18, 38)
		blocks.append(Rect2(p.at - size, size * 2))
	_grid.fill_solid_region(_grid.region, false)
	for box: Rect2 in blocks:
		var low: Vector2i = cell(box.position)
		var high: Vector2i = cell(box.end)
		_grid.fill_solid_region(Rect2i(low, high - low + Vector2i.ONE), true)


func cell(p: Vector2) -> Vector2i:
	return Vector2i(((p.clamp(MIN, MAX) - MIN) / CELL).round())


func allowed(p: Vector2) -> bool:
	if p != p.clamp(MIN, MAX):
		return false
	for box: Rect2 in blocks:
		if box.has_point(p):
			return false
	return true


func _open(p: Vector2) -> Vector2i:
	var start := cell(p)
	if not _grid.is_point_solid(start):
		return start
	var best: Vector2i = start
	var near: float = INF
	for delta: int in range(1, 13):
		for dy: int in range(-delta, delta + 1):
			for dx: int in range(-delta, delta + 1):
				if maxi(absi(dx), absi(dy)) != delta:
					continue
				var test: Vector2i = start + Vector2i(dx, dy)
				if not _grid.is_in_boundsv(test) or _grid.is_point_solid(test):
					continue
				var dist: float = p.distance_squared_to(_grid.get_point_position(test))
				if dist < near:
					best = test
					near = dist
		if near < delta * delta * CELL * CELL:
			break
	return best


func clear_line(a: Vector2, b: Vector2) -> bool:
	for box: Rect2 in blocks:
		var low: Vector2 = box.position
		var high: Vector2 = box.end
		if (a.x < low.x and b.x < low.x) or (a.x >= high.x and b.x >= high.x):
			continue
		if (a.y < low.y and b.y < low.y) or (a.y >= high.y and b.y >= high.y):
			continue
		# Keep corner clearance when steering diagonally through a formation.
		return false
	return true


func order(p: DockPiece08, target: Vector2) -> void:
	var start: Vector2i = _open(p.at)
	var finish: Vector2i = _open(target)
	p.path = _grid.get_point_path(start, finish)
	if p.path.size() > 1:
		p.path.remove_at(0)
	p.goal = _grid.get_point_position(finish)


func intercept(from: Vector2, dest: DockPiece08, pieces: Array[DockPiece08]) -> DockPiece08:
	if dest.role == DockPiece08.Role.WALL:
		return dest
	var best := dest
	for cover: DockPiece08 in pieces:
		if cover.hp <= 0 or cover.role != DockPiece08.Role.WALL:
			continue
		var box := Rect2(cover.at - Vector2(13, 46), Vector2(26, 92))
		if (
			(
				Geometry2D.segment_intersects_segment(
					from, dest.at, box.position + Vector2(13, 0), box.end - Vector2(13, 0)
				)
				!= null
			)
			and cover.at.distance_squared_to(from) < best.at.distance_squared_to(from)
		):
			best = cover
	return best
