extends ShiftKit01
## The orange tug is carried on two tracks. The eye and hitch can turn in place.


func hull() -> Mesh:
	box(Vector3(0, .55, 0), Vector3(1.13, .446, 1.03), CITRUS, .11)
	box(Vector3(0, .45, 0), Vector3(1.38, .22, 1.13), COAL, .049)
	box(Vector3(0, .653, .41), Vector3(.88, .342, .409), HONEY, .064)
	box(Vector3(0, .679, .614), Vector3(.51, .251, .061), NAVY, .027)
	for i: int in 3:
		box(Vector3(0, .61 + i * .076, .65), Vector3(.44, .034, .027), ASH, .009)
	box(Vector3(0, .388, .57), Vector3(1.114, .207, .19), NAVY, .04)
	warning(Vector3(0, .382, .664), Vector2(.938, .164), 5)
	drum(Vector3(0, .39, .752), .115, .139, BOLT, FACE)
	drum(Vector3(0, .39, .811), .146, .083, HONEY, FACE)
	drum(Vector3(0, .39, .856), .092, .039, COAL, FACE)
	for side: int in [-1, 1]:
		var x: float = .49 * side
		box(Vector3(x, .646, 0), Vector3(.4, .305, 1.087), CITRUS, .05)
		box(Vector3(x, .666, .562), Vector3(.208, .223, .084), NAVY, .032)
		box(Vector3(x, .666, .611), Vector3(.127, .131, .044), GLINT, .018)
		var basis := Basis(Vector3.UP, PI * .5 * side)
		box(Vector3(.673 * side, .649, 0), Vector3(1.01, .229, .083), IVORY, .026, basis)
		for j: int in range(-1, 2):
			var b: Basis = basis * Basis(Vector3.BACK, -.39)
			box(Vector3(.723 * side, .644, j * .314), Vector3(.163, .221, .018), CITRUS, .01, b)
	drum(Vector3(-.41, .989, -.307), .054, .646, ASH)
	drum(Vector3(-.41, 1.314, -.307), .089, .104, COAL)
	drum(Vector3(-.41, .91, -.307), .081, .123, BOLT)
	return finish()


func track() -> Mesh:
	box(Vector3.ZERO, Vector3(.327, .394, .836), COAL, .123)
	for i: int in range(-1, 2):
		drum(Vector3(0., 0., i * .368), .2, .339, NAVY, AXLE)
		drum(Vector3(0., 0., i * .368), .122, .362, ASH, AXLE)
		drum(Vector3(0., 0., i * .368), .069, .385, COAL, AXLE)
	for side: int in [-1, 1]:
		for i: int in range(-3, 4):
			box(Vector3(0, side * .205, i * .115), Vector3(.323, .043, .095), ASH, .015)
		for i: int in range(-2, 3):
			var b := Basis(Vector3.RIGHT, side * PI * .5 + i * .541)
			var p: Vector3 = Vector3(0, 0, side * .358) + b * Vector3(0, .206, 0)
			box(p, Vector3(.323, .047, .097), ASH, .011, b)
	return finish()


func head() -> Mesh:
	box(Vector3.ZERO, Vector3(.745, .443, .665), CITRUS, .101)
	box(Vector3(0, .017, .288), Vector3(.683, .351, .138), NAVY, .061)
	box(Vector3(0, .021, .362), Vector3(.479, .095, .044), GLINT, .015)
	studs(Vector3(0, 0, .358), .261, .113, BOLT, .018)
	drum(Vector3(.085, .245, -.022), .128, .093, COAL)
	drum(Vector3(.085, .348, -.022), .093, .138, BRASS)
	drum(Vector3(.085, .353, -.022), .094, .068, GLINT)
	for x: int in [-1, 1]:
		drum(Vector3(x * .378, .04, 0), .119, .043, COAL, AXLE)
		drum(Vector3(x * .411, .04, 0), .086, .038, BOLT, AXLE)
	return finish()
