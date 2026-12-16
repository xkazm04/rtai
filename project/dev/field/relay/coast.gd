class_name RelayCoast02
extends RelayPaint02
## Harbor scenery. The distant layers move more slowly than the train-side bridge piers.


func pier() -> ArrayMesh:
	box(Vector3(0, -2.16, 0), Vector3(5.31, 1.35, 15.98), CHROME, .062)
	box(Vector3(0, -1.74, 0), Vector3(5.48, .24, 16), SHELL)
	for s: float in [-1., 1.]:
		box(Vector3(s * 2.52, -1.12, 0), Vector3(.228, .158, 16), YELLOW)
		for j: int in 6:
			box(Vector3(s * 2.42, -1.41, 7. - j * 2.63), Vector3(.178, .626, .148), SLATE)
	box(Vector3(0, -8., 0), Vector3(4.5, 11.54, 2.4), ALLOY, .21)
	box(Vector3(0, -8.44, 0), Vector3(5.11, 1.26, 3.98), CHROME, .218)
	for side: float in [-1., 1.]:
		for i: int in 10:
			var a := PI * i * .05
			var b := PI * (i + 1) * .05
			var near := Vector3(0, -8. + 5.22 * sin(a), side * (8. - 6.82 * cos(a)))
			var far := Vector3(0, -8. + 5.22 * sin(b), side * (8. - 6.82 * cos(b)))
			panel((near + far) * .5, Vector3.LEFT * 4.44 * side, far - near, ALLOY)
			_surface.set_color(CHROME.srgb_to_linear())
			var offset := Vector3.RIGHT * 2.22
			if side < 0.:
				offset = -offset
			_arch_wall(near + offset, far + offset)
			_arch_wall(far - offset, near - offset)
	return finish()


func _arch_wall(near: Vector3, far: Vector3) -> void:
	var upper := Vector3(near.x, -2.61, near.z)
	var back := Vector3(far.x, -2.61, far.z)
	_triangle(near, upper, back)
	_triangle(near, back, far)


func crane() -> ArrayMesh:
	box(Vector3(-6, -6.84, 0), Vector3(22., 9.67, 48.), SLATE, .28)
	box(Vector3(-6, -1.98, 0), Vector3(22.15, .85, 47.97), CHROME, .25)
	for i: int in 11:
		var s := 1. if i % 2 else -1.
		var tone := ORANGE if i % 3 else SHELL
		box(Vector3(-4. + s, -.26, 20. - i * 4.05), Vector3(3.13, 2.8, 3.7), tone, .155)
		box(Vector3(4.68, -6.02, 21. - i * 4.15), Vector3(1.13, 8.9, .666), ALLOY, .079)
	for s: float in [-1., 1.]:
		for t: float in [-1., 1.]:
			var p := Vector3(1. + s * 1.94, 4.74, 4.12 * t)
			box(p, Vector3(1.186, 14.22, 1.789), YELLOW, .128, Basis(Vector3.RIGHT, -t * .32))
			box(Vector3(p.x, -.74, t * 6.), Vector3(1.686, 2., 4.7), RUBBER, .18)
		box(Vector3(1. + 1.94 * s, 11., 0), Vector3(1.4, 1.8, 8.15), ORANGE, .146)
		box(Vector3(5.9, 12.4, 3.29 * s), Vector3(21.3, 1.92, 1.55), YELLOW, .193)
		box(Vector3(5.9, 13.775, 3.77 * s), Vector3(21.31, .164, .156), SLATE)
		for j: int in 9:
			box(Vector3(16. - j * 2.48, 13.44, 3.77 * s), Vector3(.15, .826, .168), SLATE)
		box(Vector3(13.12, 12.06, 3.29 * s), Vector3(2.42, 1.41, 1.68), CHROME, .158)
		box(Vector3(13.12, 12.18, 3.29 * s), Vector3(2.38, .73, 1.78), SLATE)
		tube(Vector3(10, 12, 2.85 * s), Vector3(10, 7, 2.85 * s), .051, NAVY)
	box(Vector3(10, 7, 0), Vector3(2.71, 1., 6.42), YELLOW, .117)
	box(Vector3(10, 5.133, 0), Vector3(2.72, 2.71, 6.53), BLUE, .147)
	return finish()


