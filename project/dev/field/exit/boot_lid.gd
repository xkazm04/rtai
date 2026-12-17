extends "res://dev/field/exit/coachwork.gd"
## Stamped boot lid, weather seal and crown lock. The number plate
## carries the same crown as the pickup so it reads in any locale.


func rear_panel() -> void:
	var seal := PackedVector3Array()
	var bar := PackedVector3Array()
	var lip := PackedVector3Array()
	for i: int in range(-23, 24):
		var u: float = i / 23.
		var x: float = u * 1.391
		var y: float = deck_y(x, STERN)
		var z: float = STERN * (1. - .049 * pow(absf(x) / waist(STERN), 6.))
		@warning_ignore("return_value_discarded")
		seal.append(Vector3(x, y - .018, z + .009))
		@warning_ignore("return_value_discarded")
		bar.append(Vector3(x, y - .052, z + .004))
		@warning_ignore("return_value_discarded")
		lip.append(Vector3(x, y + .014, z - .046))
	coat(Finish.RUBBER)
	pipe(seal, .016, BLACK, 6)
	coat(Finish.CHROME)
	pipe(bar, .021, TRIM, 7)
	coat(Finish.ENAMEL)
	pipe(lip, .027, STRIPE, 8)
	_studs()
	_lock()


func _studs() -> void:
	for side: int in [-1, 1]:
		var seam := PackedVector3Array()
		for j: int in 15:
			var z: float = 1.422 + j * .073
			var x: float = side * (.818 + smoothstep(1.42, 2.411, z) * .083)
			var p := Vector3(x, deck_y(x, z), z)
			@warning_ignore("return_value_discarded")
			seam.append(p)
		coat(Finish.RUBBER)
		pipe(seam, .009, SEAL, 5)
		var pin := seam[9]
		coat(Finish.ENAMEL)
		drum(pin, .087, .026, SEAL)
		coat(Finish.CHROME)
		drum(pin + Vector3.UP * .021, .056, .031, TRIM)
		pipe([pin + Vector3(-.052, .041, 0), pin + Vector3(.059, .041, 0)], .015, IRON)
		for j: int in 3:
			var p := Vector3(side * (.369 + j * .114), 1.051, 2.492)
			drum(p, .016, .027, STEEL, FACE)


func _lock() -> void:
	coat(Finish.ENAMEL)
	var hub := Vector3(0, 1.073, 2.521)
	drum(hub, .102, .072, BLACK, FACE)
	coat(Finish.CHROME)
	drum(hub + Vector3.BACK * .034, .083, .061, TRIM, FACE)
	coat(Finish.RUBBER)
	drum(hub + Vector3.BACK * .066, .062, .015, INK, FACE)
	coat(Finish.CHROME)
	drum(hub + Vector3.BACK * .078, .025, .023, GOLD, FACE)
	for side: int in [-1, 1]:
		var at := hub + Vector3(.149 * side, 0, 0.)
		box(at, Vector3(.171, .027, .02), TRIM, .008)


func plate() -> void:
	coat(Finish.ENAMEL)
	var p := Vector3(0, .836, 2.475)
	box(p, Vector3(.698, .296, .136), BLACK, .059)
	coat(Finish.CHROME)
	box(p + Vector3.BACK * .061, Vector3(.646, .248, .076), TRIM, .022)
	coat(Finish.TRIM)
	box(p + Vector3.BACK * .093, Vector3(.608, .214, .044), Color("e1a239"), .017)
	coat(Finish.ENAMEL)
	var badge := p + Vector3.BACK * .121
	box(badge + Vector3.DOWN * .045, Vector3(.177, .037, .021), BLACK, .009)
	for i: int in range(-1, 2):
		var pin := badge + Vector3(.066 * i, .013, 0)
		var rot := Basis(Vector3.BACK, -.412 * i)
		box(pin, Vector3(.041, .107, .017), BLACK, .008, rot)
		drum(pin + rot.y * .052, .024, .021, BLACK, FACE)
	for side: int in [-1, 1]:
		for y: int in [-1, 1]:
			var bolt := badge + Vector3(.262 * side, y * .076, .0)
			drum(bolt, .013, .024, IRON, FACE)
			var stripe := badge + Vector3(.191 * side, y * .025, 0)
			box(stripe, Vector3(.091, .018, .018), BLACK, .004)
