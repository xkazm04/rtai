class_name ShiftQuay01
extends RefCounted
## X and Z in metres on the bonded side of the checkpoint. Mouse and crew orders
## use the same surface as manual stick movement. One grid square is half a metre.
enum Site { DESK, COLD, SCALE, TRAM, CAFE, EXIT, SERVICE }

const SPOTS: Array[Vector2] = [
	Vector2.ZERO,
	Vector2(-19., -7.5),
	Vector2(-15., -15.),
	Vector2(4., -16.5),
	Vector2(-4., -9.5),
	Vector2(8.43, -6.),
	Vector2(-13.5, -2.62)
]
const SPECIALIST: Array[int] = [0, 1, 2, 0, 0, 0, 0]
const PLAZA := Rect2(-5.4, -19., 6.05, 20.45)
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

var open: bool = false
var gate: int = Site.EXIT
var at := Vector2.ZERO
var heading: float = 2.24
var target: int = -1
var travelled: float = 0.
var moved: bool = false
var steps := PackedVector2Array()
var _grid := AStarGrid2D.new()


func _init() -> void:
	_grid.region = Rect2i(-42, -38, 61, 42)
	_grid.cell_size = Vector2(.5, .5)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	_mark_grid()


func _mark_grid() -> void:
	for x: int in range(-42, 19):
		for z: int in range(-38, 4):
			var cell := Vector2i(x, z)
			_grid.set_point_solid(cell, not accessible(Vector2(cell) * .5))


func unlock(debt: bool = false) -> void:
	open = true
	gate = Site.SERVICE if debt else Site.EXIT
	_mark_grid()


func accessible(p: Vector2) -> bool:
	for box: Rect2 in BLOCKS:
		if box.has_point(p):
			return false
	if open:
		var crossing: Rect2 = PLANK if gate == Site.SERVICE else CHANNEL
		if crossing.has_point(p):
			return true
	return PLAZA.has_point(p) or WEST.has_point(p) or EAST.has_point(p)


func nearest(radius: float = 2.24) -> int:
	var found: int = -1
	for i: int in SPOTS.size():
		if not enabled(i):
			continue
		var distance: float = at.distance_to(SPOTS[i])
		if distance <= radius:
			found = i
			radius = distance
	return found


func enabled(site: int) -> bool:
	return site == gate if open else site < Site.EXIT


func position3(site: int) -> Vector3:
	var p: Vector2 = SPOTS[site]
	return Vector3(p.x, 0., p.y)


func advance(cmd: ShiftCommand01) -> int:
	moved = false
	if cmd.site >= 0 and enabled(cmd.site):
		_route(SPOTS[cmd.site], cmd.site)
	elif cmd.destination.is_finite() and accessible(cmd.destination):
		_route(cmd.destination, -1)
	if cmd.press and cmd.site < 0 and not cmd.destination.is_finite():
		var i: int = nearest()
		if i >= 0 and not open:
			stop()
			return i
		if i >= 0:
			go_to(i)
	if cmd.motion.length_squared() > .015:
		stop()
		_manual(cmd.motion)
	elif not steps.is_empty():
		_auto()
	if target >= 0 and steps.is_empty():
		var arrival: int = target
		stop()
		if at.distance_to(SPOTS[arrival]) < 1.6:
			return arrival
	return nearest(1.05) if open else -1


func stop() -> void:
	moved = false
	target = -1
	steps.clear()


func go_to(site: int) -> void:
	_route(SPOTS[site], site)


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


func _route(p: Vector2, site: int) -> void:
	target = site
	steps = _grid.get_point_path(_cell(at), _cell(p))
	if steps.size() > 1 and _clear(at, steps[1]):
		steps.remove_at(0)
	if site < 0:
		@warning_ignore("return_value_discarded")
		steps.append(p)


func _manual(v: Vector2) -> void:
	var p: Vector2 = at
	var delta: Vector2 = v.limit_length() * (3.96 / 60.)
	if accessible(p + Vector2(delta.x, 0.)):
		p.x += delta.x
	if accessible(p + Vector2(0., delta.y)):
		p.y += delta.y
	_move(p)


func _auto() -> void:
	var left: float = 3.96 / 60.
	while left > .0001 and not steps.is_empty():
		var p: Vector2 = steps[0]
		var distance: float = at.distance_to(p)
		_move(at.move_toward(p, left))
		if distance <= left:
			steps.remove_at(0)
		left -= distance


func _move(next: Vector2) -> void:
	var delta: Vector2 = next - at
	if delta.length_squared() < .000001:
		return
	moved = true
	heading = atan2(delta.x, delta.y)
	travelled += delta.length()
	at = next
