extends SumpKit01
## The actor shares Rivet's welding mask with the duel. All dimensions below
## are in quay units, including the woven stripe around his neck.


func torso() -> Mesh:
	drum(Vector3(0, 1.406, 0), .145, .27, COAL)
	box(Vector3(0, .735, 0), Vector3(.553, .205, .415), COAL, .075)
	box(Vector3(0, .9, 0), Vector3(.49, .225, .3), ASH, .075)
	box(Vector3(0, 1.111, 0), Vector3(.648, .4, .527), IVORY, .073)
	RivetShell3D.badge(self, Vector3(0, 1.131, .286), 1.25)
	box(Vector3(0, 1.109, -.256), Vector3(.45, .32, .073), ASH, .034)
	for i: int in 3:
		box(Vector3(0, 1.216 - i * .063, -.301), Vector3(.30, .031, .023), COAL, .011)
	box(Vector3(0, .969, -.306), Vector3(.19, .035, .038), MINT, .007)
	RivetShell3D.collar(self, Vector3(0, 1.34, 0), .401)
	for s: float in [-1., 1.]:
		var p := Vector3(0, 1.34 + s * .083, 0)
		hoop(p, .409, .018, NAVY, Basis.IDENTITY)
		hoop(p + Vector3.UP * .009, .414, .005, PLATE, Basis.IDENTITY)
	for i: int in 12:
		var b := Basis(Vector3.UP, (i + .5) * TAU / 12.)
		var p := b.z * .419 + Vector3.UP * 1.391
		drum(p, .009, .013, BOLT, b * FACE)
	drum(Vector3(0, 1.261, 0), .449, .044, COAL)
	_harness()
	for i: int in 9:
		var b := Basis(Vector3.UP, i * TAU / 9.)
		box(b * Vector3(0, .778, .263), Vector3(.147, .153, .107), ASH, .02, b)
		box(b * Vector3(0, .792, .319), Vector3(.061, .049, .026), SHADE, .013, b)
	return finish()


func _harness() -> void:
	studs(Vector3(0, 1.109, -.29), .193, .127, BOLT, .012)
	for side: int in [-1, 1]:
		var start := Vector3(side * .18, 1.237, .274)
		var lower := Vector3(side * .066, 1.158, .3)
		tube(start, lower, .011, NAVY)
		drum(start + Vector3.BACK * .009, .019, .011, BOLT, FACE)
		box(Vector3(side * .236, 1.106, .264), Vector3(.016, .194, .019), SHADE, .006)
		drum(Vector3(side * .236, 1.016, .27), .019, .017, ASH, FACE)
		var coupler := Vector3(.29 * side, 1.074, -.193)
		bar(coupler, coupler - Vector3.UP * .09, Vector2(.022, .035), ASH)
		arc(
			coupler,
			coupler + Vector3(.196 * side, -.055, -.091),
			Vector3(.254 * side, .862, -.172),
			.018,
			PLATE
		)
		arc(
			coupler,
			coupler + Vector3(.167 * side, -.055, -.121),
			Vector3(.249 * side, .862, -.181),
			.013,
			COAL
		)


func arm() -> Mesh:
	drum(Vector3.ZERO, .126, .209, COAL, AXLE)
	drum(Vector3(0, -.103, 0), .136, .187, IVORY)
	drum(Vector3(0, -.221, 0), .091, .12, ASH)
	drum(Vector3(0, -.273, 0), .116, .213, NAVY, AXLE)
	for s: float in [-1., 1.]:
		var dome := Vector3(.069 * s, -.043, 0)
		oval(dome, Vector3(.085, .141, .135), IVORY, Basis.IDENTITY, 14)
		var pin := Vector3(.159 * s, -.034, .012)
		drum(pin, .042, .021, ASH, AXLE)
		drum(pin + Vector3.RIGHT * s * .013, .023, .013, BOLT, AXLE)
		for dz: float in [-.081, .081]:
			drum(Vector3(s * .131, -.073, dz), .014, .012, COAL, AXLE)
		drum(Vector3(.11 * s, -.273, .0), .076, .023, ASH, AXLE)
		drum(Vector3(.13 * s, -.273, .0), .052, .017, COAL, AXLE)
		drum(Vector3(.143 * s, -.273, .0), .026, .016, PLATE, AXLE)
	hoop(Vector3(0, -.169, 0), .136, .008, SHADE, Basis.IDENTITY)
	drum(Vector3(0, -.195, 0), .126, .018, ASH)
	return finish()


