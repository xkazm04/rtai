extends RefCounted
## Half-metre navigation grid shared by manual steering and route orders.
const VIP := Rect2(-5.4, 5.651, 6.05, 3.8)
const BRIDGE := Rect2(-4.3, -4.69, 2.4, 10.968)
const PLAZA := Rect2(-5.4, -19., 6.05, 15.474)
const WEST := Rect2(-21., -16.5, 17., 11.25)
const EAST := Rect2(-2., -19., 8.25, 15.25)
const CHANNEL := Rect2(5., -7.4, 4., 2.8)
const PLANK := Rect2(-14.53, -6.15, 2.1, 4.1)
const BLOCKS: Array[Rect2] = [
	Rect2(-13.3, -13.71, 3.66, 2.1),
	Rect2(-21., -11.12, 4.2, 2.41),
	Rect2(-17.24, -17.1, 4.48, 1.48),
	Rect2(-11.98, -17.31, 4.08, 1.56),
	Rect2(2.07, -19.1, 3.33, 1.51),
	Rect2(-9.36, -5.827, 5.121, 3.51),
	Rect2(-6.72, -7.64, 1.39, 1.317),
	Rect2(-2.346, -19., 3.315, 1.779),
	Rect2(-.34, -13.22, 3.69, 2.485),
	Rect2(-6.67, -13.18, 3.92, 2.48)
]

var _opening := Rect2()
var _grid := AStarGrid2D.new()


func _init() -> void:
	_grid.region = Rect2i(-42, -38, 61, 58)
	_grid.cell_size = Vector2(.5, .5)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	_mark_grid()


func _mark_grid() -> void:
	for x: int in range(-42, 19):
		for z: int in range(-38, 20):
			var cell := Vector2i(x, z)
			_grid.set_point_solid(cell, not accessible(Vector2(cell) * .5))


func unlock(debt: bool = false) -> void:
	_opening = PLANK if debt else CHANNEL
	_mark_grid()


func accessible(p: Vector2) -> bool:
	for box: Rect2 in BLOCKS:
		if box.has_point(p):
			return false
	if _opening.has_point(p):
		return true
	if VIP.has_point(p) or BRIDGE.has_point(p):
		return true
	return PLAZA.has_point(p) or WEST.has_point(p) or EAST.has_point(p)


func route(at: Vector2, p: Vector2) -> PackedVector2Array:
	var steps := _grid.get_point_path(_cell(at), _cell(p))
	if steps.size() > 1 and _clear(at, steps[1]):
		steps.remove_at(0)
	return steps


# Manual steering can leave a boot just over the edge of a cell. Snap to the
# closest reachable centre and only trim it off the path if the corner is clear.
func _cell(p: Vector2) -> Vector2i:
	var cell := Vector2i((p * 2.).round())
	var best := Vector2i.ZERO
	var nearest_dist: float = INF
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			var neighbor := cell + Vector2i(x, y)
			if not _grid.is_in_boundsv(neighbor) or _grid.is_point_solid(neighbor):
				continue
			var center: Vector2 = Vector2(neighbor) * .5
			var distance: float = p.distance_squared_to(center)
			if distance < nearest_dist and _clear(p, center):
				nearest_dist = distance
				best = neighbor
	return best


func _clear(a: Vector2, b: Vector2) -> bool:
	for i: int in range(1, 24):
		if not accessible(a.lerp(b, i / 24.)):
			return false
	return true
