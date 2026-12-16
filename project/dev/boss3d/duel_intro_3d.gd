class_name DuelIntro3D
extends Node2D
## Orthographic opening cutouts. Both passes read exactly the same live simulation.
const RIVET: String = "res://features/characters/art/d5/rivet/"
const CUT: int = 30
const FINISH: int = 51
const HELMET: Texture2D = preload(RIVET + "helmet.png")
const COLLAR: Texture2D = preload(RIVET + "collar.png")
const CLAW: Texture2D = preload(RIVET + "claw_closed.png")
const SHOULDER: Texture2D = preload(RIVET + "l_upperarm.png")

var rig: DuelRig3D
var state: DuelState3D
var _camera: DuelCamera3D


func update(d: DuelState3D, camera: DuelCamera3D) -> void:
	state = d
	_camera = camera
	visible = d.tick <= FINISH
	if visible:
		queue_redraw()


func project(v: Vector2, height: float) -> Vector2:
	return _camera.unproject_position(DuelKit3D.at(v, height))


func piece(tex: Texture2D, point: Vector2, angle: float, span: Vector2) -> void:
	draw_set_transform(point, angle)
	draw_texture_rect(tex, Rect2(-span * .5, span), false)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if not state:
		return
	var screen: Vector2 = get_viewport_rect().size
	var age: float = state.tick - CUT
	if age < 0:
		draw_rect(Rect2(Vector2.ZERO, screen), Color(.14, .08, .19, .16))
		var p: Vector2 = project(state.boss, 3.2)
		var px: float = p.distance_to(project(state.boss + Vector2.RIGHT, 3.2))
		rig.draw_overhead(self, p, px, state.facing.angle() - PI * .5)
		_rivet()
		_package()
	var power: float = smoothstep(-21, 0, age) * (1. - smoothstep(0, 20, age))
	if power > 0.:
		var origin: Vector2 = project(state.player, 1.)
		var radius: float = (age + 21) * screen.y / 36.
		draw_arc(origin, radius, 0, TAU, 104, Color(DuelHud3D.SOUL, power), 2. + power * 5, true)
		draw_arc(origin, radius * .92, 0, TAU, 104, Color(DuelHud3D.PAPER, power * .8), 2., true)
		for j: int in 34:
			var dir: Vector2 = Vector2.RIGHT.rotated(j * 2.39)
			var start: float = screen.y * (.24 + .16 * sin(j * 6.66) + power * .09)
			draw_line(
				origin + dir * start,
				origin + dir * (start + 103 * power),
				Color(DuelHud3D.PAPER, power * .62),
				1. + j % 3,
				true
			)
		draw_rect(Rect2(Vector2.ZERO, screen), Color(DuelHud3D.SOUL, .25 * power * power))


func _package() -> void:
	var at: Vector2 = state.target if state.approach else state.first_mark
	var p: Vector2 = project(at, .1)
	var src: Vector2 = project(state.boss, 3.2)
	var px: float = p.distance_to(project(at + Vector2.RIGHT, .1))
	var span: float = px * state.score.opener_radius
	if state.approach > 0:
		var wait: float = float(state.approach) / state.ARRIVAL
		var ready: bool = state.show_timing and state.approach <= state.score.guard_ticks
		var ink: Color = DuelHud3D.SOUL if ready or state.parry else DuelHud3D.AMBER
		if state.show_areas:
			draw_circle(p, span, Color(ink, .16))
			draw_arc(p, span, 0., TAU, 96, DuelHud3D.INK, 7., true)
			draw_arc(p, span, 0., TAU, 96, ink, 3., true)
			var closing: float = span * (1. + wait * .95)
			draw_arc(p, closing, 0., TAU, 96, DuelHud3D.INK, 6., true)
			draw_arc(p, closing, 0., TAU, 96, ink, 3., true)
		var t: float = 1. - wait
		var from: Vector2 = src.lerp(p, t) + Vector2.RIGHT * 110. * sin(t * PI)
		draw_circle(src.lerp(p, t), px * .37, Color(.04, .02, .09, .44))
		var tangent: Vector2 = p - src + Vector2.RIGHT * 110. * PI * cos(t * PI)
		_trails(from, tangent.normalized(), px * sin(t * PI), DuelHud3D.AMBER)
		rig.draw_token(self, from, t * TAU, px * (1. + .57 * sin(t * PI)))
	elif state.caught and state.tick < 25:
		var t: float = float(state.tick) / 25.
		var to: Vector2 = p.lerp(src, t) + Vector2.LEFT * 80. * sin(t * PI)
		draw_line(p, to, Color(DuelHud3D.SOUL, .81), 4., true)
		rig.draw_token(self, to, t * TAU, px * 1.3)


func _trails(point: Vector2, axis: Vector2, length_px: float, color: Color) -> void:
	for i: int in 3:
		var mid: Vector2 = point + axis.orthogonal() * (i - 1) * length_px * .52
		var tip: Vector2 = mid - axis * (1.64 + i * .29) * length_px
		draw_line(mid, tip, DuelHud3D.INK, 4., true)
		draw_line(mid, tip, color if i else DuelHud3D.PAPER, 2., true)


func _rivet() -> void:
	var height: float = 1.49 + state.height()
	var p: Vector2 = project(state.player, height)
	var px: float = p.distance_to(project(state.player + Vector2.RIGHT, height))
	var dir: Vector2 = state.player.direction_to(state.boss)
	var side: Vector2 = dir.orthogonal()
	draw_circle(project(state.player, 0), px * .66, Color(.06, .03, .1, .36))
	var reach: float = smoothstep(0., 6., state.jab) * (1. - smoothstep(8., 11., state.jab))
	var twist: float = smoothstep(0., 2., state.jab) * sin(state.jab * .39)
	for s: float in [-1., 1.]:
		var offset: float = (
			sin((state.tick - state.approach) * .36) * s * state.velocity.length() * .036
		)
		piece(SHOULDER, p + side * s * .38 * px, dir.angle(), Vector2(.51, .32) * px)
		var guard: float = minf(1., state.parry * .27)
		var rear: float = minf(1., state.dodge * .31)
		var spread: float = .55 - .31 * guard + .12 * rear
		var forward: float = .33 + offset + .44 * guard - .72 * rear
		var hand: Vector2 = p + (side * s * spread + dir * forward) * px
		if s > 0. and state.jab:
			hand += px * (dir * reach * .94 - side * (.4 * reach + .29 * twist))
			draw_line(p + side * px * .46, hand, Color(DuelHud3D.SOUL, reach), .14 * px, true)
		else:
			hand -= dir * reach * .4 * px
		piece(CLAW, hand, dir.angle() + twist * .39, Vector2(.49, .37) * px)
	piece(COLLAR, p, dir.angle() + twist * .41, Vector2.ONE * px * .95)
	piece(HELMET, p, dir.angle(), Vector2(.7, .57) * px)
