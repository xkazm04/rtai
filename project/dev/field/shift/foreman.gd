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
		arc(rot.z * .81, Vector3(s, .034, -.349), Vector3(s * .802, -.659, -.624), .081, JET)
		arc(
			Vector3(s * .13, .711, 0),
			Vector3(s * .58, 1.264, -.456),
			Vector3(s * .551, -.48, -.78),
			.078,
			COAL
		)
		drum(Vector3(s * .164, .735, -.045), .101, .112, BRASS)
	return finish()


func _port(turn: float, tilt: float, r: float) -> void:
	var rot := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -tilt)
	var p := rot.z * .691
	drum(p, r * 1.187, .116, INLAY, rot * FACE)
	drum(p + rot.z * .055, r * 1.019, .096, BRASS, rot * FACE)
	drum(p + rot.z * .104, r * .923, .051, JET, rot * FACE)
	drum(p + rot.z * .132, r * .834, .027, LANTERN, rot * FACE)
	for i: int in 8:
		var axis := (rot * Basis(Vector3.BACK, i * PI / 4.)).x
		drum(p + axis * r * 1.061 + rot.z * .062, .021, .04, PLATE, rot * FACE)
	for d: int in [-1, 1]:
		box(p + rot.z * .15 + rot.x * d * r * .277, Vector3(.023, r * 1.6, .022), PLATE, .005, rot)
		box(p + rot.z * .15 + rot.y * d * r * .277, Vector3(r * 1.6, .023, .022), PLATE, .005, rot)


func torso() -> Mesh:
	oval(Vector3(0, 1.366, .272), Vector3(1.111, 1.061, 1.094), AUBERGINE, Basis.IDENTITY, 22)
	for s: float in [-1., 1.]:
		var fold := Basis(Vector3.BACK, s * -.26)
		oval(Vector3(s * .562, .754, 1.127), Vector3(.532, .584, .672), VELVET)
		oval(Vector3(s * .482, .469, 1.622), Vector3(.511, .723, .393), AUBERGINE, fold)
		oval(Vector3(s * .558, .207, 1.964), Vector3(.435, .181, .561), LEATHER)
		box(Vector3(s * .537, .319, 2.12), Vector3(.534, .068, .14), INLAY)
		for j: int in 3:
			var bottom := Vector3(s * (.12 + j * .143), .16, 2.026)
			var seam := Vector3(s * (.563 + j * .1), 2.1, .461)
			arc(seam, Vector3(s * .18, 1.603, 2.036), bottom, .03, BRASS if j == 0 else INLAY)
		_fur(s)
	for n: int in [0, 1]:
		_chain(n)
	spigot(Vector3(0, 1.287, 1.416), .186, BRASS)
	drum(Vector3(0, 1.287, 1.533), .084, .046, Color("f33454"), FACE)
	return finish()


func _chain(i: int) -> void:
	for j: int in 17:
		var u: float = (j - 8.) / 8.
		var p := Vector3(u * .723, 1.464 + i * .29 + u * u * .685, 1.402 - u * u * .659 - .13 * i)
		var rot := Basis(Vector3.BACK, u * .85)
		oval(p, Vector3(.082, .049, .046), BRASS if j % 2 == 0 else INLAY, rot, 8)
		if j % 2 == 0:
			oval(p + Vector3.BACK * .042, Vector3(.047, .021, .011), LEATHER, rot, 6)
			oval(p + Vector3(.018, .031, .028), Vector3(.029, .012, .014), GLINT, rot, 6)


func _fur(s: float) -> void:
	for n: int in 14:
		var f := n / 13.
		var p := Vector3(
			s * (.414 + f * .853), 2.202 - .475 * f + .073 * sin(n * 2.), .724 - f * .713
		)
		var b := Basis(Vector3.BACK, s * (.107 + .6 * f))
		oval(p, Vector3(.193, .287, .311), SILK if n % 3 else SHADE, b, 8)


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
