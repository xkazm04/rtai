extends ShiftKit01
## Quayside fixtures share the same width, stopping height and stripe pitch.


func rail(a: Vector3, b: Vector3, n: int) -> void:
	for i: int in n + 1:
		var p := a.lerp(b, float(i) / float(n))
		box(p + Vector3.UP * .43, Vector3(.138, .862, .138), ASH, .013)
		box(p + Vector3.UP * .102, Vector3(.228, .209, .226), BOLT, .025)
		box(p + Vector3.UP * .853, Vector3(.198, .179, .198), BRASS, .021)
		drum(p + Vector3.UP * .955, .031, .023, COAL)
	bar(a + Vector3.UP * .842, b + Vector3.UP * .842, Vector2(.123, .107), BRASS)
	bar(a + Vector3.UP * .436, b + Vector3.UP * .436, Vector2(.069, .081), ZINC)


func outer() -> Mesh:
	rail(Vector3(-6., 0., 2.74), Vector3(-6., 0., -4.418), 5)
	rail(Vector3(-6., 0., -4.418), Vector3(-11.98, 0., -4.418), 4)
	rail(Vector3(-15.02, 0., -4.418), Vector3(-21.61, 0., -4.418), 4)
	rail(Vector3(-15.02, 0., -4.418), Vector3(-15.02, 0., -1.339), 2)
	rail(Vector3(-11.98, 0., -4.418), Vector3(-11.98, 0., -1.339), 2)
	box(Vector3(-13.5, -.221, -2.951), Vector3(3.21, .442, 3.291), SLAB)
	for i: int in 6:
		box(Vector3(-13.5, .008, -1.571 - i * .46), Vector3(2.94, .014, .042), ZINC, .006)
		box(
			Vector3(-13.5, -.178 * i - .104, -1.234 + i * .196),
			Vector3(2.94, .205, .226),
			BOLT,
			.015
		)
	rail(Vector3(-21.61, 0., -4.418), Vector3(-21.61, 0., -17.08), 8)
	rail(Vector3(-21.61, 0., -17.08), Vector3(-6., 0., -17.08), 9)
	rail(Vector3(-6., 0., -17.08), Vector3(-6., 0., -19.882), 2)
	rail(Vector3(-6., 0., -19.882), Vector3(6.7, 0., -19.882), 8)
	rail(Vector3(6.7, 0., -19.882), Vector3(6.7, 0., -9.17), 7)
	rail(Vector3(6.7, 0., -9.17), Vector3(11.8, 0., -9.17), 4)
	rail(Vector3(6.7, 0., -3.348), Vector3(11.8, 0., -3.348), 4)
	rail(Vector3(6.7, 0., 2.96), Vector3(6.7, 0., -3.348), 4)
	rail(Vector3(3.622, 0., .858), Vector3(6.652, 0., 2.4), 3)
	rail(Vector3(-3.311, 0., 1.791), Vector3(-5.96, 0., 3.92), 2)
	warning(Vector3(-.564, -.202, 3.064), Vector2(7.5, .399), 23)
	warning(Vector3(-13.884, -.247, -4.491), Vector2(15., .494), 34)
	_ramp()
	return finish()


func _ramp() -> void:
	for i: int in 10:
		var p := Vector3(-4.463, -.171 * i, 2.127 + i * .321)
		box(p, Vector3(2.612, .225, .441), SLAB, .021)
		box(p + Vector3(0, .091, .197), Vector3(2.623, .028, .034), WHITE, .01)
	rail(Vector3(-5.782, .084, 2.131), Vector3(-5.782, -1.481, 5.02), 4)
	rail(Vector3(-3.123, .082, 2.138), Vector3(-3.123, -1.481, 5.02), 4)
	for i: int in 9:
		var p := Vector3(-.912 + i * .818, .014, 2.084)
		var b := Basis(Vector3.UP, -.411)
		box(p, Vector3(.449, .018, .892), BRASS, .009, b)


func planter() -> Mesh:
	box(Vector3(0, .196, 0), Vector3(2.26, .416, .772), SLAB, .041)
	box(Vector3(0, .453, 0), Vector3(2.38, .157, .857), WHITE, .041)
	box(Vector3(0, .543, 0), Vector3(2.207, .035, .711), CLAY, .033)
	studs(Vector3(0, .226, .399), 1.015, .104, ASH, .019)
	var green: Array[Color] = [
		Color("649338"), Color("c2d959"), Color("54813c"), Color("8bac3c"), Color("d4d74d")
	]
	for i: int in 88:
		var k: float = sin(i * 14.75)
		var p := Vector3(.987 * sin(i * 1.718), .667 + .079 * k, .282 * cos(i * 1.728))
		var b := Basis(Vector3.UP, i * 2.7) * Basis(Vector3.RIGHT, .994 + .566 * k)
		bar(
			p - Vector3.UP * .044,
			p + b.y * (.23 + .117 * absf(k)),
			Vector2(.123, .023),
			green[i % 5]
		)
		var q: Vector3 = p + b.y * (.246 + .131 * absf(k))
		box(q, Vector3(.062, .161, .015), green[i % 5], .024, b)
	return finish()


func crate(color: Color) -> Mesh:
	box(Vector3(0, .505, 0), Vector3(1., .98, .974), color, .071)
	box(Vector3(0, .494, 0), Vector3(1.014, .042, .989), ZINC, .011)
	for side: int in [-1, 1]:
		var x: float = side * .383
		box(Vector3(x, .511, 0), Vector3(.087, 1.017, 1.027), ASH, .016)
		box(Vector3(x, .68, .516), Vector3(.116, .191, .047), BOLT, .022)
		box(Vector3(x, .69, .544), Vector3(.039, .058, .022), COAL, .008)
	for i: int in 3:
		box(Vector3(0, .078 + i * .111, -.484), Vector3(.427, .045, .02), ZINC, .005)
	box(Vector3(.11, .658, .503), Vector3(.286, .194, .026), PAPER, .009)
	box(Vector3(.118, .669, .521), Vector3(.189, .058, .016), ASH, .004)
	studs(Vector3(0, .524, .489), .262, .367, NAVY, .013)
	return finish()


func lamp() -> Mesh:
	drum(Vector3(0, 1.85, 0), .052, 3.74, NAVY)
	drum(Vector3(0, .47, 0), .115, .87, ZINC)
	drum(Vector3(0, .896, 0), .121, .186, HONEY)
	box(Vector3(0, 3.55, 0), Vector3(.833, .108, .174), ASH, .021)
	for d: int in [-1, 1]:
		var q := Vector3(.323 * d, 3.411, .075)
		box(q, Vector3(.285, .289, .151), NAVY, .036)
		box(q + Vector3.BACK * .081, Vector3(.189, .204, .059), GLINT, .04)
	return finish()
