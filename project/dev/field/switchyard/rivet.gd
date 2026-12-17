class_name YardRivet
extends "shell.gd"
## Four painted parts sit on an articulated linkage. Wrist position derives
## from the tether before the elbow is solved, so the cable stays taut.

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
	position.y += _compression()
	visible = true
	modulate = Color(1.055, 1.035, 1., 1.)
	if f.immunity > 0 and f.immunity % 12 < 5:
		modulate.a = .6
	if f.respawn > 0:
		modulate = Color(1.185, 1., 1., smoothstep(0., 11., f.respawn))
	_dir = 1. if f.line.enabled else f.face
	_motion = clampf(absf(f.v.x) / f.SPEED, 0., 1.)
	_phase = f.gait()
	_time = f.tick / 60.
	_on = f.floor_id >= 0
	var breath := 1.52 * sin(_time * 4.62)
	var bob := cos(_phase * 2.) * 3.07 * _motion
	var bend := sin(f.land * PI / 10.) * 13. * f.motor.load_force
	_base = Vector2(0., -44. + breath)
	_lean = clampf(f.v.x * _dir * .00039, -.08, .187)
	if _on:
		_base.y += bob + bend
		_lean += _motion * .052 - f.motor.skid * .038
	elif f.line.enabled:
		_lean = f.line.angle * .216 + .08
		_base.y -= 3.
	else:
		_lean += f.v.y * .000178
		if f.motor.diving:
			_lean = .098
		if f.thrust > 0 and f.thrust <= 24:
			_lean -= .218 * sin(f.thrust * PI / 24.)
	_goal = f.line.pin - position - _base
	_grip = Vector2(17., -30.) + (_goal - Vector2(17., -30.)).normalized() * 56.
	queue_redraw()


## A plain bumper can fire from a run. Let the boots follow its cap
## through the first four frames of compression (57% of a 50 px spring).
func _compression() -> float:
	if f.pogo <= 26:
		return 0.
	var deck := f.map.at(f.latest)
	var flex := smoothstep(26., 30., f.pogo)
	if deck.link == YardPier.Link.FORK:
		return 25. * flex
	if deck.link == YardPier.Link.SPRING and deck.drive != YardPier.Drive.DRUM:
		return 28.5 * flex
	return 0.


func _draw() -> void:
	if f.respawn > 0:
		pieces(f)
		return
	if f.line.enabled:
		_wire(_base + _grip, _base + _goal)
	var origin := _base
	_go(origin, 0.)
	_arm(1.)
	_leg(-1.)
	_go(origin, _lean)
	chassis()
	var turn := .052 * sin(_phase) * _motion
	if f.line.enabled:
		turn = clampf(_goal.angle() * .18, -.34, .12)
	_go(origin + Vector2(1., -69.).rotated(_lean), _lean * .52 + turn)
	helmet(true)
	_go(origin, 0.)
	_arm(-1.)
	_leg(1.)
	draw_set_transform(Vector2.ZERO)


func _go(pos: Vector2, angle: float) -> void:
	draw_set_transform(Vector2(pos.x * _dir, pos.y), angle * _dir, Vector2(_dir, 1.))


func _wire(hand: Vector2, at: Vector2) -> void:
	var ready_throw := f.line.angle >= f.line.SNAP
	var light := LEMON if ready_throw else JADE
	for size: float in [20., 13., 8.]:
		rule(hand, at, Color(light, .085), size)
	rule(hand, at, OJ if ready_throw else Color("037da1"), 6.)
	rule(hand, at, light, 4.7)
	rule(hand, at, WHITE, 2.4)
	var t := fposmod(_time * 3.7, 1.)
	lamp(hand.lerp(at, t), 3.7, light)
	lamp(hand, 5.1, light)


func _leg(side: float) -> void:
	var near := side > 0.
	var start := Vector2(side * 5., 0.)
	# A flatter stance phase keeps the planted tread close to world speed.
	var step := (sin(_phase) + sin(_phase * 3.) * .05) * side
	var h := maxf(0., cos(_phase) * side)
	var swing := _motion * step
	var end := Vector2(side * 8. + swing * 27., -_base.y - 11. - h * _motion * 14.)
	var d := .54 * h * _motion
	if f.motor.skid and _on:
		end = Vector2(side * 23., -_base.y - 11.)
	if not _on:
		var twist := clampf(f.v.y * .001, -1., 1.)
		var tuck := 1. - absf(twist)
		end = Vector2(side * (24. + 11. * tuck) - 6., 17. - side * 5. + twist * 6.)
		if f.line.enabled:
			end = Vector2(side * 31. - 3., 19. - side * 6. + f.line.angle * 6.)
		d = side * -.58
		if f.motor.diving:
			end = Vector2(6. + side * 9., 28.)
			d = 0.
		elif f.thrust > 0:
			end.x += side * 15. * sin(f.thrust * PI / 24.)
			end.y -= side * 7.
	var tint := Color.WHITE if near else SHADOW
	var knee := _joint(start, end, 21., -1.)
	_link(start, knee, 12., tint)
	_link(knee, end, 10., tint)
	bolt(knee, 5.4)
	_go(_base + end + Vector2.UP * 1.7, d)
	art(PARTS, BOOT, Vector2(6., 1.), Vector2(38., 29.), tint)
	_go(_base, 0.)


func _arm(side: float) -> void:
	var upper := side > 0.
	var tint := Color.WHITE if not upper or f.line.enabled else SHADOW
	var start := Vector2(17. * side, -29.).rotated(_lean)
	var t := -side * sin(_phase) * _motion
	var end := Vector2(23. * side + 35. * t, 6. - absf(t) * 16.)
	if not _on:
		end = Vector2(side * 64., -27. - side * 19. + f.v.y * .009)
	if f.motor.diving:
		end = Vector2(side * 31., -58.)
	elif f.line.enabled:
		end = _grip if upper else Vector2(-63., -8. + f.line.angle * 7.)
	var elbow := _joint(start, end, 25., 1.)
	_link(start, elbow, 17., tint)
	_link(elbow, end, 14., tint)
	var cuff := end.lerp(elbow, .34)
	var n := (end - elbow).normalized().orthogonal() * 6.6
	rule(cuff - n, cuff + n, Color(LEMON, .52), 7.)
	rule(cuff - n, cuff + n, OJ, 3.)
	bolt(elbow, 5.)
	var direction := end - elbow
	if f.line.enabled and upper:
		direction = _goal - end
	_go(_base + end, direction.angle())
	art(PARTS, FIST, Vector2(8., 0.), Vector2(31., 24.), tint)
	_go(_base, 0.)


func _link(a: Vector2, b: Vector2, w: float, c: Color) -> void:
	beam(a, b, VISOR * c, w)
	beam(a.lerp(b, .17), a.lerp(b, .81), Color("e9be95") * c, w * .89)
	bolt(a, w * .405)


func _joint(a: Vector2, b: Vector2, lim: float, bend: float) -> Vector2:
	var span := b - a
	var sag := sqrt(maxf(3., lim * lim - .25 * span.length_squared()))
	return a.lerp(b, .5) - span.normalized().orthogonal() * sag * bend
