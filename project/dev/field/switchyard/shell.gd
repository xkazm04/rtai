extends YardPaint
## Small, side-facing version of Rivet's service block, paired eye lamps and collar.
## The same pieces scatter on impact. Everything is anchored to the sole contact.

const HEAD := Rect2(117, 67, 415, 469)
const SUIT := Rect2(680, 102, 517, 474)
const BOOT := Rect2(80, 727, 492, 440)
const FIST := Rect2(715, 777, 460, 312)
const SHADOW := Color("8da6d4")
const VISOR := Color("201c31")
const COPPER := Color("ef481c")
const PORCELAIN := Color("fff3d4")


func helmet(eyes: bool) -> void:
	art(PARTS, HEAD, Vector2(3., -4.), Vector2(48., 55.))
	# Distinct square inspection panel directly under the carrying loop.
	block(Rect2(-8., -18., 16., 8.), 1.8, Color("c7baa6"))
	rule(Vector2(-5., -15.5), Vector2(5., -15.5), PORCELAIN, 3.)
	rule(Vector2(-4., -12.), Vector2(2., -12.), TIN, 1.)
	block(Rect2(1., -4., 25., 17.), 2.7, Color("5a5460"))
	block(Rect2(3., -2., 22., 13.), 1.6, VISOR)
	rule(Vector2(6., -1.), Vector2(23., -1.), Color("7c625d"), 1.)
	for x: float in [9., 19.]:
		if eyes:
			var a := Vector2(x - 3.4, 4.)
			var b := Vector2(x + 3.6, 4.)
			rule(a, b, Color(LEMON, .22), 6.7)
			rule(a, b, Color("ffcb83"), 3.5)
			rule(a, b, PORCELAIN, 2.6)
			rule(a + Vector2.UP, b + Vector2.UP, WHITE, 1.)
		else:
			var p := Vector2(x, 4.)
			rule(p - Vector2.ONE * 3., p + Vector2.ONE * 3., COPPER, 1.5)
			rule(p - Vector2(3., -3.), p + Vector2(3., -3.), COPPER, 1.5)


func chassis() -> void:
	art(PARTS, SUIT, Vector2(2., -22.), Vector2(57., 52.))
	var band := PackedVector2Array(
		[Vector2(-13., -39.), Vector2(23., -41.), Vector2(25., -32.), Vector2(-13., -28.)]
	)
	poly(band, INK)
	for i: int in 3:
		var x := -9. + i * 11.
		var a := Vector2(x, -30.4 - i)
		var b := Vector2(x + 4.7, -38. - i * .75)
		rule(a, b, Color("ff3e12"), 6.)
		rule(b, b.lerp(a, .34), Color("ff9962"), 5.3)
	rule(Vector2(-10., -28.), Vector2(20., -31.), VISOR, 1.6)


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