func cliff() -> ArrayMesh:
	for j: int in 12:
		var angle := sin(j * 3.86)
		var x := 3. * angle
		var z := 44. - j * 8.
		var y := 8. + sin(j * .8) * 4.
		var p := Vector3(x, y * .5 - 6., z)
		box(p, Vector3(25., y + 12., 12.), SHELL, 2.84, Basis(Vector3.BACK, -.183 + angle * .062))
		box(
			p + Vector3(-4, -7., -4.),
			Vector3(27., y + 10., 8.),
			ALLOY,
			2.,
			Basis(Vector3.BACK, -.28)
		)
		var top := Vector3(x, y - .88, z)
		drum(top, 11.5, 3.1, Color("79bb67"))
		for i: int in 5:
			var tree := top + Vector3(-8. - sin(i * 1.91), 2. + sin(i * 2.1), i * 1.7 - 4.)
			_outcrop(tree, Vector3(2., 2.81, 1.86), Color("166459") if i % 2 else Color("229a79"))
			_outcrop(tree + Vector3.UP * 2., Vector3(1.34, 1.63, 1.249), Color("56b474"))
			var ridge := Vector3(
				x - 13. - 4.7 * cos(j * 2.83 + i), -4. + (i % 2) * 2., z + i * 1.52 - 4.
			)
			_outcrop(ridge, Vector3(4.73, y * .538 + 1.4, 4.82), SHELL if i % 2 else CHROME)
	_tower()
	return finish()


func _tower() -> void:
	for j: int in 3:
		var p := Vector3(-2, 13., 14. + j * 7.7)
		box(p, Vector3(10., 7.47, 6.6), SHELL, .62)
		box(p + Vector3.UP * 2.9, Vector3(10.47, .84, 7.17), YELLOW)
		for i: int in 3:
			box(p + Vector3(-5., 1.2, i * 1.97 - 2.), Vector3(.32, 1.842, 1.28), BLUE)
	drum(Vector3(1, 21, 24), 1.686, 15., SHELL)
	drum(Vector3(1, 26, 24), 2.66, 1.28, SLATE)
	drum(Vector3(1, 27.23, 24), 3.49, 1.126, SHELL)
	drum(Vector3(1, 28.981, 24), 3.38, 2.41, BLUE)
	drum(Vector3(1, 30.39, 24), 3.91, .73, SHELL)
	drum(Vector3(1, 31.12, 24), 2.18, .74, YELLOW)
	drum(Vector3(1, 33.48, 24), .146, 4.319, CHROME)
	for i: int in 10:
		var b := Basis(Vector3.UP, i * TAU / 10.)
		var p := Vector3(1., 28.981, 24) + b.z * 3.47
		box(p, Vector3(.229, 2.77, .38), CHROME, .04, b)


func _outcrop(p: Vector3, scale: Vector3, tone: Color) -> void:
	var crest := p + scale * Vector3(.14, 1., -.08)
	var foot := p - scale * Vector3(.31, 1., .04)
	_surface.set_color(tone.srgb_to_linear())
	for i: int in 7:
		var a := p + _point(i, p.z) * scale
		var b := p + _point((i + 1) % 7, p.z) * scale
		_triangle(crest, a, b)
		_triangle(foot, b, a)


func _point(i: int, phase: float) -> Vector3:
	var t := phase + i * TAU / 7.
	return Vector3(sin(t), sin(t * 3.) * .244, cos(t))


func airship() -> ArrayMesh:
	for j: int in 20:
		var tint := SHELL
		if j in [2, 3, 14, 15]:
			tint = YELLOW
		if j in [4, 16, 19]:
			tint = BLUE
		var curve := (j - 10) * PI / 20.
		for i: int in 16:
			var a := i * TAU / 16.
			var b := (i + 1) * TAU / 16.
			var c := curve + PI / 20.
			var shade := YELLOW if i == 0 else tint
			_surface.set_color(shade.srgb_to_linear())
			_triangle(_hull(curve, a), _hull(c, a), _hull(c, b))
			_triangle(_hull(curve, a), _hull(c, b), _hull(curve, b))
	box(Vector3(0, -3.041, 0), Vector3(3.19, .814, 1.121), RUBBER, .18)
	box(Vector3(0, -3.93, 0), Vector3(4.41, 1.36, 1.97), YELLOW, .19)
	box(Vector3(0, -3.94, 0), Vector3(3.971, .614, 2.11), SLATE, .14)
	for i: int in 4:
		box(Vector3(i * .93 - 1.42, -3.94, 0), Vector3(.164, .718, 2.24), YELLOW)
	for x: float in [-1.6, 1.6]:
		var origin := Vector3(x, 0, 0)
		tube(origin + Vector3.DOWN * 2.47, origin + Vector3.DOWN * 3.74, .117, SLATE)
		hoop(origin, 2.97, .062, BLUE, AXLE)
	for s: float in [-1., 1.]:
		box(
			Vector3(7.46, s * 1.822, 0),
			Vector3(2.08, 3.71, .19),
			BLUE,
			.22,
			Basis(Vector3.BACK, -s * .44)
		)
		box(Vector3(7.46, 0, s * 1.822), Vector3(2.08, .191, 3.71), YELLOW, .22)
	return finish()


func _hull(theta: float, angle: float) -> Vector3:
	var r := 3.08 * cos(theta)
	return Vector3(9.71 * sin(theta), r * sin(angle), r * cos(angle))
