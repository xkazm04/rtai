extends "res://dev/field/exit/loft.gd"
## Bent glass signs project over the footpath on angle brackets. The
## luminous core and the rolled metal lip share the storefront material.
const CYAN := Color("40ceff")
const CORAL := Color("ff3065")
const AMBER := Color("ffaf48")
const WHITE := Color("ffe6bc")
const TEAL := Color("39ebb4")
const CABINET := Color("181528")


func build(style: int, side: int) -> Mesh:
	coat(Finish.PAINT)
	for dy: int in [-1, 1]:
		var sill := Vector3(.911 * side, dy * 1.371, -.17)
		tube(sill, sill + Vector3(3.05 * side, 0., 0.), .082, IRON)
		tube(sill, sill + Vector3(3.21 * side, .794 * dy, .0), .052, STEEL)
	var ring := PackedVector3Array()
	for i: int in 33:
		var a: float = i * TAU / 32.
		@warning_ignore("return_value_discarded")
		ring.append(Vector3(1.412 * cos(a), 1.762 * sin(a), .024))
	drum(Vector3(.0, .0, -.196), 1.517, .329, CABINET, FACE)
	pipe(ring, .149, IRON)
	pipe(ring, .121, CABINET)
	match style:
		0:
			_martini()
		1:
			_heart()
		2:
			_key()
		3:
			_vinyl()
	_surface.set_uv2(Vector2(2., 0.))
	for j: int in 24:
		var a: float = j * TAU / 24.
		oval(
			Vector3(1.41 * cos(a), 1.76 * sin(a), .163),
			Vector3.ONE * .065,
			AMBER if j % 2 else WHITE,
			6
		)
	return finish()


func _light(points: PackedVector2Array, tint: Color, width: float = .052) -> void:
	var shape := PackedVector3Array()
	for p: Vector2 in points:
		@warning_ignore("return_value_discarded")
		shape.append(Vector3(p.x, p.y, .154))
	_surface.set_uv2(Vector2(7., 0.))
	pipe(shape, width, tint)


func _martini() -> void:
	_light([Vector2(-.951, .679), Vector2(.0, -.328), Vector2(.951, .679)], CYAN)
	_light([Vector2(-.914, .747), Vector2(.914, .747)], CYAN)
	_light([Vector2(.0, -.33), Vector2(.0, -1.073)], CYAN)
	_light([Vector2(-.487, -1.094), Vector2(.487, -1.094)], CYAN)
	_light(
		[Vector2(-.518, .452), Vector2(.0, -.107), Vector2(.518, .452), Vector2(-.518, .452)],
		CORAL,
		.082
	)
	_light([Vector2(-.313, .291), Vector2(.438, 1.172)], WHITE, .028)
	oval(Vector3(.214, .936, .166), Vector3.ONE * .133, TEAL, 8)


func _heart() -> void:
	var path := PackedVector2Array()
	for j: int in 37:
		var a: float = TAU * j / 36.
		var y: float = 13. * cos(a) - 5. * cos(2. * a) - 2. * cos(3. * a) - cos(4. * a)
		@warning_ignore("return_value_discarded")
		path.append(Vector2(1.071 * sin(a) * sin(a) * sin(a), .066 * y + .183))
	_light(path, CORAL, .096)
	_light(
		[Vector2(-.896, -1.089), Vector2(-.141, -.063), Vector2(-.273, .091), Vector2(.896, 1.117)],
		WHITE
	)
	_light([Vector2(.653, 1.086), Vector2(.907, 1.124), Vector2(.842, .816)], AMBER)


func _key() -> void:
	_light(
		[Vector2(-.467, -.682), Vector2(-.467, .843), Vector2(.677, 1.147), Vector2(.677, -.283)],
		TEAL,
		.079
	)
	_light([Vector2(-.467, .56), Vector2(.677, .861)], TEAL, .065)
	for point: Vector3 in [Vector3(-.727, -.706, .17), Vector3(.442, -.361, .17)]:
		oval(point, Vector3(.328, .232, .057), CORAL, 10, Basis(Vector3.BACK, .368))
	_light([Vector2(-.052, -1.002), Vector2(.27, -1.128), Vector2(.691, -.934)], AMBER)


func _vinyl() -> void:
	for j: int in 4:
		var ring := PackedVector2Array()
		var radius: float = .268 + j * .243
		for i: int in 33:
			var a: float = TAU * i / 32.
			@warning_ignore("return_value_discarded")
			ring.append(Vector2.from_angle(a) * radius)
		_light(ring, AMBER if j == 0 else CYAN, .067 if j == 0 else .03)
	_light([Vector2(.938, 1.089), Vector2(.453, .639), Vector2(.32, -.331)], CORAL, .066)
	_light([Vector2(.153, -.451), Vector2(.379, -.231)], WHITE, .085)
