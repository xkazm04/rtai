extends "res://dev/field/shift/tailor.gd"
## A worn bar uniform with crossed straps and brass buttons. Arms bend around
## the tray. Its spiral handle is balanced halfway between the palms.


func shirt() -> Mesh:
	var profile: Array[Vector4] = [
		Vector4(-.064, .197, .128, -.011),
		Vector4(.039, .204, .139, -.006),
		Vector4(.099, .191, .129, .001),
		Vector4(.277, .221, .142, .037),
		Vector4(.426, .248, .16, .053),
		Vector4(.478, .249, .139, .059),
		Vector4(.514, .213, .122, .073),
		Vector4(.558, .122, .105, .094),
		Vector4(.577, .097, .097, .108)
	]
	loft(Vector3.ZERO, Basis.IDENTITY, profile, LINEN, .027)
	var vest: Array[Vector4] = [
		Vector4(-.044, .207, .141, -.004),
		Vector4(.097, .205, .152, .003),
		Vector4(.288, .236, .153, .037),
		Vector4(.397, .258, .167, .051),
		Vector4(.439, .237, .178, .057)
	]
	loft(Vector3.ZERO, Basis.IDENTITY, vest, APRON, .014)
	oval(Vector3(0, .343, .094), Vector3(.228, .176, .142), APRON, Basis.IDENTITY, 18)
	oval(Vector3(0, .036, .0), Vector3(.228, .051, .157), LEATHER, Basis.IDENTITY, 20)
	sleeve(Vector3(0, .447, .053), Vector3(0, .811, .211), SKIN, [.117, .076, .073, .085, .097])
	sleeve(Vector3(0, .501, .073), Vector3(0, .593, .128), CUFF, [.173, .157, .128])
	for s: float in [-1., 1.]:
		_straps(s)
	for k: int in 4:
		var button := Vector3(0, .432 - k * .08, .231 - k * k * .0066)
		drum(button, .017, .031, INLAY, FACE)
		drum(button + Vector3.BACK * .019, .008, .016, SEAM, FACE)
	_braid()
	return finish()


func _straps(s: float) -> void:
	var shoulder := Vector3(.149 * s, .523, .056)
	arc(shoulder, Vector3(.149 * s, .577, .194), Vector3(.127 * s, .416, .209), .026, SEAM)
	arc(shoulder, Vector3(.167 * s, .538, -.129), Vector3(.132 * s, .39, -.101), .025, APRON)
	arc(
		Vector3(.132 * s, .39, -.101),
		Vector3(.011 * s, .255, -.137),
		Vector3(-.121 * s, .034, -.122),
		.024,
		APRON
	)
	drum(Vector3(.131 * s, .397, .217), .019, .013, BRASS, FACE)
	drum(Vector3(.104 * s, .074, -.134), .018, .021, INLAY, FACE)
	var knot := Vector3(.012 * s, .06, -.149)
	var rot := Basis(Vector3.BACK, s * .347)
	oval(knot + Vector3(.047 * s, 0., 0.), Vector3(.072, .037, .039), SEAM, rot)
	arc(knot, Vector3(.047 * s, .033, -.193), Vector3(.097 * s, -.113, -.188), .017, APRON)


func upper(s: float) -> Mesh:
	var shoulder := Vector3(.231 * s, .445, .053)
	var elbow := Vector3(.302 * s, .159, .124)
	oval(shoulder, Vector3(.097, .097, .118), LINEN, Basis.IDENTITY, 16)
	sleeve(shoulder, elbow, LINEN, [.09, .104, .094, .084, .085, .072, .062])
	sleeve(
		shoulder.lerp(elbow, .65), shoulder.lerp(elbow, .939), CUFF, [.092, .096, .091, .092, .081]
	)
	var axis := Basis(Quaternion(Vector3.UP, shoulder.direction_to(elbow)))
	for t: float in [.671, .779, .924]:
		hoop(shoulder.lerp(elbow, t), .091, .0043, SEAM if t > .7 else INLAY, axis)
	var pin := shoulder.lerp(elbow, .843) + axis.x * .09 * s
	drum(pin, .021, .021, INLAY, axis * AXLE)
	drum(pin + axis.x * .011 * s, .011, .011, APRON, axis * AXLE)
	return finish()


