extends "paint.gd"
## Corrugated parcels, reusable orange flight cases and a two-fan mail carrier.


func cart() -> ArrayMesh:
	var p := Vector3(0, -.496, 0)
	box(p, Vector3(1.414, .284, 1.177), RUBBER, .107)
	box(p + Vector3.UP * .056, Vector3(1.442, .159, 1.207), YELLOW, .083)
	box(p + Vector3.BACK * .596, Vector3(.802, .177, .081), NAVY, .059)
	box(p + Vector3.BACK * .631, Vector3(.626, .064, .043), MINT, .021)
	for s: float in [-1., 1.]:
		for t: float in [-1., 1.]:
			var axle := p + Vector3(.62 * s, -.144, .384 * t)
			drum(axle, .158, .268, RUBBER, AXLE)
			drum(axle, .082, .296, SLATE, AXLE)
	return carton(SHELL)


func carton(accent: Color) -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.96, .72, .87), accent, .049)
	box(Vector3.ZERO, Vector3(.165, .739, .882), Color("dcac74"), .011)
	box(Vector3(0, .366, 0), Vector3(.44, .008, .38), SHELL, .012)
	label(Vector3(.274, .093, .438))
	for s: float in [-1., 1.]:
		var tape := Vector3(-.25 + s * .13, -.227, .438)
		panel(tape, Vector3.RIGHT * .11, Vector3(.223, .263, 0), ORANGE)
	return finish()


func label(p: Vector3) -> void:
	box(p, Vector3(.319, .197, .014), SHELL, .011)
	for i: int in 14:
		var mark := p + Vector3(-.135 + i * .02, .008, .01)
		panel(mark, Vector3.RIGHT * (.006 if i % 3 else .018), Vector3.UP * .13, NAVY)


func carrier(accent: Color, relay: bool) -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.924, .79, .78), accent, .086)
	for s: float in [-1., 1.]:
		for k: float in [-1., 1.]:
			var p := Vector3(.43 * s, 0, .356 * k)
			box(p, Vector3(.104, .787, .124), RUBBER, .018)
			for y: float in [-.319, .319]:
				box(p + Vector3.UP * y, Vector3(.138, .151, .147), SLATE, .022)
		box(Vector3(.217 * s, 0, -.007), Vector3(.049, .804, .79), YELLOW, .017)
		var rotor := Vector3(.787 * s, .71, 0)
		tube(rotor, rotor - Vector3.RIGHT * .48 * s, .078, RUBBER)
		hoop(rotor, .341, .07, YELLOW)
		hoop(rotor - Vector3.UP * .083, .341, .044, RUBBER)
		drum(rotor, .12, .19, NAVY)
		drum(rotor, .083, .22, MINT)

	var hub := Vector3(0, .69, 0)
	drum(hub, .47, .29, YELLOW)
	drum(hub, .35, .404, RUBBER)
	drum(hub, .285, .586, YELLOW)
	box(hub + Vector3.BACK * .364, Vector3(.72, .286, .274), NAVY, .07)
	box(hub + Vector3.BACK * .503, Vector3(.552, .109, .081), MINT)
	if relay:
		drum(Vector3.BACK * .421, .326, .168, NAVY, FACE)
		drum(Vector3.BACK * .492, .261, .143, MINT, FACE)
		drum(Vector3.BACK * .581, .167, .093, TEAL, FACE)
	elif accent == TEAL:
		box(Vector3.BACK * .402, Vector3(.595, .591, .055), NAVY, .039)
		box(Vector3.BACK * .441, Vector3(.444, .169, .028), MINT, .018)
		box(Vector3.BACK * .441, Vector3(.168, .444, .028), MINT, .018)
	elif accent == CRIMSON:
		for s: float in [-1., 1.]:
			var p := Vector3(s * .121, .018, .413)
			box(p, Vector3(.222, .423, .064), NAVY, .031)
			box(p + Vector3.BACK * .044, Vector3(.085, .288, .049), LAMP, .014)
	else:
		label(Vector3(.026, .034, .397))
	return finish()
