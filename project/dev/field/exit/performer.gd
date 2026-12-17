extends "res://dev/field/exit/wardrobe.gd"
## One internally batched mesh per limb. All joints pivot about their top.


func body(style: int) -> Mesh:
	var fabric: Color = CLOTH[style]
	var shoulders: float = .283 if style == 0 else .239
	oval(Vector3(0, -.021, 0), Vector3(.214, .142, .149), BOOT, 12)
	_surface.set_uv2(Vector2(13. if style == 1 else 11., 0.))
	cut(
		[
			Vector4(.019, .211, .156, 0),
			Vector4(.078, .181, .137, 0),
			Vector4(.151, .167, .134, 0),
			Vector4(.232, .198, .142, .009),
			Vector4(.343, shoulders * .932, .161, .014),
			Vector4(.419, shoulders, .141, 0),
			Vector4(.49, .117, .093, 0),
			Vector4(.493, .061, .084, 0)
		],
		fabric,
		16
	)
	coat(Finish.PAINT)
	oval(Vector3(0, .488, 0), Vector3(.087, .132, .093), SKIN[style])
	coat(Finish.LEATHER)
	oval_band(.084, Vector2(.192, .147), .061, BOOT)
	coat(Finish.CHROME)
	box(Vector3(0, .084, .144), Vector3(.086, .052, .016), GOLD)
	coat(Finish.PAINT)
	for side: int in [-1, 1]:
		var start := Vector3(.029 * side, .226, .173)
		var pin := Vector3(.142 * side, .434, .132)
		thread(start, pin, .022, STEEL if style == 0 else GOLD)
		oval(pin, Vector3(.052, .031, .023), fabric.lightened(.23), 8)
	harness(style)
	if style == 1:
		wings()
	else:
		_jacket(style)
	return finish()


func _jacket(style: int) -> void:
	if style == 0:
		coat(Finish.CHROME)
		for j: int in 6:
			oval(Vector3(-.061, .177 + .044 * j, .16), Vector3.ONE * .014, STEEL, 6)
		oval_band(.475, Vector2(.155, .109), .061, BOOT)
		box(Vector3(.223, .409, .071), Vector3(.069, .129, .054), PINK)
		return
	thread(Vector3(0, .429, .169), Vector3(.041, .107, .166), .039, TIE)
	oval(Vector3(0, .439, .163), Vector3(.051, .041, .039), TIE)
	for side: int in [-1, 1]:
		thread(Vector3(0, .414, .166), Vector3(.121 * side, .489, .073), .041, Color.WHITE)


func thigh(style: int) -> Mesh:
	var tone := SKIN[style] if style == 1 else INK
	_surface.set_uv2(Vector2(12. if style == 1 else 11., 0.))
	cut(
		[
			Vector4(-.47, .038, .049, 0),
			Vector4(-.431, .079, .084, 0),
			Vector4(-.32, .081, .099, .009),
			Vector4(-.168, .109, .131, 0),
			Vector4(-.051, .109, .121, -.013),
			Vector4(.061, .083, .086, -.021)
		],
		tone
	)
	coat(Finish.LEATHER)
	oval_band(-.109, Vector2(.114, .141), .178, CLOTH[style] if style < 2 else BOOT)
	oval_band(-.181, Vector2(.119, .141), .039, PINK if style == 1 else STEEL)
	kneepad(style)
	return finish()


func shin(style: int) -> Mesh:
	var tone := SKIN[style] if style == 1 else CLOTH[style].darkened(.34)
	_surface.set_uv2(Vector2(12. if style == 1 else 11., 0.))
	cut(
		[
			Vector4(-.447, .057, .058, 0),
			Vector4(-.287, .066, .079, -.023),
			Vector4(-.173, .078, .099, -.033),
			Vector4(-.087, .082, .084, -.014),
			Vector4(.024, .068, .071, 0)
		],
		tone
	)
	coat(Finish.LEATHER)
	oval_band(-.327, Vector2(.083, .098), .203, BOOT)
	oval_band(-.241, Vector2(.091, .103), .033, GOLD if style == 1 else PINK)
	cut(
		[
			Vector4(-.524, .043, .095, .044),
			Vector4(-.512, .086, .162, .062),
			Vector4(-.479, .091, .171, .071),
			Vector4(-.437, .086, .161, .063),
			Vector4(-.407, .079, .114, .028),
			Vector4(-.367, .081, .096, 0)
		],
		BOOT
	)
	coat(Finish.CHROME)
	oval(Vector3(0, -.519, .063), Vector3(.089, .019, .162), GOLD if style == 1 else STEEL, 10)
	for step: int in 3:
		oval(
			Vector3(0, -.389 - .015 * step, .098 + .027 * step), Vector3(.057, .012, .014), STEEL, 7
		)
	if style == 1:
		for z: float in [-.037, .156]:
			for side: int in [-1, 1]:
				var p := Vector3(.07 * side, -.553, z)
				drum(p, .057, .043, PINK, AXLE)
				oval(p, Vector3(.029, .032, .032), GOLD, 8)
	return finish()


func arm(style: int) -> Mesh:
	oval(Vector3(0, -.175, 0), Vector3(.077, .214, .082), SKIN[style])
	_surface.set_uv2(Vector2(13. if style == 1 else 11., 0.))
	oval(Vector3(0, -.019, 0), Vector3(.101, .123, .119), CLOTH[style])
	oval_band(-.093, Vector2(.099, .109), .045, CLOTH[style])
	coat(Finish.LEATHER)
	oval_band(-.226, Vector2(.087, .091), .052, PINK if style == 1 else BOOT)
	if style == 0:
		coat(Finish.CHROME)
		for j: int in range(-2, 3):
			var p := Vector3(.086 * sin(.68 * j), .051, .097 * cos(.68 * j))
			thread(p * .741, p * 1.436, .021, STEEL)
	return finish()


func hand(style: int) -> Mesh:
	var tone: Color = SKIN[style]
	cut(
		[
			Vector4(-.311, .038, .049, 0),
			Vector4(-.246, .048, .057, 0),
			Vector4(-.115, .067, .081, -.008),
			Vector4(-.039, .078, .076, 0),
			Vector4(.017, .059, .067, 0)
		],
		tone
	)
	wristband(style)
	oval(Vector3(0, -.327, 0), Vector3(.062, .076, .054), tone)
	thread(Vector3(0, -.287, .034), Vector3(.069, -.331, .041), .026, tone)
	for k: int in 4:
		var x: float = (k - 1.5) * .026
		var p := Vector3(x, -.366, .018)
		var spread := Vector3(x * 1.266, -.427 + absf(x) * .68, .035)
		thread(p, spread, .017, tone, 6)
	return finish()
