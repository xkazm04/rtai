extends SumpKit01
## The audience chamber's cushions, bronze cartouche and sealed job case.


func throne() -> Mesh:
	box(Vector3(0, .282, 0), Vector3(3.256, .513, 2.505), WOOD, .273)
	box(Vector3(0, .474, 0), Vector3(3.279, .135, 2.553), INLAY, .286)
	box(Vector3(0, .837, -.012), Vector3(3.232, .665, 2.462), OXBLOOD, .373)
	oval(Vector3(0, 1.751, -.855), Vector3(1.684, 1.642, .494), WOOD, Basis.IDENTITY, 24)
	oval(Vector3(0, 1.765, -.782), Vector3(1.594, 1.561, .521), VELVET, Basis.IDENTITY, 24)
	hoop(Vector3(0, 1.772, -.62), 1.54, .061, INLAY)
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


func briefcase() -> Mesh:
	box(Vector3.ZERO, Vector3(.984, .283, .714), LEATHER, .079)
	box(Vector3(0, .038, 0), Vector3(1., .034, .729), INLAY, .068)
	for s: float in [-1., 1.]:
		box(Vector3(.321 * s, 0, 0), Vector3(.081, .304, .728), INLAY, .025)
		box(Vector3(.214 * s, .041, .37), Vector3(.083, .126, .038), BRASS, .01)
		for d: float in [-1., 1.]:
			box(Vector3(.443 * s, 0., .291 * d), Vector3(.119, .312, .141), INLAY, .038)
		tube(Vector3(.129 * s, 0., .344), Vector3(.129 * s, 0., .449), .031, PLATE)
	tube(Vector3(-.129, 0, .449), Vector3(.129, 0, .449), .031, BRASS)
	drum(Vector3(0, .148, 0), .123, .039, INLAY)
	drum(Vector3(0, .171, 0), .078, .015, LANTERN)
	return finish()
