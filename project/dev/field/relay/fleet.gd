class_name RelayFleet02
extends RelayPaint02
## Interchangeable hard points for an intact flight and its torn-off parts.
## The pilot pod is built around the origin, the load hangs below it.


func head(kind: StringName, broken: bool = false) -> ArrayMesh:
	var band := YELLOW
	if kind == &"relay":
		band = BLUE
	elif kind == &"boost":
		band = TEAL
	elif kind == &"shield":
		band = ORANGE
	drum(Vector3(0, -.046, 0), .402, .292, RUBBER)
	drum(Vector3(0, .026, 0), .47, .24, band)
	drum(Vector3(0, .106, 0), .425, .103, YELLOW)
	drum(Vector3(0, .154, 0), .345, .068, SLATE)
	drum(Vector3(0, .178, 0), .298, .069, YELLOW)
	box(Vector3.BACK * .384, Vector3(.774, .342, .274), NAVY, .081)
	box(Vector3.BACK * .451, Vector3(.741, .301, .188), SLATE, .077)
	box(Vector3.BACK * .503, Vector3(.692, .259, .128), RUBBER, .052)
	for s: float in [-1., 1.]:
		var pin := Vector3(s * .327, -.121, .548)
		hex_head(pin, .026, FACE)
		var ear := Vector3(.435 * s, -.056, 0)
		drum(ear, .098, .144, SLATE, AXLE)
		drum(ear, .053, .155, YELLOW, AXLE)
		_eye(s, kind, broken)
	_detail(kind, broken)
	return finish()


func _eye(s: float, kind: StringName, dead: bool) -> void:
	var p := Vector3(.139 * s, .011, .578)
	if dead:
		for side: float in [-1., 1.]:
			box(p, Vector3(.061, .208, .022), LAMP, .007, Basis(Vector3.BACK, side * .714))
	elif kind == &"boost":
		for side: float in [-1., 1.]:
			box(
				p + Vector3.RIGHT * .04 * side,
				Vector3(.121, .062, .032),
				MINT,
				.009,
				Basis(Vector3.BACK, -.67 * side)
			)
	elif kind == &"shield" or kind == &"relay":
		box(p, Vector3(.208, .089, .033), LAMP, .016, Basis(Vector3.BACK, .36 * s))
	elif kind == &"blink":
		box(p, Vector3(.171, .025, .033), MINT, .009)
	else:
		box(p, Vector3(.164, .108, .031), MINT, .022)
		box(p + Vector3.UP * .039, Vector3(.12, .059, .036), LAMP, .012)


func _detail(kind: StringName, broken: bool) -> void:
	if broken:
		# Two clipped wire loops and a courier halo left on the wrong side of the impact.
		hoop(Vector3(0, .443, 0), .259, .029, LAMP)
		for s: float in [-1., 1.]:
			var a := Vector3(.113 * s, -.146, .092)
			var b := a + Vector3(.061 * s, -.22, .127)
			tube(a, b, .027, CRIMSON)
			tube(b, b + Vector3(.067 * s, .023, .047), .017, ORANGE)
	elif kind == &"shield":
		for s: float in [-1., 1.]:
			var b := Vector3(.214 * s, .14, .02)
			tube(b, b + Vector3(.158 * s, .207, 0), .049, CRIMSON)
	elif kind == &"relay":
		for i: int in 3:
			var p := Vector3((i - 1) * .201, .207, .0)
			box(p, Vector3(.066, .211, .218), YELLOW, .02)
	else:
		var b := Vector3(-.237, .154, 0)
		tube(b, b + Vector3(-.096, .196, .03), .023, NAVY)
		drum(b + Vector3(-.096, .212, .03), .052, .065, YELLOW)


func fan() -> ArrayMesh:
	hoop(Vector3.ZERO, .338, .073, YELLOW)
	hoop(Vector3.DOWN * .082, .338, .045, RUBBER)
	drum(Vector3.ZERO, .114, .187, NAVY)
	drum(Vector3.ZERO, .078, .203, MINT)
	for i: int in 3:
		var rot := Basis(Vector3.UP, i * TAU / 3.)
		box(rot.x * .193, Vector3(.209, .023, .064), SLATE, .018, rot)
	return finish()