func lower(s: float) -> Mesh:
	var elbow := Vector3(.302 * s, .159, .124)
	var palm := Vector3(.294 * s, .222, .474)
	sleeve(elbow, palm, SKIN, [.062, .066, .056, .046, .039, .037])
	oval(elbow, Vector3(.065, .067, .067), SKIN)
	_tally(elbow, palm, s)
	sleeve(elbow.lerp(palm, .685), elbow.lerp(palm, .796), INLAY, [.053, .052])
	oval(palm, Vector3(.047, .031, .064), LIGHT)
	for j: int in 4:
		var p := palm + Vector3((j - 1.5) * .021 * s, .014, .032)
		var rot := Basis(Vector3.RIGHT, -.111 + j * .022)
		oval(p + Vector3(0., -.001, .041), Vector3(.012, .012, .046 - .003 * j), LIGHT, rot, 8)
	oval(palm + Vector3(-.048 * s, .019, .016), Vector3(.021, .017, .041), LIGHT)
	return finish()


func shoes() -> Mesh:
	var kilt: Array[Vector4] = [
		Vector4(.513, .278, .215, .032),
		Vector4(.532, .28, .218, .032),
		Vector4(.578, .266, .202, .028),
		Vector4(.731, .258, .174, .019),
		Vector4(.826, .238, .162, .003),
		Vector4(.897, .204, .139, .006),
		Vector4(.941, .201, .133, .008)
	]
	loft(Vector3.ZERO, Basis.IDENTITY, kilt, APRON, .03)
	var trim: Array[Vector4] = [Vector4(.511, .283, .221, .032), Vector4(.538, .284, .222, .032)]
	loft(Vector3.ZERO, Basis.IDENTITY, trim, SEAM, .03)
	oval(Vector3(0, .901, .007), Vector3(.221, .068, .151), LEATHER, Basis.IDENTITY, 16)
	for side: float in [-1., 1.]:
		var foot := Vector3(.143 * side, 0, .141 * side)
		var knee := Vector3(.137 * side, .462, foot.z * .576 + .06)
		var ankle := foot + Vector3.UP * .13
		sleeve(Vector3(.115 * side, .753, 0), knee, BOOT, [.11, .102, .091, .087])
		oval(knee, Vector3(.082, .092, .088), BOOT)
		sleeve(knee, ankle, BOOT, [.08, .089, .092, .079, .065, .061])
		sleeve(knee.lerp(ankle, .705), ankle, LEATHER, [.071, .074, .073, .062])
		oval(foot + Vector3(0, .051, .063), Vector3(.091, .059, .172), JET, Basis.IDENTITY, 14)
		oval(foot + Vector3(0, .09, .024), Vector3(.086, .08, .113), LEATHER, Basis.IDENTITY, 14)
		box(foot + Vector3(0, .123, .104), Vector3(.101, .028, .034), INLAY, .012)
	return finish()


# Four ink bars below the cuff repeat the wheel of the four witnesses.
func _tally(elbow: Vector3, palm: Vector3, s: float) -> void:
	var basis := Basis(Quaternion(Vector3.UP, elbow.direction_to(palm)))
	for i: int in 4:
		var t := .234 + .0343 * i
		var p := elbow.lerp(palm, t) + basis.x * s * (.073 - t * .034)
		var b := basis * Basis(Vector3.RIGHT, -.261)
		oval(p, Vector3(.0038, .004, .022 if i == 2 else .018), BOOT, b, 7)


func _braid() -> void:
	for s: float in [-1., 1.]:
		var shoulder := Vector3(.13 * s, .406, .214)
		var waist := Vector3(.072 * s, .051, .148)
		arc(shoulder, Vector3(.151 * s, .313, .217), waist, .006, SEAM)
		arc(shoulder, Vector3(.072 * s, .313, .283), Vector3(0, .374, .245), .0038, INLAY)
		var collar := Vector3(.094 * s, .478, .219)
		oval(collar, Vector3(.051, .039, .017), CUFF, Basis(Vector3.BACK, s * .821))
		oval(collar - Vector3.UP * .03, Vector3(.012, .012, .012), INLAY)
	oval(Vector3(0, .464, .234), Vector3(.027, .031, .026), LEATHER)
	for i: int in 10:
		var p := Vector3(.142, .088 + i * .016, .117 + i * .0049)
		tube(p, p + Vector3(.003, .009, .004), .0027, LINEN)
