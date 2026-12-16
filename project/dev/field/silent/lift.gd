extends SilentArt06
## Orange cargo lift and the staggered blue service trunk on the crane apron.


func block(size: Vector2) -> Mesh:
	var width: float = size.x
	var depth: float = size.y
	box(Vector3(0., 2.71, 0.), Vector3(width, 5.51, depth), BOLT, .091)
	box(Vector3(0., 2.1, 0.), Vector3(width + .01, 4.234, depth + .024), HULL, .067)
	box(Vector3(0., .291, 0.), Vector3(width + .025, .59, depth + .064), ASH, .062)
	box(Vector3(0., .609, 0.), Vector3(width + .028, .123, depth + .076), SAFETY, .04)
	box(Vector3(0., 5.431, 0.), Vector3(width + .13, .273, depth + .157), HULL, .081)
	_rail(Vector3(0., 5.552, depth * .5 - .164), width)
	var front := Vector3(.0, 0., depth * .5)
	for i: int in range(-2, 3):
		_panel(front + Vector3(i * width * .2, .0, 0.), width * .2)
	_door(front)
	_conduit(front)
	return finish()


func _panel(p: Vector3, w: float) -> void:
	box(p + Vector3(-w * .5, 2.619, .025), Vector3(.019, 5.236, .028), ASH, .007)
	box(p + Vector3(.0, 4.211, .056), Vector3(w, .044, .059), ASH, .009)
	for i: int in [-1, 1]:
		var pin := p + Vector3(i * (w * .5 - .123), .0, .068)
		for y: float in [.229, 1.495, 2.916, 4.018, 4.347, 5.112]:
			drum(pin + Vector3.UP * y, .038, .024, NAVY, FACE)


func _door(at: Vector3) -> void:
	var p := at + Vector3(.0, 1.511, .082)
	box(p, Vector3(3.229, 3.051, .174), COAL, .102)
	box(p + Vector3(.0, .0, .108), Vector3(3.011, 2.954, .221), SAFETY, .084)
	box(p + Vector3(.0, -.013, .228), Vector3(2.612, 2.684, .099), BRASS, .088)
	box(p + Vector3(.0, .0, .274), Vector3(2.567, 2.658, .014), COAL, .024)
	for i: int in [-1, 1]:
		box(p + Vector3(1.158 * i, .0, .294), Vector3(.069, 2.209, .011), AQUA, .013)
	studs(p + Vector3(.0, .0, .214), Vector2(1.415, 1.351), COAL, .068)
	_lamp(p + Vector3(.0, 1.932, .111))


func leaf() -> Mesh:
	var p := Vector3(.0, 1.511, .082)
	box(p + Vector3(.0, .067, .339), Vector3(2.478, 2.422, .089), TANGERINE, .136)
	box(p + Vector3(.0, .056, .404), Vector3(1.924, 1.945, .041), ORANGE, .097)
	box(p + Vector3(.0, .056, .427), Vector3(1.857, 1.861, .028), TANGERINE, .104)
	_ribs(p)
	for u: int in [-1, 1]:
		for v: int in [-1, 1]:
			var q := p + Vector3(.95 * u, 1.024 * v + .08, .438)
			box(q, Vector3(.296, .186, .06), BRASS, .036)
			drum(q + Vector3(.0, .0, .044), .061, .071, NAVY, FACE)
	box(p + Vector3(0., -1.189, .436), Vector3(2.54, .401, .081), NAVY, .044)
	stripe(p + Vector3(.0, -1.192, .49), 6, .384, .42, LEMON)
	return finish()


func _ribs(p: Vector3) -> void:
	for side: int in [-1, 1]:
		var edge := p + Vector3(.647 * side, .032, .455)
		box(edge, Vector3(.038, 1.142, .023), BRASS, .009)
		box(edge + Vector3.RIGHT * .034, Vector3(.037, 1.108, .027), SAFETY, .009)
		for y: int in [-1, 1]:
			var q: Vector3 = edge + Vector3(.116 * side, .686 * y, .0)
			var angle := Basis(Vector3.BACK, .745 * side * y)
			box(q, Vector3(.392, .047, .035), BRASS, .008, angle)
			box(q + Vector3(0., .045, .0), Vector3(.351, .039, .026), SAFETY, .007, angle)
			drum(q + Vector3(-.263 * side, .064 * y, .0), .041, .04, BRASS, FACE)
		box(p + Vector3(.0, .031 + side * .558, .451), Vector3(1.283, .04, .024), BRASS, .011)


