extends YardPaint
## Rivet's painted parts turn about the same anchors used for the cable
## solver, running cycle and scattering parts on impact.

const HEAD := Rect2(31, 90, 591, 501)
const SUIT := Rect2(698, 88, 490, 506)
const BOOT := Rect2(71, 739, 520, 428)
const FIST := Rect2(655, 710, 556, 424)
const SHADOW := Color("bd8f80")
const VISOR := Color("1d1011")


func helmet(eyes: bool) -> void:
	art(PARTS, HEAD, Vector2(-4., -7.), Vector2(78., 65.))
	for x: float in [13., 25.]:
		var p := Vector2(x, 6.4 - x * .02)
		if eyes:
			glow(p, Vector2(12., 9.), Color(OJ, .52))
			rule(p - Vector2(3.8, 0.), p + Vector2(3.8, -.2), MILK, 2.4)
		else:
			draw_circle(p, 5., INK)
			rule(p - Vector2.ONE * 3., p + Vector2.ONE * 3., RED, 1.5)
			rule(p - Vector2(3., -3.), p + Vector2(3., -3.), RED, 1.5)


func chassis() -> void:
	art(PARTS, SUIT, Vector2(2., -23.), Vector2(60., 58.))


func pieces(f: YardRunner) -> void:
	var age := (39. - f.respawn) / 39.
	if PlayerSettings.shared().reduced_motion:
		_still(age)
		return
	var crushed := f.last_drop.y < f.SEAS
	for i: int in 18:
		var side := 1. if i % 2 == 0 else -1.
		var at := Vector2(0., -33.)
		var rise := 185. + 167. * absf(sin(i * 3.84 + .3))
		if i == 0:
			rise = 461.
			at.y -= 64.
		var across := 83. + 107. * absf(sin(i * .83))
		at.x += across * side * age
		at.y += age * (age * (525. if crushed else 343.) - rise)
		if crushed and at.y > -12.:
			at.y = -12. - absf(sin(at.y * .04)) * 18. * (1. - age)
		draw_set_transform(at, side * age * (5. + i))
		_piece(i)
	draw_set_transform(Vector2.ZERO)


func _piece(i: int) -> void:
	match i:
		0:
			helmet(false)
		1:
			chassis()
		2, 3:
			art(PARTS, BOOT, Vector2.ZERO, Vector2(32., 28.))
		4, 5:
			art(PARTS, FIST, Vector2.ZERO, Vector2(30., 22.))
		6, 7, 8:
			for j: int in 4:
				var p := Vector2.RIGHT.rotated(j * PI * .25) * 10.
				rule(-p, p, INK, 4.2)
			bolt(Vector2.ZERO, 6.)
		_:
			rule(Vector2(-4., -3.), Vector2(6., 4.), VISOR, 4.7)
			rule(Vector2(-4., -3.), Vector2(6., 4.), LEMON if i % 3 == 0 else TIN, 2.7)


func _still(age: float) -> void:
	draw_set_transform(Vector2(0., -47. + age * 10.), .18)
	helmet(false)
	draw_set_transform(Vector2(-16., -13.), -1.12, Vector2(.53, 1.))
	chassis()
	draw_set_transform(Vector2.ZERO)
