extends SumpKit01
## The field medic has a narrow ceramic frame and two braided service lines.


func head() -> Mesh:
	box(Vector3(0, 0, .066), Vector3(.456, .335, .436), PINE, .093)
	box(Vector3(0, -.021, .18), Vector3(.45, .269, .361), COAL, .079)
	box(Vector3(0, -.016, .356), Vector3(.383, .18, .079), SHADE, .04)
	box(Vector3(0, -.016, .393), Vector3(.318, .126, .041), COAL, .024)
	box(Vector3(0, -.016, .42), Vector3(.271, .102, .016), PINE, .008)
	for x: int in [-1, 1]:
		drum(Vector3(.224 * x, 0., 0.), .13, .072, NAVY, AXLE)
		drum(Vector3(.264 * x, 0., 0.), .096, .036, BRASS, AXLE)
		drum(Vector3(.288 * x, 0., 0.), .061, .029, PINE, AXLE)
		drum(Vector3(.303 * x, 0., 0.), .036, .01, INLAY, AXLE)
		drum(Vector3(.314 * x, 0., 0.), .017, .016, NAVY, AXLE)
	_cap()
	drum(Vector3(0, .154, -.03), .293, .085, JADE)
	drum(Vector3(0, .273, -.039), .32, .19, WHITE)
	_facings()
	drum(Vector3(0, .371, -.04), .334, .035, PINE)
	drum(Vector3(0, .397, -.04), .31, .02, FROST)
	box(Vector3(0, .272, .285), Vector3(.175, .057, .024), PINE, .007)
	box(Vector3(0, .272, .285), Vector3(.056, .178, .026), PINE, .007)
	return finish()


func _facings() -> void:
	var brow := Vector3(0, -.015, .425)
	box(brow, Vector3(.323, .14, .02), COAL, .019)
	studs(brow - Vector3.BACK * .015, .169, .071, BOLT, .008)
	for s: float in [-1., 1.]:
		var z := Vector3(.267 * s, .0, .0)
		hoop(z, .106, .012, INLAY, AXLE)
		hoop(z + Vector3(.027 * s, .0, .0), .068, .009, BOLT, AXLE)
		var p := Vector3(.199 * s, -.017, .178)
		box(p, Vector3(.062, .206, .238), FROST, .027)
		for j: int in 3:
			var bar_pos := p + Vector3(.028 * s, -.051 + j * .041, 0.)
			box(bar_pos, Vector3(.018, .017, .123), PINE, .007)
		var mark := Vector3(.14 * s, .272, .253)
		drum(mark, .014, .028, PLATE, FACE)
		drum(mark + Vector3.BACK * .013, .007, .01, INLAY, FACE)
		var lip := Vector3(.137 * s, -.087, .309)
		tube(lip, lip + Vector3(0, -.071, .0), .014, PLATE)


func pulse() -> Mesh:
	var trace: Array[Vector2] = [
		Vector2(-.127, 0.),
		Vector2(-.063, 0.),
		Vector2(-.041, -.019),
		Vector2(-.013, .044),
		Vector2(.016, -.038),
		Vector2(.041, .011),
		Vector2(.065, 0.),
		Vector2(.127, 0.)
	]
	for k: int in range(1, trace.size()):
		var low := trace[k - 1]
		var high := trace[k]
		tube(Vector3(low.x, low.y, 0), Vector3(high.x, high.y, 0), .011, MINT)
	return finish()


func torso() -> Mesh:
	drum(Vector3(0, 2.035, 0), .089, .482, NAVY)
	drum(Vector3(0, 2.013, 0), .095, .079, BOLT)
	drum(Vector3(0, 1.825, 0), .184, .175, FROST)
	for i: int in 6:
		drum(Vector3(0, 1.93 + i * .041, 0), .104, .019, BOLT if i % 3 == 0 else ASH)
	box(Vector3(0, 1.654, 0), Vector3(.475, .416, .366), JADE, .098)
	box(Vector3(0, 1.682, .085), Vector3(.47, .27, .325), WHITE, .066)
	box(Vector3(0, 1.37, 0), Vector3(.37, .21, .301), PINE, .058)
	box(Vector3(0, 1.164, 0), Vector3(.495, .314, .423), FROST, .054)
	box(Vector3(0, 1.082, .159), Vector3(.394, .346, .155), IVORY, .043)
	box(Vector3(0, 1.318, 0), Vector3(.48, .098, .389), NAVY, .04)
	box(Vector3(0, 1.318, .219), Vector3(.155, .111, .038), BRASS, .018)
	box(Vector3(0, 1.111, .232), Vector3(.206, .129, .03), WHITE, .008)
	for x: int in [-1, 1]:
		var a := Vector3(.195 * x, 1.87, -.264)
		var b := Vector3(.192 * x, 2.21, -.076)
		var m := Vector3(.495 * x, .405, -.878)
		box(Vector3(.245 * x, 1.171, 0), Vector3(.11, .256, .238), IVORY, .022)
		drum(Vector3(.144 * x, 1.619, -.253), .134, .602, JADE)
		drum(a, .138, .145, BRASS)
		arc(a, m, b, .047, PINE)
		arc(a + Vector3.BACK * .041, m + Vector3.BACK * .04, b, .026, JADE)
		_couplings(a, m, b)
		_tank(x)
	return finish()


