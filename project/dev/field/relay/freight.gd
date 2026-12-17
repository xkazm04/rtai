class_name RelayFreight02
extends RelayPaint02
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
	_stamp(accent)
	for s: float in [-1., 1.]:
		var tape := Vector3(-.25 + s * .13, -.227, .438)
		panel(tape, Vector3.RIGHT * .11, Vector3(.223, .263, 0), ORANGE)
	return finish()


func _stamp(accent: Color) -> void:
	var mark := Color("aa7258") if accent == SHELL else Color("693d3f")
	# Sealing strips, a folded seam and two upward freight arrows.
	for side: float in [-1., 1.]:
		var x := side * .255
		panel(Vector3(x, .362, -.131), Vector3.RIGHT * .298, Vector3.FORWARD * .012, mark)
		panel(Vector3(x * .694, .363, .041), Vector3.RIGHT * .029, Vector3.FORWARD * .77, CHROME)
		var front := Vector3(-.253 + side * .046, .159, .438)
		for s: float in [-1., 1.]:
			panel(
				front + Vector3(.014 * s, .031, 0),
				Vector3.RIGHT * .017,
				Vector3(-.028 * s, .031, 0),
				mark
			)
		panel(front, Vector3.RIGHT * .022, Vector3.UP * .107, mark)
		var corner := Vector3(.483 * side, -.205, 0)
		panel(corner, Vector3.FORWARD * .547 * side, Vector3.UP * .072, mark)
		panel(corner + Vector3.UP * .039, Vector3.FORWARD * .548 * side, Vector3.UP * .018, CHROME)
	panel(Vector3(-.253, .087, .438), Vector3.RIGHT * .159, Vector3.UP * .018, mark)
	var tape := Vector3(0, .01, .443)
	panel(tape, Vector3.RIGHT * .008, Vector3.UP * .64, mark)
	for i: int in 6:
		panel(
			tape + Vector3(-.045, .24 - i * .107, .003),
			Vector3.RIGHT * .023,
			Vector3.UP * .041,
			mark
		)


func label(p: Vector3) -> void:
	box(p, Vector3(.319, .197, .014), SHELL, .011)
	for i: int in 14:
		var mark := p + Vector3(-.135 + i * .02, .008, .01)
		panel(mark, Vector3.RIGHT * (.006 if i % 3 else .018), Vector3.UP * .13, NAVY)


func capsule(accent: Color, relay: bool) -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.924, .79, .78), accent, .086)
	for s: float in [-1., 1.]:
		for k: float in [-1., 1.]:
			var p := Vector3(.43 * s, 0, .356 * k)
			box(p, Vector3(.104, .787, .124), RUBBER, .018)
			for y: float in [-.319, .319]:
				box(p + Vector3.UP * y, Vector3(.138, .151, .147), SLATE, .022)
		box(Vector3(.217 * s, 0, -.007), Vector3(.049, .804, .79), YELLOW, .017)
	if relay:
		drum(Vector3.BACK * .421, .326, .168, NAVY, FACE)
		drum(Vector3.BACK * .492, .261, .143, MINT, FACE)
		drum(Vector3.BACK * .581, .167, .093, TEAL, FACE)
	elif accent == TEAL:
		box(Vector3.BACK * .402, Vector3(.595, .591, .055), NAVY, .039)
		box(Vector3.BACK * .441, Vector3(.444, .169, .028), MINT, .018)
		box(Vector3.BACK * .441, Vector3(.168, .444, .028), MINT, .018)
	elif accent == CRIMSON:
		drum(Vector3.BACK * .39, .223, .122, NAVY, FACE)
		drum(Vector3.BACK * .431, .141, .099, ORANGE, FACE)
		drum(Vector3.BACK * .453, .089, .097, LAMP, FACE)
	else:
		label(Vector3(.026, .034, .397))
	return finish()
