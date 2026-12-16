class_name YardRivet
extends YardPaint
## Four painted parts sit on an articulated linkage. Wrist position derives
## from the tether before the elbow is solved, so the cable stays taut.

const HEAD := Rect2(117, 67, 415, 469)
const SUIT := Rect2(680, 102, 517, 474)
const BOOT := Rect2(80, 727, 492, 440)
const FIST := Rect2(715, 777, 460, 312)
const SHADOW := Color("8da6d4")

var f: YardRunner
var _dir := 1.
var _motion: float
var _phase: float
var _time: float
var _on: bool
var _base: Vector2
var _lean: float
var _grip: Vector2
var _goal: Vector2


func update(runner: YardRunner) -> void:
	f = runner
	position = f.p
	if f.pogo > 26 and f.map.at(f.latest).link == YardPier.Link.FORK:
		position.y += 25. * smoothstep(26., 30., f.pogo)
	visible = f.respawn == 0 or f.hurt > 7
	modulate = Color(1.055, 1.035, 1., 1.)
	if f.immunity > 0 and f.immunity % 12 < 5:
		modulate.a = .6
	if f.respawn > 0:
		modulate = Color(1.7, .45, .28, f.hurt / 23.)
	_dir = 1. if f.line.enabled else f.face
	_motion = clampf(absf(f.v.x) / f.SPEED, 0., 1.)
	_phase = f.sprint * .039
	_time = f.tick / 60.
	_on = f.floor_id >= 0
	var breath := 1.52 * sin(_time * 4.62)
	var bob := cos(_phase * 2.) * 3.07 * _motion
	var bend := sin(f.land * PI / 10.) * 9.
	_base = Vector2(0., -37. + breath)
	_lean = clampf(f.v.x * _dir * .00039, -.08, .187)
	if _on:
		_base.y += bob + bend
	elif f.line.enabled:
		_lean = f.line.angle * .179 + .023
		_base.y -= 3.
	else:
		_lean += f.v.y * .00018
	_goal = f.line.pin - position - _base
	_grip = Vector2(17., -30.) + (_goal - Vector2(17., -30.)).normalized() * 56.
	queue_redraw()


func _draw() -> void:
	if f.line.enabled:
		_wire(_base + _grip, _base + _goal)
	var origin := _base
	if f.respawn > 0:
		origin.y -= sin(f.hurt * PI / 23.) * 49.
	_go(origin, 0.)
	_arm(1.)
	_leg(-1.)
	_go(origin, _lean)
	art(PARTS, SUIT, Vector2(2., -22.), Vector2(57., 52.))
	var turn := .052 * sin(_phase) * _motion
	if f.line.enabled:
		turn = clampf(_goal.angle() * .18, -.34, .12)
	_go(origin + Vector2(1., -61.).rotated(_lean), _lean * .52 + turn)
	art(PARTS, HEAD, Vector2(3., -4.), Vector2(48., 55.))
	draw_circle(Vector2(15., 4.), 9., Color(JADE, .156))
	rule(Vector2(11., 1.), Vector2(18., 1.), WHITE, 1.7)
	_go(origin, 0.)
	_arm(-1.)
	_leg(1.)
	draw_set_transform(Vector2.ZERO)


func _go(pos: Vector2, angle: float) -> void:
	if f.respawn > 0:
		angle += (23. - f.hurt) * -.078
	draw_set_transform(Vector2(pos.x * _dir, pos.y), angle * _dir, Vector2(_dir, 1.))


func _wire(hand: Vector2, at: Vector2) -> void:
	for size: float in [20., 13., 8.]:
		rule(hand, at, Color(JADE, .085), size)
	rule(hand, at, Color("037da1"), 6.)
	rule(hand, at, JADE, 4.7)
	rule(hand, at, WHITE, 2.4)
	var t := fposmod(_time * 3.7, 1.)
	lamp(hand.lerp(at, t), 3.7, JADE)
	lamp(hand, 5.1, JADE)


func _leg(side: float) -> void:
	var near := side > 0.
	var start := Vector2(side * 5., 0.)
	var step := sin(_phase) * side
	var h := maxf(0., cos(_phase) * side)
	var swing := _motion * step
	var end := Vector2(side * 8. + swing * 27., -_base.y - 11. - h * _motion * 14.)
	var d := .54 * h * _motion
	if not _on:
		var twist := clampf(f.v.y * .001, -1., 1.)
		end = Vector2(side * 22. - 6., 18. + side * 5. + twist * 5.)
		if f.line.enabled:
			end = Vector2(side * 31. - 4., 19. - side * 2.)
		d = side * -.58
	var tint := Color.WHITE if near else SHADOW
	var knee := _joint(start, end, 21., -1.)
	_link(start, knee, 12., tint)
	_link(knee, end, 10., tint)
	bolt(knee, 5.4)
	_go(_base + end, d)
	art(PARTS, BOOT, Vector2(6., 1.), Vector2(30., 26.), tint)
	_go(_base, 0.)


func _arm(side: float) -> void:
	var upper := side > 0.
	var tint := Color.WHITE if not upper or f.line.enabled else SHADOW
	var start := Vector2(17. * side, -29.).rotated(_lean)
	var t := -side * sin(_phase) * _motion
	var end := Vector2(12. * side + 30. * t, 6. - absf(t) * 16.)
	if not _on:
		end = Vector2(side * 51., -24. - side * 19. + f.v.y * .009)
	if f.line.enabled:
		end = _grip if upper else Vector2(-66., -11.)
	var elbow := _joint(start, end, 25., 1.)
	_link(start, elbow, 17., tint)
	_link(elbow, end, 14., tint)
	var cuff := end.lerp(elbow, .34)
	var n := (end - elbow).normalized().orthogonal() * 6.6
	rule(cuff - n, cuff + n, Color(JADE, .52), 7.)
	rule(cuff - n, cuff + n, JADE, 3.)
	bolt(elbow, 5.)
	var direction := end - elbow
	if f.line.enabled and upper:
		direction = _goal - end
	_go(_base + end, direction.angle())
	art(PARTS, FIST, Vector2(3., 0.), Vector2(29., 21.), tint)
	_go(_base, 0.)


func _link(a: Vector2, b: Vector2, w: float, c: Color) -> void:
	beam(a, b, NAVY * c, w)
	beam(a.lerp(b, .21), a.lerp(b, .72), Color("e3cfb0") * c, w * .74)
	bolt(a, w * .405)


func _joint(a: Vector2, b: Vector2, lim: float, bend: float) -> Vector2:
	var span := b - a
	var sag := sqrt(maxf(3., lim * lim - .25 * span.length_squared()))
	return a.lerp(b, .5) - span.normalized().orthogonal() * sag * bend