func arm() -> Mesh:
	drum(Vector3.ZERO, .129, .168, PINE, AXLE)
	oval(Vector3(0, -.048, 0), Vector3(.105, .144, .116), IVORY)
	for side: float in [-1., 1.]:
		var bolt := Vector3(.086 * side, 0, 0)
		drum(bolt, .103, .023, WHITE, AXLE)
		drum(bolt + Vector3.RIGHT * .017 * side, .043, .031, PLATE, AXLE)
		drum(bolt + Vector3.RIGHT * .032 * side, .026, .016, BOLT, AXLE)
		drum(Vector3(.073 * side, -.317, 0), .056, .031, ASH, AXLE)
		drum(Vector3(.092 * side, -.317, 0), .026, .011, INLAY, AXLE)
	drum(Vector3(0, -.204, 0), .088, .035, JADE)
	drum(Vector3(0, -.149, 0), .084, .294, WHITE)
	drum(Vector3(0, -.322, 0), .082, .144, COAL, AXLE)
	return finish()


func fist() -> Mesh:
	drum(Vector3(0, -.166, 0), .086, .278, WHITE)
	drum(Vector3(0, -.29, 0), .082, .05, PINE)
	drum(Vector3(0, -.248, 0), .089, .023, BOLT)
	box(Vector3(0, -.367, 0), Vector3(.149, .154, .121), ASH, .03)
	for z: int in 3:
		box(Vector3(0, -.402, .056 * (z - 1)), Vector3(.156, .081, .047), COAL, .009)
	return finish()


func board() -> Mesh:
	box(Vector3.ZERO, Vector3(.432, .537, .049), COAL, .019)
	box(Vector3(0, 0, -.026), Vector3(.386, .469, .015), FROST, .006)
	box(Vector3(0, .241, .001), Vector3(.147, .066, .07), BOLT, .02)
	box(Vector3(0, 0, .027), Vector3(.18, .055, .012), JADE, .006)
	for s: int in [-1, 1]:
		box(Vector3(.202 * s, 0., .023), Vector3(.018, .391, .016), INLAY, .006)
	for k: int in 6:
		box(
			Vector3(.022 * k - .054, -.169, .027),
			Vector3(.012, .023, .008),
			MINT if k < 2 else PINE
		)
	box(Vector3(0, 0, .027), Vector3(.056, .18, .012), JADE, .006)
	studs(Vector3(0, 0, .029), .182, .226, INLAY, .009)
	for i: int in 5:
		box(Vector3(.012, .126 - i * .061, -.036), Vector3(.264, .011, .008), JADE)
	for s: float in [-1., 1.]:
		drum(Vector3(.054 * s, .241, .041), .011, .017, ASH, FACE)
	return finish()


func thigh() -> Mesh:
	drum(Vector3(0, -.23, 0), .064, .47, ASH)
	drum(Vector3(0, -.216, 0), .073, .143, PINE)
	drum(Vector3(0, -.433, 0), .098, .131, COAL, AXLE)
	return finish()


func boot() -> Mesh:
	drum(Vector3(0, -.27, 0), .058, .469, NAVY)
	drum(Vector3(0, -.362, 0), .08, .208, JADE)
	box(Vector3(0, -.518, .045), Vector3(.186, .129, .321), FROST, .039)
	box(Vector3(0, -.587, .045), Vector3(.191, .054, .352), PINE, .022)
	return finish()


func _cap() -> void:
	var center := Vector3(0, .273, -.039)
	for t: float in [-.082, .079]:
		hoop(center + Vector3.UP * t, .319, .007, INLAY, Basis.IDENTITY)
	for s: float in [-1., 1.]:
		var p := center + Vector3(.32 * s, 0., 0.)
		tube(p + Vector3.UP * .081, p - Vector3.UP * .082, .006, JADE)
		drum(p, .018, .013, INLAY, AXLE)
	var cap := center + Vector3.UP * .135
	hoop(cap, .261, .006, JADE, Basis.IDENTITY)
	box(cap, Vector3(.238, .003, .079), JADE)
	box(cap, Vector3(.079, .005, .238), JADE)


func _couplings(a: Vector3, m: Vector3, b: Vector3) -> void:
	for i: int in range(1, 21):
		var t := i / 21.
		var edge := a.lerp(m, t)
		var far := m.lerp(b, t)
		var p := edge.lerp(far, t)
		var axis := Basis(Quaternion(Vector3.UP, edge.direction_to(far)))
		drum(p, .054, .019, INLAY if i % 5 == 0 else NAVY, axis)


func _tank(s: float) -> void:
	var p := Vector3(.144 * s, 1.619, -.253)
	for t: float in [-.227, .18]:
		drum(p + Vector3.UP * t, .142, .037, PINE)
	box(p - Vector3.BACK * .125, Vector3(.129, .314, .022), NAVY, .01)
	box(p + Vector3(0, -.034, -.141), Vector3(.069, .208, .012), MINT, .006)
	for k: int in 5:
		box(p + Vector3(0, .088 - k * .041, -.149), Vector3(.086, .012, .008), JADE)
