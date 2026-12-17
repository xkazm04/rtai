extends "res://dev/boss3d/examples/kiln_mesh.gd"
## 1.94 m figures. Y is up, forward is +Z, all body lengths in metres.
## Each part is batched across the crowd and pivots at its proximal joint.
const SKIN: Array[Color] = [Color("de9661"), Color("874426"), Color("edaf84")]
const CLOTH: Array[Color] = [Color("2b182f"), Color("ffa91b"), Color("efe7db")]
const PINK := Color("fb176d")
const ACID := Color("dafe1e")
const BOOT := Color("28172a")
const TIE := Color("cf1031")


func body(style: int) -> Mesh:
	var fabric: Color = CLOTH[style]
	var h: float = .292 if style == 0 else .254
	_taper(Vector3(0, -.076, 0), Vector2(.192, .135), Vector2(.184, .138), .197, BOOT)
	_taper(Vector3(0, .08, 0), Vector2(.185, .156), Vector2(.167, .124), .176, fabric)
	_taper(Vector3(0, .256, 0), Vector2(.167, .124), Vector2(h, .157), .218, fabric)
	_taper(Vector3(0, .414, 0), Vector2(h, .157), Vector2(h * .86, .116), .108, fabric)
	drum(Vector3(0, .495, 0), .09, .167, SKIN[style])
	box(Vector3(0, .134, .0), Vector3(.375, .07, .29), BOOT, .082)
	box(Vector3(0, .132, .148), Vector3(.076, .056, .023), GOLD)
	if style == 0:
		for side: int in [-1, 1]:
			box(
				Vector3(.121 * side, .353, .142),
				Vector3(.039, .237, .039),
				STEEL,
				.013,
				Basis(Vector3.BACK, -side * .49)
			)
	elif style == 1:
		box(Vector3(0, .276, -.164), Vector3(.262, .324, .082), PINK)
		for j: int in range(-4, 5):
			var rot := Basis(Vector3.BACK, j * .26)
			var p := Vector3(0, .336, -.207) + rot.y * .439
			box(p, Vector3(.094, .736, .072), PINK if j % 2 else GOLD, .028, rot)
	else:
		box(Vector3(.034, .32, .178), Vector3(.092, .305, .043), TIE, .017, Basis(Vector3.BACK, .2))
	return finish()


func head(style: int) -> Mesh:
	var skin: Color = SKIN[style]
	for side: int in [-1, 1]:
		var pin := Vector3(.144 * side, .107, 0)
		drum(pin, .043, .039, skin, AXLE)
		drum(pin - Vector3.UP * .052, .035, .038, GOLD, FACE)
	_taper(Vector3(0, .111, 0), Vector2(.103, .116), Vector2(.146, .152), .218, skin)
	_taper(Vector3(0, .25, 0), Vector2(.154, .173), Vector2(.116, .139), .114, BOOT)
	box(Vector3(0, .128, .151), Vector3(.064, .087, .078), skin, .021)
	if style == 1:
		_bird()
	else:
		box(Vector3(0, .041, .086), Vector3(.216, .124, .143), CLAY if style == 2 else BOOT, .045)
		for side: int in [-1, 1]:
			var point := Vector3(.076 * side, .175, .131)
			box(point, Vector3(.136, .071, .061), DARK, .018)
			box(
				point + Vector3.BACK * .034, Vector3(.091, .027, .014), PINK if style == 2 else ACID
			)
		if style == 0:
			for j: int in range(-2, 3):
				var angle := Basis(Vector3.RIGHT, j * .35)
				box(
					Vector3(0, .16, .0) + angle.y * .22,
					Vector3(.087, .382, .094),
					PINK,
					.012,
					angle
				)
		else:
			drum(Vector3(0, .293, 0), .196, .036, DARK)
			drum(Vector3(0, .393, 0), .146, .24, INK)
			drum(Vector3(0, .353, 0), .153, .063, TIE)
	box(Vector3(0, .049, .166), Vector3(.129, .093, .046), DARK, .021)
	box(Vector3(0, .069, .189), Vector3(.102, .024, .012), Color.WHITE)
	return finish()


func _bird() -> void:
	drum(Vector3(0, .247, 0), .183, .154, PINK)
	box(Vector3(0, .182, .208), Vector3(.21, .113, .32), GOLD, .067, Basis(Vector3.RIGHT, .32))
	for side: int in [-1, 1]:
		var p := Vector3(.091 * side, .294, .157)
		drum(p, .096, .082, Color.WHITE, FACE)
		drum(p + Vector3.BACK * .044, .054, .035, DARK, FACE)
		var rot := Basis(Vector3.BACK, side * .63)
		box(Vector3(.14 * side, .358, 0), Vector3(.087, .314, .063), PINK, .03, rot)


func thigh(style: int) -> Mesh:
	var tone := SKIN[style] if style == 1 else BOOT
	_taper(Vector3(0, -.209, 0), Vector2(.079, .081), Vector2(.121, .122), .454, tone)
	drum(Vector3(0, -.109, 0), .121, .146, CLOTH[style] if style < 2 else INK)
	box(Vector3(0, -.426, .036), Vector3(.163, .154, .135), BOOT, .055)
	return finish()


