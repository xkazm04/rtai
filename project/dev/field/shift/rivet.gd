extends ShiftKit01
## Rivet has the same two uprights on the carry handle as the portrait. The vent,
## service plugs and tool belt stay visible in the conversation camera.


func head() -> Mesh:
	box(Vector3.ZERO, Vector3(.548, .438, .453), IVORY, .106)
	box(Vector3(0, -.045, .211), Vector3(.41, .211, .079), SHADE, .035)
	box(Vector3(0, -.044, .249), Vector3(.311, .136, .049), COAL, .023)
	box(Vector3(0, -.044, .277), Vector3(.255, .055, .025), MINT, .012)
	studs(Vector3(0, -.04, .255), .171, .07, NAVY, .013)
	box(Vector3(0, .325, -.027), Vector3(.294, .069, .083), HONEY, .027)
	tube(Vector3(-.15, .347, -.024), Vector3(.15, .347, -.024), .042, BRASS)
	for d: int in [-1, 1]:
		drum(Vector3(.271 * d, -.04, 0), .17, .096, COAL, AXLE)
		drum(Vector3(.33 * d, -.04, 0), .135, .038, ASH, AXLE)
		drum(Vector3(.357 * d, -.04, 0), .091, .033, COAL, AXLE)
		drum(Vector3(.379 * d, -.04, 0), .059, .024, BRASS, AXLE)
		tube(Vector3(.15 * d, .2, -.067), Vector3(.125 * d, .35, -.026), .031, NAVY)
		drum(Vector3(.145 * d, .35, -.027), .056, .088, NAVY, AXLE)
		drum(Vector3(.195 * d, .35, -.027), .025, .018, SHADE, AXLE)
		box(Vector3(.158 * d, .185, -.068), Vector3(.099, .094, .1), ASH, .021)
		drum(Vector3(.168 * d, -.095, -.221), .025, .021, COAL, FACE)
	return finish()


func torso() -> Mesh:
	drum(Vector3(0, 1.406, 0), .145, .27, COAL)
	box(Vector3(0, .735, 0), Vector3(.553, .205, .415), COAL, .075)
	box(Vector3(0, .9, 0), Vector3(.49, .225, .3), ASH, .075)
	box(Vector3(0, 1.111, 0), Vector3(.648, .4, .527), IVORY, .073)
	box(Vector3(0, 1.117, .261), Vector3(.43, .279, .067), COAL, .021)
	box(Vector3(0, 1.127, .299), Vector3(.321, .175, .038), CITRUS, .019)
	box(Vector3(0, 1.13, .321), Vector3(.205, .042, .016), GLINT, .007)
	box(Vector3(0, 1.109, -.256), Vector3(.45, .32, .073), ASH, .034)
	for i: int in 3:
		box(Vector3(0, 1.216 - i * .063, -.301), Vector3(.30, .031, .023), COAL, .011)
	box(Vector3(0, .969, -.306), Vector3(.19, .035, .038), MINT, .007)
	drum(Vector3(0, 1.339, 0), .396, .146, NAVY)
	for i: int in 16:
		var y := Basis(Vector3.UP, i * TAU / 16.)
		var b: Basis = y * Basis(Vector3.RIGHT, -.386)
		var color: Color = CITRUS if i % 2 else COAL
		box(y * Vector3(0, 1.337, .383), Vector3(.154, .173, .086), color, .012, b)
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
