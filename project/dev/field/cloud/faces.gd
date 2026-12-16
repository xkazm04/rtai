class_name CloudFaces03
extends RefCounted
## Compact enameled heads. Keeping the eyes and headgear on a separate pivot
## lets the gaze acquire the moving manta before the shoulders follow.


static func make(id: int) -> ArrayMesh:
	if id == 0:
		return _tag()
	if id == 1:
		return _halo()
	return _torque()


static func _tag() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3.ZERO, Vector3(.595, .405, .48), m.INK, .09)
	m.box(Vector3(0, .026, .057), Vector3(.558, .348, .473), m.CREAM, .069)
	m.box(Vector3(0, -.082, .275), Vector3(.432, .151, .078), m.TAR, .025)
	m.box(Vector3(0, -.076, .318), Vector3(.298, .058, .018), m.CYAN, .007)
	m.box(Vector3(-.052, .049, -.067), Vector3(.062, .371, .48), m.SLATE, .018)
	for s: float in [-1., 1.]:
		m.drum(Vector3(.31 * s, .011, -.019), .19, .111, m.NIGHT, m.AXLE)
		m.drum(Vector3(.365 * s, .011, -.019), .142, .038, m.IRON, m.AXLE)
		m.drum(Vector3(.389 * s, .011, -.019), .084, .019, m.TAR, m.AXLE)
		m.drum(Vector3(.401 * s, .011, -.019), .058, .014, m.LEMON, m.AXLE)
		m.box(Vector3(.18 * s, .205, .033), Vector3(.098, .081, .13), m.INK)
		m.bar(Vector3(.18 * s, .22, .03), Vector3(.205 * s, .45, -.012), Vector2(.063, .085), m.TAR)
		m.drum(Vector3(.205 * s, .452, -.013), .067, .105, m.NIGHT, m.FACE)
		m.bolt(Vector3(.205 * s, .452, .044), .037)
		for y: float in [.145, -.12]:
			m.bolt(Vector3(.239 * s, y, .294), .015)
	m.tube(Vector3(-.2, .452, -.013), Vector3(.2, .452, -.013), .05, m.GOLD)
	m.box(Vector3(.076, -.023, -.243), Vector3(.159, .113, .039), m.TAR)
	m.box(Vector3(.074, -.028, -.262), Vector3(.082, .039, .017), m.CYAN)
	for s: float in [-1., 1.]:
		m.bolt(Vector3(.165 * s, -.096, -.237), .023)
		m.box(Vector3(.051 * s, .45, -.013), Vector3(.021, .104, .108), m.BRASS, .013)
	return m.finish()


static func _halo() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.ball(Vector3(0, .011, -.037), Vector3(.318, .313, .295), m.MILK)
	m.ball(Vector3(0, -.028, .105), Vector3(.282, .299, .289), m.TAR)
	m.box(Vector3(0, -.247, .173), Vector3(.319, .127, .237), m.MILK, .057)
	for s: float in [-1., 1.]:
		m.bar(
			Vector3(.242 * s, -.056, .139),
			Vector3(.102 * s, -.234, .267),
			Vector2(.108, .109),
			m.CREAM
		)
		m.drum(Vector3(.287 * s, -.029, .026), .164, .106, m.NIGHT, m.AXLE)
		m.drum(Vector3(.349 * s, -.029, .026), .134, .028, m.CREAM, m.AXLE)
		m.drum(Vector3(.367 * s, -.029, .026), .104, .017, m.GOLD, m.AXLE)
		m.drum(Vector3(.377 * s, -.029, .026), .076, .013, m.INK, m.AXLE)
		var cheek := Basis(Vector3.UP, .392 * s) * Basis(Vector3.BACK, .36 * s)
		m.ball(Vector3(.111 * s, .005, .369), Vector3(.079, .042, .016), m.CYAN, cheek)
	var pose := Basis(Vector3.RIGHT, -.21)
	m.spin(
		Vector3(0, .122, .01),
		[
			Vector2(0, 0),
			Vector2(.357, 0),
			Vector2(.37, .042),
			Vector2(.34, .078),
			Vector2(.388, .31),
			Vector2(.36, .343),
			Vector2(0, .343)
		],
		[m.NIGHT, m.LEMON, m.EDGE, m.MILK, m.CREAM, m.MILK],
		pose
	)
	var crest := Vector3(0, .354, .31)
	m.box(crest, Vector3(.076, .199, .073), m.ORANGE, .012)
	m.box(crest + Vector3.BACK * .003, Vector3(.205, .073, .073), m.ORANGE, .012)
	return m.finish()


static func _torque() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.spin(
		Vector3.ZERO,
		[
			Vector2(0, -.237),
			Vector2(.403, -.237),
			Vector2(.424, -.154),
			Vector2(.414, .083),
			Vector2(.35, .235),
			Vector2(.26, .281),
			Vector2(0, .289)
		],
		[m.TAR, m.RED, m.PUMPKIN, m.RED, m.PUMPKIN, m.RED]
	)
	m.box(Vector3(0, -.162, .405), Vector3(.169, .047, .034), m.DARK)
	m.ball(Vector3(0, .023, .276), Vector3(.322, .16, .212), m.NIGHT)
	m.ball(Vector3(0, .009, .336), Vector3(.252, .082, .181), m.SUN)
	for s: float in [-1., 1.]:
		m.drum(Vector3(.4 * s, .023, -.082), .154, .128, m.INK, m.AXLE)
		m.drum(Vector3(.465 * s, .023, -.082), .119, .061, m.ORANGE, m.AXLE)
		var p := Vector3(.186 * s, .238, .201)
		var tilt: Basis = Basis(Vector3.UP, .169 * s) * Basis(Vector3.RIGHT, -.47)
		m.drum(p, .172, .181, m.TAR, tilt * m.FACE)
		m.drum(p + tilt.z * .085, .15, .046, m.STEEL, tilt * m.FACE)
		m.drum(p + tilt.z * .118, .116, .024, m.NIGHT, tilt * m.FACE)
		m.ball(p + tilt.z * .13, Vector3(.091, .091, .032), m.SKY, tilt)
		m.ball(
			p + tilt.z * .163 + Vector3(-.023, .024, 0), Vector3(.042, .023, .011), m.CREAM, tilt
		)
		m.bolt(Vector3(s * .326, -.158, .261))
	m.bar(Vector3(-.169, .264, .216), Vector3(.169, .264, .216), Vector2(.052, .073), m.INK)
	return m.finish()