func fist() -> Mesh:
	drum(Vector3(0, -.122, 0), .146, .163, IVORY)
	drum(Vector3(0, -.231, 0), .161, .132, NAVY)
	drum(Vector3(0, -.272, 0), .167, .036, MINT)
	drum(Vector3(0, -.321, 0), .146, .06, COAL)
	for band: float in [-.191, -.242, -.304]:
		hoop(Vector3.UP * band, .154, .009, BOLT, Basis.IDENTITY)
	var panel := Vector3(.133, -.125, 0)
	box(panel, Vector3(.054, .115, .169), SHADE, .018)
	box(panel + Vector3.RIGHT * .011, Vector3(.067, .099, .141), IVORY, .019)
	for d: float in [-1., 1.]:
		drum(panel + Vector3(.046, .016, d * .051), .012, .009, NAVY, AXLE)
		box(Vector3(.142, -.251, d * .081), Vector3(.041, .082, .024), ASH, .007)
	drum(Vector3(0, -.354, 0), .092, .127, BOLT)
	box(Vector3(0, -.429, 0), Vector3(.206, .196, .216), COAL, .039)
	for i: int in 3:
		_knuckle((i - 1.) * .082, .011 * absf(i - 1.))
	var thumb := Vector3(-.111, -.422, .113)
	oval(thumb, Vector3(.059, .082, .061), ASH)
	oval(thumb + Vector3(.012, -.064, -.021), Vector3(.049, .064, .052), COAL)
	return finish()


func _knuckle(z: float, lift: float) -> void:
	var p := Vector3(.079, -.451 + lift, z)
	var roll := Basis(Vector3.BACK, -.17)
	box(p, Vector3(.086, .161, .076), ASH, .024, roll)
	box(p + Vector3(.044, .017, 0), Vector3(.029, .079, .062), BOLT, .012, roll)
	drum(p + Vector3(.068, .024, 0), .012, .011, NAVY, AXLE)
	var fold := p + Vector3(-.017, -.058, 0)
	drum(fold, .038, .081, NAVY, FACE)
	box(fold + Vector3(-.039, -.031, 0), Vector3(.115, .067, .072), ASH, .018)
	box(fold + Vector3(-.112, -.021, 0), Vector3(.074, .059, .069), NAVY, .016)


func thigh() -> Mesh:
	drum(Vector3(0, -.14, 0), .088, .276, COAL)
	drum(Vector3(0, -.097, 0), .146, .171, IVORY)
	drum(Vector3(0, -.238, 0), .123, .192, ASH, AXLE)
	for d: int in [-1, 1]:
		var pin := Vector3(.136 * d, -.238, 0)
		drum(pin, .069, .092, COAL, AXLE)
		drum(pin + Vector3.RIGHT * .044 * d, .044, .041, BOLT, AXLE)
		drum(pin + Vector3.RIGHT * .061 * d, .022, .016, PLATE, AXLE)
	box(Vector3(0, -.232, .102), Vector3(.195, .137, .085), IVORY, .024)
	return finish()


func boot() -> Mesh:
	box(Vector3(0, -.13, 0), Vector3(.248, .183, .246), IVORY, .053)
	box(Vector3(0, -.289, .025), Vector3(.289, .169, .407), NAVY, .053)
	box(Vector3(0, -.38, .023), Vector3(.31, .059, .438), COAL, .043)
	box(Vector3(0, -.291, .137), Vector3(.294, .157, .206), ASH, .047)
	box(Vector3(0, -.21, .033), Vector3(.229, .04, .253), SHADE, .013)
	for d: int in [-1, 1]:
		box(Vector3(0, -.301, .03 + d * .211), Vector3(.066, .082, .021), BRASS, .008)
		drum(Vector3(.123 * d, -.139, 0), .033, .02, NAVY, AXLE)
		drum(Vector3(.14 * d, -.139, 0), .016, .017, BOLT, AXLE)
		for j: int in 4:
			box(Vector3(.148 * d, -.379, j * .097 - .113), Vector3(.03, .057, .065), ASH, .007)
		box(Vector3(.086 * d, -.299, .24), Vector3(.029, .068, .019), NAVY, .004)
	return finish()
