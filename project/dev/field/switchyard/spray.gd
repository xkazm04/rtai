class_name YardSpray
extends "wake.gd"
## Motion trails use actual recent sole positions. Landing dust, arcs and flashes
## follow launches on the simulation tick.

var f: YardRunner
var _history: Array[Vector2] = []
var _calm: bool
var _time: float


func update(runner: YardRunner, calm: bool) -> void:
	f = runner
	_calm = calm
	_time = f.tick / 60.
	if f.respawn > 0 or f.floor_id >= 0 or calm:
		_history.clear()
	else:
		_history.push_front(f.p + Vector2(-13., -11.))
		if _history.size() > 18:
			@warning_ignore("return_value_discarded")
			_history.pop_back()
	queue_redraw()


func _draw() -> void:
	if not _calm:
		if f.line.enabled:
			crescent(f)
		else:
			_tail()
		if f.motor.skid > 0 and f.floor_id >= 0:
			_puff(f.p, 1. - f.motor.skid / 7., LEMON, 47.)
		if f.land > 0:
			_puff(f.p, 1. - f.land * .1, WHITE, 38.)
		if f.pogo > 0:
			_puff(f.last_pad, 1. - f.pogo / 30., LEMON, 69.)
	if not _calm and f.motor.power > 7:
		shock(f.last_pad, (25. - f.motor.power) / 18., LEMON)
	if not _calm and f.thrust > 9 and f.line.release >= f.tick - 14:
		shock(f.line.pin, (f.tick - f.line.release) / 15., JADE)
	if f.respawn > 0:
		_puff(f.last_drop, 1. - f.respawn / 39., WHITE, 117.)
	if f.coins.flash > 0:
		_puff(f.coins.nearest, 1. - f.coins.flash / 18., JADE, 48.)
	_contact()


func _tail() -> void:
	var power := f.pogo > 0 or f.thrust > 0 or f.motor.diving
	if _history.size() < 3:
		return
	var tint := JADE if f.thrust >= 15 or f.motor.diving else LEMON
	for i: int in range(1, _history.size()):
		var old := _history[i]
		var now := _history[i - 1]
		var life := 1. - i / float(_history.size())
		var w := life * 10.4
		var sway := sin(_time * 9. + i * .09) * 9.
		if power:
			rule(old, now, Color(OJ if tint == LEMON else JADE, life * .45), w * 2.1)
			rule(old, now, Color(tint, life), w)
			rule(old, now, Color(WHITE, life), w * .52)
			var delta := Vector2(i * .6, -7. - sway)
			rule(old + delta, now + delta, Color(tint, life * .82), w * .28)
			var dust := Vector2(sin(i) * 3., sin(i * 1.77 + _time * 2.) * 19.)
			if i % 3 == 0:
				lamp(old + dust, life * 1.95, tint)
			rule(old + dust, now + dust, Color(MILK, life), 1. + life)
		elif i < 10:
			rule(old, now, Color(WHITE, life * .28), w * .5)


func _puff(p: Vector2, t: float, c: Color, radius: float) -> void:
	var amount := 11 if not _calm else 4
	for i: int in amount:
		var theta := i * PI / (amount - 1.)
		var d := Vector2(cos(theta), -.82 * sin(theta))
		var at := p + d * radius * t * (1. + .18 * cos(i * 7.38))
		var tone := WHITE if i % 2 else c
		rule(at, at + d * (1. - t) * 17., Color(tone, 1. - t), 3.)
		draw_circle(at, maxf(.25, 3. - 3. * t), tone)


func _contact() -> void:
	if f.floor_id < 0:
		return
	draw_set_transform(f.p, .0, Vector2(1., .165))
	draw_circle(Vector2.ZERO, 39., Color(INK, .215))
	draw_circle(Vector2.ZERO, 29., Color(INK, .44))
	draw_set_transform(Vector2.ZERO)
