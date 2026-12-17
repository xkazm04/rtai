extends YardPaint
## Each event stays on its own pier. Death leaves the evidence and people
## already brought up intact. The exit only falls shut behind the suspect.

var f: YardRunner
var _calm: bool
var _time: float
var _detonation := YardPaint.new()


func background(world: Node2D) -> void:
	@warning_ignore("return_value_discarded")
	_detonation.draw.connect(_detonate)
	world.add_child(_detonation)


func update(runner: YardRunner) -> void:
	f = runner
	_calm = PlayerSettings.shared().reduced_motion
	_time = f.tick / 60.
	_detonation.queue_redraw()
	queue_redraw()


func _draw() -> void:
	if f.p.x < 1850.:
		var age := f.tick - f.rescue.start if f.rescue.start >= 0 else 0
		_door(f.map.at(1).origin + Vector2(513., 0.), age)
		_detonator(age)
		_welder()
	for index: int in [f.rescue.MIDDLE, f.rescue.END]:
		var place := f.map.at(index).origin
		if absf(f.p.x - place.x) > 1400.:
			continue
		var chase := f.tick - f.rescue.pursuit[index] if f.rescue.pursuit.has(index) else 0
		_door(place + Vector2(554., 0.), chase)
	for id: int in f.rescue.saved:
		var deck := f.map.at(id)
		var lower := deck.lower()
		if absf(f.p.x - lower.x) < 1210.:
			var to := f.map.at(id + 1).origin + Vector2(73., 0.)
			_lift(lower + Vector2(-106., 45.), to, f.tick - f.rescue.saved[id], deck)
	if f.map.stop - f.p.x < 1200.:
		_finale()


func _door(spot: Vector2, age: int, exit: bool = false) -> void:
	var p := spot - Vector2(8., 146.)
	var slam := smoothstep(67., 83., age)
	if exit:
		slam = smoothstep(0., 364., f.map.stop - f.p.x)
	glow(p, Vector2(282., 341.), Color(RED, .55 - .36 * slam))
	art(SCENE, DOOR, p, Vector2(246., 310.))
	if exit:
		draw_rect(Rect2(spot - Vector2(45., 201.), Vector2(93., 204.)), Color("034537"))
		glow(spot - Vector2(0., 75.), Vector2(87., 158.), Color(JADE, .91))
	var beacon := p + Vector2(14., -99.)
	var pulse := .68 if _calm else .65 + .3 * sin(_time * 6.8)
	glow(beacon, Vector2(154., 93.), Color(RED, pulse))
	rule(beacon - Vector2(25., -2.), beacon + Vector2(20., -2.), MILK, 3.)
	if slam > 0.:
		var y := 198. * slam
		var source := Rect2(
			SHUTTER.position.x,
			SHUTTER.end.y - SHUTTER.size.y * slam,
			SHUTTER.size.x,
			SHUTTER.size.y * slam
		)
		art(CREW, source, spot + Vector2(0., -201. + y * .5), Vector2(93., y))
		rule(spot + Vector2(-45., y - 201.), spot + Vector2(47., y - 201.), RED, 5.)
	if age < 68 and not exit:
		_suspect(spot, age)
	glow(spot, Vector2(152., 32.), Color(RED, .65 - .41 * slam))


func _suspect(spot: Vector2, age: int) -> void:
	var u := minf(1., age / 62.)
	var stride := age % 15
	var open := stride < 9
	var into := smoothstep(.71, 1., u)
	var pulse := sin(_time * 4.11) if age == 0 else 0.
	var step := 6. * sin(stride * PI / 15.)
	var pos := spot - Vector2(214. - 229. * u, 5. + step) + Vector2(0., 2.8 * pulse)
	var dim := 1. - smoothstep(55., 68., age)
	var s := Vector2(167., 179. if open else 158.) * (1. - into * .39)
	var at := pos - Vector2(22., s.y * .5)
	glow(at, Vector2(141., 136.), Color(OJ, .53 * dim))
	art(SCENE, RUN if open else PUSH, at, s, Color(WHITE, dim))
	var eye := at + s * Vector2(.42, .12 - .5)
	glow(eye, Vector2(19., 11.), Color(RED, .61 * dim))


