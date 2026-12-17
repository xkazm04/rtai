extends SumpKit01
## Every patron has a distinct silhouette at conversation distance. All smoke
## the same jointed clay pipe so the plume can follow the cup on its swivel.


func head(variant: int) -> Mesh:
	match variant:
		0:
			_square()
		1:
			_pilot()
		2:
			_mask()
		3:
			_scope()
	var p := Vector3(.261, -.213, .657)
	tube(Vector3(.147, -.129, .237), p, .029, BRASS)
	tube(Vector3(.147, -.129, .237), Vector3(.171, -.146, .316), .047, JET)
	drum(p, .073, .155, PLATE)
	drum(p + Vector3.UP * .054, .084, .031, INLAY)
	drum(p + Vector3.UP * .074, .062, .025, LILAC)
	for j: int in 4:
		var b := Basis(Vector3.UP, j * TAU / 4.)
		drum(p + b.z * .072, .012, .124, BOTTLE)
	return finish()


func _square() -> void:
	box(Vector3.ZERO, Vector3(.614, .514, .543), PATINA, .117)
	box(Vector3(0, 0, .235), Vector3(.613, .256, .218), JET)
	box(Vector3(0, .012, .343), Vector3(.411, .061, .027), LANTERN, .01)
	box(Vector3(0, -.183, .218), Vector3(.393, .08, .173), INLAY, .019)
	var b := Basis(Vector3.BACK, -.101)
	drum(Vector3(0, .213, 0), .479, .064, LEATHER, b)
	drum(Vector3(0, .323, 0), .318, .204, OXBLOOD, b)
	drum(Vector3(0, .28, 0), .332, .042, INLAY, b)
	for s: float in [-1., 1.]:
		drum(Vector3(s * .31, 0, 0), .138, .061, PLATE, AXLE)
		drum(Vector3(s * .351, 0, 0), .094, .055, INLAY, AXLE)
		hoop(Vector3(s * .377, -.156, 0), .073, .012, INLAY, AXLE)


func _pilot() -> void:
	oval(Vector3.ZERO, Vector3(.343, .326, .313), BOTTLE, Basis.IDENTITY, 16)
	drum(Vector3(0, -.166, 0), .299, .149, PLATE)
	drum(Vector3(0, .231, 0), .338, .076, INLAY)
	var b := Basis(Vector3.BACK, .293)
	oval(Vector3(.063, .332, 0), Vector3(.358, .143, .371), AUBERGINE, b, 16)
	oval(Vector3(.127, .481, 0), Vector3.ONE * .065, BRASS)
	for s: float in [-1., 1.]:
		var aim := Basis(Vector3.UP, .371 * s)
		var p := aim.z * .315 + Vector3.UP * .048
		drum(p, .144, .146, INLAY, aim * FACE)
		drum(p + aim.z * .069, .119, .024, JET, aim * FACE)
		drum(p + aim.z * .091, .066, .028, LILAC, aim * FACE)
		hoop(p + aim.z * .087, .099, .009, PLATE, aim * FACE)
		tube(Vector3(s * .226, -.093, .212), Vector3(s * .123, -.134, .31), .027, INLAY)


func _mask() -> void:
	oval(Vector3(0, -.046, 0), Vector3(.312, .37, .295), PLATE, Basis.IDENTITY, 16)
	box(Vector3(0, .036, .235), Vector3(.519, .218, .153), BOTTLE, .057)
	drum(Vector3(0, .033, .308), .159, .088, INLAY, FACE)
	drum(Vector3(0, .033, .349), .114, .061, LANTERN, FACE)
	drum(Vector3(0, .033, .396), .061, .021, JET, FACE)
	var b := Basis(Vector3.RIGHT, .179)
	drum(Vector3(0, .263, 0), .407, .049, COAL, b)
	drum(Vector3(0, .449, 0), .288, .336, JET, b)
	drum(Vector3(0, .354, 0), .303, .079, VELVET, b)
	drum(Vector3(0, .614, .038), .311, .038, LEATHER, b)
	for i: int in 6:
		box(Vector3((i - 2.5) * .043, -.195, .268), Vector3(.034, .083, .061), IVORY, .008)


func _scope() -> void:
	drum(Vector3.ZERO, .338, .489, PLATE)
	drum(Vector3(0, .137, 0), .361, .193, BOTTLE)
	oval(Vector3(0, .236, 0), Vector3(.351, .141, .35), PATINA)
	hoop(Vector3(0, .386, 0), .106, .018, INLAY)
	for k: int in 9:
		var b := Basis(Vector3.UP, (k - 4) * .31)
		box(b.z * .363 + Vector3.UP * .141, Vector3(.065, .067, .028), MINT, .009, b)
		box(b.z * .336 - Vector3.UP * .036, Vector3(.024, .135, .031), JET, .004, b)
	drum(Vector3(0, -.188, 0), .358, .057, INLAY)
