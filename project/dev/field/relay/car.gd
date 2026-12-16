class_name RelayCar02
extends RelayPaint02
## Repeating 24-metre carriage. Painted tread strips face up, running board doors face in.


func build() -> ArrayMesh:
	box(Vector3(0, -.42, 0), Vector3(9.16, .65, 23.98), SLATE, .19)
	for j: int in 8:
		var z: float = -10.5 + j * 3.
		_tread(z, j)
		for s: float in [-1., 1.]:
			_handrail(s, z)
	for s: float in [-1., 1.]:
		_beam(s)
		if s < 0.:
			_sorter(s)
		else:
			_guide()
		for j: int in 3:
			_post(s, .61 if j == 1 else 7. - j * 8.)
	_gate()
	return finish()


func _tread(z: float, j: int) -> void:
	var shade := Color("808cb0") if j % 2 else Color("939db7")
	box(Vector3(0, -.073, z), Vector3(4.49, .14, 2.994), shade, .036)
	for s: float in [-1., 1.]:
		box(Vector3(3.43 * s, -.073, z), Vector3(2.31, .14, 2.994), CHROME, .036)
		panel(Vector3(1.95 * s, .001, z), Vector3.RIGHT * .11, Vector3.FORWARD * 1.35, YELLOW)
		panel(Vector3(1.95 * s, .001, z + 1.), Vector3.RIGHT * .11, Vector3.FORWARD * .31, YELLOW)
		for i: int in 4:
			panel(
				Vector3(1.64 * s, .002, z + i * .098 - .16),
				Vector3.RIGHT * .27,
				Vector3.FORWARD * .036,
				SLATE
			)
		panel(Vector3(.63 * s, .001, z), Vector3.RIGHT * .012, Vector3.FORWARD * 2.99, ALLOY)
		if j % 2:
			panel(Vector3(s, .001, z + .9), Vector3.RIGHT * .18, Vector3.FORWARD * .06, CHROME)


func _handrail(s: float, z: float) -> void:
	var x := 4.39 * s
	box(Vector3(x, .46, z), Vector3(.108, .95, .136), SLATE, .018)
	box(Vector3(x, .08, z), Vector3(.19, .16, .28), RUBBER, .028)
	if z < 0:
		return
	if z < 2:
		box(Vector3(x, .19, 0), Vector3(.179, .22, 23.96), SHELL)
		box(Vector3(x, .905, 0), Vector3(.14, .155, 23.99), YELLOW, .023)
		box(Vector3(x, .817, 0), Vector3(.125, .05, 23.99), RUBBER, .02)


func _beam(s: float) -> void:
	var x := 4.19 * s
	box(Vector3(x, 4.76, 0), Vector3(.66, .62, 23.97), SLATE, .12)
	box(Vector3(x, 5.08, 0), Vector3(.7, .19, 23.92), SHELL, .067)
	box(Vector3(x - .351 * s, 4.825, 0), Vector3(.09, .295, 23.58), YELLOW, .024)
	box(Vector3(x, 4.425, 0), Vector3(.38, .07, 23.88), RUBBER)
	for i: int in 6:
		var z := i * 4. - 10.
		box(Vector3(x, 4.31, z), Vector3(.47, .24, 1.58), YELLOW, .071)
		box(Vector3(x, 4.17, z), Vector3(.31, .075, 1.37), SLATE, .025)
		box(Vector3(x, 4.135, z), Vector3(.2, .07, 1.19), LAMP)


func _post(s: float, z: float) -> void:
	var x := 4.3 * s
	box(Vector3(x, 2.25, z), Vector3(.365, 4.6, .47), SLATE, .045)
	box(Vector3(x - s * .14, 2.58, z), Vector3(.205, 3.8, .485), YELLOW, .06)
	box(Vector3(x, .5, z), Vector3(.51, 1.05, .64), ALLOY)
	box(Vector3(x, .16, z), Vector3(.54, .235, .69), RUBBER)
	box(Vector3(x - s * .137, 4.16, z), Vector3(.62, .85, .58), YELLOW, .098)
	box(Vector3(x - s * .08, 4.48, z), Vector3(.77, .27, .68), RUBBER, .067)
	var a := Vector3(x - s * .03, 1.39, z + .29)
	var b := Vector3(x - s * .023, .59, z + .29)
	tube(a, b, .042, NAVY)
	tube(a, a + Vector3.BACK * .14, .043, NAVY)
	tube(a + Vector3.BACK * .14, b + Vector3.BACK * .14, .043, YELLOW)
	tube(b, b + Vector3.BACK * .14, .043, NAVY)


