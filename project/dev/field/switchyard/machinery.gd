class_name YardMachinery
extends "drum.gd"

var f: YardRunner
var first: int
var last: int
var _t: float
var _left: float


func update(runner: YardRunner) -> void:
	f = runner
	_left = -global_position.x
	_t = f.tick / 60.
	first = maxi(0, f.latest - 2)
	last = mini(f.map.piers.size(), f.latest + 4)
	queue_redraw()


func _draw() -> void:
	for i: int in range(first, last):
		var pier := f.map.at(i)
		if pier.origin.x + pier.width + pier.gap < _left - 132. or pier.origin.x > _left + 1412.:
			continue
		if pier.has_hook():
			_hook(pier)
		if pier.id == 1:
			_spring(pier.origin + Vector2(94., -60.), 60.)
		if pier.link == YardPier.Link.SPRING:
			if pier.drive == YardPier.Drive.DRUM:
				drum(pier, f, _t)
			else:
				_spring(pier.pad(), 50.)
		if pier.link == YardPier.Link.FORK:
			_rescue(pier)
		if pier.drive == YardPier.Drive.PRESS:
			_press(pier)
		if pier.moving():
			_lift(pier)
		if pier.link == YardPier.Link.FINISH:
			_goal(pier)
	_cells()


func _hook(deck: YardPier) -> void:
	var p := deck.pin(f.tick)
	var attached := f.line.enabled and deck.id == f.line.at
	var active := deck.id == f.latest and f.line.available(f)
	var glow := Color(JADE, .238 if attached else .086)
	draw_circle(p, 25. + sin(_t * 3.1) * 4., glow)
	var s := Vector2(193., 161.)
	art(PLANT, BLOCK, p + Vector2(0, -62.), s)
	draw_arc(p + Vector2.UP * 44., 34., .422, PI - .422, 18, Color(JADE, .132), 8.)
	if active:
		var r := 25. + 2. * sin(_t * 8.)
		for i: int in 4:
			var a := i * PI * .5 + _t * 1.7
			draw_arc(p, r, a, a + .692, 7, Color(INK, .45), 4.)
			draw_arc(p, r, a, a + .692, 7, JADE, 2.)
	if attached:
		var ready_throw := f.line.angle >= f.line.SNAP
		var hot := LEMON if ready_throw else JADE
		lamp(p, 4., hot)
		if deck.id > 0:
			_throw_meter(p, hot, ready_throw)


func _throw_meter(p: Vector2, c: Color, ready_throw: bool) -> void:
	var start := PI * .74
	var amount := clampf(inverse_lerp(-.88, f.line.SNAP, f.line.angle), .01, 1.)
	draw_arc(p, 29., PI * .26, start, 22, Color(INK, .64), 8.)
	draw_arc(p, 29., start - amount * PI * .48, start, 22, c, 4.)
	var end := p + Vector2.RIGHT.rotated(PI * .26) * 29.
	var r := 8. if ready_throw else 4.
	lamp(end, r, LEMON)


func _spring(p: Vector2, h: float) -> void:
	var t := 30. - f.pogo
	var scale_y := 1.
	if p.distance_to(f.last_pad) < 2. and f.pogo > 0:
		scale_y -= exp(-t * .157) * cos(t * .404) * .57
	var s := Vector2(h * 1.545, h * scale_y)
	art(PLANT, BUMPER, p + Vector2.DOWN * (h - s.y * .5), s)


func _arrow(p: Vector2, r: float, c: Color) -> void:
	var u := Vector2.RIGHT.rotated(r)
	var a := p - u.rotated(.57) * 8.
	var b := p - u.rotated(-.57) * 8.
	var path := PackedVector2Array([a, p, b])
	draw_polyline(path, Color(c, .33), 7.)
	draw_polyline(path, c, 4.)
	draw_polyline(path, WHITE, 1.8)


func _rescue(deck: YardPier) -> void:
	var p := deck.lower()
	draw_set_transform(p)
	var ax := deck.gap * .5
	beam(Vector2(-ax - 65., 151.), Vector2(ax + 65., 151.), SIDE, 13.)
	art(TRANSIT, ENGINE, Vector2(0., 104. + sin(_t * 14.) * 1.12), Vector2(244., 100.))
	art(STEEL, DECK, Vector2(0, 51), Vector2(190., 26.))
	draw_set_transform(Vector2.ZERO)
	var pad := deck.catcher(f)
	if not f.coins.sealed.has(deck.id):
		seal(pad + Vector2.UP * (38. + 4. * sin(_t * 5.)), 1.12, true)
	_spring(pad, 40.)


func _press(deck: YardPier) -> void:
	var p := Vector2(deck.press(), deck.origin.y)
	var rise := deck.pier_arm(f.tick)
	var phase := deck.phase(f.tick)
	var danger := phase >= 18. and phase < 144.
	draw_set_transform(p)
	var c := RED if danger else JADE
	var y := -86. * rise
	if rise > 0.:
		block(Rect2(-33., y, 66., -y + 7.), 7., SIDE)
		beam(Vector2(-18., y), Vector2(-18., 3.), TIN, 9.)
		beam(Vector2(18., y), Vector2(18., 3.), TIN, 9.)
	art(PLANT, CRATE, Vector2(0, y + 23.), Vector2(95., 53.))
	block(Rect2(-51., y - 7., 102., 14.), 5., c.darkened(.24))
	for i: int in range(-1, 2):
		lamp(Vector2(i * 36., y), 4., c)
	if danger:
		_arrow(Vector2(0., y - 26. + sin(_t * 12.) * 4.), -PI * .5, RED)
	draw_set_transform(Vector2.ZERO)


func _lift(deck: YardPier) -> void:
	var p := deck.place(f.tick) + Vector2(deck.width * .5, 34.)
	var d := deck.place(f.tick + 5) - deck.place(f.tick)
	for i: int in 3:
		_arrow(p + Vector2((i - 1) * 23., 0.), d.angle(), JADE)


func _goal(deck: YardPier) -> void:
	var p := Vector2(f.map.stop, deck.origin.y)
	art(TRANSIT, PLANE, p + Vector2(232., -113.), Vector2(448., 245.))
	p.x -= 57.
	beam(p, p + Vector2.UP * 179., SIDE, 9.)
	for i: int in 3:
		_arrow(p + Vector2(-88. + i * 26., -97.), 0., JADE)
	lamp(p + Vector2.UP * 177., 12., LEMON)


func _cells() -> void:
	for i: int in range(first * 3, mini(last * 3, f.coins.spots.size())):
		if f.coins.spots[i].x < _left - 39. or f.coins.spots[i].x > _left + 1319.:
			continue
		var caught := f.coins.captured[i]
		var age := f.tick - caught
		if caught < -1 or (caught >= 0 and age > 16):
			continue
		var p := f.coins.spots[i] + Vector2.DOWN * 3. * sin(_t * 3.8 + i * 1.5)
		var fade := 0. if caught < 0 else age / 16.
		draw_set_transform(p + Vector2.UP * fade * 34., .64 + .083 * sin(_t * 4. + i) + fade * PI)
		draw_circle(Vector2.ZERO, 26., Color(JADE, .142 * (1. - fade)))
		draw_circle(Vector2.ZERO, 34., Color(JADE, .054 * (1. - fade)))
		art(PLANT, CELL, Vector2.ZERO, Vector2(21., 43.) * (1. - fade))
	draw_set_transform(Vector2.ZERO)
