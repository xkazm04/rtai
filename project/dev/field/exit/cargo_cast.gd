extends RefCounted


## Static casts for the freight course. Build each once and share it across encounters.
func parcel() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3.ZERO, Vector3(1., .992, 1.), ExitCast04.GOLD, .082)
	a.box(Vector3.ZERO, Vector3(.171, 1.004, 1.013), ExitCast04.ORANGE, .028)
	for x: float in [-1., 1.]:
		for z: float in [-1., 1.]:
			for y: float in [-1., 1.]:
				var p := Vector3(x, y, z) * .424
				a.box(p, Vector3(.202, .204, .201), ExitCast04.INK, .034)
		a.box(Vector3(.24, .116, .506 * x), Vector3(.309, .231, .029), ExitCast04.WHITE, .01)
		for j: int in 4:
			a.box(
				Vector3(.163 + j * .052, .133, .523 * x), Vector3(.023, .126, .024), ExitCast04.INK
			)
		a.box(Vector3(x * .498, .1, .036), Vector3(.022, .267, .413), ExitCast04.WHITE)
		a.box(Vector3(x * .509, .081, .021), Vector3(.022, .096, .264), ExitCast04.NAVY)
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


func lorry() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, .91, 0), Vector3(2.785, .58, 5.384), ExitCast04.INK)
	a.box(Vector3(0, 1.877, -2.066), Vector3(2.682, 2.186, 2.041), ExitCast04.NAVY, .2)
	a.box(Vector3(0, 2.405, -2.088), Vector3(2.711, .857, 2.078), ExitCast04.AZURE, .14)
	a.box(Vector3(0, 3.789, .7), Vector3(2.86, .183, 4.201), ExitCast04.NAVY)
	a.box(Vector3(0, 2.426, -1.27), Vector3(2.86, 2.52, .244), ExitCast04.INK)
	a.box(Vector3(0, .649, 2.782), Vector3(2.54, .15, .272), ExitCast04.SLATE)
	a.box(Vector3(0, .931, 2.713), Vector3(.62, .152, .104), ExitCast04.MINT)
	for x: float in [-1., 1.]:
		_truck_side(a, x)
		_emblem(a, x)
		for z: float in [-1.987, 1.763]:
			var p := Vector3(1.251 * x, .568, z)
			a.drum(p, .568, .446, ExitCast04.TYRE, ExitCast04.AXLE)
			a.drum(p + Vector3(x * .235, 0, 0), .392, .137, ExitCast04.IRON, ExitCast04.AXLE)
			a.drum(p + Vector3(x * .283, 0, 0), .247, .111, ExitCast04.DARK, ExitCast04.AXLE)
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
	var a := ExitCast04.new()
	a.box(Vector3(0, .64, 0), Vector3(3.128, .656, 3.32), ExitCast04.RED, .122)
	a.box(Vector3(0, 1.748, -.73), Vector3(2.476, 1.739, 1.831), ExitCast04.ORANGE, .169)
	a.box(Vector3(0, 2.067, -.747), Vector3(2.541, .828, 1.867), ExitCast04.NAVY, .147)
	a.box(Vector3(0, 2.589, -.751), Vector3(2.726, .267, 2.071), ExitCast04.WHITE, .083)
	a.drum(Vector3(0, 2.872, -.734), .154, .327, ExitCast04.GOLD)
	a.drum(Vector3(0, 3.051, -.734), .119, .175, ExitCast04.GLOW if intact else ExitCast04.INK)
	a.box(Vector3(0, 1.294, .915), Vector3(2.69, .862, 1.428), ExitCast04.RED, .096)
	for x: int in range(-2, 3):
		var rot := Basis(Vector3.BACK, -.304)
		a.box(
			Vector3(x * .541, 1.295, 1.657), Vector3(.253, .808, .059), ExitCast04.WHITE, .016, rot
		)
	for side: int in [-1, 1]:
		var optics := Color("ffed87") if intact else ExitCast04.INK
		a.box(Vector3(side * .431, 2.095, .197), Vector3(.267, .312, .09), optics, .043)
		a.box(Vector3(side * 1.169, .641, 1.679), Vector3(.322, .197, .16), ExitCast04.GLOW)
		for z: float in [-1.12, 1.12]:
			var p := Vector3(1.456 * side, .457, z)
			a.drum(p, .464, .42, ExitCast04.INK, ExitCast04.AXLE)
			a.drum(p + Vector3(.21 * side, 0, 0), .276, .116, ExitCast04.STEEL, ExitCast04.AXLE)
	return a.finish()


