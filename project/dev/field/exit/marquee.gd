extends "res://dev/field/exit/loft.gd"
## Segmented bent neon, runway bulbs and a foil fan at the apex.
const PINK := Color("fa1958")
const LIME := Color("76e7d7")
const COPPER := Color("9c3412")
const CARAMEL := Color("ff8119")


func gate() -> Mesh:
	for i: int in 34:
		var theta: float = PI * (i + .5) / 34.
		var rot := Basis(Vector3.BACK, theta)
		var base := Vector3(0, 2.71, 0)
		var pos: Vector3 = base + rot.x * 8.53
		box(pos, Vector3(1.15, .88, 1.04), COPPER, .084, rot)
		box(pos + Vector3.BACK * .51, Vector3(.704, .79, .099), PINK, .042, rot)
		for edge: int in [-1, 1]:
			var p: Vector3 = pos + rot.x * edge * .488 + Vector3.BACK * .542
			box(p, Vector3(.174, .86, .216), PINK if edge == 1 else LIME, .018, rot)
		drum(pos + Vector3.BACK * .617, .198, .174, GLOW, FACE)
		if i % 2:
			box(pos + rot.x * .873, Vector3(.94, .412, .342), GOLD, .076, rot)
	for side: int in [-1, 1]:
		var origin := Vector3(8.53 * side, 1.321, 0)
		box(origin, Vector3(1.184, 2.822, 1.05), COPPER)
		box(origin + Vector3.BACK * .524, Vector3(.699, 2.8, .152), PINK)
		for j: int in 4:
			drum(origin + Vector3(0, j * .714 - 1., .62), .211, .162, GLOW, FACE)
	_fan()
	return finish()


func _fan() -> void:
	var pos := Vector3(0, 11.31, .61)
	for i: int in range(-4, 5):
		var rot := Basis(Vector3.BACK, i * .307)
		var feather: Vector3 = pos + rot.y * 1.58
		box(feather, Vector3(.442, 2.68, .37), PINK if i % 2 else GOLD, .18, rot)
		box(feather + Vector3.BACK * .211, Vector3(.127, 2.2, .049), GLOW, .021, rot)
		drum(feather + rot.y * 1.27, .262, .438, CARAMEL, FACE)
	drum(pos, .973, .711, GOLD, FACE)
	drum(pos + Vector3.BACK * .412, .731, .221, COPPER, FACE)
	drum(pos + Vector3.BACK * .526, .516, .271, GLOW, FACE)


func rays() -> Mesh:
	coat(Finish.PAINT)
	_collar()
	for i: int in 20:
		var turn := Basis(Vector3.BACK, i * TAU / 20.)
		var span: float = 1.68 if i % 2 else 1.467
		if turn.y.y < -.24:
			span = minf(span, 1.24)
		var point: Vector3 = turn.y * span
		var crown: Vector3 = turn.y * 1.034 + Vector3.BACK * .126
		var left: Vector3 = crown - turn.x * .149
		var right: Vector3 = crown + turn.x * .149
		var ridge: Vector3 = crown + Vector3.BACK * .087
		_surface.set_color(CARAMEL.srgb_to_linear())
		_triangle(point, ridge, left)
		_surface.set_color(GOLD.srgb_to_linear())
		_triangle(point, right, ridge)
		_surface.set_color(COPPER.srgb_to_linear())
		_triangle(point, left, right)
	return finish()


func flags() -> Mesh:
	var a := Vector3(-12., 12.5, -2.)
	for i: int in 34:
		var x: float = -12. + (i + 1) * 24. / 34.
		var b := Vector3(x, 8.52 + x * x * .0277, x / 6.)
		tube(a, b, .037, IRON)
		var hue: Color = GOLD if i % 2 else PINK
		_surface.set_color(hue.srgb_to_linear())
		_triangle(a, b, (a + b) * .5 + Vector3(.2, -.81 - .48 * sin(i * 1.71), .27))
		drum(a, .083, .086, GLOW, FACE)
		a = b
	return finish()


func _collar() -> void:
	for offset: int in 2:
		var rail := PackedVector3Array()
		var radius: float = 1.028 + .08 * offset
		for i: int in 81:
			var a: float = TAU * i / 80.
			@warning_ignore("return_value_discarded")
			rail.append(Vector3(sin(a) * radius, cos(a) * radius, .207))
		pipe(rail, .021, COPPER if offset else GOLD)
	for j: int in 60:
		var rot := Basis(Vector3.BACK, j * TAU / 60.)
		var p := rot.y * 1.07 + Vector3.BACK * .213
		box(p, Vector3(.117, .088, .053), COPPER, .022, rot)
		oval(p + Vector3.BACK * .037, Vector3(.026, .026, .027), GLOW if j % 3 else LIME, 6)
