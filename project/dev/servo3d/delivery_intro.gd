class_name DeliveryIntro
extends Node2D
## Orthographic opening cutouts. Both passes read exactly the same live simulation.
const SERVO: String = "res://features/bosses/servo/art/"
const RIVET: String = "res://features/characters/art/d5/rivet/"
const CUT: int = 47
const FINISH: int = 68
const RACK: Texture2D = preload(SERVO + "rack3.png")
const PAD: Texture2D = preload(SERVO + "pad_hazard.png")
const CRATE: Texture2D = preload(SERVO + "crate.png")
const ARM: Texture2D = preload(SERVO + "arm.png")
const TORSO: Texture2D = preload(SERVO + "torso.png")
const HEAD: Texture2D = preload(SERVO + "head.png")
const HELMET: Texture2D = preload(RIVET + "helmet.png")
const COLLAR: Texture2D = preload(RIVET + "collar.png")
const CLAW: Texture2D = preload(RIVET + "claw_closed.png")
const SHOULDER: Texture2D = preload(RIVET + "l_upperarm.png")

var _d: DeliveryDuel
var _camera: DeliveryCamera


func update(d: DeliveryDuel, camera: DeliveryCamera) -> void:
	_d = d
	_camera = camera
	visible = d.tick <= FINISH
	if visible:
		queue_redraw()


func _draw() -> void:
	if not _d:
		return
	var screen: Vector2 = get_viewport_rect().size
	var age: float = _d.tick - CUT
	if age < 0:
		draw_rect(Rect2(Vector2.ZERO, screen), Color(.14, .08, .19, .16))
		_servo()
		_rivet()
		_package()
	var power: float = smoothstep(-21, 0, age) * (1. - smoothstep(0, 20, age))
	if power > 0.:
		var origin: Vector2 = _at(_d.player, 1.)
		var radius: float = (age + 21) * screen.y / 36.
		draw_arc(origin, radius, 0, TAU, 104, Color(DeliveryHud.SOUL, power), 2. + power * 5, true)
		draw_arc(origin, radius * .92, 0, TAU, 104, Color(DeliveryHud.PAPER, power * .8), 2., true)
		for j: int in 34:
			var dir: Vector2 = Vector2.RIGHT.rotated(j * 2.39)
			var start: float = screen.y * (.24 + .16 * sin(j * 6.66) + power * .09)
			draw_line(
				origin + dir * start,
				origin + dir * (start + 103 * power),
				Color(DeliveryHud.PAPER, power * .62),
				1. + j % 3,
				true
			)
		draw_rect(Rect2(Vector2.ZERO, screen), Color(DeliveryHud.SOUL, .25 * power * power))


func _package() -> void:
	var at: Vector2 = _d.target if _d.approach else _d.first_mark
	var p: Vector2 = _at(at, .1)
	var src: Vector2 = _at(_d.boss, 3.2)
	var px: float = p.distance_to(_at(at + Vector2.RIGHT, .1))
	var span: float = px * _d.move.reach
	if _d.approach > 0:
		var wait: float = float(_d.approach) / _d.ARRIVAL
		var ready: bool = _d.approach <= _d.score.guard_ticks
		var ink: Color = DeliveryHud.SOUL if ready or _d.parry else DeliveryHud.AMBER
		draw_circle(p, span, Color(ink, .16))
		draw_arc(p, span, 0., TAU, 96, DeliveryHud.INK, 7., true)
		draw_arc(p, span, 0., TAU, 96, ink, 3., true)
		var closing: float = span * (1. + wait * .95)
		draw_arc(p, closing, 0., TAU, 96, DeliveryHud.INK, 6., true)
		draw_arc(p, closing, 0., TAU, 96, ink, 3., true)
		var t: float = 1. - wait
		var from: Vector2 = src.lerp(p, t) + Vector2.RIGHT * 110. * sin(t * PI)
		draw_circle(src.lerp(p, t), px * .37, Color(.04, .02, .09, .44))
		var tangent: Vector2 = p - src + Vector2.RIGHT * 110. * PI * cos(t * PI)
		_trails(from, tangent.normalized(), px * sin(t * PI), DeliveryHud.AMBER)
		_piece(CRATE, from, t * TAU, Vector2.ONE * px * (1. + .57 * sin(t * PI)))
	elif _d.caught and _d.tick < 25:
		var t: float = float(_d.tick) / 25.
		var to: Vector2 = p.lerp(src, t) + Vector2.LEFT * 80. * sin(t * PI)
		draw_line(p, to, Color(DeliveryHud.SOUL, .81), 4., true)
		_piece(CRATE, to, t * TAU, Vector2.ONE * px * 1.3)


