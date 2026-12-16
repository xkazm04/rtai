class_name CloudLimbs03
extends RefCounted

const LENGTH: Array[float] = [.349, .429, .514]
const RADIUS: Array[float] = [.134, .098, .203]
const REACH: Array[float] = [.426, .408, .618]


static func shoulder(id: int) -> ArrayMesh:
	var m := CloudMetal03.new()
	var r: float = RADIUS[id]
	var shell: Color = m.PUMPKIN if id == 2 else m.CREAM
	m.drum(Vector3.ZERO, r * 1.41, r * 2.14, m.TAR, m.AXLE)
	m.drum(Vector3(0, -LENGTH[id] * .53, 0), r * .84, LENGTH[id], m.IRON)
	m.drum(Vector3(0, -LENGTH[id], 0), r, r * 1.7, m.TAR, m.AXLE)
	m.spin(
		Vector3.ZERO,
		[
			Vector2(r * 1.47, -r * .51),
			Vector2(r * 1.62, -r * .43),
			Vector2(r * 1.56, r * .42),
			Vector2(r * 1.17, r * 1.13),
			Vector2(r * .71, r * 1.35),
			Vector2(0, r * 1.38)
		],
		[m.INK, shell, shell, shell, m.MILK if id < 2 else m.RED]
	)
	for s: float in [-1., 1.]:
		m.drum(Vector3(r * 1.42 * s, 0, 0), r * .47, r * .39, m.INK, m.AXLE)
		m.drum(Vector3(r * 1.66 * s, 0, 0), r * .22, r * .19, m.LEMON, m.AXLE)
	if id == 1:
		m.box(Vector3(0, 0, .151), Vector3(.046, .124, .028), m.ORANGE)
		m.box(Vector3(0, 0, .151), Vector3(.121, .048, .03), m.ORANGE)
	else:
		m.bolt(Vector3(r * .29, r * .31, r * 1.5), r * .17)
	return m.finish()


static func forearm(id: int) -> ArrayMesh:
	var m := CloudMetal03.new()
	var reach: float = REACH[id]
	var r: float = [.18, .089, .215][id]
	m.drum(Vector3(0, -reach * .44, 0), r * .78, reach * .92, m.INK)
	m.spin(
		Vector3(0, -reach * .51, 0),
		[
			Vector2(r * .71, -reach * .46),
			Vector2(r, -reach * .42),
			Vector2(r * 1.07, -reach * .34),
			Vector2(r * 1.09, -reach * .21),
			Vector2(r * 1.11, reach * .19),
			Vector2(r, reach * .26),
			Vector2(r * .81, reach * .31)
		],
		[m.TAR, m.IRON, m.CYAN if id == 0 else m.GOLD, m.CREAM, m.EDGE, m.INK]
	)
	var p := Vector3(0, -reach, 0)
	m.box(p, Vector3(r * 1.47, r * 1.23, r * 1.79), m.NIGHT, r * .3)
	for i: int in 3:
		m.box(
			p + Vector3(0, -r * .31, r * (i - 1) * .579),
			Vector3(r * 1.58, r * .83, r * .51),
			m.INK,
			r * .122
		)
		m.bolt(p + Vector3(-r * .795, -r * .33, r * (i - 1) * .579), r * .136, m.AXLE)
	m.box(p + Vector3(0, r * .045, r * .773), Vector3(r * 1.33, r * .73, r * .641), m.IRON)
	return m.finish()


static func boot(id: int) -> ArrayMesh:
	var m := CloudMetal03.new()
	if id == 0:
		m.box(Vector3(0, .068, .084), Vector3(.434, .126, .683), m.TAR, .073)
		m.box(Vector3(0, .159, .119), Vector3(.399, .135, .564), m.INK, .092)
		m.box(Vector3(0, .197, .054), Vector3(.355, .179, .331), m.CREAM, .061)
		m.box(Vector3(0, .068, .431), Vector3(.107, .067, .028), m.GOLD)
		m.drum(Vector3(0, .222, .036), .123, .387, m.INK, m.AXLE)
	else:
		m.box(Vector3(0, .084, .162), Vector3(.186, .13, .373), m.INK)
		m.box(
			Vector3(0, .12, .162),
			Vector3(.181, .153, .371),
			m.CREAM,
			.077,
			Basis(Vector3.RIGHT, .29)
		)
		m.bar(Vector3(0, 0, -.116), Vector3(0, .179, 0), Vector2(.123, .107), m.NIGHT)
		m.drum(Vector3(0, .196, 0), .077, .188, m.GOLD, m.AXLE)
	return m.finish()


