extends SumpKit01
## Bending at the waist brings the collar into view. The bottle and glasses
## stay vertical on a separate pivot between both hands.


func platter() -> Mesh:
	var tray := Vector3.ZERO
	drum(tray, .37, .04, INLAY)
	drum(tray + Vector3.UP * .021, .348, .016, BRASS)
	drum(tray + Vector3.UP * .029, .328, .006, PATINA)
	hoop(tray + Vector3.UP * .02, .354, .011, BRASS, Basis.IDENTITY)
	hoop(tray - Vector3.UP * .014, .367, .009, PLATE, Basis.IDENTITY)
	for k: int in 20:
		var b := Basis(Vector3.UP, k * TAU / 20.)
		drum(tray + b.z * .37, .014, .007, INLAY, b * FACE)
	return finish()


func carafe() -> Mesh:
	var tray := Vector3.ZERO
	var flask := Vector3(-.121, .173, .159)
	drum(flask - Vector3.UP * .119, .108, .044, INLAY)
	oval(flask, Vector3(.133, .169, .133), HONEY)
	drum(flask + Vector3.UP * .15, .051, .23, INLAY)
	drum(flask + Vector3.UP * .261, .061, .048, GLINT)
	hoop(flask, .119, .012, INLAY, Basis.IDENTITY)
	hoop(flask + Vector3.UP * .097, .106, .009, GLINT, Basis.IDENTITY)
	for i: int in 10:
		var b := Basis(Vector3.UP, TAU * i / 10.)
		oval(flask + b.z * .126, Vector3(.009, .058, .009), LANTERN, b, 6)
	for i: int in 2:
		var pos := tray + Vector3(.137, .102, .094 - i * .248)
		drum(pos, .059, .143, PATINA)
		drum(pos + Vector3.UP * .079, .061, .016, LANTERN)
		drum(pos + Vector3.UP * .065, .064, .017, INLAY)
		drum(pos - Vector3.UP * .055, .061, .018, BRASS)
		for j: int in 6:
			var b := Basis(Vector3.UP, j * TAU / 6.)
			oval(pos + b.z * .059, Vector3(.013, .024, .004), INLAY, b, 6)
	return finish()


func collar() -> Mesh:
	hoop(Vector3.UP * .041, .134, .015, INLAY, Basis.IDENTITY)
	hoop(Vector3.DOWN * .041, .134, .015, INLAY, Basis.IDENTITY)
	for k: int in 24:
		var b := Basis(Vector3.UP, k * TAU / 24.)
		box(b.z * .135, Vector3(.037, .081, .017), BOTTLE, .006, b)
	for i: int in 12:
		var b := Basis(Vector3.UP, TAU * i / 12.)
		var p := b.z * .15
		drum(p, .016, .016, BRASS, b * FACE)
		box(p + Vector3.UP * .033, Vector3(.039, .017, .024), INLAY, .007, b)
	drum(Vector3(0., 0., .144), .052, .049, BRASS, FACE)
	drum(Vector3(0., 0., .17), .041, .014, LANTERN, FACE)
	hoop(Vector3.ZERO, .139, .016, INLAY, Basis.IDENTITY)
	drum(Vector3(0, 0, -.149), .061, .051, LANTERN, FACE)
	drum(Vector3(0, 0, -.176), .024, .012, OXBLOOD, FACE)
	return finish()


func irons() -> Mesh:
	for side: float in [-1., 1.]:
		var foot := Vector3(.143 * side, 0, .141 * side)
		hoop(foot + Vector3.UP * .166, .089, .029, INLAY, Basis.IDENTITY)
	for j: int in 11:
		var u: float = j / 10.
		var a := Vector3(-.144, .158, -.141)
		var m := Vector3(-.071, -.116, .162)
		var b := Vector3(.143, .158, .147)
		var p := a.lerp(m, u).lerp(m.lerp(b, u), u)
		var turn := Basis(Vector3.UP, -.815) * Basis(Vector3.RIGHT, 1.31 if j % 2 else .157)
		hoop(p, .026, .007, PLATE if j % 3 else INLAY, turn * FACE)
	return finish()


func pipe() -> Mesh:
	drum(Vector3(0, .164, 0), .263, .324, PLATE)
	oval(Vector3(0, .452, 0), Vector3(.242, .296, .242), LILAC)
	for i: int in 6:
		var d := Vector3.BACK.rotated(Vector3.UP, TAU * i / 6.)
		arc(
			d * .091 + Vector3.UP * .232,
			d * .451 + Vector3.UP * .491,
			d * .062 + Vector3.UP * .738,
			.021,
			INLAY
		)
	drum(Vector3(0, .818, 0), .072, .454, INLAY)
	drum(Vector3(0, 1.057, 0), .152, .136, LEATHER)
	drum(Vector3(0, 1.119, 0), .127, .042, LILAC)
	arc(Vector3(.0, .743, 0.), Vector3(.712, .792, .409), Vector3(.537, 1.294, .456), .037, JET)
	return finish()