func _detonator(age: int) -> void:
	var gone := f.rescue.key >= 0
	var grab := f.tick - f.rescue.key if gone else 0
	if grab >= 18:
		return
	var u := clampf(age / 17., 0., 1.)
	var p := f.rescue.pickup(f)
	var theta := -.095
	if age == 0 and not _calm:
		p.y += 2.8 * sin(_time * 4.11)
	if not _calm:
		p += Vector2((1. - u) * 47., -89. * (1. - u * u) - 13. * absf(sin(u * TAU)))
		theta -= (1. - u) * 2.1
		if gone:
			p = p.lerp(f.p + YardLine.HIP, smoothstep(0., 18., grab))
			theta += grab * .27
	var alpha := 1. - smoothstep(11., 18., grab)
	draw_set_transform(p, theta)
	glow(Vector2.ZERO, Vector2(84., 45.), Color(LEMON, .3 * alpha))
	art(SCENE, TRIGGER, Vector2.ZERO, Vector2(101., 42.) * alpha)
	if age % 60 < 33 and not gone:
		var c := Vector2(38., -5.)
		var t := sin(PI * (age % 60) / 33.)
		rule(c - Vector2(0., 16. * t), c + Vector2(0., 16. * t), MILK, 2.1)
		rule(c - Vector2(13. * t, 0.), c + Vector2(13. * t, 0.), WHITE, 2.1)
	draw_set_transform(Vector2.ZERO)


func _welder() -> void:
	var age := f.tick - f.rescue.first if f.rescue.first >= 0 else 0
	var p := Vector2(478., 704.)
	var spot := p + Vector2(0., -52. + 5. * sin(_time * 3.1))
	if age < 16:
		glow(spot, Vector2(138., 128.), Color(OJ, .65))
		art(SCENE, HAND, spot, Vector2(210., 164.))
	if age >= 16:
		_lift(p, Vector2(291., f.map.at(0).origin.y), age - 16, f.map.at(0))
	for i: int in 13:
		var a := p + Vector2(-132. + i * 24., 0.)
		beam(a, a + Vector2(-24., 37.), SIDE, 7.)
	for a: float in [0., 13., 33.]:
		var start := p + Vector2(-164., a)
		beam(start, start + Vector2(338., 0.), NAVY if a < 30. else SIDE, 8.)
	art(STEEL, BEAM, p + Vector2(28., 55.), Vector2(434., 53.), Color("8d6058"))


func _detonate() -> void:
	if f.rescue.blast >= 0:
		_burst(Vector2(37., 402.), f.tick - f.rescue.blast)
	if f.rescue.breach >= 0:
		var place := f.map.at(f.rescue.breached).origin
		_burst(place + Vector2(-199., -124.), f.tick - f.rescue.breach)


func _burst(p: Vector2, ticks: int) -> void:
	if ticks > 72 or _calm:
		return
	var u := ticks / 72.
	var life := 1. - smoothstep(.24, 1., u)
	var size := life * (.38 + .62 * smoothstep(0., .12, u))
	_detonation.draw_set_transform(p)
	_detonation.glow(Vector2.ZERO, Vector2(500., 502.) * size, Color(OJ, life))
	_detonation.glow(Vector2.ZERO, Vector2(324., 334.) * size, Color(MILK, life))
	_detonation.art(
		CREW, FLASH, Vector2(131., -36.) * size, Vector2(557., 538.) * size, Color(WHITE, life)
	)
	for i: int in 57:
		var d := Vector2.RIGHT.rotated(i * .79)
		var a := d * (61. + 189. * u + i % 8 * 18.)
		_detonation.rule(a, a + d * (61. + 33. * sin(i)) * life, Color(MILK, life), 1. + i % 3)
		var b := a + Vector2(1., i % 5 * 11.)
		_detonation.rule(b, b + d * (9. + i % 7) * life, Color(INK, life), i % 4 + 1.)
	_detonation.draw_set_transform(Vector2.ZERO)


func _lift(start: Vector2, target: Vector2, age: int, pier: YardPier) -> void:
	var large := pier.id == 0
	var elapsed := age * (1.7 if large else .672)
	var end := smoothstep(33., 53., elapsed)
	var u := smoothstep(5., 46., elapsed)
	var here := start.lerp(target, u)
	here.y = lerpf(start.y, target.y - 78., smoothstep(3., 22., elapsed)) + 78. * end
	var winch := pier.pin(f.tick)
	if elapsed < 53.:
		var lock := here - Vector2(0., 106.)
		rule(winch, lock, Color(JADE, .32), 9.)
		rule(winch, lock, MILK, 2.4)
		for s: float in [-1., 1.]:
			var foot := here + Vector2(43. * s, 0.)
			rule(lock, foot, INK, 4.1)
			rule(lock, foot, JADE, 1.9)
		lamp(lock, 3., JADE)
		art(STEEL, DECK, here + Vector2(0., 4.), Vector2(112., 14.))
	var h := 130. if large else 99.
	var part := WELDER if large or pier.id % 2 == 0 else FITTER
	art(CREW, part, here - Vector2(0., h * .5), Vector2(h * .633, h))
	glow(here, Vector2(91., 26.), Color(JADE, .59 * (1. - end)))


func _finale() -> void:
	var door := Vector2(f.map.stop + 41., f.map.piers[-1].origin.y)
	_door(door, 90, true)
