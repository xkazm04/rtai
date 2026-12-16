class_name SilentMotion06
extends RefCounted
## Human steering, a click on the deck and a click on a terminal all feed here.
const SNEAK: float = 2.143
const DASH: float = 4.674
var at: Vector2
var face: float = 1.829
var speed: float = 0.
var travelled: float = 0.
var loud: bool = false
var target: int = -1
var route := PackedVector2Array()
var tucked: bool = true
var gait: float = 0.


func spawn(point: Vector2) -> void:
	at = point
	face = 1.829
	speed = 0.
	loud = false
	tucked = true
	cancel()


func cancel() -> void:
	route.clear()
	target = -1


func advance(roof: SilentDeck06, cmd: SilentIntent06) -> void:
	var manual: bool = cmd.move.length_squared() > .007
	if manual or cmd.stop:
		cancel()
	elif cmd.request >= 0 and cmd.request < roof.marks.size():
		var mark: SilentMark06 = roof.marks[cmd.request]
		if not mark.done and mark.online:
			target = cmd.request
			route = roof.path(at, mark.at)
	elif cmd.walk_to.is_finite() and roof.accessible(cmd.walk_to):
		target = -1
		route = roof.path(at, cmd.walk_to)
	var before: Vector2 = at
	var length: float = (DASH if cmd.quick else SNEAK) / 60.
	if manual:
		at = roof.slide(at, cmd.move.limit_length() * length)
	elif not route.is_empty():
		_follow(length)
	var moved: float = before.distance_to(at)
	travelled += moved
	gait += moved
	speed = moved * 60.
	loud = cmd.quick and speed > SNEAK + .1
	if moved > .00001:
		var next: float = before.direction_to(at).angle()
		face = rotate_toward(face, next, .209)
	tucked = not loud and _beside(roof)


func _beside(roof: SilentDeck06) -> bool:
	for prop: SilentCover06 in roof.cover:
		if prop.rect.grow(1.02).has_point(at):
			return true
	return false


func _follow(length: float) -> void:
	while length > .0001 and not route.is_empty():
		var d: float = at.distance_to(route[0])
		at = at.move_toward(route[0], length)
		if d <= length:
			route.remove_at(0)
		length -= d
