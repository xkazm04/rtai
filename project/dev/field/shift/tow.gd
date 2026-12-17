extends SumpKit01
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
	drum(Vector3(-.41, 1.367, -.307), .063, .011, JET)
	for i: int in 5:
		drum(Vector3(-.41, 1.029 + i * .041, -.307), .062, .013, COAL)
	_chassis()
	return finish()


func track() -> Mesh:
	box(Vector3.ZERO, Vector3(.327, .372, .829), COAL, .094)
	for i: int in range(-1, 2):
		drum(Vector3(0., 0., i * .368), .187, .333, NAVY, AXLE)
	return finish()


func roller() -> Mesh:
	drum(Vector3.ZERO, .141, .351, ASH, AXLE)
	drum(Vector3.ZERO, .111, .363, COAL, AXLE)
	drum(Vector3.ZERO, .062, .37, PLATE, AXLE)
	for s: float in [-1., 1.]:
		var center := Vector3(.184 * s, 0, 0)
		drum(center, .037, .017, BOLT, AXLE)
		for k: int in 6:
			var p := center + Vector3.UP.rotated(Vector3.RIGHT, TAU * k / 6.) * .088
			drum(p, .018, .011, ASH, AXLE)
	return finish()


func link() -> Mesh:
	box(Vector3.ZERO, Vector3(.331, .037, .095), ASH, .012)
	box(Vector3(0, .018, .003), Vector3(.26, .012, .038), NAVY, .006)
	drum(Vector3(0, -.007, -.043), .023, .34, COAL, AXLE)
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
		_side(x)
	_beacon()
	return finish()


func _chassis() -> void:
	studs(Vector3(0, .683, .647), .233, .096, BOLT, .012)
	for s: float in [-1., 1.]:
		var headlight := Vector3(.49 * s, .666, .631)
		studs(headlight, .079, .079, BOLT, .01)
		for j: int in 3:
			box(headlight + Vector3((j - 1.) * .043, 0, .006), Vector3(.009, .137, .009), INLAY)
		var bar_top := Vector3(.564 * s, .819, -.169)
		tube(bar_top, bar_top + Vector3.BACK * .41, .025, INLAY)
		for t: float in [0., .41]:
			drum(bar_top + Vector3.BACK * t, .034, .077, NAVY)
		var lamp := Vector3(.481 * s, .668, -.547)
		box(lamp, Vector3(.251, .151, .029), NAVY, .029)
		box(lamp - Vector3.BACK * .022, Vector3(.202, .097, .019), Color("ff3724"), .013)
		studs(lamp - Vector3.BACK * .022, .108, .058, BOLT, .009)
	for i: int in 4:
		box(Vector3(0., .511 + .059 * i, -.518), Vector3(.565, .037, .039), NAVY, .009)


func _side(s: float) -> void:
	var housing := Vector3(s * .422, .04, 0)
	drum(housing, .053, .037, ASH, AXLE)
	drum(housing, .025, .049, BOLT, AXLE)
	for k: int in 4:
		var rot := Basis(Vector3.RIGHT, k * PI / 2. + .776)
		drum(housing + rot.y * .07, .008, .033, COAL, AXLE)
	var flank := Vector3(s * .371, -.136, .0)
	tube(flank - Vector3.BACK * .226, flank + Vector3.BACK * .227, .009, PLATE)
	var seam := Vector3(s * .268, .221, -.019)
	tube(seam - Vector3.BACK * .217, seam + Vector3.BACK * .233, .007, PLATE)
	for j: int in 3:
		box(Vector3(.369 * s, -.017 + j * .034, -.178), Vector3(.017, .014, .093), COAL, .005)


func _beacon() -> void:
	var cap := Vector3(.085, .363, -.022)
	drum(cap + Vector3.UP * .051, .098, .031, HONEY)
	for k: int in 4:
		var b := Basis(Vector3.UP, k * PI * .5 + .678)
		drum(cap + b.z * .092 - Vector3.UP * .011, .009, .139, PLATE)
	var port := Vector3(.034, -.004, -.336)
	box(port, Vector3(.277, .153, .026), PLATE, .014)
	box(port - Vector3.BACK * .013, Vector3(.253, .121, .019), NAVY, .009)
	for i: int in 3:
		box(port + Vector3(-.081 + i * .081, 0, -.024), Vector3(.043, .048, .014), JADE, .006)
