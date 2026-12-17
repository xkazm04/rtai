extends SumpKit01
## The old reservoir is lined with fluted piers. Each arch can hold an
## elevated gambling balcony, an outflow pipe or a lock gate.

const BASALT := Color("534152")
const MOSS := Color("3b3141")
const ROSE := Color("a04545")


func bay() -> Mesh:
	var center := Vector3(0, 3.47, 0)
	for i: int in 19:
		var t := PI * (i + .5) / 19.
		var rot := Basis(Vector3.BACK, t)
		var p := center + rot.x * 2.873
		var thick := 1.13 if i == 9 else .697
		box(p, Vector3(thick, .49, 1.49), BASALT if i % 2 else MOSS, .052, rot)
		box(p + rot.x * .175, Vector3(.123, .519, 1.56), PATINA, .023, rot)
		box(p - rot.x * .298, Vector3(.082, .445, 1.64), INLAY, .021, rot)
		box(p + rot.x * .48, Vector3(.716, .582, 1.218), MOSS, .026, rot)
	for s: float in [-1., 1.]:
		var root := Vector3(s * 2.96, 0, 0)
		box(root + Vector3.UP * 1.42, Vector3(.684, 4.65, 1.34), MOSS)
		for j: int in 3:
			var trunk := root + Vector3((j - 1) * .241, 1.47, .64 + .073 * (j % 2))
			drum(trunk, .163, 4.63, PATINA if j == 1 else PLATE)
		for h: float in [.22, 3.32, 3.59]:
			box(root + Vector3.UP * h, Vector3(.951, .26, 1.913), BASALT)
			box(root + Vector3.UP * (h + .1), Vector3(1., .079, 1.996), INLAY)
		var base := root + Vector3(0, 1.27, .793)
		tube(base, base + Vector3(0, .557, .664), .083, INLAY)
		lantern(base + Vector3(0, .83, .674), .215)
	box(Vector3(0, 7.27, 0), Vector3(6.517, .79, 2.06), MOSS)
	for j: int in 2:
		tube(Vector3(-3.26, 7.209 + .23 * j, 1.), Vector3(3.26, 7.209 + .23 * j, 1.), .096, PLATE)
	_rail()
	return finish()


func _rail() -> void:
	for y: float in [7.811, 8.425, 8.641]:
		tube(Vector3(-3.241, y, .752), Vector3(3.241, y, .752), .054, INLAY)
	for k: int in 15:
		var root := Vector3((k - 7) * .452, 7.601, .752)
		tube(root, root + Vector3.UP * 1.051, .045, PLATE)
		if k % 7 == 0:
			tube(root, root + Vector3.UP * 1.504, .086, PATINA)
			lantern(root + Vector3.UP * 1.581, .182)
		else:
			oval(root + Vector3.UP * .542, Vector3(.094, .267, .094), INLAY, Basis.IDENTITY, 6)


func balcony() -> Mesh:
	box(Vector3(0, .79, -.23), Vector3(5.692, .549, 1.867), MOSS, .15)
	box(Vector3(0, .96, -.23), Vector3(5.724, .067, 1.886), INLAY)
	var center := Vector3(0, .81, -.12)
	drum(center, 2.136, .463, BASALT)
	drum(center + Vector3.UP * .129, 2.185, .091, INLAY)
	for k: int in 19:
		var yaw := (k - 9.) * .16
		var p := center + Vector3.BACK.rotated(Vector3.UP, yaw) * 2.061
		tube(p + Vector3.UP * .211, p + Vector3.UP * 1.036, .041, PLATE)
		oval(p + Vector3.UP * .595, Vector3(.071, .183, .071), INLAY, Basis.IDENTITY, 6)
		if k % 6 == 0:
			lantern(p + Vector3.UP * 1.269, .165)
	for y: float in [1.046, .839, .297]:
		var last := center + Vector3.UP * y
		for k: int in 19:
			var p := (
				center + Vector3.UP * y + Vector3.BACK.rotated(Vector3.UP, (k - 9.) * .16) * 2.061
			)
			if k:
				tube(last, p, .057, INLAY)
			last = p
	for k: int in 3:
		var p := Vector3((k - 1) * 1.52, 4.57, .537)
		arc(
			p - Vector3.RIGHT * .781,
			p - Vector3.UP * 1.671,
			p + Vector3.RIGHT * .781,
			.362,
			OXBLOOD
		)
		arc(p - Vector3.RIGHT * .781, p - Vector3.UP * 1.671, p + Vector3.RIGHT * .781, .045, BRASS)
	for x: float in [-1.25, 1.25]:
		tube(Vector3(x, 3.356, .107), Vector3(x, 5.79, .107), .029, INLAY)
		lantern(Vector3(x, 3.13, .107), .208)
	return finish()


