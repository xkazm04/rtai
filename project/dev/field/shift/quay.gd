class_name ShiftQuay01
extends RefCounted
## X and Z in metres on the pontoons around the Don’s private barge. Mouse and crew orders
## use the same surface as manual stick movement. One grid square is half a metre.
enum Site { DESK, COLD, SCALE, TRAM, CAFE, EXIT, SERVICE }

const SPOTS: Array[Vector2] = [
	Vector2(0, 8),
	Vector2(-19., -7.5),
	Vector2(-15., -15.),
	Vector2(4., -16.5),
	Vector2(-4., -9.5),
	Vector2(8.43, -6.),
	Vector2(-13.5, -2.62)
]
const SPECIALIST: Array[int] = [0, 1, 2, 0, 0, 0, 0]
var open: bool = false
var gate: int = Site.EXIT
var at: Vector2 = SPOTS[0]
var heading: float = 2.24
var target: int = -1
var travelled: float = 0.
var moved: bool = false
var steps := PackedVector2Array()
var _deck := preload("res://dev/field/shift/deck.gd").new()


func unlock(debt: bool = false) -> void:
	open = true
	gate = Site.SERVICE if debt else Site.EXIT
	_deck.unlock(debt)


func accessible(p: Vector2) -> bool:
	return _deck.accessible(p)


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


func _route(p: Vector2, site: int) -> void:
	target = site
	steps = _deck.route(at, p)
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
