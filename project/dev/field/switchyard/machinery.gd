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
			for k: int in 3:
				_arrow(Vector2(f.map.stop - 80. + k * 26., pier.origin.y - 97.), 0., JADE)
	_cells()


func _hook(deck: YardPier) -> void:
	var p := deck.pin(f.tick)
	var attached := f.line.enabled and deck.id == f.line.at
	var active := deck.id == f.latest and f.line.available(f)
	var high := attached and f.line.angle >= f.line.SNAP
	var hot := LEMON if high else JADE
	var h := minf(224., p.y - 27.)
	var y := p.y - h * .84
	beam(Vector2(p.x, 33.), Vector2(p.x, y + 23.), TIN, 14.)
	block(Rect2(p.x - 39., 27., 78., 37.), 6., SIDE)
	for k: float in [-1., 1.]:
		bolt(Vector2(p.x + k * 24., 45.), 7.)
	if deck.id == 0:
		_timecard(p)
	if deck.id == 0 or deck.id == f.latest or active:
		_cone(deck, p, hot)
	art(SCENE, HOOK, p + Vector2.UP * h * .352, Vector2(h * .369, h))
	glow(p, Vector2(61., 73.), Color(hot, .49))
	if active:
		var r := 36. + 2. * sin(_t * 8.)
		for i: int in 4:
			var a := i * PI * .5 + _t * 1.7
			draw_arc(p, r, a, a + .692, 7, Color(INK, .53), 5.)
			draw_arc(p, r, a, a + .692, 7, hot, 3.)
	if attached:
		lamp(p, 4., hot)
		if deck.id > 0:
			_throw_meter(p, hot, high)


func _timecard(p: Vector2) -> void:
	var calm := PlayerSettings.shared().reduced_motion
	var a := .024 if calm else sin(_t * 3.8) * .17
	draw_set_transform(Vector2(p.x + 169., 47.), a)
	art(PLANT, TAG, Vector2(-9., 69.), Vector2(94., 145.))
	glow(Vector2(-4., 128.), Vector2(48., 58.), Color(OJ, .54))
	draw_set_transform(Vector2.ZERO)


func _cone(deck: YardPier, p: Vector2, c: Color) -> void:
	var target := f.map.at(deck.id + 1).place(f.tick) + Vector2(94., 0.)
	var w := 83. + sin(_t * 2.7) * 7.
	var points := PackedVector2Array(
		[
			p - Vector2(16., 0.),
			p + Vector2(16., 0.),
			target + Vector2(w, 0.),
			target - Vector2(w, 0.)
		]
	)
	var up := Color(c, .37)
	var low := Color(c, .108)
	draw_polygon(points, PackedColorArray([up, up, low, low]))
	glow(target, Vector2(w * 1.72, 53.), Color(c, .7))
	draw_set_transform(target, 0., Vector2(1., .139))
	draw_circle(Vector2.ZERO, w, Color(c, .3))
	draw_arc(Vector2.ZERO, w, 0., TAU, 51, c, 9.)
	draw_arc(Vector2.ZERO, w - 3., 0., TAU, 51, WHITE, 4.)
	draw_set_transform(Vector2.ZERO)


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
	var pad := deck.catcher(f)
	var ax := deck.gap * .5
	beam(p + Vector2(-ax - 65., 165.), p + Vector2(ax + 65., 165.), SIDE, 15.)
	var old := f.rescue.saved.has(deck.id)
	var c := JADE if old else RED
	art(PLANT, ENGINE, p + Vector2(0., 106. + sin(_t * 14.) * 1.12), Vector2(278., 122.))
	glow(p + Vector2(114., 98.), Vector2(57., 41.), Color(LEMON, .82))
	if not old:
		var trapped := p + Vector2(-106., 9. + 4. * sin(_t * 3.1))
		art(SCENE, HAND, trapped, Vector2(127., 96.))
	art(STEEL, DECK, p + Vector2(0, 51), Vector2(261., 26.))
	lamp(p + Vector2(-75., 53.), 5., c)
	_spring(pad, 40.)
	if not old:
		_arrow(pad + Vector2(0., -33. + 5. * sin(_t * 5.)), PI * .5, JADE)


func _press(deck: YardPier) -> void:
	var p := Vector2(deck.press(), deck.origin.y)
	var cut := f.rescue.isolated(deck.id, f.tick)
	var rise := 0. if cut else deck.pier_arm(f.tick)
	var phase := deck.phase(f.tick)
	var danger := not cut and phase >= 18. and phase < 144.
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
		glow(Vector2(0., y), Vector2(88., 57.), Color(RED, .32))
		_arrow(Vector2(0., y - 26. + sin(_t * 12.) * 4.), -PI * .5, RED)
	draw_set_transform(Vector2.ZERO)


func _lift(deck: YardPier) -> void:
	var p := deck.place(f.tick) + Vector2(deck.width * .5, 34.)
	var d := deck.place(f.tick + 5) - deck.place(f.tick)
	for i: int in 3:
		_arrow(p + Vector2((i - 1) * 23., 0.), d.angle(), JADE)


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
		draw_set_transform(p + Vector2.UP * fade * 34., -.58 + .083 * sin(_t * 4. + i) + fade * PI)
		glow(Vector2.ZERO, Vector2(49., 37.), Color(JADE, .39 * (1. - fade)))
		art(PLANT, CELL, Vector2.ZERO, Vector2(46., 23.) * (1. - fade))
	draw_set_transform(Vector2.ZERO)
