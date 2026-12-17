extends RefCounted
## Keep the campaign HUD fixed while sampling and drawing the battle at a
## common zoom. Wheel zoom preserves the point under the cursor where possible.
const ORIGIN := Vector2(640, 353)
const HALF := Vector2(640, 285)
const WINDOW := Rect2(24, 81, 181, 70)
const MAP := Rect2(30, 86, 169, 60)
var zoom: float = 1.
var focus: Vector2 = ORIGIN
var _wanted: float = 1.
var _pin: Vector2 = ORIGIN


func project(world: Vector2) -> Vector2:
	return ORIGIN + (world - focus) * zoom


func ground(point: Vector2) -> Vector2:
	return (point - ORIGIN) / zoom + focus


func _inside() -> void:
	var margin: Vector2 = HALF * (1. - 1. / zoom)
	focus = focus.clamp(ORIGIN - margin, ORIGIN + margin)


func map_point(pos: Vector2) -> Vector2:
	return (pos - MAP.position) * HALF * 2. / MAP.size + ORIGIN - HALF


func jump(pos: Vector2) -> void:
	focus = map_point(pos)
	_inside()


func wheel(direction: float, point: Vector2) -> void:
	_pin = point
	_wanted = clampf(_wanted + direction * .3, 1., 2.2)


func manual(point: Vector2, frozen: bool) -> void:
	if frozen:
		return
	if absf(zoom - _wanted) > .0001:
		var before := ground(_pin)
		zoom = move_toward(zoom, _wanted, .055)
		focus += before - ground(_pin)
	elif zoom > 1.:
		var step := Vector2.ZERO
		if point.x > 0 and point.x < 1280 and point.y > 57 and point.y < 647:
			step.x = clampf((point.x - 1242.) / 35., 0., 1.) - clampf((38. - point.x) / 35., 0., 1.)
			step.y = clampf((point.y - 595.) / 39., 0., 1.) - clampf((108. - point.y) / 39., 0., 1.)
		focus += step * 9. / zoom
	_inside()


## A moving commander's view through the same limits as manual controls.
## The show pilot never consults a render frame to decide where to look.
func follow(tick: int, reduced: bool) -> void:
	if reduced:
		return
	var route: Array[Vector4] = [
		Vector4(0, 640, 353, 1.),
		Vector4(95, 640, 353, 1.),
		Vector4(235, 440, 332, 1.41),
		Vector4(413, 536, 315, 1.43),
		Vector4(557, 621, 430, 1.48),
		Vector4(775, 703, 298, 1.56),
		Vector4(960, 640, 353, 1.),
		Vector4(1110, 640, 353, 1.),
		Vector4(1300, 632, 411, 1.27),
		Vector4(1585, 600, 319, 1.35),
		Vector4(1785, 646, 314, 1.5),
		Vector4(1980, 640, 353, 1.),
		Vector4(2210, 640, 353, 1.),
		Vector4(2420, 699, 364, 1.22),
		Vector4(2650, 798, 407, 1.53),
		Vector4(2850, 716, 370, 1.20),
		Vector4(3080, 841, 377, 1.55),
		Vector4(3260, 640, 353, 1.),
		Vector4(3370, 640, 353, 1.),
		Vector4(3590, 795, 378, 1.34),
		Vector4(3810, 861, 380, 1.59),
		Vector4(4000, 839, 367, 1.48)
	]
	for i: int in range(1, route.size()):
		var end: Vector4 = route[i]
		if tick <= end.x or i == route.size() - 1:
			var start: Vector4 = route[i - 1]
			var key: Vector4 = start.lerp(end, smoothstep(start.x, end.x, tick))
			focus = Vector2(key.y, key.z)
			zoom = key.w
			_inside()
			return
