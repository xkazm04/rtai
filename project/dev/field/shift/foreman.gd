extends SumpKit01
## The Don dives for a living. Latticed lenses and air lines replace his face.


func head() -> Mesh:
	oval(Vector3.ZERO, Vector3(.727, .711, .704), PATINA, Basis.IDENTITY, 24)
	drum(Vector3(0, -.26, 0), .705, .335, PLATE)
	drum(Vector3(0, -.413, 0), .802, .114, INLAY)
	drum(Vector3(0, -.49, 0), .764, .09, JET)
	drum(Vector3(0, .574, 0), .408, .152, INLAY)
	drum(Vector3(0, .693, 0), .317, .114, PATINA)
	hoop(Vector3(0, .73, 0), .163, .042, INLAY)
	for i: int in 18:
		var d := Vector3.BACK.rotated(Vector3.UP, TAU * i / 18.)
		drum(d * .731 - Vector3.UP * .353, .043, .059, BRASS)
	_port(.0, -.029, .285)
	for side: int in [-1, 1]:
		_port(side * .844, -.071, .178)
		_port(side * .484, .694, .155)
		var s := float(side)
		var rot := Basis(Vector3.UP, s * 1.42)
		drum(rot.z * .673, .232, .199, INLAY, rot * FACE)
		drum(rot.z * .783, .169, .129, JET, rot * FACE)
		_hose(rot.z * .81, Vector3(s * 1.342, .034, -.349), Vector3(s * .802, -.659, -.624))
		_hose(
			Vector3(s * .13, .711, 0),
			Vector3(s * .719, 1.528, -.456),
			Vector3(s * .551, -.48, -.78)
		)
		drum(Vector3(s * .164, .735, -.045), .101, .112, BRASS)
	return finish()


func _hose(a: Vector3, b: Vector3, c: Vector3) -> void:
	var last := a
	for i: int in range(1, 21):
		var f := i / 20.
		var p := a.lerp(b, f).lerp(b.lerp(c, f), f)
		tube(last, p, .079, JET)
		var bushing := Basis(Quaternion(Vector3.UP, last.direction_to(p)))
		drum(p, .092, .032, PLATE if i % 5 == 1 else NAVY, bushing)
		last = p


func _port(turn: float, tilt: float, r: float) -> void:
	var rot := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -tilt)
	var p := rot.z * .691
	hoop(p + rot.z * .017, r * 1.164, .036, PLATE, rot * FACE)
	hoop(p + rot.z * .133, r * .885, .013, INLAY, rot * FACE)
	drum(p, r * 1.187, .116, INLAY, rot * FACE)
	drum(p + rot.z * .055, r * 1.019, .096, BRASS, rot * FACE)
	drum(p + rot.z * .104, r * .923, .051, JET, rot * FACE)
	drum(p + rot.z * .132, r * .834, .027, GLINT, rot * FACE)
	for i: int in 12:
		var stud := (rot * Basis(Vector3.BACK, i * PI / 6.)).x
		var nose := p + stud * r * 1.083 + rot.z * .083
		drum(nose, .023, .044, BOTTLE, rot * FACE)
		drum(nose + rot.z * .022, .015, .013, INLAY, rot * FACE)
	for d: int in [-1, 1]:
		box(p + rot.z * .15 + rot.x * d * r * .277, Vector3(.031, r * 1.6, .026), JET, .005, rot)
		box(p + rot.z * .15 + rot.y * d * r * .277, Vector3(r * 1.6, .031, .026), JET, .005, rot)


func torso() -> Mesh:
	oval(Vector3(0, 1.366, .272), Vector3(1.111, 1.061, 1.094), AUBERGINE, Basis.IDENTITY, 22)
	for n: int in [0, 1]:
		_chain(n)
	spigot(Vector3(0, 1.287, 1.416), .186, BRASS)
	drum(Vector3(0, 1.287, 1.533), .093, .046, Color("f33454"), FACE)
	oval(Vector3(0, 1.287, 1.562), Vector3(.081, .081, .037), Color("ff2c3b"))
	oval(Vector3(.031, 1.322, 1.592), Vector3(.018, .014, .006), GLINT)
	return finish()


func _chain(i: int) -> void:
	for j: int in 17:
		var u: float = (j - 8.) / 8.
		var p := Vector3(u * .723, 1.464 + i * .29 + u * u * .685, 1.402 - u * u * .659 - .13 * i)
		var rot := Basis(Vector3.BACK, u * .831) * Basis(Vector3.RIGHT, .942 if j % 2 else .013)
		hoop(p, .065, .016, BRASS, rot * FACE)
		if j % 2 == 0:
			oval(p + Vector3(.018, .059, .012), Vector3(.024, .012, .012), GLINT, rot, 6)