func shin(style: int) -> Mesh:
	var tone := SKIN[style] if style == 1 else INK
	_taper(Vector3(0, -.205, 0), Vector2(.052, .06), Vector2(.086, .089), .454, tone)
	drum(Vector3(0, -.345, 0), .089, .21, BOOT)
	box(Vector3(0, -.461, .053), Vector3(.166, .136, .304), BOOT, .049)
	box(Vector3(0, -.512, .056), Vector3(.166, .043, .298), GOLD if style == 1 else STEEL)
	if style == 1:
		for z: float in [-.023, .151]:
			drum(Vector3(0, -.554, z), .059, .173, PINK, AXLE)
	return finish()


func arm(style: int) -> Mesh:
	drum(Vector3(0, -.154, 0), .079, .372, SKIN[style])
	drum(Vector3(0, -.034, 0), .11, .185, CLOTH[style])
	drum(Vector3(0, -.219, 0), .087, .052, BOOT)
	return finish()


func hand(style: int) -> Mesh:
	_taper(Vector3(0, -.148, 0), Vector2(.041, .045), Vector2(.075, .078), .297, SKIN[style])
	drum(Vector3(0, -.247, 0), .073, .079, GOLD if style == 1 else BOOT)
	box(Vector3(0, -.342, 0), Vector3(.109, .164, .119), SKIN[style], .041)
	return finish()


func _taper(c: Vector3, bottom: Vector2, top: Vector2, h: float, hue: Color) -> void:
	_surface.set_color(hue.srgb_to_linear())
	var lift: Vector3 = Vector3.UP * h * .5
	for i: int in 10:
		var low: Vector2 = Vector2.from_angle(i * TAU / 10.)
		var high: Vector2 = Vector2.from_angle((i + 1) * TAU / 10.)
		var a := c + Vector3(low.x * bottom.x, 0, low.y * bottom.y) - lift
		var b := c + Vector3(high.x * bottom.x, 0, high.y * bottom.y) - lift
		var u := c + Vector3(low.x * top.x, 0, low.y * top.y) + lift
		var v := c + Vector3(high.x * top.x, 0, high.y * top.y) + lift
		_triangle(a, u, v)
		_triangle(a, v, b)
		_triangle(a, b, c - lift)
		_triangle(u, c + lift, v)


func spectator(style: int) -> Mesh:
	var fabric: Color = CLOTH[style]
	_taper(Vector3(0, 1.127, 0), Vector2(.187, .161), Vector2(.282, .145), .636, fabric)
	_taper(Vector3(0, 1.604, 0), Vector2(.125, .122), Vector2(.139, .161), .329, SKIN[style])
	_taper(Vector3(0, 1.771, 0), Vector2(.161, .182), Vector2(.14, .143), .166, BOOT)
	if style == 0:
		_taper(Vector3(0, 1.871, 0), Vector2(.067, .162), Vector2(.041, .183), .296, PINK)
	elif style == 1:
		_taper(Vector3(0, 1.83, 0), Vector2(.17, .142), Vector2(.224, .179), .286, PINK)
		box(Vector3(0, 1.715, .206), Vector3(.214, .121, .256), GOLD)
	else:
		drum(Vector3(0, 1.844, 0), .217, .043, BOOT)
		drum(Vector3(0, 1.938, 0), .15, .2, INK)
		drum(Vector3(0, 1.908, 0), .158, .048, TIE)
	box(Vector3(0, 1.651, .144), Vector3(.269, .076, .064), DARK)
	box(Vector3(0, 1.523, .136), Vector3(.129, .069, .056), BOOT)
	box(Vector3(0, 1.546, .167), Vector3(.102, .019, .016), Color.WHITE)
	for side: int in [-1, 1]:
		var rot := Basis(Vector3.BACK, -side * (.42 + .281 * (side + 1) + style * .339))
		var eyes := Vector3(.077 * side, 1.65, .18)
		box(eyes, Vector3(.091, .054, .02), GOLD if style == 1 else ACID)
		var shoulder := Vector3(.249 * side, 1.36, 0)
		var elbow: Vector3 = shoulder + rot.y * .32 + Vector3.BACK * .078
		var point := Basis(Vector3.BACK, side * (.33 - style * .41)) * rot
		var tip: Vector3 = elbow + point.y * .342 + Vector3.BACK * .18
		tube(shoulder, elbow, .088, fabric if style == 2 else SKIN[style])
		tube(elbow, tip, .068, SKIN[style])
		tube(tip.lerp(elbow, .31), tip.lerp(elbow, .17), .083, ACID if style == 2 else BOOT)
		_taper(tip, Vector2(.081, .081), Vector2(.082, .083), .158, SKIN[style])
		_taper(Vector3(side * .139, .43, 0), Vector2(.077, .086), Vector2(.116, .127), .88, BOOT)
	return finish()