func _trails(point: Vector2, axis: Vector2, length_px: float, color: Color) -> void:
	for i: int in 3:
		var mid: Vector2 = point + axis.orthogonal() * (i - 1) * length_px * .52
		var tip: Vector2 = mid - axis * (1.64 + i * .29) * length_px
		draw_line(mid, tip, DeliveryHud.INK, 4., true)
		draw_line(mid, tip, color if i else DeliveryHud.PAPER, 2., true)


func _at(v: Vector2, height: float) -> Vector2:
	return _camera.unproject_position(DeliveryKit.at(v, height))


func _servo() -> void:
	var p: Vector2 = _at(_d.boss, 3.2)
	var px: float = p.distance_to(_at(_d.boss + Vector2.RIGHT, 3.2))
	var rot: float = _d.facing.angle() - PI * .5
	var side: Vector2 = Vector2.RIGHT.rotated(rot)
	draw_circle(_at(_d.boss, 0), px * 1.65, Color(.06, .03, .1, .33))
	for s: float in [-1., 1.]:
		var hand: Vector2 = _d.boss + _d.facing * 1.56 + side * s * 3.1
		var disc: Vector2 = _at(hand, 1.58)
		var elbow: Vector2 = p + side * s * .74 * px
		_piece(
			ARM,
			elbow.lerp(disc, .5),
			elbow.direction_to(disc).angle() - PI * .5,
			Vector2(.6 * px, elbow.distance_to(disc))
		)
		_piece(PAD, disc, (_d.tick - _d.approach) * .087 * s, Vector2.ONE * 1.88 * px)
		var wing: Vector2 = _at(_d.boss + side * s * 1.65 - _d.facing * .63, 4.)
		_piece(RACK, wing, rot, Vector2(2.94, 2.38) * px)
	_piece(TORSO, p, rot, Vector2(1.84, 1.76) * px)
	_piece(HEAD, p + _d.facing * px * .78, rot, Vector2(1.17, 1.35) * px)


func _rivet() -> void:
	var p: Vector2 = _at(_d.player, 1.49)
	var px: float = p.distance_to(_at(_d.player + Vector2.RIGHT, 1.49))
	var dir: Vector2 = _d.player.direction_to(_d.boss)
	var side: Vector2 = dir.orthogonal()
	draw_circle(_at(_d.player, 0), px * .66, Color(.06, .03, .1, .36))
	for s: float in [-1., 1.]:
		var offset: float = sin((_d.tick - _d.approach) * .28) * s * _d.velocity.length() * .036
		_piece(SHOULDER, p + side * s * .38 * px, dir.angle(), Vector2(.51, .32) * px)
		var hand: Vector2 = p + (side * s * .55 + dir * (.33 + offset)) * px
		_piece(CLAW, hand, dir.angle(), Vector2(.49, .37) * px)
	_piece(COLLAR, p, dir.angle(), Vector2.ONE * px * .95)
	_piece(HELMET, p, dir.angle(), Vector2(.7, .57) * px)


func _piece(tex: Texture2D, point: Vector2, angle: float, span: Vector2) -> void:
	draw_set_transform(point, angle)
	draw_texture_rect(tex, Rect2(-span * .5, span), false)
	draw_set_transform(Vector2.ZERO)
