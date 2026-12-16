class_name RelayGauntlet02
extends RelayPaint02
## Rivet's worn two-jaw clamp. Local X runs from the wrist toward the grip,
## local Z points through the four studs on the exposed service plate.

const IVORY := Color("ebd5b9")
const COPPER := Color("a35436")
const BONE := Color("ffe6be")
const OXIDE := Color("b33c1c")
const SOCKET := Color("332e3a")
const JAW := Color("ad9ca0")


func palm() -> ArrayMesh:
	# Leave the round wrist hub independent of the angular cheek block.
	var p := Vector3.RIGHT * .063
	tube(Vector3.ZERO, p, .021, SOCKET)
	drum(Vector3.ZERO, .039, .061, NAVY, FACE)
	drum(Vector3.ZERO, .034, .069, IVORY, FACE)
	drum(Vector3.BACK * .034, .023, .009, COPPER, FACE)
	drum(Vector3.BACK * .038, .018, .009, SOCKET, FACE)
	drum(Vector3.BACK * .041, .014, .007, CHROME, FACE)
	hex_head(Vector3.BACK * .045, .008, FACE)
	box(p, Vector3(.073, .092, .064), SOCKET, .011)
	box(p + Vector3.BACK * .012, Vector3(.069, .088, .057), COPPER, .009)
	box(p + Vector3.BACK * .022, Vector3(.067, .084, .045), IVORY, .008)
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			var stud := p + Vector3(.022 * x, .029 * y, .045)
			drum(stud, .0084, .002, COPPER, FACE)
			hex_head(stud + Vector3.BACK * .002, .0067, FACE)
	_scuffs(p + Vector3.BACK * .045)
	return finish()


func _scuffs(p: Vector3) -> void:
	for i: int in 10:
		var s := -1. if i % 2 else 1.
		var at := p + Vector3(.025 * sin(i * 9.15), s * (.034 + .004 * sin(i * 1.7)), 0)
		var stain := COPPER if i % 3 else BONE
		panel(at, Vector3(.003, .004, 0), Vector3(-.001, .001, 0), stain)


func jaw() -> ArrayMesh:
	# A bent flange, a dark pad, and a tiny line of polished exposed metal.
	var a := Vector3(-.009, -.002, 0)
	var b := Vector3(.039, .032, 0)
	var c := Vector3(.098, -.001, 0)
	_flange(a, b, .044)
	_flange(b, c, .036)
	var axis := Basis(Vector3.BACK, -.51)
	var end := (b + c) * .5
	box(end - axis.y * .018, Vector3(.065, .008, .047), SOCKET, .003, axis)
	box(end - axis.y * .022, Vector3(.063, .003, .042), CHROME, .001, axis)
	for i: int in 4:
		var z := i * .012 - .018
		box(end - axis.y * .023 + Vector3.BACK * z, Vector3(.054, .003, .004), SLATE, .001, axis)
	drum(Vector3.ZERO, .023, .061, SLATE, FACE)
	drum(b + Vector3.BACK * .013, .019, .027, JAW, FACE)
	hex_head(b + Vector3.BACK * .027, .006, FACE)
	return finish()


func _flange(a: Vector3, b: Vector3, h: float) -> void:
	var rot := Basis(Vector3.BACK, atan2(b.y - a.y, b.x - a.x))
	var mid := (a + b) * .5
	var len := a.distance_to(b)
	box(mid, Vector3(len + .013, h, .047), SOCKET, .007, rot)
	box(mid + Vector3.BACK * .003, Vector3(len + .009, h - .003, .046), COPPER, .006, rot)
	box(mid + Vector3.BACK * .005, Vector3(len + .006, h - .006, .046), JAW, .005, rot)
	box(mid + rot.y * (h * .5 - .004), Vector3(len, .006, .034), IVORY, .002, rot)
	box(
		mid + Vector3.BACK * .028 + rot.y * (h * .5 - .007),
		Vector3(len * .86, .002, .001),
		BONE,
		.001,
		rot
	)


func forearm() -> ArrayMesh:
	# The cuff is a cut-down version of the red and black neck insulation.
	drum(Vector3.DOWN * .125, .026, .267, NAVY)
	drum(Vector3.DOWN * .062, .031, .072, CHROME)
	drum(Vector3.DOWN * .13, .045, .086, SLATE)
	drum(Vector3.DOWN * .126, .048, .077, IVORY)
	drum(Vector3.DOWN * .112, .05, .024, SOCKET)
	drum(Vector3.DOWN * .112, .051, .016, TEAL)
	hoop(Vector3.DOWN * .112, .05, .006, MINT)
	drum(Vector3.DOWN * .068, .043, .039, SOCKET)
	for i: int in 12:
		var rot := Basis(Vector3.UP, i * TAU / 12.)
		var p := Vector3.DOWN * .068 + rot.z * .042
		box(p, Vector3(.009, .036, .004), OXIDE, .001, rot * Basis(Vector3.BACK, -.39))
	box(Vector3.DOWN * .219, Vector3(.082, .112, .081), SOCKET, .016)
	box(Vector3.DOWN * .216, Vector3(.08, .098, .086), IVORY, .015)
	for x: float in [-1., 1.]:
		var stud := Vector3(.025 * x, -.183, .043)
		hex_head(stud, .006, FACE)
	return finish()


func upper() -> ArrayMesh:
	drum(Vector3.DOWN * .174, .039, .35, SOCKET)
	drum(Vector3.DOWN * .169, .047, .273, IVORY)
	drum(Vector3.ZERO, .06, .098, NAVY, AXLE)
	drum(Vector3.ZERO, .05, .102, IVORY, AXLE)
	return finish()
