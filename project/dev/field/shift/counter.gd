extends SumpKit01
## The audience chamber's cushions, bronze cartouche and sealed job case.


func throne() -> Mesh:
	box(Vector3(0, .282, 0), Vector3(3.256, .513, 2.505), WOOD, .273)
	box(Vector3(0, .474, 0), Vector3(3.279, .135, 2.553), INLAY, .286)
	box(Vector3(0, .837, -.012), Vector3(3.232, .665, 2.462), OXBLOOD, .373)
	oval(Vector3(0, 1.751, -.855), Vector3(1.684, 1.642, .494), WOOD, Basis.IDENTITY, 24)
	oval(Vector3(0, 1.765, -.782), Vector3(1.594, 1.561, .521), VELVET, Basis.IDENTITY, 24)
	hoop(Vector3(0, 1.772, -.62), 1.54, .061, INLAY)
	_quilting()
	for side: float in [-1., 1.]:
		var arm := Vector3(side * 1.436, 1.113, .373)
		box(arm, Vector3(.412, .98, 1.917), WOOD, .163)
		drum(arm + Vector3.UP * .373, .286, 2.044, OXBLOOD, FACE)
		spigot(arm + Vector3(0, .373, 1.014), .249, INLAY)
		for j: int in 10:
			drum(arm + Vector3(side * .207, .039, .894 - j * .193), .034, .04, BRASS, AXLE)
		for i: int in 3:
			var p := Vector3(side * (1.581 - .138 * i), 2.086 + .381 * i, -.509)
			drum(p, .061, .784, PLATE)
			drum(p + Vector3.UP * .418, .128, .15, INLAY)
			oval(p + Vector3.UP * .56, Vector3(.084, .187, .084), LANTERN)
	return finish()


func _quilting() -> void:
	var center := Vector3(0, 1.765, -.782)
	for y: int in 8:
		for x: int in range(-4, 5):
			var p := Vector2((x + .5 * (y % 2)) * .364, (y - 2.) * .236)
			if p.length() > 1.413:
				continue
			var face := _curve(p)
			oval(center + face, Vector3(.055, .055, .024), LEATHER, Basis.IDENTITY, 8)
			drum(center + face + Vector3.BACK * .024, .032, .021, INLAY, FACE)
			for s: float in [-1., 1.]:
				var q := p + Vector2(s * .182, .236)
				if q.length() > 1.524:
					continue
				var m := _curve(p.lerp(q, .5))
				arc(
					center + face,
					center + m * 2. - (face + _curve(q)) * .5,
					center + _curve(q),
					.011,
					OXBLOOD
				)
	hoop(Vector3(0, 1.772, -.584), 1.481, .031, PLATE)
	for j: int in 29:
		var dir := Vector3.RIGHT.rotated(Vector3.BACK, j * PI / 28.)
		oval(
			center + dir * 1.518 + Vector3.BACK * .221, Vector3.ONE * .029, INLAY, Basis.IDENTITY, 8
		)


func _curve(p: Vector2) -> Vector3:
	var d := p / Vector2(1.594, 1.561)
	return Vector3(p.x, p.y, .523 * sqrt(maxf(.0, 1. - d.length_squared())))


func briefcase() -> Mesh:
	box(Vector3(0, -.074, 0), Vector3(.984, .127, .714), LEATHER, .079)
	box(Vector3(0, -.118, 0), Vector3(1., .049, .729), PLATE, .068)
	box(Vector3(0, -.026, 0), Vector3(.986, .039, .717), INLAY, .052)
	for hand: float in [-1., 1.]:
		box(Vector3(.469 * hand, -.004, 0), Vector3(.046, .089, .672), WOOD, .012)
		box(Vector3(0, -.009, .335 * hand), Vector3(.913, .109, .046), WOOD, .012)
		box(Vector3(.321 * hand, -.054, 0), Vector3(.081, .172, .728), INLAY, .025)
		for d: float in [-1., 1.]:
			box(Vector3(.443 * hand, -.067, .291 * d), Vector3(.119, .143, .141), INLAY, .038)
			drum(Vector3(.414 * hand, -.073, .364 * d), .019, .011, PLATE, FACE)
		box(Vector3(.228 * hand, -.019, .371), Vector3(.096, .104, .037), INLAY, .012)
		drum(Vector3(.228 * hand, -.015, .399), .032, .023, JET, FACE)
		tube(Vector3(.129 * hand, -.015, .344), Vector3(.129 * hand, -.015, .453), .026, PLATE)
	tube(Vector3(-.129, -.015, .461), Vector3(.129, -.015, .461), .033, INLAY)
	tube(Vector3(-.087, -.015, .464), Vector3(.087, -.015, .464), .034, LEATHER)
	return finish()


# The lid pivots about the back hinge. Its straps meet the lower stamping.
func lid() -> Mesh:
	var center := Vector3(0, .063, .355)
	box(center, Vector3(.984, .126, .714), LEATHER, .079)
	box(center - Vector3.UP * .047, Vector3(1., .029, .727), INLAY, .068)
	box(center - Vector3.UP * .067, Vector3(.854, .032, .563), OXBLOOD, .066)
	hoop(Vector3(0, -.03, .355), .134, .014, INLAY, Basis.IDENTITY)
	for hand: float in [-1., 1.]:
		box(center + Vector3(.321 * hand, 0, 0), Vector3(.081, .139, .728), INLAY, .025)
		box(center + Vector3(.228 * hand, -.036, .376), Vector3(.089, .107, .04), BRASS, .011)
		for d: float in [-1., 1.]:
			box(center + Vector3(.443 * hand, 0, .291 * d), Vector3(.119, .142, .141), INLAY, .038)
			drum(center + Vector3(.434 * hand, .074, .291 * d), .026, .018, PLATE)
		for j: int in 6:
			drum(center + Vector3(.321 * hand, .072, (j - 2.5) * .101), .016, .01, PLATE)
	drum(center + Vector3.UP * .073, .137, .037, PLATE)
	drum(center + Vector3.UP * .096, .107, .02, BRASS)
	drum(center + Vector3.UP * .113, .072, .022, BOTTLE)
	drum(center + Vector3.UP * .126, .042, .017, LANTERN)
	return finish()


func advance() -> Mesh:
	for col: int in 5:
		for row: int in 4:
			var p := Vector3((col - 2) * .164, .006, (row - 1.5) * .141)
			box(p, Vector3(.159, .066, .136), BRASS, .014)
			box(p + Vector3.UP * .033, Vector3(.107, .009, .075), INLAY, .009)
			oval(p + Vector3.UP * .039, Vector3(.038, .006, .029), HONEY, Basis.IDENTITY, 8)
	return finish()