func _guide() -> void:
	for s: float in [-1., 1.]:
		var x := 3.04 + s * .62
		box(Vector3(x, .026, 0), Vector3(.158, .06, 23.98), RUBBER, .021)
		box(Vector3(x, .067, 0), Vector3(.086, .048, 23.98), CHROME, .021)
	for i: int in 6:
		var p := Vector3(3.04, .013, i * 4. - 10.27)
		box(p, Vector3(1.1, .033, .29), ALLOY)
		box(p, Vector3(.72, .04, .16), SLATE)


func _sorter(s: float) -> void:
	var x := 3. * s
	box(Vector3(x, .42, 0), Vector3(1.71, .815, 23.8), RUBBER, .105)
	box(Vector3(x, .094, 0), Vector3(1.735, .145, 23.78), YELLOW)
	for k: float in [-1., 1.]:
		box(Vector3(x + k * .76, .887, 0), Vector3(.18, .16, 23.67), ALLOY)
	for i: int in 6:
		var z := -10. + i * 4.
		var p := Vector3(x - .884 * s, .54, z)
		box(p, Vector3(.117, .66, 3.94), SLATE)
		box(p + Vector3.UP * .316, Vector3(.178, .26, 3.95), YELLOW)
		box(p + Vector3.BACK * 1.74, Vector3(.181, .93, .35), YELLOW)
		box(p + Vector3.UP * .004 + Vector3.LEFT * .06 * s, Vector3(.08, .38, 1.), NAVY)
		box(p + Vector3.UP * .011 + Vector3.LEFT * .109 * s, Vector3(.033, .15, .82), MINT)
		box(p + Vector3.UP * .086 + Vector3.FORWARD * 1.1, Vector3(.163, .441, .79), SHELL)
		hex_head(p + Vector3.BACK * 1.74 + Vector3.LEFT * .10 * s, .065, AXLE)


func _gate() -> void:
	var p := Vector3(0, 4.39, -9.)
	box(p, Vector3(8.99, .763, 1.13), RUBBER, .138)
	box(p + Vector3.BACK * .36, Vector3(8.6, .67, .67), YELLOW, .09)
	for s: float in [-1., 1.]:
		var arm := p + Vector3.RIGHT * s * 3.13
		box(arm + Vector3.DOWN * .86, Vector3(.485, 2.33, .81), YELLOW, .083)
		box(arm + Vector3.DOWN * 1.82, Vector3(.83, .63, .94), SLATE, .061)
		box(arm + Vector3.DOWN * 1.89, Vector3(.67, .58, .76), YELLOW, .17)
		hex_head(arm + Vector3.BACK * .72, .194, FACE)
		box(
			p + Vector3.RIGHT * s * 2.9 + Vector3.UP * .84,
			Vector3(.41, 2., .38),
			CHROME,
			.058,
			Basis(Vector3.BACK, s * .68)
		)
		box(p + Vector3.RIGHT * s * 2.05 + Vector3.DOWN * .43, Vector3(.95, .191, .44), LAMP)
	box(p + Vector3.UP * 1.45, Vector3(5.15, .42, .48), SHELL, .123)
	box(p + Vector3.BACK * .719, Vector3(2.48, 1.01, .36), CHROME, .1)
	box(p + Vector3.BACK * .904, Vector3(2.32, .877, .132), NAVY, .055)
	for x: float in [-.53, 0., .53]:
		for s: float in [-1., 1.]:
			var arrow := Vector3(x, .13 * s, .991)
			box(p + arrow, Vector3(.13, .42, .09), MINT, .02, Basis(Vector3.BACK, s * .77))
