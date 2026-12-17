extends YardPaint
## Service lifts give every rescue a visible destination. All panel states
## and gantry travel derive from the same clock that controls collision.
var f: YardRunner


func update(runner: YardRunner) -> void:
	f = runner
	queue_redraw()


func _draw() -> void:
	var deck := f.map.at(f.rescue.LAST_PRESS)
	if absf(deck.press() - f.p.x) < 1210. and f.rescue.relay >= 0:
		_switch(
			Vector2(deck.press(), deck.origin.y),
			f.rescue.isolated(deck.id, f.tick),
			f.tick - f.rescue.relay
		)
	if f.map.stop - f.p.x < 1200.:
		_survivors(Vector2(f.map.stop + 41., f.map.piers[-1].origin.y))


func _survivors(door: Vector2) -> void:
	var survivors: Array[int] = []
	if f.rescue.first >= 0:
		survivors.append(0)
	for id: int in f.rescue.saved:
		survivors.append(id)
	var n := 0
	for id: int in survivors:
		if id == f.rescue.LAST_TRAIN:
			_homecoming(door + Vector2(374., 0.))
			continue
		var h := 117. + 13. * cos(id * 1.738) + 1.5 * sin(f.tick / 60. * 4.1 + id)
		var spot := door + Vector2(115. + 46. * n, -h * .5)
		var tint := Color("ceb8a6") if n % 2 else WHITE
		if id == 0:
			tint = Color("f7c994")
		var part := WELDER if id % 2 == 0 else FITTER
		art(CREW, part, spot, Vector2(h * .646, h), tint)
		glow(spot + Vector2(-14., -h * .263), Vector2(22., 14.), Color(OJ, .24))
		n += 1


## The same service lift that isolated the press brings the last welder
## down beside the others. Never show a missing worker among the living.
func _homecoming(ground: Vector2) -> void:
	var age := f.tick - f.rescue.relay
	if f.rescue.relay < 0 or age < 205:
		return
	var down := smoothstep(209., 278., age)
	var p := ground + Vector2.DOWN * 4. + Vector2.UP * 482. * (1. - down)
	beam(p + Vector2(-59., 0.), p + Vector2(-59., -645.), TIN, 3.)
	beam(p + Vector2(59., 0.), p + Vector2(59., -645.), TIN, 3.)
	art(STEEL, BEAM, p + Vector2(0., 19.), Vector2(147., 31.))
	art(STEEL, DECK, p + Vector2(0., 5.), Vector2(149., 14.))
	var lean := sin(PI * smoothstep(271., 294., age))
	var h := 136. - lean * 23.
	art(CREW, WELDER, p - Vector2(0., h * .5), Vector2(87., h))
	lamp(p - Vector2(57., 4.), 5., JADE)
	lamp(p + Vector2(57., -4.), 5., JADE)
	glow(p, Vector2(82., 31.), Color(JADE, lean * .417))


## The welder rides a side gantry. The blade crosses the live contacts
## on the same tick the press becomes safe.
func _switch(press: Vector2, cut: bool, age: int) -> void:
	var p := press + Vector2(116., -199. - 108. * (1. - smoothstep(0., 29., age)))
	p.y -= 427. * smoothstep(157., 202., age)
	var point := p + Vector2(-61., -64.)
	var turn := smoothstep(26., 47., age)
	var light := JADE if cut else RED
	for side: int in [-1, 1]:
		var pin := p + Vector2(86. * side, 2.)
		beam(pin, pin + Vector2.UP * 421., SIDE, 4.)
	cable(point + Vector2.DOWN * 31., press, 53., 6.)
	art(STEEL, BEAM, p + Vector2.DOWN * 21., Vector2(212., 38.))
	art(STEEL, DECK, p + Vector2.DOWN * 5., Vector2(217., 15.))
	var lean := sin(PI * turn)
	art(
		CREW,
		WELDER,
		p + Vector2(15. - lean * 13., -68. + lean * 5.),
		Vector2(88., 137. - 10. * lean)
	)
	block(Rect2(point - Vector2(19., 48.), Vector2(38., 102.)), 6., NAVY)
	lamp(point - Vector2(0., 36.), 5., light)
	var shaft := Vector2.RIGHT.rotated(lerpf(-1.04, 1.04, turn)) * 49.
	beam(point, point + shaft, TIN, 7.)
	bolt(point, 7.)
	beam(point + shaft - Vector2(5., 1.), point + shaft + Vector2(10., 1.), light, 11.)
	if cut:
		var age_s := (age - f.rescue.CUT_DELAY) / 60.
		var a := smoothstep(0., .29, age_s)
		glow(point, Vector2(82., 77.), Color(JADE, .44 - .31 * a))
		if a < 1. and not PlayerSettings.shared().reduced_motion:
			for i: int in 18:
				var ray := Vector2.RIGHT.rotated(i * 2.39)
				var arc := ray * age_s * (139. + i * 12.) + Vector2.DOWN * 457. * age_s * age_s
				rule(point + arc, point + arc + ray * 9., Color(LEMON, 1. - a), 2.)
