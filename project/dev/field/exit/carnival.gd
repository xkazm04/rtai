extends "res://dev/field/exit/loft.gd"
## Anchors for the four neighbourhoods. A lantern arcade, two
## illuminated Art Deco pylons and the riveted waterfront span.
const SUN := Color("fbcc84")
const ROSE := Color("df144a")
const COAL := Color("20192d")
const BRASS := Color("b87633")
const LANTERN := Color("ff5132")
const MINT := Color("55e4d7")


func lanterns() -> Mesh:
	coat(Finish.PAINT)
	for tier: int in 2:
		var line := PackedVector3Array()
		for i: int in range(-9, 10):
			var x: float = i * 1.38 + tier * .67
			var y: float = 7.684 + .017 * x * x + .609 * tier
			var pos := Vector3(x, y, x * .157 + tier * 4.77)
			@warning_ignore("return_value_discarded")
			line.append(pos)
			_paper(pos, .83 + .17 * cos(i * .77 + tier))
		pipe(line, .032, IRON)
	return finish()


func _paper(pos: Vector3, k: float) -> void:
	var p: Vector3 = pos - Vector3.UP * (.79 * k)
	var height: float = .623 * k
	oval(p, Vector3(.456 * k, height, .456 * k), LANTERN, 12)
	pipe(PackedVector3Array([pos, p - Vector3.UP * height]), .027, COAL, 5)
	for dir: int in [-1, 1]:
		var pin := p + Vector3.UP * height * .9 * dir
		drum(pin, .229 * k, .119, BRASS)
		drum(pin + Vector3.UP * .062, .222 * k, .021, GLOW)
	for i: int in range(-3, 4):
		var rib: float = .203 * i
		var point: Vector3 = p + Vector3.UP * height * rib
		var curve := PackedVector3Array()
		for j: int in 13:
			var a: float = TAU * j / 12.
			var chord := Vector3(sin(a), 0, cos(a))
			@warning_ignore("return_value_discarded")
			curve.append(point + chord * .459 * k * sqrt(1. - rib * rib))
		pipe(curve, .0093, CLAY, 3)
	oval(p - Vector3.UP * (height + .17), Vector3(.047, .16, .047), GOLD, 6)


func fan() -> Mesh:
	coat(Finish.PAINT)
	for side: int in [-1, 1]:
		var x: float = side * 9.748
		for i: int in range(-2, 3):
			var h: float = 14. + i * 1.231 - i * i * .278
			var point := Vector3(x + i * .527 * side, h * .5, 0.)
			box(point, Vector3(.642, h, 1.485 - absf(i) * .27), COAL, .112)
			var mark := point + Vector3.BACK * (.728 - absf(i) * .135)
			box(mark, Vector3(.27, h - .51, .117), BRASS)
			box(mark + Vector3.BACK * .081, Vector3(.114, h - 1.11, .073), MINT)
			oval(mark + Vector3.UP * h * .5, Vector3(.23, .341, .23), SUN, 9)
		var pin := Vector3(side * 9.27, 5.24, .863)
		for j: int in 7:
			var spin := Basis(Vector3.BACK, .123 * j * side)
			var h: float = 10.214 - j * .601
			var p := pin + spin.y * h * .5
			box(p, Vector3(.401, h, .288), BRASS, .102, spin)
			box(p + Vector3.BACK * .141, Vector3(.147, h - .19, .136), SUN, .053, spin)
			oval(p + spin.y * h * .5, Vector3(.241, .411, .209), MINT, 9, spin)
		drum(pin, .704, .418, BRASS, FACE)
		drum(pin + Vector3.BACK * .276, .428, .21, SUN, FACE)
	_canopy()
	return finish()


func _canopy() -> void:
	var pillar := Vector3(0, 10.207, 1.188)
	drum(pillar, 1.56, .551, BRASS, FACE)
	drum(pillar + Vector3.BACK * .347, 1.44, .267, COAL, FACE)
	drum(pillar + Vector3.BACK * .561, .343, .215, GLOW, FACE)
	for j: int in 24:
		var spin := Basis(Vector3.BACK, j * TAU / 24.)
		var h: float = 1.048 if j % 2 else .714
		box(pillar + Vector3.BACK * .513 + spin.y * .881, Vector3(.077, h, .084), SUN, .021, spin)
	for j: int in 3:
		var y: float = 8.86 + j * .528
		box(Vector3(0, y, .757), Vector3(17.321, .172, .341), COAL)
		box(Vector3(0, y, .944), Vector3(17.373, .071, .061), MINT)
	for i: int in range(-9, 10):
		var p := Vector3(i * .807, 9.37, .996)
		box(p, Vector3(.068, 1.034, .112), BRASS)
		oval(p, Vector3(.087, .132, .093), SUN, 7)


func span() -> Mesh:
	coat(Finish.PAINT)
	for side: int in [-1, 1]:
		var x: float = side * 9.93
		for j: int in [-1, 1]:
			var p := Vector3(x + side * j * .817, 11.97, 0)
			box(p, Vector3(.739, 24., 1.761), INK, .168)
			box(p + Vector3.BACK * .857, Vector3(.42, 23.91, .121), IRON)
			box(p + Vector3.BACK * .923, Vector3(.093, 23.61, .091), MINT)
			oval(p + Vector3.UP * 12.165, Vector3(.211, .312, .211), LANTERN, 8)
		for j: int in 10:
			var slant: float = .616 if j % 2 else -.616
			box(
				Vector3(x, 1.231 + j * 2.39, 0.),
				Vector3(.223, 2.919, .328),
				STEEL,
				.057,
				Basis(Vector3.BACK, slant)
			)
		for y: float in [1.32, 6.65, 11.4, 16.2, 21.11]:
			var ledge := Vector3(x, y, 0.)
			box(ledge, Vector3(2.619, .549, 1.993), IRON, .137)
			oval(ledge + Vector3.BACK * 1.038, Vector3(.776, .067, .11), MINT, 8)
		for j: int in [-1, 1]:
			var line := PackedVector3Array([Vector3(x, 22., .0), Vector3(x, 3., j * 27.)])
			pipe(line, .107, IRON)
			for i: int in 11:
				var p: Vector3 = line[0].lerp(line[1], (i + 1.) / 12.)
				pipe(PackedVector3Array([p, Vector3(x, 0., p.z)]), .031, STEEL)
				oval(p, Vector3.ONE * .121, MINT, 6)
	_overhang()
	return finish()


func _overhang() -> void:
	for y: float in [10.977, 21.18]:
		box(Vector3(0, y, 0.), Vector3(18.731, .741, 1.521), INK, .149)
		box(Vector3(0, y, .704), Vector3(18.6, .317, .229), IRON, .074)
		for i: int in range(-10, 11):
			var p := Vector3(i * .823, y - .328, .83)
			oval(p, Vector3(.124, .099, .098), SUN, 7)
		for side: int in [-1, 1]:
			var spin := Basis(Vector3.BACK, .76 * side)
			box(Vector3(6.72 * side, y - 2.116, 0), Vector3(.447, 6.873, .776), INK, .084, spin)
			box(Vector3(6.72 * side, y - 2.116, .397), Vector3(.086, 6.636, .083), MINT, .033, spin)
