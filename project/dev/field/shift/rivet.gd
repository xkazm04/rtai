extends ShiftKit01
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
