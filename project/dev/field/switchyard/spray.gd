class_name YardSpray
extends "wake.gd"
## Motion trails use actual recent sole positions. Tiny deterministic spray
## arcs break against the piles at the foot of the piers.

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
		for i: int in range(maxi(0, f.latest - 2), mini(f.latest + 4, f.map.piers.size())):
			var deck := f.map.at(i)
			if not deck.moving():
				var inset := deck.width * .12
				if deck.id % 3 == 2:
					inset = deck.width * .33
				_foam(deck.origin.x + inset, i * 1.12, -1.)
				_foam(deck.origin.x + deck.width - inset, i + 1.7, 1.)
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


func _foam(x: float, phase: float, s: float) -> void:
	var screen_x := x + global_position.x
	if screen_x < -138. or screen_x > 1418.:
		return
	var t := _time + phase
	var amp := .61 + .39 * sin(t * 3.1)
	var y := 776. - global_position.y + sin(t * 3.) * 9. + sin(x * .25) * 14.
	for i: int in 73:
		var u := fposmod(i * .274 + t * (.74 + .23 * cos(i * 17.)), 1.)
		var v := float((i * 37) % 57) / 57.
		var dx := u * (23. + v * 80.) + 13. * sin(i * 1.51)
		var dy := (u * u * 1.13 - u) * (141. + v * 395.) * (.25 + amp)
		var p := Vector2(x + dx * s, y + dy)
		var size := (3. - u * 2.) * (1.34 - v)
		var slope := Vector2(s * (.55 + v * .45), 2.26 * u - 1.)
		rule(p - slope * size * 3.2, p + slope * size, Color("d8f8ff"), size * 1.58)
		if i % 2 == 0:
			# A tiny quad avoids rebuilding a circle mesh per droplet.
			var d := size * .74
			rule(p - Vector2(d, d * 1.6), p + Vector2(d, -d * 1.6), Color("f7ffff"), d * 2.)
	for i: int in 23:
		var d := i / 22.
		var a := Vector2(x + d * 63. * s, y - 2. - 30. * sin(d * PI) * amp)
		var b := a + Vector2(s * 13., 7. + 14. * sin(i + t * 5.))
		rule(a, b, Color("bbecffba"), 6.)
		rule(a, b, Color("e7ffffdc"), 4.)


func _contact() -> void:
	if f.floor_id < 0:
		return
	draw_set_transform(f.p, .0, Vector2(1., .165))
	draw_circle(Vector2.ZERO, 39., Color(INK, .215))
	draw_circle(Vector2.ZERO, 29., Color(INK, .44))
	draw_set_transform(Vector2.ZERO)
