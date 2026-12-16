extends SilentArt06
## Working luffing rails, yellow sill beams and the pickup trolley over the channel.


func frame() -> Mesh:
	var q := Vector3(-9.784, 6.487, .0)
	for u: int in [-1, 1]:
		var p := q + Vector3(u * .672, .0, -3.)
		box(p, Vector3(.32, .626, 24.), SAFETY, .048)
		box(p - Vector3.UP * .298, Vector3(.422, .088, 24.1), BRASS, .036)
		box(p + Vector3.UP * 1.173, Vector3(.116, .118, 24.), LEMON, .029)
		box(p + Vector3.UP * .784, Vector3(.086, .076, 24.), LEMON, .023)
		for j: int in 17:
			box(p + Vector3(.0, .741, (j - 8) * 1.458), Vector3(.097, .913, .093), SAFETY, .023)
	for j: int in 12:
		var cross := q + Vector3(.0, -.015, 7.44 - j * 1.945)
		box(cross, Vector3(1.746, .731, .256), LEMON, .039)
		box(cross - Vector3.UP * .428, Vector3(1.43, .198, .504), NAVY, .041)
	box(q + Vector3(.0, .113, -3.), Vector3(1.539, .213, 24.), ASH, .06)
	_supports(q)
	return finish()


func _supports(q: Vector3) -> void:
	for u: int in [-1, 1]:
		for z: float in [2.41, -11.54]:
			var p := q + Vector3(.625 * u, -.37, z)
			var foot := p + Vector3(-3.747, -10.751, 5.561)
			var axes := Basis(Quaternion(Vector3.UP, foot.direction_to(p)))
			box(p.lerp(foot, .5), Vector3(.712, foot.distance_to(p), .693), SAFETY, .063, axes)
			box(p, Vector3(.771, .859, 1.39), BRASS, .061)
			box(p + Vector3.UP * .209, Vector3(.921, .299, 1.647), ASH, .046)
			for k: int in 3:
				var stud := p + Vector3(.381, .077, k * .474 - .437)
				drum(stud, .087, .07, NAVY, AXLE)


func hoist() -> Mesh:
	box(Vector3(0., 2.943, .0), Vector3(1.61, .457, 1.536), NAVY, .083)
	box(Vector3(1.837, 2.964, .0), Vector3(3.229, .321, .796), BRASS, .054)
	for u: int in [-1, 1]:
		for v: int in [-1, 1]:
			drum(Vector3(.374 * u, 1.72, .441 * v), .03, 2.271, COAL)
			tube(Vector3(.374 * u, .746, .441 * v), Vector3(.772 * u, .491, 1.361 * v), .057, NAVY)
	box(Vector3(0., .834, .0), Vector3(1.174, .241, 1.313), ASH, .033)
	box(Vector3.ZERO, Vector3(1.72, 1.11, 3.546), TANGERINE, .066)
	for u: int in [-1, 1]:
		for j: int in 11:
			box(Vector3(.866 * u, .0, .271 * (j - 5)), Vector3(.085, .911, .142), ORANGE, .017)
		for v: int in [-1, 1]:
			box(Vector3(.852 * u, .49 * v, .0), Vector3(.145, .141, 3.629), BRASS, .017)
			box(Vector3(.834 * u, .0, 1.728 * v), Vector3(.213, 1.21, .153), NAVY, .017)
	return finish()


func crossbeam() -> Mesh:
	for side: int in [-1, 1]:
		box(Vector3(0., .0, side * 1.147), Vector3(39., .681, .764), ASH)
		box(Vector3(0., .22, side * 1.567), Vector3(39., .155, .083), SAFETY)
	for i: int in range(-10, 11):
		box(Vector3(i * 1.872, .0, .0), Vector3(.582, .33, 2.861), ASH)
	box(Vector3(.0, .0, .0), Vector3(39., .371, .668), NAVY)
	box(Vector3(10., .0, -2.), Vector3(4.431, .574, 8.), NAVY)
	return finish()
