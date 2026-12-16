class_name CloudSolar03
extends RefCounted
## Gold structural spars, paired photovoltaics and a hot ceramic belly.
## The two wings share one set of solar blades in reverse span order.


static func hull() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.ball(Vector3(0, -.076, 0), Vector3(1.434, .719, 2.38), m.INK)
	m.ball(Vector3(0, .134, -.183), Vector3(1.339, .844, 2.43), m.NIGHT)
	for i: int in 6:
		var z: float = -1.861 + i * .592
		var envelope: float = sqrt(1. - pow(z / 2.63, 2.))
		m.ball(
			Vector3(0, -.414 * envelope, z), Vector3(1.43 * envelope, .577 * envelope, .393), m.TAR
		)
		m.ball(
			Vector3(0, -.426 * envelope, z), Vector3(1.452 * envelope, .58 * envelope, .323), m.GOLD
		)
	for s: float in [-1., 1.]:
		_ribs(m, s)
		_aerial(m, s)
	for j: int in 5:
		m.box(Vector3(0, .945, -.61 + j * .235), Vector3(.302, .163, .096), m.IRON)
	return m.finish()


static func _ribs(m: CloudMetal03, s: float) -> void:
	for i: int in 5:
		var z: float = -1.64 + .677 * i
		var frame := Basis(Vector3.BACK, -.36 * s) * Basis(Vector3.RIGHT, .164 * z)
		var p := Vector3(.674 * s, .728 - z * z * .121, z)
		m.box(p, Vector3(.974, .129, .726), m.GOLD, .051, frame)
		m.box(p + frame.y * .079, Vector3(.848, .113, .653), m.OCEAN, .072, frame)
		for j: int in range(-1, 2):
			m.box(
				p + frame * Vector3(.204 * j, .137, 0), Vector3(.016, .011, .64), m.SKY, .003, frame
			)
		m.bolt(p + frame * Vector3(.444 * s, .038, 0), .044)
	m.tube(Vector3(.253 * s, .918, -1.1), Vector3(.27 * s, .913, 1.173), .056, m.LEMON)
	m.tube(Vector3(1.164 * s, .299, 1.13), Vector3(1.201 * s, .184, -1.68), .139, m.NIGHT)


static func _aerial(m: CloudMetal03, s: float) -> void:
	for i: int in 2:
		var p := Vector3((.47 + .126 * i) * s, .983, -.675 - i * .446)
		m.drum(p, .137, .242, m.NIGHT)
		m.drum(p + Vector3.UP * .124, .132, .066, m.GOLD)
		m.drum(p + Vector3.UP * .279, .068, .296, m.INK)
		m.drum(p + Vector3.UP * .415, .099, .071, m.LEMON)
		m.drum(p + Vector3.UP * .461, .069, .042, m.SUN)
		if i == 1:
			m.tube(p + Vector3.UP * .35, p + Vector3.UP * .947, .026, m.TAR)
			m.drum(p + Vector3.UP * .964, .041, .09, m.SUN)


static func vane(i: int, n: int) -> ArrayMesh:
	var m := CloudMetal03.new()
	var u: float = (i + .5) / n
	var span: float = 4.65 * (1. - .94 * pow(u, 1.47))
	var width: float = .762 if i < 9 else .728
	var base := Vector3(0, -.064, 0)
	m.box(base, Vector3(width, .174, span), m.NIGHT, .081)
	m.box(Vector3(0, .012, 0), Vector3(width, .088, span), m.GOLD, .067)
	var blue: Color = [m.OCEAN, Color("263a96"), Color("334aa2")][i % 3]
	m.box(Vector3(0, .039, 0), Vector3(width - .078, .094, span - .131), blue, .048)
	var paint: Color = Color("7a96d7") if i % 2 == 0 else Color("8ba1df")
	for j: int in [-1, 1]:
		m.box(Vector3(.12 * j, .089, 0), Vector3(.016, .01, span - .183), paint, .003)
	var cells := maxi(2, roundi(span / .41))
	for k: int in range(1, cells):
		var z: float = span * (float(k) / cells - .5)
		var seam: bool = k % 4 == 0
		if seam:
			m.box(Vector3(0, .088, z), Vector3(width - .054, .041, .134), m.TAR, .012)
			m.box(Vector3(0, .115, z - .016), Vector3(width - .037, .034, .052), m.GOLD, .009)
			for s: float in [-1., 1.]:
				m.box(Vector3(.238 * s, .128, z), Vector3(.074, .044, .138), m.LEMON, .021)
		else:
			m.box(Vector3(0, .091, z), Vector3(width - .134, .012, .014), paint, .003)
	for s: float in [-1., 1.]:
		m.box(
			Vector3(0, .017, s * (span * .5 - .031)),
			Vector3(width + .018, .196, .091),
			m.LEMON,
			.027
		)
		m.box(
			Vector3(0, -.102, s * (span * .5 - .024)), Vector3(width * .54, .117, .11), m.INK, .021
		)
		m.drum(Vector3(.228 * s, .119, span * .5 - .038), .027, .023, m.TAR)
		m.drum(Vector3(-.228 * s, .119, span * .5 - .038), .026, .017, m.TAR)
	if i in [1, 4, 7]:
		_lamp(m, span)
	return m.finish()


static func plume() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3.ZERO, Vector3(.34, .103, .58), m.GOLD, .022)
	m.box(Vector3(0, .014, 0), Vector3(.298, .112, .526), m.OCEAN, .014)
	m.box(Vector3(0, .068, 0), Vector3(.296, .016, .019), m.SKY, .006)
	m.drum(Vector3(0, 0, .273), .051, .332, m.BRASS, m.AXLE)
	return m.finish()


static func _lamp(m: CloudMetal03, span: float) -> void:
	var q := Vector3(0, -.16, .5 * span)
	m.drum(q, .351, .263, m.IRON, m.FACE)
	m.drum(q + Vector3.BACK * .153, .301, .094, m.NIGHT, m.FACE)
	m.drum(q + Vector3.BACK * .203, .217, .036, m.GOLD, m.FACE)
	m.drum(q + Vector3.BACK * .222, .161, .044, m.SUN, m.FACE)