func _lamp(p: Vector3) -> void:
	box(p, Vector3(1.738, .393, .319), COAL, .082)
	box(p + Vector3(.0, .0, .18), Vector3(1.593, .258, .139), SAFETY, .041)
	box(p + Vector3(.0, .0, .272), Vector3(1.416, .165, .074), SHINE, .025)


func _rail(p: Vector3, length: float) -> void:
	for i: int in 7:
		var q := p + Vector3((i - 3) * length * .16, .0, 0.)
		box(q + Vector3.UP * .562, Vector3(.114, 1.125, .134), SAFETY, .029)
		box(q + Vector3.UP * .104, Vector3(.268, .208, .204), ASH, .044)
	for y: float in [.62, 1.115]:
		box(p + Vector3.UP * y, Vector3(length, .119, .118), LEMON, .036)


func _conduit(p: Vector3) -> void:
	for d: int in [-1, 1]:
		var u: Vector3 = p + Vector3(3.17 * d, .0, .244)
		for k: int in 3:
			var line := u + Vector3((k - 1) * .172, .0, .0)
			drum(line + Vector3.UP * 2.942, .07, 5.861, NAVY)
			for y: float in [.282, 2.72, 3.13, 5.052]:
				drum(line + Vector3.UP * y, .091, .077, SAFETY)
		box(u + Vector3.UP * 1.35, Vector3(.775, 1.036, .466), ASH, .076)
		box(u + Vector3(0., 1.35, .245), Vector3(.684, .904, .154), HULL, .062)
		box(u + Vector3(0., 1.519, .346), Vector3(.27, .317, .053), BRASS, .031)
		box(u + Vector3(0., 1.519, .38), Vector3(.213, .247, .043), SAFETY, .025)


func shaft(size: Vector2) -> Mesh:
	var p := Vector3(.71, 0., size.y * .5)
	box(p + Vector3(.0, 1.131, -.492), Vector3(3.661, 2.316, .171), COAL, .024)
	for i: int in 6:
		var o := Vector3(.0, .0, -.123 * i)
		box(
			p + o + Vector3.UP * (.017 + .063 * i),
			Vector3(3.19, .078, .132),
			Color("21c2c8") if i % 2 == 0 else DEEP,
			.024
		)
		for d: int in [-1, 1]:
			box(
				p + o + Vector3(d * (1.747 - i * .059), 1.103, .0),
				Vector3(.067, 2.219, .096),
				Color("24c2d1") if i % 2 == 0 else GLASS,
				.017
			)
	for d: int in [-1, 1]:
		var post := p + Vector3(1.945 * d, 1.144, -.235)
		box(post, Vector3(.526, 2.364, 1.214), DEEP, .081)
		box(post + Vector3(0., -.019, .611), Vector3(.325, 2.085, .087), SKY, .046)
	for i: int in 9:
		box(p + Vector3((i - 4) * .264, 1.731, .268), Vector3(.218, .146, .173), LAZER, .018)
	_pipe(p)
	return finish()


func _pipe(p: Vector3) -> void:
	var top := p + Vector3(-.292, 2.845, -.163)
	box(top, Vector3(5.263, 1.389, 1.854), SKY, .226)
	for i: int in 5:
		var band := top + Vector3(1.059 * (i - 2), .0, .0)
		box(band, Vector3(.1, 1.421, 1.884), ASH, .069)
		box(band + Vector3(0., .0, .943), Vector3(.103, .57, .042), SAFETY, .018)
	var leg := p + Vector3(-2.898, 1.267, .0)
	box(leg, Vector3(1.191, 2.54, 1.662), SKY, .16)
	box(
		leg + Vector3(.118, 1.319, -.096),
		Vector3(1.264, 1.56, 1.751),
		SKY,
		.196,
		Basis(Vector3.BACK, -.49)
	)
	for h: float in [.43, 1.83]:
		box(leg + Vector3.UP * (h - 1.26), Vector3(1.249, .137, 1.735), ASH, .037)
