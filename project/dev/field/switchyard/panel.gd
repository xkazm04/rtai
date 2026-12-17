extends YardPaint
## A short strip of three life lamps and three sets of charge contacts.
## The rescued worker tally replaces the cargo counter after the blast.

const DEEP := Color("0d0e11")
const GLOW := Color("ff7429")


func health(f: YardRunner) -> void:
	var plate := PackedVector2Array(
		[Vector2(22, 20), Vector2(177, 20), Vector2(162, 66), Vector2(22, 66)]
	)
	poly(plate, DEEP)
	rule(Vector2(22, 21), Vector2(176, 21), OJ, 3.)
	rule(Vector2(23, 66), Vector2(163, 66), Color(TIN, .64), 2.)
	for i: int in 3:
		_heart(Vector2(55. + i * 38., 43.), i < f.hearts)
	bolt(Vector2(31., 32.), 2.1)
	bolt(Vector2(31., 55.), 2.1)
	if f.coins.total > 0 or f.coins.charge > 0:
		_bank(f.coins.charge)


func crew(f: YardRunner, font: Font) -> void:
	if f.rescue.key < 0:
		return
	var back := PackedVector2Array(
		[Vector2(183, 20), Vector2(345, 20), Vector2(330, 66), Vector2(168, 66)]
	)
	poly(back, DEEP)
	rule(Vector2(184, 21), Vector2(344, 21), JADE, 3.)
	rule(Vector2(169, 66), Vector2(331, 66), Color(TIN, .72), 2.)
	art(CREW, Rect2(170., 1., 295., 197.), Vector2(207., 42.), Vector2(42., 30.))
	var total := f.coins.trains + 1
	var count := f.rescue.count()
	var text := tr(&"YARD__COUNT").format({"saved": count, "total": total})
	draw_string(
		font,
		Vector2(231., 50.),
		text,
		HORIZONTAL_ALIGNMENT_CENTER,
		55.,
		18,
		JADE if count == total else MILK
	)
	art(SCENE, TRIGGER, Vector2(310., 42.), Vector2(39., 19.))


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
	poly(shape, Color("ffb11f") if lit else SIDE)
	draw_set_transform(p + Vector2.UP, 0., Vector2.ONE * .94)
	poly(shape, WHITE if lit else NAVY)
	draw_set_transform(Vector2.ZERO)


func _bank(charge: int) -> void:
	block(Rect2(23., 65., 141., 20.), 6., NAVY)
	for group: int in 3:
		var x := 25. + 46. * group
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
				rule(a, b, Color(JADE, .115), 14.)
				rule(a.lerp(b, .25), a.lerp(b, .75), Color(WHITE, .88), 2.)
