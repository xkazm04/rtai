extends SumpKit01
## The mob's green felt straddles the cut between tavern and counting house.
## The high rollers leave their bone dice, scented drinks and bar tabs behind.
const FELT := Color("25584a")
const DAIS := Color("4a1a1b")
const CHEST := Color("97522b")


func table() -> Mesh:
	drum(Vector3.UP * .098, .467, .191, PLATE)
	drum(Vector3.UP * .142, .491, .074, INLAY)
	drum(Vector3.UP * .412, .196, .594, WOOD)
	drum(Vector3.UP * .451, .209, .191, BOTTLE)
	drum(Vector3.UP * .723, .539, .186, WOOD)
	drum(Vector3.UP * .797, .571, .093, INLAY)
	drum(Vector3.UP * .843, .533, .048, FELT)
	hoop(Vector3.UP * .866, .431, .012, INLAY, Basis.IDENTITY)
	decanter(Vector3(.181, .869, -.211), PATINA)
	_cards(Vector3(-.131, .873, .156), -.67)
	_chips(Vector3(.227, .869, .141), OXBLOOD, 5)
	_chips(Vector3(.106, .869, .296), IVORY, 2)
	_chips(Vector3(-.264, .869, -.111), VELVET, 3)
	return finish()


func _chips(p: Vector3, tone: Color, height: int) -> void:
	for i: int in height:
		drum(p + Vector3.UP * (.023 * i + .011), .067, .023, tone)
		drum(p + Vector3.UP * (.023 * i + .019), .068, .007, INLAY)
	drum(p + Vector3.UP * (.023 * height), .042, .006, IVORY)


func _cards(p: Vector3, yaw: float) -> void:
	for i: int in 3:
		var b := Basis(Vector3.UP, yaw + .266 * i)
		var center := p + Vector3(.052 * i, .008 * i, 0)
		box(center, Vector3(.124, .009, .196), SILK, .008, b)
		box(center + Vector3.UP * .006, Vector3(.093, .003, .163), OXBLOOD, .006, b)
		oval(center + Vector3.UP * .009, Vector3(.027, .003, .043), INLAY, b, 8)


func roulette() -> Mesh:
	var center := Vector3.ZERO
	drum(center, .55, .113, LEATHER)
	drum(center + Vector3.UP * .056, .457, .036, OXBLOOD)
	drum(center + Vector3.UP * .074, .386, .017, WOOD)
	for j: int in 28:
		var b := Basis(Vector3.UP, j * TAU / 28.)
		var p := center + b.z * .437 + Vector3.UP * .081
		var tint := OXBLOOD if j % 2 else JET
		box(p, Vector3(.095, .023, .123), tint, .009, b)
		box(p + b.x * .047, Vector3(.007, .031, .123), INLAY, .002, b)
		drum(p + Vector3.UP * .014, .013, .024, SILK)
	hoop(center + Vector3.UP * .059, .538, .042, INLAY, Basis.IDENTITY)
	hoop(center + Vector3.UP * .109, .36, .027, PLATE, Basis.IDENTITY)
	drum(center + Vector3.UP * .133, .157, .111, PLATE)
	drum(center + Vector3.UP * .222, .049, .204, INLAY)
	for k: int in 4:
		var b := Basis(Vector3.UP, k * PI * .5)
		tube(center + Vector3.UP * .293, center + Vector3.UP * .293 + b.z * .221, .027, INLAY)
		oval(center + Vector3.UP * .293 + b.z * .224, Vector3.ONE * .052, BRASS)
	oval(center + Vector3(.451, .137, .031), Vector3.ONE * .043, WHITE)
	return finish()


func house() -> Mesh:
	var p := Vector3(0., .572, 0.)
	box(p, Vector3(3.191, .996, 1.235), LEATHER, .182)
	box(p, Vector3(3.217, .076, 1.248), INLAY, .188)
	for k: int in 9:
		var x := .342 * (k - 4)
		oval(p + Vector3(x, .0, .614), Vector3(.081, .158, .024), PATINA)
		drum(p + Vector3(x, .01, .646), .046, .026, INLAY, FACE)
	p.y = 1.124
	box(p, Vector3(3.481, .166, 1.398), WOOD, .238)
	box(p, Vector3(3.507, .056, 1.431), INLAY, .241)
	box(p + Vector3.UP * .071, Vector3(3.336, .099, 1.269), FELT, .186)
	for row: int in 3:
		for col: int in 8:
			var spot := Vector3(.36 + .131 * col, 1.254, .147 * row - .049)
			box(spot, Vector3(.122, .017, .14), JET if (col + row) % 2 else OXBLOOD, .008)
			drum(spot + Vector3.UP * .011, .016, .014, SILK)
	lantern(Vector3(-1.392, 1.519, -.228), .171)
	for j: int in 6:
		_chips(Vector3(.367 + .151 * j, 1.246, .449), IVORY if j % 2 else CITRUS, 3 + j % 3)
	_cards(Vector3(.671, 1.249, -.353), .349)
	decanter(Vector3(1.37, 1.249, -.35), BOTTLE)
	return finish()


func manifest() -> Mesh:
	var p := Vector3(0, .271, 0)
	box(p, Vector3(2.428, .534, 1.108), WOOD, .113)
	box(p, Vector3(2.446, .078, 1.122), PLATE, .114)
	for k: int in 3:
		var pos := Vector3((k - 1) * .674, .962, .103)
		var b := Basis(Vector3.UP, (k - 1) * .12)
		box(pos, Vector3(.63, .826, .793), CHEST, .061, b)
		for s: float in [-1., 1.]:
			box(pos + b.x * s * .187, Vector3(.058, .843, .832), INLAY, .018, b)
		box(pos + b.z * .426, Vector3(.446, .289, .027), SILK, .019, b)
		for j: int in 4:
			box(
				pos + b.z * .446 + b.y * (j * .041 - .073), Vector3(.248, .018, .011), WOOD, .004, b
			)
		drum(pos + b.z * .463 + Vector3(.128, .049, 0), .077, .025, OXBLOOD, b * FACE)
	for j: int in 3:
		decanter(Vector3(-.634 + .179 * j, 1.389, .167), BOTTLE)
	lantern(Vector3(.684, 1.631, 0), .134)
	return finish()
