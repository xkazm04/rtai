extends "res://dev/field/shift/tailor.gd"
## Head pivots at the top of the neck. Distinct silhouettes put the different
## servers in profile even when the players choose the same approach.


func server(long_hair: bool) -> Mesh:
	var outline: Array[Vector4] = [
		Vector4(-.153, .047, .061, .071),
		Vector4(-.136, .081, .099, .048),
		Vector4(-.093, .112, .119, .024),
		Vector4(-.046, .129, .131, .013),
		Vector4(-.014, .133, .137, .007),
		Vector4(.021, .136, .137, .002),
		Vector4(.068, .135, .134, .004),
		Vector4(.111, .114, .118, .008),
		Vector4(.149, .079, .084, .012),
		Vector4(.173, .025, .021, .014)
	]
	loft(Vector3.ZERO, Basis.IDENTITY, outline, LIGHT)
	oval(Vector3(0, -.013, .142), Vector3(.023, .054, .021), SKIN, Basis(Vector3.RIGHT, -.31))
	oval(Vector3(0, -.041, .162), Vector3(.022, .018, .021), LIGHT)
	oval(Vector3(0, -.086, .143), Vector3(.044, .014, .011), Color("8a3235"))
	arc(Vector3(-.041, -.09, .142), Vector3(0, -.077, .158), Vector3(.041, -.09, .142), .004, HAIR)
	for side: float in [-1., 1.]:
		_features(side)
	if long_hair:
		_bun()
	else:
		_coiffure()
	return finish()


func _features(s: float) -> void:
	var angle := Basis(Vector3.UP, s * .408)
	var p := Vector3(s * .056, .008, .127)
	oval(p, Vector3(.033, .016, .009), HAIR, angle)
	oval(p + angle.y * .002, Vector3(.03, .012, .011), SILK, angle)
	oval(p + angle.z * .012, Vector3(.012, .012, .005), JET, angle)
	var brow := p + angle.y * .033
	oval(brow, Vector3(.043, .008, .013), HAIR, angle * Basis(Vector3.BACK, s * -.237))
	var ear := Vector3(.134 * s, -.013, -.009)
	oval(ear, Vector3(.027, .048, .03), SKIN)
	oval(ear + Vector3(s * .019, 0, 0), Vector3(.009, .029, .015), Color("b8644d"))
	hoop(ear + Vector3(.013 * s, -.047, .005), .025, .0066, BRASS, AXLE)
	oval(ear + Vector3(.017 * s, -.077, .005), Vector3(.012, .014, .012), GLINT)


func _bun() -> void:
	var axis := Basis(Vector3.RIGHT, -.423)
	oval(Vector3(0, .067, -.059), Vector3(.159, .153, .17), HAIR, axis, 24)
	oval(Vector3(0, .049, -.123), Vector3(.142, .153, .112), HAIR, axis, 16)
	oval(Vector3(0, .151, -.221), Vector3(.11, .104, .097), GLOSS, axis, 16)
	hoop(Vector3(0, .093, -.159), .112, .013, INLAY, axis * FACE)
	for j: int in 10:
		var b := Basis(Vector3.BACK, j * TAU / 10.)
		oval(Vector3(0, .154, -.231) + b.y * .074, Vector3(.043, .044, .089), HAIR, b)
	for j: int in 21:
		var u: float = (j - 10.) * .099
		var p := Vector3(.138 * u, .029 + .074 * (1. - absf(u)), .112 - .138 * u * u)
		var m := Vector3(.173 * u, .341 - .224 * u * u, .006 - .051 * u * u)
		var b := Vector3(.087 * u, .093 - .067 * u * u, -.194)
		arc(p, m, b, .021, HAIR)
		arc(p + Vector3.UP * .021, m + Vector3.UP * .024, b, .0038, GLOSS)
	for s: float in [-1., 1.]:
		arc(
			Vector3(.121 * s, .075, .05),
			Vector3(.177 * s, -.025, .01),
			Vector3(.117 * s, -.081, .052),
			.012,
			HAIR
		)


func _coiffure() -> void:
	oval(Vector3(0, .073, -.074), Vector3(.161, .144, .146), BOOT, Basis.IDENTITY, 20)
	for i: int in 7:
		var p := Vector3((i - 3) * .039, .137, .06)
		var axis := Basis(Vector3.BACK, .36)
		oval(p, Vector3(.048, .076, .097), HAIR if i % 2 else GLOSS, axis)
	for s: float in [-1., 1.]:
		var p := Vector3(.042 * s, -.069, .147)
		oval(p, Vector3(.046, .016, .018), HAIR, Basis(Vector3.BACK, -.287 * s))


func blink() -> Mesh:
	for s: float in [-1., 1.]:
		var aim := Basis(Vector3.UP, s * .408)
		var p := Vector3(s * .056, .008, .127)
		oval(p + aim.z * .007, Vector3(.037, .022, .015), LIGHT, aim)
		oval(p + aim.z * .022 - aim.y * .002, Vector3(.032, .004, .005), HAIR, aim)
	return finish()
