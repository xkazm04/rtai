extends "res://dev/field/exit/loft.gd"
## Driverless parade tow. An amber beacon, hydraulic forks, stained counterweight
## and a pair of electric eyes distinguish its silhouette from the race cars.
const SKY := Color("637b83")
const HULL := Color("ca2e0d")
const RED := Color("e64219")
const CREAM := Color("ebd7aa")
const TYRE := Color("17151c")
const PANE := Color("111d30")
const CYLINDER := Color("88858f")
const BRASS := Color("e79a3c")


func build(intact: bool) -> Mesh:
	coat(Finish.ENAMEL)
	box(Vector3(0, .625, .0), Vector3(2.42, .521, 3.313), DARK, .211)
	box(Vector3(0, .628, 1.636), Vector3(3.045, .476, .299), IRON, .087)
	coat(Finish.PAINT)
	_cab()
	_weight()
	_hoist()
	for side: int in [-1, 1]:
		_details(side, intact)
		_axle(side)
		for z: float in [-1.084, 1.084]:
			_wheel(Vector3(side * 1.381, .493, z), side)
	_beacon(intact)
	return finish()


func _cab() -> void:
	var rows: Array[PackedVector3Array] = []
	for v: Vector3 in [
		Vector3(1.19, .695, .0),
		Vector3(1.31, 1.08, .12),
		Vector3(1.283, 1.473, .106),
		Vector3(1.211, 1.629, .061),
		Vector3(1.164, 1.674, .01)
	]:
		rows.append(_frame(v.x, v.y, .839 + v.z))
	skin(rows, RED, true)
	rows = []
	coat(Finish.GLASS)
	for v: Vector3 in [
		Vector3(1.164, 1.664, .849),
		Vector3(1.158, 1.755, .811),
		Vector3(1.059, 2.329, .753),
		Vector3(1.02, 2.417, .736)
	]:
		rows.append(_frame(v.x, v.y, v.z))
	skin(rows, PANE, true)
	coat(Finish.PAINT)
	box(Vector3(0, 2.443, -.743), Vector3(2.378, .169, 1.847), CREAM, .274)
	coat(Finish.ENAMEL)
	box(Vector3(0, 2.365, -.744), Vector3(2.312, .073, 1.756), DARK, .226)
	for i: int in [-1, 1]:
		tube(Vector3(i * .99, 1.655, .041), Vector3(i * .929, 2.414, -.046), .064, HULL)
		tube(Vector3(i * .997, 1.612, -1.506), Vector3(i * .916, 2.376, -1.346), .073, RED)


