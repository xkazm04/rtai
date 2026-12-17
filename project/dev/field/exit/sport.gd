extends "res://dev/field/exit/chassis.gd"
## The two privateers share a wheelbase and chassis. Distinct aero kits
## and lamps keep the running order visible under changing street light.
enum Model { RIVET, WING, COMET }
const CYAN := Color("44ecff")
const ROSE := Color("fc3b83")


func sport(model: Model) -> void:
	if model == Model.COMET:
		_ducktail()
		_scoop()
	else:
		_wing()
	_badge(model)


func buckets(side: int) -> void:
	var pos := Vector3(.877 * side, .842, 2.447)
	coat(Finish.ENAMEL)
	box(pos, Vector3(1.038, .44, .155), BLACK, .073)
	for j: int in [-1, 1]:
		var p := pos + Vector3(j * .232, .0, .058)
		coat(Finish.CHROME)
		_ring(p, .207, .142, TRIM)
		coat(Finish.ENAMEL)
		_ring(p + Vector3.BACK * .063, .178, .076, BLACK)
		coat(Finish.SIGNAL)
		_ring(p + Vector3.BACK * .103, .154, .038, RED)
		coat(Finish.ENAMEL)
		_ring(p + Vector3.BACK * .128, .093, .027, Color("3a070d"))
		coat(Finish.SIGNAL)
		drum(p + Vector3.BACK * .147, .044, .017, RED, FACE)
		var vent := Vector3(side * .889 + j * .115, .292, 2.364)
		coat(Finish.CHROME)
		drum(vent, .113, .429, IRON, FACE)
		coat(Finish.RUBBER)
		drum(vent + Vector3.BACK * .217, .084, .013, BLACK, FACE)
		coat(Finish.SIGNAL)
		drum(vent + Vector3.BACK * .226, .048, .009, RED, FACE)


func _ducktail() -> void:
	var upper: Array[PackedVector3Array] = []
	var lower: Array[PackedVector3Array] = []
	var lip := PackedVector3Array()
	for i: int in range(-14, 15):
		var x: float = i * .106
		var u: float = absf(i / 14.)
		var h: float = 1.382 + .174 * pow(u, 2.)
		var z: float = 2.448 - .079 * u
		var point := Vector3(x, h, z)
		@warning_ignore("return_value_discarded")
		lip.append(point)
		var back := Vector3(x, 1.203 + .116 * u, 1.909)
		var high := Vector3(x, h - .087, 2.226)
		upper.append(PackedVector3Array([back, high, point]))
		lower.append(
			PackedVector3Array([point, point - Vector3.UP * .091, back - Vector3.UP * .087])
		)
	coat(Finish.PAINT)
	skin(upper, finish_color)
	coat(Finish.ENAMEL)
	skin(lower, DARK)
	_surface.set_uv2(Vector2(15., 0.))
	pipe(lip, .027, CYAN)
	for side: int in [-1, 1]:
		var edge := upper[0 if side == -1 else -1]
		coat(Finish.CHROME)
		pipe(edge, .027, STEEL)
		for j: int in 3:
			var p := Vector3(side * (.313 + j * .138), .197, 2.131)
			coat(Finish.ENAMEL)
			box(p, Vector3(.034, .252, .787), BLACK, .013, Basis(Vector3.RIGHT, -.167))


func _scoop() -> void:
	var shell := PackedVector3Array()
	var rows: Array[PackedVector3Array] = []
	for j: int in 10:
		var z: float = -.509 + j * .091
		var h: float = cabin(z) - .037
		var row := PackedVector3Array()
		for i: int in range(-8, 9):
			var x: float = i * .056
			var height: float = .253 * pow(1. - j / 10., .57) * (1. - pow(i / 8., 4.))
			@warning_ignore("return_value_discarded")
			row.append(Vector3(x, h + height, z))
		rows.append(row)
		@warning_ignore("return_value_discarded")
		shell.append(row[8])
	coat(Finish.ENAMEL)
	skin(rows, BLACK, false, true)
	box(Vector3(0, 1.729, -.49), Vector3(.747, .197, .061), DARK, .021)
	_surface.set_uv2(Vector2(15., 0.))
	pipe(rows[0], .022, CYAN)
	pipe(shell, .014, CYAN)
	for side: int in [-1, 1]:
		var p := Vector3(side * 1.287, .379, .0)
		coat(Finish.PAINT)
		box(p, Vector3(.274, .164, 1.871), finish_color, .077)
		_surface.set_uv2(Vector2(15., 0.))
		box(p + Vector3.RIGHT * side * .136, Vector3(.059, .047, 1.81), CYAN, .016)


func _wing() -> void:
	coat(Finish.ENAMEL)
	for dir: int in [-1, 1]:
		box(Vector3(.892 * dir, 1.456, 2.098), Vector3(.073, .612, .279), BLACK, .027)
		box(Vector3(1.48 * dir, 1.751, 2.115), Vector3(.037, .271, .588), finish_color, .018)
		for i: int in 2:
			var p := Vector3(1.496 * dir, 1.774, 1.996 + i * .197)
			_surface.set_uv2(Vector2(15., 0.))
			box(p, Vector3(.021, .164, .061), ROSE, .008, Basis(Vector3.RIGHT, -.424))
		coat(Finish.ENAMEL)
	box(
		Vector3(0, 1.744, 2.094), Vector3(2.97, .087, .462), BLACK, .04, Basis(Vector3.RIGHT, -.124)
	)
	coat(Finish.PAINT)
	box(
		Vector3(0, 1.746, 2.021),
		Vector3(2.89, .067, .218),
		finish_color,
		.021,
		Basis(Vector3.RIGHT, -.124)
	)
	coat(Finish.SIGNAL)
	box(Vector3(0, 1.778, 2.31), Vector3(2.831, .027, .058), RED, .018)


func _badge(model: Model) -> void:
	coat(Finish.ENAMEL)
	var center := Vector3(.0, .839, 2.489)
	box(center, Vector3(.647, .292, .128), BLACK, .059)
	_surface.set_uv2(Vector2(15., 0.))
	var comet: bool = model == Model.COMET
	var line: PackedVector3Array
	if comet:
		line = [Vector3(-.25, .017, .0), Vector3(.0, -.071, .0), Vector3(.25, .017, .0)]
	else:
		line = [
			Vector3(-.179, -.038, .0),
			Vector3(-.073, .067, .0),
			Vector3(.0, -.039, .0),
			Vector3(.073, .067, .0),
			Vector3(.179, -.038, .0)
		]
	for j: int in line.size():
		line[j] += center + Vector3.BACK * .071
	pipe(line, .018, CYAN if comet else ROSE)


func _ring(p: Vector3, radius: float, thickness: float, tint: Color) -> void:
	const Z: Array[float] = [.5, .5, .317, -.5]
	const R: Array[float] = [.018, .956, 1., 1.]
	var rings: Array[PackedVector3Array] = []
	for j: int in 4:
		var rim := PackedVector3Array()
		var z: float = thickness * Z[j]
		var r: float = radius * R[j]
		for k: int in 24:
			var a: float = TAU * k / 24.
			@warning_ignore("return_value_discarded")
			rim.append(p + Vector3(sin(a) * r, cos(a) * r, z))
		rings.append(rim)
	skin(rings, tint, true)