static func strut(id: int, upper: bool) -> ArrayMesh:
	var m := CloudMetal03.new()
	var r: float = .105 if id == 0 else .071
	m.drum(Vector3(0, .5, 0), r * .71, 1., m.INK)
	m.drum(Vector3(0, .27, 0), r, .19, m.IRON)
	m.box(
		Vector3(0, .54, 0), Vector3(2 * r, .51, 2.1 * r), m.CREAM if not upper else m.INK, r * .38
	)
	m.drum(Vector3(0, .751, 0), r * 1.06, .062, m.GOLD)
	if upper:
		m.drum(Vector3.ZERO, r * 1.2, r * 2.74, m.TAR, m.AXLE)
		m.drum(Vector3.ZERO, r * .743, r * 2.91, m.IRON, m.AXLE)
	return m.finish()


static func pinion() -> ArrayMesh:
	var m := CloudMetal03.new()
	var blade := _quill()
	for i: int in 4:
		var b := Basis(Vector3.BACK, -.33 * i).scaled(Vector3(1. - i * .091, 1., 1.))
		var at := Transform3D(b, Vector3(.19, -i * .061, -i * .053))
		m.plate(blade, at, .067, m.MILK, m.INK)
		m.bar(
			at * Vector3(.28, .225, .035),
			at * Vector3(1.26, .092, .035),
			Vector2(.023, .026),
			m.SLATE
		)
		m.bar(
			at * Vector3(.928, .158, .037),
			at * Vector3(1.076, -.14, .037),
			Vector2(.069, .018),
			m.ORANGE
		)
		m.bolt(at * Vector3(.166, .079, .031), .033)
		m.bar(
			at * Vector3(.28, .225, -.035),
			at * Vector3(1.26, .092, -.035),
			Vector2(.024, .024),
			m.INK
		)
		m.bar(
			at * Vector3(.928, .158, -.037),
			at * Vector3(1.076, -.14, -.037),
			Vector2(.066, .022),
			m.ORANGE
		)
		m.bolt(at * Vector3(.166, .079, -.049), .033)
	m.drum(Vector3(.133, .026, 0), .169, .222, m.INK, m.FACE)
	m.drum(Vector3(.133, .026, 0), .091, .263, m.GOLD, m.FACE)
	return m.finish()


static func shade() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.drum(Vector3(0, -.653, 0), .026, 1.52, m.INK)
	m.spin(
		Vector3.ZERO,
		[
			Vector2(.028, -1.208),
			Vector2(.221, -.451),
			Vector2(.227, -.41),
			Vector2(.153, -.303),
			Vector2(.049, -.297)
		],
		[m.CREAM, m.ORANGE, m.ORANGE, m.LEMON]
	)
	for i: int in 7:
		var q := Vector3(sin(TAU * i / 7.), 0, cos(TAU * i / 7.))
		m.bar(
			q * .026 + Vector3.DOWN * 1.189,
			q * .223 + Vector3.DOWN * .426,
			Vector2(.032, .039),
			m.ORANGE
		)
	m.drum(Vector3(0, -1.276, 0), .034, .114, m.GOLD)
	return m.finish()


static func skirt() -> ArrayMesh:
	var m := CloudMetal03.new()
	var path := PackedVector2Array(
		[
			Vector2(0, .044),
			Vector2(.184, -.9),
			Vector2(-.067, -.973),
			Vector2(-.247, -.533),
			Vector2(-.142, 0)
		]
	)
	for j: int in 6:
		var b := Basis(Vector3.UP, .79 + j * .942)
		m.plate(path, Transform3D(b * Basis(Vector3.RIGHT, -.39), b.z * .241), .064, m.CREAM, m.INK)
	return m.finish()


static func _quill() -> PackedVector2Array:
	return PackedVector2Array(
		[
			Vector2(-.076, 0),
			Vector2(.146, .26),
			Vector2(1.256, .112),
			Vector2(1.58, -.065),
			Vector2(1.42, -.141),
			Vector2(.025, -.185)
		]
	)