func _frame(half_width: float, y: float, depth: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j: int in 32:
		var theta: float = j * TAU / 32.
		var corner := Vector2(sin(theta), cos(theta))
		var x: float = pow(absf(corner.x), .376) * signf(corner.x)
		var z: float = pow(absf(corner.y), .387) * signf(corner.y)
		@warning_ignore("return_value_discarded")
		ring.append(Vector3(half_width * x, y, depth * z - .756))
	return ring


func _weight() -> void:
	coat(Finish.ENAMEL)
	box(Vector3(0, 1.177, 1.139), Vector3(2.11, .941, 1.102), DARK, .168)
	_surface.set_uv2(Vector2(13., 0.))
	box(Vector3(0, 1.348, 1.637), Vector3(2.035, .584, .263), HULL, .073)
	coat(Finish.CHROME)
	for i: int in range(-3, 4):
		drum(Vector3(i * .31, 1.548, 1.784), .029, .056, CYLINDER, FACE)
	for j: int in 3:
		box(Vector3(0, .723 + j * .107, 1.802), Vector3(1.782, .045, .056), STEEL, .015)
	for i: int in [-1, 1]:
		box(Vector3(i * 1.231, .764, 1.657), Vector3(.456, .567, .341), DARK, .138)
		drum(Vector3(1.233 * i, .789, 1.816), .207, .137, CYLINDER, FACE)
		coat(Finish.LAMP)
		oval(Vector3(i * 1.231, .79, 1.875), Vector3(.154, .151, .062), CREAM, 12)
		coat(Finish.CHROME)


func _details(side: int, intact: bool) -> void:
	coat(Finish.ENAMEL)
	var eye := Vector3(side * .378, 2.024, .033)
	drum(eye, .246, .117, DARK, FACE)
	coat(Finish.CHROME)
	drum(eye + Vector3.BACK * .056, .212, .088, CYLINDER, FACE)
	coat(Finish.GLASS)
	drum(eye + Vector3.BACK * .103, .184, .073, TYRE, FACE)
	if intact:
		_surface.set_uv2(Vector2(14., .0))
		oval(eye + Vector3.BACK * .148, Vector3(.096, .126, .041), GOLD)
	coat(Finish.CHROME)
	var mirror := Vector3(1.372 * side, 2.117, -.201)
	tube(Vector3(.953 * side, 1.911, .0), mirror, .038, CYLINDER)
	box(mirror, Vector3(.201, .39, .166), STEEL, .064)
	pipe(
		[
			Vector3(side * .861, 1.134, .346),
			Vector3(side * 1.037, 1.525, .46),
			Vector3(side * 1.037, 2.172, .442),
			Vector3(side * 1.117, 2.364, .44)
		],
		.088,
		IRON
	)
	drum(Vector3(side * 1.037, 1.868, .442), .13, .37, STEEL)
	coat(Finish.ENAMEL)
	for j: int in 5:
		drum(Vector3(side * 1.037, 1.737 + j * .064, .442), .139, .026, DARK)


func _beacon(intact: bool) -> void:
	coat(Finish.ENAMEL)
	box(Vector3(0, 2.582, -.688), Vector3(1.86, .132, .376), DARK, .101)
	coat(Finish.CHROME)
	for j: int in [-1, 1]:
		var p := Vector3(.726 * j, 2.671, -.689)
		drum(p, .175, .094, IRON)
		if intact:
			_surface.set_uv2(Vector2(14., float(j)))
		oval(p + Vector3.UP * .128, Vector3(.153, .191, .153), GOLD if intact else INK, 14)
		coat(Finish.CHROME)


func _hoist() -> void:
	coat(Finish.ENAMEL)
	for side: int in [-1, 1]:
		box(Vector3(side * .684, 1.11, -1.623), Vector3(.121, 1.747, .223), IRON)
		box(Vector3(side * .687, .271, -1.815), Vector3(.147, .142, .631), STEEL)
		tube(Vector3(side * .717, .753, -1.671), Vector3(side * .717, 1.738, -1.738), .076, HULL)
		box(Vector3(side * .871, 1.081, .731), Vector3(.373, .441, .437), RED)


func _axle(side: int) -> void:
	coat(Finish.PAINT)
	box(Vector3(side * 1.32, .759, .0), Vector3(.379, .491, 1.245), HULL, .125)
	coat(Finish.CHROME)
	for j: int in 3:
		box(Vector3(side * 1.514, .642 + j * .124, -.086), Vector3(.052, .043, .773), IRON, .013)


func _wheel(p: Vector3, side: int) -> void:
	coat(Finish.RUBBER)
	drum(p, .504, .405, TYRE, AXLE)
	var hub: Vector3 = p + Vector3.RIGHT * .196 * side
	coat(Finish.CHROME)
	drum(hub, .341, .118, CYLINDER, AXLE)
	coat(Finish.ENAMEL)
	drum(hub + Vector3.RIGHT * .061 * side, .282, .076, RED, AXLE)
	coat(Finish.CHROME)
	drum(hub + Vector3.RIGHT * .124 * side, .169, .145, IRON, AXLE)
	var rows: Array[PackedVector3Array] = []
	for rad: float in [.565, .592, .637]:
		var arc := PackedVector3Array()
		for j: int in 17:
			var a: float = (j / 16. - .5) * 3.02
			@warning_ignore("return_value_discarded")
			arc.append(p + Vector3(side * .248, rad * cos(a), rad * sin(a)))
		rows.append(arc)
	coat(Finish.PAINT)
	skin(rows, RED)
	pipe(rows[1], .042, RED)
	var inside := PackedVector3Array()
	for point: Vector3 in rows[2]:
		@warning_ignore("return_value_discarded")
		inside.append(point - Vector3(side * .462, 0., 0.))
	skin([inside, rows[2]], HULL)
