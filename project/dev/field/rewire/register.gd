class_name RewireRegister09
extends RewireMetal09
## Ticket dispenser chassis, warning-striped base and inspection visor.


func base() -> RewireRegister09:
	box(Vector3(0, .06, 0), Vector3(1.43, .12, .868), DARK, .034)
	box(Vector3(0, .192, 0), Vector3(1.48, .239, .935), INK, .039)
	box(Vector3(0, .205, .44), Vector3(1.35, .265, .123), DARK, .017)
	for i: int in 5:
		var tick := Basis(Vector3.BACK, -.495)
		box(Vector3(-.538 + i * .269, .21, .507), Vector3(.138, .239, .031), GOLD, .003, tick)
	for s: float in [-1., 1.]:
		box(Vector3(.689 * s, .225, 0), Vector3(.142, .26, .869), RED, .025)
		for j: int in 3:
			axle(Vector3(.764 * s, .224, .28 - j * .28), Vector3.RIGHT * .042, .053, DARK, 8)
			axle(Vector3(.792 * s, .224, .28 - j * .28), Vector3.RIGHT * .03, .027, ALLOY, 6)
	axle(Vector3(0, .341, 0), Vector3.UP * .135, .442, DARK, 20)
	axle(Vector3(0, .355, 0), Vector3.UP * .09, .452, STEEL, 20)
	return self


func body() -> RewireRegister09:
	box(Vector3(0, .29, 0), Vector3(.934, .645, .704), RED, .075)
	box(Vector3(0, .567, 0), Vector3(.841, .16, .574), INK, .038)
	box(Vector3(0, .332, .327), Vector3(.633, .523, .104), DARK, .021)
	box(Vector3(0, .334, .386), Vector3(.594, .493, .045), CREAM, .021)
	box(Vector3(0, .417, .412), Vector3(.334, .112, .021), INK, .013)
	box(Vector3(0, .436, .43), Vector3(.235, .027, .02), ALLOY)
	box(Vector3(0, .277, .409), Vector3(.272, .053, .041), STEEL)
	for s: float in [-1., 1.]:
		_lug(s)
		for key: int in 2:
			axle(Vector3(.245 * s, .149 + .37 * key, .413), Vector3.BACK * .024, .022, INK, 7)
	for key: int in 3:
		var size := Vector3(.049, .043, .028)
		box(Vector3(.065 * (key - 1), .167, .413), size, LAMP if key == 0 else HEAT)
	axle(Vector3(0, .74, 0), Vector3.UP * .342, .191, STEEL)
	for offset: float in [.655, .743, .836]:
		axle(Vector3(0, offset, 0), Vector3.UP * .054, .216, DARK)
	return self


func _lug(s: float) -> void:
	box(Vector3(.465 * s, .399, 0), Vector3(.111, .251, .426), HEAT, .03)
	axle(Vector3(.544 * s, .429, 0), Vector3.RIGHT * .107, .153, DARK)
	axle(Vector3(.602 * s, .429, 0), Vector3.RIGHT * .046, .12, STEEL)
	axle(Vector3(.633 * s, .429, 0), Vector3.RIGHT * .018, .051, PALE, 8)
	for i: int in 3:
		box(Vector3(.468 * s, .082 + i * .067, 0), Vector3(.023, .04, .277), INK)


func head() -> RewireRegister09:
	box(Vector3(0, 0, -.067), Vector3(1.06, .598, .662), INK, .077)
	box(Vector3(0, 0, .033), Vector3(1.129, .637, .464), HEAT, .081)
	box(Vector3(0, 0, .201), Vector3(1.093, .568, .284), GOLD, .045)
	box(Vector3(0, 0, .273), Vector3(.983, .444, .217), DARK, .038)
	box(Vector3(0, .066, .381), Vector3(.819, .201, .015), Color("202039"), .009)
	box(Vector3(0, -.226, .344), Vector3(1.02, .083, .051), HEAT, .01)
	box(Vector3(0, .311, -.012), Vector3(.744, .095, .298), DARK, .025)
	box(Vector3(0, .36, -.012), Vector3(.432, .037, .24), HEAT)
	_radio()
	for s: float in [-1., 1.]:
		axle(Vector3(.559 * s, -.021, -.085), Vector3.RIGHT * .097, .229, DARK, 20)
		axle(Vector3(.603 * s, -.021, -.085), Vector3.RIGHT * .058, .187, STEEL, 20)
		axle(Vector3(.635 * s, -.021, -.085), Vector3.RIGHT * .026, .126, ALLOY, 14)
		axle(Vector3(.667 * s, -.021, -.085), Vector3.RIGHT * .039, .058, DARK, 8)
		for y: float in [-.203, .203]:
			axle(Vector3(.508 * s, y, .35), Vector3.BACK * .027, .023, INK, 7)
	return self


func _radio() -> void:
	axle(Vector3(.37, .354, -.153), Vector3.UP * .119, .074, DARK)
	axle(Vector3(.37, .49, -.153), Vector3.UP * .184, .025, INK)
	axle(Vector3(.37, .605, -.153), Vector3.BACK * .12, .087, DARK)
	axle(Vector3(.37, .609, -.144), Vector3.BACK * .133, .066, HEAT)
	axle(Vector3(.37, .632, -.114), Vector3.BACK * .092, .031, LAMP)


func eye(s: float) -> RewireRegister09:
	axle(Vector3.ZERO, Vector3.BACK * .025, .083, LAMP)
	axle(Vector3(.004, -.003, .014), Vector3.BACK * .015, .039, INK, 10)
	axle(Vector3(.014, .007, .026), Vector3.BACK * .007, .013, LAMP, 6)
	box(
		Vector3(0, .074, .021), Vector3(.196, .104, .019), DARK, .006, Basis(Vector3.BACK, s * .276)
	)
	return self
