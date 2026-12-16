extends YardPaint
## Riveted, recessed heart lamps. Groups of three battery windows
## share a frame because an air kick spends one complete group.

const DARK := Color("102034")
const DEEP := Color("070f25")
const ENAMEL := Color("ff8521")
const GLOW := Color("17ffd0")


func health(f: YardRunner) -> void:
	block(Rect2(24, 22, 174, 54), 14., Color(DEEP, .53))
	block(Rect2(23, 17, 174, 55), 14., DEEP)
	block(Rect2(24, 18, 171, 53), 13., SIDE)
	block(Rect2(34, 20, 152, 49), 10., NAVY)
	block(Rect2(39, 23, 142, 43), 9., DARK)
	rule(Vector2(49., 63.), Vector2(171., 63.), Color("425b79"), 1.5)
	rule(Vector2(49., 24.), Vector2(171., 24.), INK, 1.6)
	rule(Vector2(82., 19.), Vector2(117., 19.), Color(TIN, .75), 1.4)
	_caps()
	for i: int in 3:
		_heart(Vector2(70. + i * 39., 45.), i < f.hearts)
	if f.coins.total > 0 or f.coins.charge > 0:
		_bank(f.coins.charge)


func _caps() -> void:
	var shape := PackedVector2Array(
		[
			Vector2(36., 18.),
			Vector2(55., 18.),
			Vector2(41., 34.),
			Vector2(41., 56.),
			Vector2(55., 71.),
			Vector2(36., 71.),
			Vector2(24., 58.),
			Vector2(24., 32.)
		]
	)
	poly(shape, ENAMEL)
	poly([shape[0], shape[1], shape[2], Vector2(29., 41.), shape[7]], Color("ffae25"))
	poly([shape[3], shape[4], shape[5], shape[6]], OJ)
	@warning_ignore("return_value_discarded")
	shape.append(shape[0])
	draw_polyline(shape, INK, 2.2)
	rule(Vector2(38., 20.), Vector2(50., 20.), MILK, 2.)
	rule(Vector2(26., 33.), Vector2(37., 20.), Color("ffe67a"), 1.7)
	rule(Vector2(42., 26.), Vector2(38., 31.), Color(MILK, .7), 2.)
	rule(Vector2(38., 68.), Vector2(47., 68.), LEMON, 1.5)
	bolt(Vector2(32., 44.), 2.5)
	bolt(Vector2(40., 61.), 1.8)
	for s: float in [-1., 1.]:
		var a := Vector2(181., 45. + s * 23.)
		var b := Vector2(191., 45. + s * 12.)
		rule(a, b, INK, 7.)
		rule(a, b, LEMON, 4.4)
		rule(a, b, MILK, 1.3)
	rule(Vector2(191., 35.), Vector2(191., 54.), ENAMEL, 5.)
	bolt(Vector2(191., 44.), 2.2)


func _heart(p: Vector2, lit: bool) -> void:
	var shape := PackedVector2Array()
	for i: int in 40:
		var t := TAU * i / 40.
		var x := sin(t)
		var y := 13. * cos(t) - 5. * cos(2. * t) - 2. * cos(3. * t) - cos(4. * t)
		@warning_ignore("return_value_discarded")
		shape.append(Vector2(13.45 * x * x * x, -.817 * y))
	draw_set_transform(p + Vector2.DOWN, 0., Vector2.ONE * 1.14)
	poly(shape, DEEP)
	if lit:
		for i: int in 4:
			draw_set_transform(p, 0., Vector2.ONE * (1.74 - i * .17))
			poly(shape, Color(GLOW, .037 + i * .027))
		draw_set_transform(p, 0., Vector2(1.09, 1.09))
		poly(shape, GLOW)
	draw_set_transform(p)
	poly(shape, Color("c2fff0") if lit else SIDE)
	draw_set_transform(p + Vector2.UP, 0., Vector2.ONE * .94)
	poly(shape, WHITE if lit else NAVY)
	draw_set_transform(Vector2.ZERO)


func _bank(charge: int) -> void:
	block(Rect2(40., 65., 146., 22.), 6., NAVY)
	for group: int in 3:
		var x := 44. + 46. * group
		var charged := charge >= (group + 1) * 3
		block(Rect2(x, 68., 44., 16.), 3., DEEP)
		for j: int in 3:
			var a := Vector2(x + 8. + 13. * j, 80.)
			var b := a + Vector2(3.6, -9.)
			var c := SIDE
			if group * 3 + j < charge:
				c = JADE if charged else LEMON
			rule(a, b, c, 9.)
			rule(a.lerp(b, .66), b, c.lightened(.42), 9.)
			if charged:
				rule(a, b, Color(GLOW, .115), 14.)
				rule(a.lerp(b, .25), a.lerp(b, .75), Color(WHITE, .88), 2.)
