class_name EditionAccents
extends Node2D
## Short tapered brush strokes around a world-space contact, always below the HUD.

const INK: Color = Color("15162d")
const CREAM: Color = Color("fff3d6")
const GOLD: Color = Color("ffbe2e")
const MINT: Color = Color("31f2d1")
const RED: Color = Color("f1373f")
var _camera: Camera3D
var _center: Vector3
var _tone: Color
var _strength: float
var _left: int = 0
var _angle: float = 0.


func update(duel: DeliveryDuel, camera: Camera3D) -> void:
	_camera = camera
	if _left > 0:
		_left -= 1
		queue_redraw()
	if duel.tick < duel.INTRO:
		return
	var at: Vector3 = DeliveryKit.at(duel.player, 1.07 + duel.height())
	var core: Vector3 = DeliveryKit.at(duel.boss, 2.37)
	if &"break" in duel.cues or &"phase" in duel.cues or &"win" in duel.cues:
		_stamp(core, GOLD, 1.64)
	elif &"counter" in duel.cues or &"burst" in duel.cues:
		_stamp(at.lerp(core, .088), MINT, 1.18)
	elif &"slam" in duel.cues:
		_stamp(at, MINT, 1.55)
	elif &"hurt" in duel.cues:
		_stamp(at, RED, 1.23)
	elif &"hit" in duel.cues and _left < 3:
		var hand: Vector3 = at.move_toward(core, 1.36)
		_stamp(core if duel.distance() > 3.5 else hand, GOLD, 1.08 if duel.combo == 3 else .66)


func _stamp(center: Vector3, tone: Color, strength: float) -> void:
	_center = center
	_tone = tone
	_strength = strength
	_left = 9
	_angle = fmod(_angle + .67, TAU)
	queue_redraw()


func _draw() -> void:
	if _left <= 0 or _camera.is_position_behind(_center):
		return
	var point: Vector2 = _camera.unproject_position(_center)
	var size: float = get_viewport_rect().size.y / 800. * _strength
	var age: float = 1. - _left / 9.
	var scale_out: float = size * (.71 + .42 * smoothstep(0., .61, age))
	var count: int = 12 if _strength > 1. else 7
	for i: int in count:
		var dir: Vector2 = Vector2.from_angle(_angle + TAU * i / count + .22 * sin(i * 3.57))
		var radius: float = 49. + 22. * sin(i * 2.13)
		var a: Vector2 = point + dir * (radius + 43. * age) * scale_out
		var b: Vector2 = a + dir * (52. + 27. * cos(i * 2.07)) * scale_out * (1. - age)
		var brush: Vector2 = dir.orthogonal() * size * (5.3 - 4.4 * age)
		_stroke(a, b, brush * 1.33, INK)
		_stroke(a.lerp(b, .09), b.lerp(a, .12), brush, CREAM if i % 3 else _tone)


func _stroke(a: Vector2, b: Vector2, pen: Vector2, ink: Color) -> void:
	var shoulder: Vector2 = a.lerp(b, .72)
	draw_colored_polygon(PackedVector2Array([a, shoulder + pen, b, shoulder - pen * .47]), ink)