func shoulder() -> Mesh:
	oval(Vector3(0, -.294, 0), Vector3(.424, .68, .393), AUBERGINE)
	for k: int in 3:
		drum(Vector3(0, -.553 - k * .077, 0), .395 - k * .021, .046, INLAY)
	drum(Vector3(0, -.812, 0), .277, .234, PATINA)
	return finish()


func palm(ring: bool) -> Mesh:
	box(Vector3(.0, 0, .164), Vector3(.625, .31, .586), PLATE, .123)
	for i: int in 4:
		var p := Vector3((i - 1.5) * .155, 0, .471)
		box(p, Vector3(.132, .212, .406), INLAY, .05)
		drum(p + Vector3.BACK * .18, .092, .137, PATINA, AXLE)
		box(p + Vector3(0, -.076, .259), Vector3(.12, .153, .196), PLATE, .034)
		if ring and i < 3:
			drum(p + Vector3.UP * .096, .075, .049, BRASS)
			drum(p + Vector3.UP * .123, .051, .022, Color("f62b59"))
	return finish()


# Pleats open towards the embroidered hem, where a line of small weights
# hangs the fabric down in front of his shins.
func _crease(s: float, u: float, t: float) -> Vector3:
	var fold := (.016 + .027 * t) * sin(21.3 * u + .717 * s + t * 1.276)
	var width := .727 + .37 * sin(1.727 * t)
	var inset := .562 - .413 * smoothstep(.0, .674, t) + .043 * sin(t * PI)
	var x := inset + width * sin(u * 1.512)
	var y := 2.081 - 1.674 * t - .246 * u * u + fold * .614
	var hem := .736 + 1.543 * sin(t * 1.997) - .11 * t
	var z := hem - u * u * (.727 + .12 * t) + fold
	return Vector3(s * x, y, z)


func _normal(s: float, u: float, t: float) -> Vector3:
	var dx := _crease(s, u + .008, t) - _crease(s, u - .008, t)
	var dy := _crease(s, u, t + .008) - _crease(s, u, t - .008)
	return s * dy.cross(dx).normalized()


func _lap(s: float) -> void:
	for row: int in 18:
		var t := row / 18.
		var h := (row + 1.) / 18.
		for column: int in 27:
			var u := column / 27. if s > 0 else (column + 1.) / 27.
			var v := u + s / 27.
			var a := _crease(s, u, t)
			var b := _crease(s, u, h)
			var c := _crease(s, v, h)
			var d := _crease(s, v, t)
			var normals: Array[Vector3] = [
				_normal(s, u, t), _normal(s, u, h), _normal(s, v, h), _normal(s, v, t)
			]
			var edge: bool = column in [0, 1] or row == 17
			_surface.set_color((GRAPE if edge else AUBERGINE).srgb_to_linear())
			quad(a, b, c, d, normals)
			if column in [0, 2]:
				tube(a if s > 0 else d, b if s > 0 else c, .019, BRASS if column == 0 else INLAY)
			if row in [16, 17]:
				tube(b, c, .016, INLAY if row == 16 else BRASS)
			if row == 17 and column % 2 == 0 and column < 16:
				_tassel((b + c) * .5, s)


func _tassel(root: Vector3, s: float) -> void:
	oval(root - Vector3.UP * .034, Vector3(.031, .039, .031), BRASS, Basis.IDENTITY, 7)
	for i: int in 4:
		var tip := root + Vector3((i - 1.5) * .022 - .012 * s, -.128 + .016 * sin(i), .026)
		tube(root - Vector3.UP * .051, tip, .009, INLAY if i % 2 else BRASS)


func regalia() -> Mesh:
	for s: float in [-1., 1.]:
		var fold := Basis(Vector3.BACK, s * -.26)
		oval(Vector3(s * .562, .754, 1.127), Vector3(.532, .584, .672), VELVET)
		oval(Vector3(s * .482, .469, 1.622), Vector3(.511, .723, .393), AUBERGINE, fold)
		oval(Vector3(s * .558, .207, 1.964), Vector3(.435, .181, .561), LEATHER)
		box(Vector3(s * .537, .319, 2.12), Vector3(.534, .068, .14), INLAY)
		_lap(s)
	return finish()
