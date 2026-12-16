extends "res://dev/field/exit/cast.gd"


## Rivet's bolted porcelain shell, two warm eyes, crown block and striped union collar.
func driver() -> ArrayMesh:
	box(Vector3(0, 1.38, .096), Vector3(.676, .448, .54), SLATE, .104)
	drum(Vector3(0, 1.58, .06), .358, .204, DARK)
	drum(Vector3(0, 1.61, .06), .354, .178, RED)
	for i: int in 10:
		var ring := Basis(Vector3.UP, i * TAU / 10.)
		box(
			Vector3(0, 1.61, .06) + ring * Vector3(0, 0, .353),
			Vector3(.113, .192, .035),
			INK,
			.01,
			ring * Basis(Vector3.BACK, -.54)
		)
	for sign_x: float in [-1., 1.]:
		var shoulder := Vector3(sign_x * .346, 1.481, .07)
		var elbow := Vector3(sign_x * .583, 1.33, -.243)
		var hand := Vector3(sign_x * .44, 1.45, -.58)
		tube(shoulder, elbow, .139, SHELL)
		tube(elbow, hand, .118, SLATE)
		tube(elbow.lerp(hand, .08), elbow.lerp(hand, .29), .157, SHELL)
		tube(elbow.lerp(hand, .305), elbow.lerp(hand, .417), .143, MINT)
		tube(elbow.lerp(hand, .44), elbow.lerp(hand, .89), .132, ENAMEL)
		drum(hand, .118, .181, INK, AXLE)
		tube(hand, hand + Vector3(0, -.196, 0), .045, GOLD)
	return finish()


func helmet() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.544, .397, .464), SHELL, .087)
	box(Vector3(0, .035, -.106), Vector3(.551, .236, .368), ENAMEL, .092)
	box(Vector3(0, .032, -.286), Vector3(.535, .154, .064), INK, .023)
	box(Vector3(0, .177, 0), Vector3(.018, .051, .33), DARK, .008)
	box(Vector3(0, .228, -.054), Vector3(.173, .095, .181), ENAMEL, .018)
	box(Vector3(0, .261, -.054), Vector3(.125, .038, .129), GOLD, .011)
	box(Vector3(0, .014, .235), Vector3(.369, .159, .036), SHELL, .032)
	box(Vector3(0, .026, .26), Vector3(.24, .065, .028), DARK, .012)
	box(Vector3(0, .031, .276), Vector3(.193, .03, .021), MINT, .008)
	for sign_x: float in [-1., 1.]:
		var a: float = sign_x
		box(
			Vector3(.121 * a, .033, -.321),
			Vector3(.165, .042, .016),
			Color("fff1bb"),
			.009,
			Basis(Vector3.BACK, .096 * a)
		)
		for y: float in [-.071, .106]:
			drum(Vector3(.171 * a, y, .257), .011, .013, INK, FACE)
		for z: float in [-.102, .015, .118]:
			drum(Vector3(.04 * a, .196, z), .012, .013, SLATE)
		drum(Vector3(.282 * a, 0., 0.), .171, .087, DARK, AXLE)
		drum(Vector3(.325 * a, 0., 0.), .141, .053, SLATE, AXLE)
		drum(Vector3(.354 * a, 0., 0.), .098, .023, INK, AXLE)
		drum(Vector3(.368 * a, 0., 0.), .051, .023, GOLD, AXLE)
		drum(Vector3(.146 * a, .014, .26), .014, .02, INK, FACE)
		box(Vector3(.17 * a, .182, -.034), Vector3(.11, .086, .14), INK, .026)
		tube(Vector3(.18 * a, .168, -.03), Vector3(.168 * a, .408, -.056), .035, INK)
		drum(Vector3(.168 * a, .417, -.056), .057, .091, INK, FACE)
		drum(Vector3(.168 * a, .417, -.012), .029, .025, STEEL, FACE)
	tube(Vector3(-.158, .417, -.056), Vector3(.158, .417, -.056), .042, GOLD)
	for y: float in [-.103, .116]:
		box(Vector3(0, y, .225), Vector3(.014, .141, .02), SLATE, .004)
	return finish()
