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
	for i: int in 9:
		var b := Basis(Vector3.UP, i * TAU / 9.)
		box(b * Vector3(0, .778, .263), Vector3(.147, .153, .107), ASH, .02, b)
		box(b * Vector3(0, .792, .319), Vector3(.061, .049, .026), SHADE, .013, b)
	return finish()


func arm() -> Mesh:
	drum(Vector3.ZERO, .121, .177, COAL, AXLE)
	drum(Vector3(0, -.103, 0), .129, .187, IVORY)
	drum(Vector3(0, -.221, 0), .091, .12, ASH)
	drum(Vector3(0, -.273, 0), .116, .172, NAVY, AXLE)
	return finish()


func fist() -> Mesh:
	drum(Vector3(0, -.122, 0), .141, .163, IVORY)
	drum(Vector3(0, -.231, 0), .168, .147, NAVY)
	drum(Vector3(0, -.272, 0), .175, .055, MINT)
	drum(Vector3(0, -.321, 0), .151, .06, COAL)
	box(Vector3(0, -.443, 0), Vector3(.23, .193, .223), ASH, .045)
	for i: int in 3:
		box(Vector3(0, -.47, (i - 1) * .086), Vector3(.252, .166, .074), NAVY, .02)
	box(Vector3(-.105, -.393, .116), Vector3(.118, .15, .092), COAL, .017)
	return finish()


func thigh() -> Mesh:
	drum(Vector3(0, -.14, 0), .088, .276, COAL)
	drum(Vector3(0, -.097, 0), .146, .171, IVORY)
	drum(Vector3(0, -.238, 0), .123, .192, ASH, AXLE)
	return finish()


func boot() -> Mesh:
	box(Vector3(0, -.13, 0), Vector3(.248, .183, .246), IVORY, .053)
	box(Vector3(0, -.289, .025), Vector3(.289, .169, .407), NAVY, .053)
	box(Vector3(0, -.38, .023), Vector3(.31, .059, .438), COAL, .043)
	for d: int in [-1, 1]:
		box(Vector3(0, -.301, .03 + d * .202), Vector3(.066, .082, .021), BRASS, .008)
		drum(Vector3(.123 * d, -.139, 0), .033, .02, NAVY, AXLE)
	return finish()


# Overlays sit on the shared RivetShell3D crown. The folded seams and paint
# chips follow the press's profile so they survive a turn in dialogue.
func hardware() -> Mesh:
	for s: float in [-1., 1.]:
		_ear(s)
		_hose(s)
		_crimp(s)
		_visor(s)
	_ridge(Vector3(.233, .192, .202), .004, PLATE)
	_ridge(Vector3(.151, .283, .139), .006, JET)
	_ridge(Vector3(.151, .287, .14), .0025, SHADE)
	_ridge(Vector3(.188, -.184, .185), .004, PLATE)
	return finish()


func _ridge(shape: Vector3, r: float, tone: Color) -> void:
	var a := Vector3(0, shape.y, shape.z)
	for i: int in range(1, 25):
		var angle := TAU * i / 24.
		var b := Vector3(sin(angle) * shape.x, shape.y, cos(angle) * shape.z)
		tube(a, b, r, tone)
		a = b


func _crimp(s: float) -> void:
	var rim: Array[Vector3] = [
		Vector3(s * .154, -.182, .103),
		Vector3(s * .189, -.042, .122),
		Vector3(s * .198, .135, .121),
		Vector3(s * .191, .192, .114),
		Vector3(s * .172, .241, .103),
		Vector3(s * .124, .283, .078)
	]
	var a := rim[0]
	for b: Vector3 in rim.slice(1):
		tube(a, b, .005, PLATE)
		tube(a + Vector3.BACK * .004, b + Vector3.BACK * .004, .002, OXBLOOD)
		oval(b, Vector3(.009, .008, .009), INLAY, Basis.IDENTITY, 6)
		a = b
	for i: int in 6:
		var t := .13 + .093 * i
		var p := rim[0].lerp(rim[1], t)
		var d := Vector3(-s * .012, .012 * sin(i * s), .011)
		tube(p, p + d * (1. + sin(i * 5.981)), .003, PLATE if i % 2 else BRASS)


func _ear(s: float) -> void:
	var p := Vector3(.299 * s, .038, -.027)
	var out := Vector3.RIGHT * s
	drum(p, .089, .008, ASH, AXLE)
	hoop(p + out * .004, .091, .009, COAL, AXLE)
	hoop(p + out * .012, .078, .005, INLAY, AXLE)
	drum(p + out * .013, .063, .019, NAVY, AXLE)
	drum(p + out * .027, .046, .015, BOLT, AXLE)
	for i: int in 9:
		var rot := Basis(Vector3.RIGHT, i * TAU / 9.)
		var b := p + out * .019 + rot.y * .056
		drum(b, .008, .014, JET, AXLE)
	for i: int in 3:
		var at := p + out * .036 + Vector3.UP * ((i - 1.) * .017)
		box(at, Vector3(.008, .009, .061 if i == 1 else .043), JET, .002)


func _hose(s: float) -> void:
	var a := Vector3(.259 * s, .043, -.121)
	var b := Vector3(.329 * s, .316, -.316)
	var c := Vector3(.074 * s, .414, -.22)
	var d := Vector3(.065 * s, .316, -.039)
	var p := a
	for i: int in 18:
		var q := a.bezier_interpolate(b, c, d, (i + 1.) / 18.)
		var v := p.direction_to(q)
		tube(q - v * .013, q, .021, INLAY if i in [3, 14] else ASH)
		p = q


func _visor(s: float) -> void:
	var p := Vector3(s * .143, .143, .237)
	box(p + Vector3(-s * .032, .002, -.012), Vector3(.193, .013, .033), JET, .003)
	box(p + Vector3(-s * .025, .009, .0), Vector3(.162, .007, .019), SHADE, .002)
	oval(Vector3(.188 * s, .111, .273), Vector3(.011, .012, .007), BOLT, Basis.IDENTITY, 7)
	var b := Vector3(.169 * s, -.128, .113)
	oval(b, Vector3(.017, .014, .012), ASH, Basis.IDENTITY, 8)
	drum(b + Vector3.BACK * .011, .008, .014, SHADE, FACE)
	for i: int in 4:
		var t := i * .013
		var u := Vector3(s * (.134 + t), .163, .166 - t * .6)
		tube(u, u + Vector3(.01, .02 * sin(s * i), .012), .004, PLATE)
