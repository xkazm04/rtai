class_name EditionAccents
extends Node2D
## Short tapered brush strokes around a world-space contact, always below the HUD.

const INK: Color = Color("211a16")
const CREAM: Color = Color("ffe7c6")
const GOLD: Color = Color("ffb32c")
const MINT: Color = Color("5efde2")
const RED: Color = Color("ff610d")
var _camera: Camera3D
var _center: Vector3
var _tone: Color
var _strength: float
var _left: int = 0
var _angle: float = 0.
var _charge: float = 0.
var _hand: Vector3
var _beat: float = 0.


func charge(hand: MeshInstance3D, strength: float, tick: int) -> void:
	if strength <= 0. and _charge <= 0.:
		return
	_charge = strength
	_hand = hand.to_global(Vector3(0., -.36, 0.))
	_beat = tick * .27
	queue_redraw()


func _current() -> void:
	if _charge <= 0. or _camera.is_position_behind(_hand):
		return
	var root: Vector2 = _camera.unproject_position(_hand)
	var size: float = get_viewport_rect().size.y / 800. * _charge
	for i: int in 10:
		draw_circle(root, size * (18. + i * 2.7), Color(MINT, .032 * _charge))
	var at := root + Vector2(-9., 23.) * size
	for i: int in 16:
		var t: float = i / 15.
		var dir: Vector2 = Vector2.from_angle(1.84 - 3.64 * t)
		var spike: float = 23. + 5.8 * cos(21. * t + _beat) + 2.9 * sin(i * 3.1)
		var point: Vector2 = root + dir * size * spike
		_spark(at, point, size)
		at = point
	for i: int in 7:
		var jitter: float = cos(_beat + i * 2.35) * 5.6
		var point := root + Vector2(-6. + jitter + i * 1.7, -23. - i * 8.) * size
		_spark(at, point, size)
		at = point


func _spark(a: Vector2, b: Vector2, size: float) -> void:
	for i: int in 3:
		var hue := Color(MINT, (.16 + i * .38) * _charge)
		if i == 2:
			hue = Color("dffff3")
			hue.a = _charge
		draw_line(a, b, hue, (8. - 3. * i) * size, true)


func update(duel: DuelState3D, camera: Camera3D) -> void:
	_camera = camera
	if _left > 0:
		_left -= 1
		queue_redraw()
	if duel.tick < duel.INTRO:
		return
	var at: Vector3 = DuelKit3D.at(duel.player, 1.07 + duel.height())
	var core: Vector3 = DuelKit3D.at(duel.boss, 2.37)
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
	_current()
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