func stairs() -> Mesh:
	box(Vector3(0, 1.74, -.14), Vector3(5.759, .596, 2.12), MOSS)
	for i: int in 16:
		var p := Vector3(0, 1.858 - .177 * i, 1.096 + .284 * i)
		box(p, Vector3(3.515, .322, .443), BASALT)
		box(p + Vector3(0, .124, .205), Vector3(3.52, .043, .048), INLAY)
		for s: float in [-1., 1.]:
			var rail := p + Vector3(s * 1.794, .098, 0)
			box(rail, Vector3(.379, .578, .316), MOSS)
			if i % 3 == 0:
				drum(rail + Vector3.UP * .521, .118, 1.083, PATINA)
				drum(rail + Vector3.UP * .96, .18, .092, INLAY)
				if i % 6 == 0:
					lantern(rail + Vector3.UP * 1.354, .166)
	for s: float in [-1., 1.]:
		var a := Vector3(s * 1.794, 2.947, 1.096)
		tube(a, a + Vector3(0, -2.655, 4.26), .057, INLAY)
	return finish()


func sluice() -> Mesh:
	var p := Vector3(0, 3.38, .197)
	drum(p, 2.17, 1.392, MOSS, FACE)
	drum(p + Vector3.BACK * .43, 2.26, .326, PLATE, FACE)
	drum(p + Vector3.BACK * .72, 1.884, .089, JET, FACE)
	hoop(p + Vector3.BACK * .8, 1.885, .112, INLAY)
	for k: int in 24:
		var d := Vector3.RIGHT.rotated(Vector3.BACK, k * TAU / 24.)
		drum(p + d * 2.083 + Vector3.BACK * .67, .061, .192, INLAY, FACE)
	for k: int in 11:
		var x := (k - 5) * .325
		tube(p + Vector3(x, -1.285, .799), p + Vector3(x, sqrt(3.33 - x * x), .799), .052, PATINA)
	box(p + Vector3(0, -.686, 1.159), Vector3(3.117, .521, 1.249), PATINA)
	box(p + Vector3(0, -.536, 1.636), Vector3(3.184, .082, .418), INLAY)
	for s: float in [-1., 1.]:
		var rot := Basis(Vector3.BACK, s * .12)
		box(p + Vector3(s * 1.489, -.327, 1.239), Vector3(.251, .763, 1.361), PLATE, .073, rot)
		var base := p + Vector3(s * 2.377, -2.513, .92)
		drum(base, .244, 4.931, BOTTLE)
		for j: int in 5:
			drum(base + Vector3.UP * (j - 1.), .297, .09, PLATE)
	return finish()


func door() -> Mesh:
	var base := Vector3(0, 1.983, .19)
	box(base, Vector3(5.566, 5.774, .421), BOTTLE)
	for k: int in 9:
		var h := .33 + k * .49
		box(Vector3(0, h, .474), Vector3(5.479, .463, .314), PATINA)
		box(Vector3(0, h + .13, .647), Vector3(5.479, .047, .13), PLATE)
	for x: float in [-2.268, -1.951, -.172, .172, 1.951, 2.268]:
		drum(Vector3(x, 2.228, .738), .104, 5.862, PLATE)
	spigot(base + Vector3.BACK * .726, 1.381, PLATE)
	for k: int in 8:
		var rot := Basis(Vector3.BACK, k * PI / 4.)
		box(base + rot.x * .736 + Vector3.BACK * .819, Vector3(.352, .119, .173), INLAY, .024, rot)
	return finish()
