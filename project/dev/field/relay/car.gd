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
		_locker(p)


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
		_clamp(arm, s)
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


## The mail chute always faces inward from the port rail.
func _locker(p: Vector3) -> void:
	var hatch := p + Vector3(.082, .086, -1.1)
	for i: int in 5:
		var vent := hatch + Vector3(.004, .098, .197 - i * .094)
		panel(vent, Vector3.FORWARD * .053, Vector3.UP * .091, SLATE)
	box(hatch + Vector3(.006, -.078, .04), Vector3(.017, .118, .472), RUBBER, .004)
	box(hatch + Vector3(.018, -.049, .04), Vector3(.027, .043, .423), ALLOY, .004)
	var stripe := p + Vector3(.091, .304, -.913)
	for i: int in 4:
		panel(stripe + Vector3.BACK * i * .193, Vector3.FORWARD * .098, Vector3(0, .162, .09), NAVY)
	box(p + Vector3(.138, .095, 0), Vector3(.023, .037, .946), ALLOY, .008)
	for sign_x: float in [-1., 1.]:
		var edge := p + Vector3(.135, .011, .429 * sign_x)
		box(edge, Vector3(.033, .186, .061), CHROME, .011)
		box(p + Vector3(.087, .156, 1.15 + .28 * sign_x), Vector3(.034, .256, .058), RUBBER, .009)
	box(p + Vector3(.091, .094, 1.15), Vector3(.074, .05, .599), ORANGE, .017)


func _clamp(p: Vector3, side: float) -> void:
	# Two actuator pistons and a replaceable rubber shoe.
	var sole := p + Vector3(0, -1.82, .474)
	box(sole, Vector3(.706, .476, .08), RUBBER, .037)
	box(sole + Vector3.BACK * .041, Vector3(.623, .376, .076), CHROME, .033)
	box(sole + Vector3.BACK * .086, Vector3(.539, .261, .046), SLATE, .014)
	for i: int in 3:
		var face := sole + Vector3(.165 - i * .165, .012, .112)
		panel(face, Vector3.RIGHT * .088, Vector3(.078, .209, 0), YELLOW)
	for k: float in [-1., 1.]:
		var piston := p + Vector3(k * .136, -.944, .409)
		drum(piston, .056, 1.19, RUBBER)
		drum(piston, .058, .673, CHROME)
		drum(piston + Vector3.DOWN * .341, .069, .154, ORANGE)
	box(sole + Vector3.UP * .302, Vector3(.752, .077, .19), YELLOW, .023)
	var plate := p + Vector3(-.824 * side, .019, .704)
	box(plate, Vector3(.709, .369, .052), ORANGE, .016)
	for i: int in 3:
		panel(
			plate + Vector3(.209 - i * .209, 0, .029),
			Vector3.RIGHT * .102,
			Vector3(side * .1, .316, 0),
			NAVY
		)
	var cap := p + Vector3(.461 * side, .34, .482)
	box(cap, Vector3(.484, .153, .351), CHROME, .044)
	box(cap + Vector3.UP * .102, Vector3(.349, .106, .223), LAMP, .039)
