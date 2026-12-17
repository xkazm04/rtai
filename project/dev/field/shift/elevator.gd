extends SumpKit01
## The reservoir's street lift. The two leaves of the grille concertina
## at the jambs. All the chains and braces belong to the same batched shell.


func cab() -> Mesh:
	box(Vector3(0, -.19, 0), Vector3(3.627, .493, 2.92), PATINA, .122)
	box(Vector3(0, .057, 0), Vector3(3.493, .073, 2.822), INLAY)
	box(Vector3(0, .103, 0), Vector3(2.89, .033, 2.614), OXBLOOD)
	box(Vector3(0, .163, 1.473), Vector3(3.731, .137, .266), BRASS)
	box(Vector3(0, 3.929, 0), Vector3(3.797, .391, 3.11), BOTTLE, .136)
	box(Vector3(0, 4.133, 0), Vector3(3.59, .079, 2.99), INLAY)
	box(Vector3(0, 1.912, -1.368), Vector3(3.42, 3.711, .158), GRAPE)
	for i: int in range(-4, 5):
		box(Vector3(i * .327, 1.915, -1.213), Vector3(.211, 3.56, .059), VELVET)
	for d: int in [-1, 1]:
		_column(d)
		for y: float in [1.01, 3.23]:
			var p := Vector3(d * 1.628, y, .0)
			box(p, Vector3(.158, .142, 2.863), INLAY)
		for j: int in 7:
			drum(Vector3(d * 1.613, 1.96, j * .35 - 1.09), .032, 3.71, PLATE)
		lantern(Vector3(d * 1.129, 2.02, -.982), .231)
	for i: int in 3:
		_arrow(Vector3(0, 1.26 + .562 * i, -1.071))
	_emblem()
	_chassis()
	return finish()


func _chassis() -> void:
	box(Vector3(0, -.449, 0), Vector3(3.342, .128, 2.754), PLATE, .073)
	for d: int in [-1, 1]:
		var runner := Vector3(1.37 * d, -.532, 0)
		box(runner, Vector3(.247, .191, 2.467), JET)
		for j: int in range(-2, 3):
			drum(runner + Vector3(0, -.087, j * .485), .066, .098, INLAY)
		var bar := Basis(Vector3.UP, d * .769)
		box(Vector3(0, -.527, 0), Vector3(3.502, .101, .183), BOTTLE, .032, bar)
	drum(Vector3(0, -.607, 0), .624, .169, JET)
	hoop(Vector3(0, -.688, 0), .493, .037, INLAY, Basis.IDENTITY)
	drum(Vector3(0, -.697, 0), .314, .091, PATINA)


func _column(d: int) -> void:
	var p := Vector3(d * 1.59, 0, 1.312)
	drum(p + Vector3.UP * 1.91, .195, 3.772, PATINA)
	lantern(p + Vector3.UP * 3.24, .219)
	for h: float in [.314, .524, 2.817, 3.679]:
		drum(p + Vector3.UP * h, .243, .145, INLAY)
	var rail := Vector3(d * 1.7, 0, -.963)
	box(rail + Vector3.UP * 5., Vector3(.281, 19.933, .321), PLATE, .073)
	for n: int in 3:
		var r := Vector3(1.17 * d, 4.47, -.413 + .339 * n)
		drum(r, .319, .109, INLAY, FACE)
		drum(r, .231, .124, JET, FACE)
		drum(r, .117, .141, BRASS, FACE)
		drum(r + Vector3(.246 * d, 7., 0), .044, 14., JET)
	box(Vector3(.936 * d, 4.31, .092), Vector3(.194, .553, 1.243), INLAY, .046)
	tube(p + Vector3.UP * 3.917, rail + Vector3.UP * 5.84, .071, BRASS)


func _emblem() -> void:
	var at := Vector3(0., 3.797, 1.611)
	for i: int in 3:
		box(at + Vector3(0, i * .109, .032), Vector3(3.319 - i * .531, .074, .063), INLAY)
	drum(at, .626, .184, INLAY, FACE)
	drum(at + Vector3.BACK * .117, .517, .054, BOTTLE, FACE)
	hoop(at + Vector3.BACK * .163, .467, .017, BRASS)
	_arrow(at + Vector3.BACK * .204)


func _arrow(p: Vector3) -> void:
	for d: int in [-1, 1]:
		var place := p + Vector3(d * .128, 0, .028)
		box(place, Vector3(.386, .122, .06), MINT, .02, Basis(Vector3.BACK, -d * .69))


func grille() -> Mesh:
	for i: int in 4:
		for j: int in 4:
			var p := Vector3(i * .331, 1.156 + j * .704, 0.)
			for d: int in [-1, 1]:
				var end := Vector3(.326, .707 * d, 0)
				tube(p - Vector3.UP * d * .354, p + end - Vector3.UP * d * .354, .029, INLAY)
			drum(p + Vector3(.161, 0, .041), .057, .044, BRASS, FACE)
	box(Vector3(.65, .544, 0.), Vector3(1.37, .672, .051), BOTTLE)
	box(Vector3(1.303, 1.924, 0.), Vector3(.096, 3.52, .083), BRASS)
	return finish()