func yoke() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.31, .389, .24), NAVY, .04)
	box(Vector3.ZERO, Vector3(.358, .133, .28), ALLOY, .026)
	for s: float in [-1., 1.]:
		var p := Vector3(.276 * s, .092, .0)
		tube(p, p + Vector3(.194 * s, .1, 0), .068, RUBBER)
		drum(p, .073, .223, YELLOW, AXLE)
	return finish()


func crank() -> ArrayMesh:
	tube(Vector3.ZERO, Vector3.DOWN * .294, .036, NAVY)
	drum(Vector3.DOWN * .217, .083, .15, SLATE)
	drum(Vector3.DOWN * .176, .087, .038, YELLOW)
	for s: float in [-1., 1.]:
		var p := Vector3(.116 * s, -.336, .0)
		tube(Vector3.DOWN * .257, p, .041, ALLOY)
		tube(p, p + Vector3(-.031 * s, -.072, .022), .032, NAVY)
	return finish()


func paper() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.362, .286, .018), SHELL, .006)
	for i: int in 3:
		box(Vector3(-.048, .066 - .048 * i, .01), Vector3(.154, .018, .012), SLATE, .002)
	drum(Vector3(.089, -.046, .009), .063, .017, CRIMSON, FACE)
	hex_head(Vector3(.089, -.046, .019), .027, FACE)
	return finish()


func rotor_nut() -> ArrayMesh:
	drum(Vector3.ZERO, .092, .059, SLATE)
	drum(Vector3.ZERO, .064, .071, YELLOW)
	drum(Vector3.ZERO, .036, .079, NAVY)
	return finish()


func panel_half() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.348, .522, .126), ORANGE, .031)
	box(Vector3.RIGHT * .117, Vector3(.09, .536, .138), YELLOW, .019)
	box(Vector3(-.085, .129, .072), Vector3(.144, .157, .021), SHELL, .012)
	return finish()


func battery() -> ArrayMesh:
	drum(Vector3.ZERO, .118, .332, NAVY)
	drum(Vector3.ZERO, .126, .159, TEAL)
	drum(Vector3.ZERO, .131, .091, MINT)
	for hand: float in [-1., 1.]:
		drum(Vector3.UP * .129 * hand, .123, .049, YELLOW)
	return finish()


func shield() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.544, .614, .123), CRIMSON, .052)
	box(Vector3.BACK * .052, Vector3(.417, .478, .094), RUBBER, .041)
	for s: float in [-1., 1.]:
		box(Vector3(s * .084, .0, .103), Vector3(.061, .26, .048), LAMP, .012)
	return finish()


func hull() -> ArrayMesh:
	# The parcel opens along two stamped seams, exposing the rib cage and
	# a torn braid through the battery port. Arm links stay on their pins.
	box(Vector3.FORWARD * .184, Vector3(.692, .481, .284), RUBBER, .051)
	box(Vector3.UP * .129, Vector3(1.014, .125, .202), SLATE, .043)
	for s: float in [-1., 1.]:
		var shoulder := Vector3(.427 * s, .135, .0)
		drum(shoulder, .136, .175, NAVY, AXLE)
		drum(shoulder, .111, .182, ORANGE, AXLE)
		drum(shoulder, .062, .192, RUBBER, AXLE)
		var rot := Basis(Vector3.BACK, s * .151)
		for j: int in 3:
			var p := Vector3(.291 * s, .026 - j * .146, .057)
			box(p, Vector3(.19, .112, .31), SLATE, .037, rot)
			box(p + Vector3.BACK * .142, Vector3(.179, .041, .059), ORANGE, .019, rot)
		var neck := Vector3(.316 * s, .189, .05)
		var plug := neck + Vector3(.06 * s, .281, .11)
		tube(neck, plug, .033, CRIMSON)
		tube(plug, plug + Vector3(s * .111, .036, -.042), .022, YELLOW)
	var port := Vector3(0, -.024, .142)
	drum(port, .194, .311, NAVY, FACE)
	drum(port + Vector3.BACK * .125, .183, .091, SLATE, FACE)
	drum(port + Vector3.BACK * .18, .138, .046, RUBBER, FACE)
	drum(port + Vector3.BACK * .204, .091, .043, ORANGE, FACE)
	drum(port + Vector3.BACK * .229, .073, .021, LAMP, FACE)
	tube(Vector3.UP * .188, Vector3.UP * .284, .108, ALLOY)
	hoop(Vector3.UP * .263, .119, .038, NAVY)
	return finish()
