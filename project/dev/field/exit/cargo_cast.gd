extends RefCounted


## Static casts for the freight course. Build each once and share it across encounters.
func parcel() -> Mesh:
	var a := ExitCast04.new()
	a.drum(Vector3.ZERO, .619, .197, ExitCast04.GOLD, ExitCast04.FACE)
	a.drum(Vector3(0, 0, .105), .547, .084, ExitCast04.GLOW, ExitCast04.FACE)
	a.drum(Vector3(0, 0, .159), .486, .068, ExitCast04.ORANGE, ExitCast04.FACE)
	a.box(Vector3(.0, -.107, .203), Vector3(.601, .237, .086), ExitCast04.GLOW)
	for i: int in range(-1, 2):
		var angle := Basis(Vector3.BACK, -.37 * i)
		a.box(
			Vector3(i * .251, .069, .204), Vector3(.149, .369, .076), ExitCast04.GLOW, .019, angle
		)
		a.drum(Vector3(i * .299, .241, .205), .078, .081, ExitCast04.GLOW, ExitCast04.FACE)
	return a.finish()


func boost_pad() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, .034, 0), Vector3(3.86, .062, 5.83), ExitCast04.NAVY, .039)
	for x: float in [-1., 1.]:
		a.box(Vector3(x * 1.774, .076, 0), Vector3(.105, .058, 5.58), ExitCast04.MINT, .022)
		for j: int in range(-1, 2):
			var rot := Basis(Vector3.UP, -x * .406)
			a.box(
				Vector3(.728 * x, .085, j * 1.58),
				Vector3(1.727, .05, .643),
				ExitCast04.MINT,
				.033,
				rot
			)
	return a.finish()


func barrier() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, .43, 0), Vector3(4.32, .82, 1.548), ExitCast04.RED, .154)
	a.box(Vector3(0, .725, 0), Vector3(4.101, .957, 1.124), ExitCast04.RED, .134)
	for i: int in range(-2, 3):
		var rot := Basis(Vector3.BACK, -.409)
		a.box(Vector3(.77 * i, .613, .784), Vector3(.327, .452, .03), ExitCast04.WHITE, .01, rot)
		a.box(Vector3(.77 * i, .992, .575), Vector3(.327, .359, .03), ExitCast04.WHITE, .01, rot)
	for x: float in [-1., 1.]:
		a.box(Vector3(x * 1.582, .134, 0), Vector3(.421, .252, 1.72), ExitCast04.INK)
		a.drum(Vector3(x * 1.666, 1.245, 0), .147, .142, ExitCast04.NAVY)
		a.drum(Vector3(x * 1.666, 1.386, 0), .121, .177, ExitCast04.GLOW)
	return a.finish()


func ramp() -> Mesh:
	var a := ExitCast04.new()
	var slope := Basis(Vector3.RIGHT, .104)
	var top := Vector3(0, .39, 3.8)
	a.box(top, Vector3(4.65, .18, 7.88), ExitCast04.NAVY, .088, slope)
	a.box(Vector3(0, .27, .15), Vector3(4.33, .68, .44), ExitCast04.INK)
	for side: int in [-1, 1]:
		var rot := slope * Basis(Vector3.UP, -.528 * side)
		a.box(
			top + slope * Vector3(2.184 * side, .117, 0),
			Vector3(.191, .193, 7.98),
			ExitCast04.GOLD,
			.033,
			slope
		)
		for j: int in range(-1, 2):
			var p: Vector3 = top + slope * Vector3(.85 * side, .104, j * 2.174)
			a.box(p, Vector3(2.07, .06, .653), ExitCast04.MINT, .022, rot)
	return a.finish()


func tug(intact: bool = true) -> Mesh:
	return preload("res://dev/field/exit/tractor.gd").new().build(intact)


func distress() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3.ZERO, Vector3(1.43, .689, .488), ExitCast04.ORANGE, .095)
	a.box(Vector3(0, .012, .17), Vector3(1.356, .598, .264), ExitCast04.INK, .083)
	for i: int in [-1, 1]:
		for side: int in [-1, 1]:
			var angle := Basis(Vector3.BACK, side * .77)
			a.box(
				Vector3(i * .326, 0, .316), Vector3(.107, .416, .067), Color("ffe287"), .012, angle
			)
		a.drum(Vector3(i * .699, .0, .0), .21, .167, ExitCast04.SLATE, ExitCast04.AXLE)
	a.drum(Vector3(0, .399, 0), .111, .148, ExitCast04.RED)
	return a.finish()
