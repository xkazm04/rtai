extends SumpKit01
## The laundry takes sealed chests across on low, cable-drawn skiffs.
## Each silhouette is assembled once and instanced across the galleries.


func trader(guest: bool) -> Mesh:
	var coat := VELVET if guest else PATINA
	for side: int in [-1, 1]:
		var p := Vector3(side * .173, .035, 0)
		tube(p, p + Vector3(0, .683, .056), .097, JET)
		box(p, Vector3(.26, .173, .42), LEATHER)
		var upper := Vector3(side * .378, 1.237, .017)
		var elbow := Vector3(side * .471, .889, .145)
		tube(upper, elbow, .142, coat)
		tube(elbow, Vector3(side * .247, 1.147, .453), .083, PLATE)
		oval(elbow, Vector3.ONE * .138, INLAY, Basis.IDENTITY, 6)
	drum(Vector3(0, .933, 0), .338, .801, coat)
	drum(Vector3(0, .719, 0), .364, .097, PLATE)
	arc(Vector3(-.25, 1.263, .201), Vector3(0, .868, .531), Vector3(.25, 1.263, .201), .021, BRASS)
	box(Vector3(0, 1.628, 0), Vector3(.566, .461, .47), BOTTLE, .183)
	box(Vector3(0, 1.655, .235), Vector3(.354, .086, .071), LANTERN)
	drum(Vector3(0, 1.856, 0), .402 if guest else .34, .075, OXBLOOD)
	drum(Vector3(0, 1.957, 0), .253, .233, OXBLOOD)
	return finish()


func ferry() -> Mesh:
	# Splayed bow and stern share the same planking.
	oval(Vector3.ZERO, Vector3(2.206, .492, .776), WOOD, Basis.IDENTITY, 16)
	box(Vector3(0, .377, 0), Vector3(3.022, .174, 1.243), PLATE, .32)
	for s: float in [-1., 1.]:
		var p := Vector3(2.256 * s, .624, 0)
		for hand: float in [-1., 1.]:
			var a := Vector3(0, .353, .703 * hand)
			var m := Vector3(1.122 * s, .209, .743 * hand)
			arc(a, m, p, .073, INLAY)
			arc(a - Vector3.UP * .13, m - Vector3.UP * .113, p, .096, BOTTLE)
		tube(p - Vector3.UP * .417, p + Vector3.UP * .24, .082, PATINA)
		lantern(p + Vector3.UP * .43, .147)
	for i: int in 3:
		var p := Vector3(i * .681 - .102, .77, .037)
		box(p, Vector3(.647, .681, .869), WOOD)
		for s: float in [-.212, .212]:
			box(p + Vector3(s, 0, 0), Vector3(.097, .716, .921), INLAY)
		box(p + Vector3(0, .098, .452), Vector3(.589, .063, .043), JET)
		drum(p + Vector3(0, .041, .495), .102, .071, BRASS, FACE)
	var mast := Vector3(-1.442, 1.489, -.057)
	drum(mast, .071, 2.669, PLATE)
	tube(mast + Vector3.UP * 1.336, mast + Vector3(.871, 1.336, 0), .059, INLAY)
	lantern(mast + Vector3(.741, 1.044, 0), .163)
	return finish()


func cable() -> Mesh:
	var last := Vector3(-3.248, 5.42, 2.64)
	for j: int in range(1, 17):
		var u: float = j / 16.
		var p := Vector3((u - .5) * 6.496, 5.42 - 4.219 * u * (1. - u), 2.64)
		tube(last, p, .027, BOTTLE)
		if j % 3 == 2:
			var drop := Vector3.DOWN * (.536 if j % 2 else .226)
			tube(p, p + drop, .027, PLATE)
			lantern(p + drop, .122 if j % 2 else .193)
		last = p
	return finish()


func wheel() -> Mesh:
	hoop(Vector3.ZERO, .661, .052, INLAY)
	drum(Vector3.ZERO, .121, .192, INLAY, FACE)
	for j: int in 8:
		var dir := Vector3.RIGHT.rotated(Vector3.BACK, TAU * j / 8.)
		tube(Vector3.ZERO, dir * .812, .048, PLATE)
		oval(dir * .811, Vector3.ONE * .073, INLAY, Basis.IDENTITY, 8)
	drum(Vector3.BACK * .093, .079, .072, LANTERN, FACE)
	return finish()


# Vertex paint stores launch origins and arc parameters for the GPU.
func spray() -> Mesh:
	for k: int in 490:
		var air := k >= 296
		var seed_a := fposmod(k * .4433447, 1.)
		var seed_b := fposmod(k * .3641556, 1.)
		var seed_c := fposmod(k * .3165671, 1.)
		var code := Color(seed_a, seed_b, seed_c * .321 + (.465 if air else .017))
		var size := Vector3(.026, .043, .031) if air else Vector3(.237, .121, .174)
		oval(Vector3.ZERO, size * (.424 + seed_c * .615), code.linear_to_srgb(), Basis.IDENTITY, 5)
	return finish()