func _truck_side(a: ExitCast04, x: float) -> void:
	a.box(Vector3(1.386 * x, 2.434, .7), Vector3(.124, 2.56, 4.19), ExitCast04.NAVY)
	a.box(Vector3(1.447 * x, 2.302, .7), Vector3(.04, 1.83, 2.56), ExitCast04.SHELL)
	a.box(Vector3(1.458 * x, 1.546, .7), Vector3(.052, .227, 3.64), ExitCast04.GOLD)
	a.box(Vector3(1.093 * x, 2.394, 2.767), Vector3(.638, 2.408, .123), ExitCast04.SHELL)
	a.box(Vector3(1.081 * x, 1.779, 2.837), Vector3(.717, .214, .046), ExitCast04.GOLD)
	a.box(Vector3(1.016 * x, .932, 2.711), Vector3(.592, .283, .144), ExitCast04.RED)
	a.box(Vector3(1.016 * x, .934, 2.795), Vector3(.392, .15, .064), ExitCast04.GLOW)
	a.box(Vector3(x * 1.441, 1.251, .493), Vector3(.229, .152, 4.41), ExitCast04.SLATE)
	a.box(Vector3(x * 1.377, 3.634, 2.795), Vector3(.216, .171, .174), ExitCast04.STEEL)
	a.box(Vector3(x * 1.511, 2.42, -2.253), Vector3(.183, .524, .227), ExitCast04.INK)
	a.tube(Vector3(x * 1.26, 2.28, -2.24), Vector3(x * 1.54, 2.32, -2.24), .036, ExitCast04.IRON)
	for i: int in 3:
		var b := Basis(Vector3.BACK, -.549)
		a.box(
			Vector3(x * (.855 + .203 * i), 1.779, 2.871),
			Vector3(.093, .226, .041),
			ExitCast04.INK,
			.014,
			b
		)
	for h: float in [1.341, 3.513]:
		a.box(Vector3(1.307 * x, h, 2.847), Vector3(.261, .124, .113), ExitCast04.INK)
	a.box(Vector3(1.34 * x, 3.846, 2.523), Vector3(.196, .116, .222), ExitCast04.GOLD)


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


func _emblem(a: ExitCast04, x: float) -> void:
	var p := Vector3(1.476 * x, 2.426, .641)
	for i: int in 3:
		for side: int in [-1, 1]:
			var angle := Basis(Vector3.RIGHT, -side * .592)
			var col: Color = ExitCast04.ORANGE if i == 0 else ExitCast04.NAVY
			var at := p + Vector3(0, side * .239, i * .51 - .471)
			a.box(at, Vector3(.042, .683, .26), col, .018, angle)
	var door := Vector3(x * .873, 2.781, 2.854)
	a.box(door, Vector3(.194, .389, .072), ExitCast04.STEEL, .016)
	a.box(door, Vector3(.114, .27, .078), ExitCast04.INK, .014)
	a.box(door + Vector3(.036 * x, 0, .041), Vector3(.048, .217, .078), ExitCast04.GOLD, .013)
	a.box(Vector3(x * 1.049, 2.169, 2.838), Vector3(.447, .076, .024), ExitCast04.NAVY)
	for z: float in [-1.564, 1.403]:
		a.box(Vector3(x * 1.475, 3.719, z + .57), Vector3(.105, .114, .261), ExitCast04.GOLD)
