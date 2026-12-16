class_name YardMachinery
extends YardPaint

var f: YardRunner
var manual: bool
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
				_drum(pier)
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
		lamp(p, 4., JADE)


func _spring(p: Vector2, h: float) -> void:
	var t := 30. - f.pogo
	var scale_y := 1.
	if p.distance_to(f.last_pad) < 2. and f.pogo > 0:
		scale_y -= exp(-t * .157) * cos(t * .404) * .57
	var s := Vector2(h * 1.545, h * scale_y)
	art(PLANT, BUMPER, p + Vector2.DOWN * (h - s.y * .5), s)


func _drum(deck: YardPier) -> void:
	var p := deck.origin + Vector2(deck.width - 145., -31.)
	draw_set_transform(p)
	art(PLANT, Rect2(168., 283., 300., 228.), Vector2(0., 18.), Vector2(64., 25.))
	art(STEEL, DECK, Vector2(0, 1), Vector2(219., 28.))
	var pulse: float = 1. - f.pogo / 30. if f.last_pad == deck.pad() else 1.
	var axis := (_t - .5) * 2.7
	for behind: bool in [true, false]:
		for i: int in 3:
			var phase := axis + i * TAU / 3.
			var depth := cos(phase)
			if (depth < 0.) != behind:
				continue
			var x := sin(phase) * 82.
			var y := -38. + depth * 4.
			var s := Vector2.ONE * (58. + depth * 4.)
			var tint := Color("8da5da") if behind else Color.WHITE
			if i == 0:
				tint *= Color(1., 1.61, 2.1)
			art(PLANT, CRATE, Vector2(x, y), s, tint)
		var d := .77 + .23 * pulse
		if behind:
			art(
				STEEL,
				Rect2(440., 518., 133., 181.),
				Vector2(0, -38),
				Vector2(51., 61.),
				Color("c2d4eb")
			)
			art(PLANT, Rect2(816., 694., 241., 120.), Vector2(0., -73. * d), Vector2(79., 30.))
			rule(Vector2(-18., -84. * d), Vector2(12., -84. * d), Color(MILK, .84), 2.)
		else:
			for i: int in 4:
				var u := fposmod(_t * 1.2 + i * .25, 1.)
				var hand := Vector2(224. * u - 112., -16. + sin(PI * u) * 7.)
				rule(hand - Vector2(24, 0), hand, Color(LEMON, .8), 2.8)
				_arrow(hand, 0., LEMON)
	draw_set_transform(Vector2.ZERO)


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
	if manual and not f.coins.sealed.has(deck.id):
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
