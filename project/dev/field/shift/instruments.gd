extends "res://dev/field/shift/tailor.gd"
## Moving indicators are driven by the same positions as the three trial
## cursors. The physical dials can be read with the interface out of shot.


func collar_probe() -> void:
	var p := Vector3(-.821, 1.571, .656)
	drum(p + Vector3.BACK * .114, .064, .034, JET, FACE)
	drum(p + Vector3.BACK * .129, .043, .031, LANTERN, FACE)
	for k: int in 10:
		var b := Basis(Vector3.UP, k * TAU / 10.)
		var d := Vector3(-.809, 1.511, .366) + b.z * .287
		drum(d + Vector3.UP * .083, .024, .061, INLAY)
	arc(p, Vector3(-.36, 1.256, 1.076), Vector3(-.285, 1.585, .524), .023, JET)
	arc(p, Vector3(-.34, 1.219, 1.041), Vector3(-.229, 1.671, .536), .012, CITRUS)
	for s: float in [-1., 1.]:
		var post := Vector3(s * 1.334, 1.548, -.458)
		for j: int in 7:
			drum(post + Vector3.UP * j * .143, .107, .037, PLATE)


func scan() -> Mesh:
	tube(Vector3(0, -.314, 0), Vector3(0, .314, 0), .008, GLINT)
	oval(Vector3(0, .298, 0), Vector3(.031, .031, .018), GLINT)
	studs(Vector3.ZERO, .031, .331, INLAY, .016)
	return finish()


func dial(p: Vector3) -> void:
	var center := p + Vector3.BACK * .193
	hoop(center, .543, .014, PLATE)
	hoop(center, .389, .007, INLAY)
	for k: int in range(-20, 21):
		if k % 4:
			var b := Basis(Vector3.BACK, k * .0885)
			box(center + b.y * .499, Vector3(.014, .053, .025), PLATE, .004, b)
	for s: float in [-1., 1.]:
		var end := center + Vector3(s * .497, -.192, .0)
		tube(end, end - Vector3.RIGHT * s * .776, .009, INLAY)
		var pin := center + Vector3(s * .123, -.313, .0)
		drum(pin, .056, .038, INLAY, FACE)
		drum(pin + Vector3.BACK * .021, .037, .025, PLATE, FACE)
		for j: int in 3:
			var cable := Vector3((1.19 + j * .045) * s, 3.143, -.363)
			hoop(cable, .047, .013, INLAY, FACE)
		var rail := Vector3(s * 1.596, .947, -.358)
		for j: int in 7:
			drum(rail + Vector3.UP * .348 * j, .171, .058, BRASS)
	cog(center - Vector3.UP * .319, .111, BOTTLE, BRASS)


func needle() -> Mesh:
	tube(Vector3(0, -.147, 0), Vector3(0, .437, 0), .024, OXBLOOD)
	for s: float in [-1., 1.]:
		var p := Vector3(s * .039, .312, .0)
		tube(p, Vector3(0, .442, 0), .014, LEATHER)
		tube(p, Vector3(0, .246, 0), .012, LEATHER)
	drum(Vector3.ZERO, .089, .073, JET, FACE)
	drum(Vector3.BACK * .044, .051, .027, BRASS, FACE)
	drum(Vector3.BACK * .061, .016, .011, LEATHER, FACE)
	return finish()


func sack(p: Vector3, index: int) -> void:
	var fold := Basis(Vector3.BACK, -.174 + index * .24)
	var profile: Array[Vector4] = [
		Vector4(-.386, .264, .289, 0),
		Vector4(-.353, .341, .342, -.015),
		Vector4(-.221, .364, .399, 0),
		Vector4(.076, .356, .413, -.021),
		Vector4(.28, .263, .277, 0),
		Vector4(.39, .132, .145, .017),
		Vector4(.429, .103, .133, 0),
		Vector4(.557, .181, .182, .029),
		Vector4(.618, .154, .153, .031),
		Vector4(.633, .061, .041, .043)
	]
	loft(p, fold, profile, SHADE, .097)
	for k: int in 7:
		var b := fold * Basis(Vector3.UP, k * TAU / 7.)
		var fold_at := p + b.y * .496 + b.z * .116
		tube(fold_at, fold_at + b.y * (.146 + .054 * sin(k)) + b.z * .048, .038, SHADE)
	for k: int in 3:
		hoop(p + fold.y * (.384 + .023 * k), .157 - k * .011, .017, LEATHER, fold)
	var seal := p + Vector3(0., -.052, .383)
	drum(seal, .137, .089, OXBLOOD, FACE)
	cog(seal + Vector3.BACK * .047, .111, INLAY, OXBLOOD)
	var knot := p + fold * Vector3(.064, .39, .127)
	for s: float in [-1., 1.]:
		var delta := Vector3(.074 * s, -.042, .086)
		arc(knot, knot + delta, seal, .012, OXBLOOD)


func control(p: Vector3) -> void:
	studs(p + Vector3.BACK * .064, .317, .158, INLAY, .012)
	for k: int in range(-6, 7):
		var angle := k * .119
		var b := Basis(Vector3.BACK, angle)
		var anchor := p + Vector3(0, -.181, .063) + b.y * .301
		var length := .043 if k % 2 == 0 else .024
		box(anchor, Vector3(.011, length, .012), LEATHER, .002, b)
	drum(p + Vector3(0, -.119, .062), .041, .073, JET, FACE)


func recording_head() -> void:
	for s: float in [-1., 1.]:
		var point_at := Vector3(.988 * s, 1.824, .724)
		drum(point_at, .107, .067, PATINA, FACE)
		drum(point_at + Vector3.BACK * .041, .053, .036, INLAY, FACE)
		var bus := Vector3(1.426 * s, .413, .371)
		arc(bus, bus + Vector3(s * .46, 1.63, .277), bus + Vector3.UP * 1.774, .042, JET)
		for t: float in [.422, 2.98]:
			oval(Vector3(1.238 * s, t, .628), Vector3.ONE * .031, INLAY)
		for j: int in 7:
			var p := Vector3(s * (.282 + j * .112), .521, .614)
			box(p, Vector3(.071, .105, .062), PLATE if j % 3 else BOLT)
		for k: int in 2:
			var p := Vector3(.431 * s, 1.813 + k * .036, .74)
			tube(p - Vector3.RIGHT * .364, p + Vector3.RIGHT * .364, .012, JET)
	box(Vector3(0, 1.811, .741), Vector3(.384, .202, .151), PLATE, .036)
	studs(Vector3(0, 1.819, .822), .136, .047, BOLT, .012)
	drum(Vector3(.0, 1.811, .828), .038, .034, Color("f63234"), FACE)


func bracket() -> Mesh:
	var tip := Vector3.UP * .482
	var screw := Vector3.UP * .592
	box(screw, Vector3(.057, .137, .076), PATINA, .014)
	drum(screw + Vector3.BACK * .042, .027, .023, MINT, FACE)
	for s: float in [-1., 1.]:
		tube(tip, screw + Vector3(s * .036, -.051, .0), .017, MINT)
	return finish()
