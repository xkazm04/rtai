class_name CloudShells03
extends RefCounted
## Center each chassis on its suspension. The two legs, drive wheel, mail
## satchels and feathered stabilizers use their own hinges.


static func chest(id: int) -> ArrayMesh:
	var m := CloudMetal03.new()
	match id:
		0:
			_tag(m)
		1:
			_halo(m)
		2:
			_torque(m)
	return m.finish()


static func _tag(m: CloudMetal03) -> void:
	m.box(Vector3.ZERO, Vector3(.81, .623, .581), m.CREAM, .112)
	m.box(Vector3(0, .24, -.047), Vector3(.824, .219, .546), m.INK, .059)
	m.drum(Vector3(0, .338, 0), .166, .152, m.NIGHT)
	m.box(Vector3(0, -.059, .279), Vector3(.518, .463, .161), m.NIGHT, .051)
	m.box(Vector3(0, -.046, .34), Vector3(.411, .412, .092), m.IRON, .032)
	m.box_light(Vector3(0, -.181, .383), Vector3(.246, .042, .021), m.CYAN)
	for i: int in 3:
		m.box(Vector3(0, .079 - i * .076, .387), Vector3(.272, .038, .024), m.TAR)
	m.box(Vector3(0, -.331, 0), Vector3(.741, .181, .457), m.INK, .025)
	for s: float in [-1., 1.]:
		m.box(
			Vector3(s * .238, .252, .093),
			Vector3(.185, .203, .524),
			m.ORANGE,
			.035,
			Basis(Vector3.RIGHT, .29)
		)
		m.box(Vector3(s * .286, -.327, .209), Vector3(.123, .177, .138), m.SLATE)
		m.bolt(Vector3(s * .272, -.323, .281), .042)
		m.drum(Vector3(s * .414, .099, 0), .152, .135, m.TAR, m.AXLE)
	_parcel(m)
	for s: float in [-1., 1.]:
		m.bar(
			Vector3(.362 * s, -.172, .28), Vector3(.362 * s, .112, .28), Vector2(.032, .036), m.INK
		)
		m.bolt(Vector3(.314 * s, .157, .296), .021)
		m.bolt(Vector3(.313 * s, -.224, .296), .021)
		m.bolt(Vector3(.155 * s, .116, .382), .014)
	for i: int in range(-1, 2):
		m.box(Vector3(.151 * i, -.321, .247), Vector3(.081, .109, .116), m.GOLD, .021)


static func _parcel(m: CloudMetal03) -> void:
	var p := Vector3(0, -.015, -.367)
	m.box(p, Vector3(.657, .491, .261), m.NIGHT, .056)
	m.box(p + Vector3.FORWARD * .074, Vector3(.562, .423, .204), m.BRASS, .039)
	m.box(p + Vector3.FORWARD * .186, Vector3(.404, .254, .026), m.CREAM, .019)
	m.box(p + Vector3.UP * .243, Vector3(.414, .053, .169), m.IRON, .018)
	for s: float in [-1., 1.]:
		m.bar(
			p + Vector3(0, -.043, -.208),
			p + Vector3(.197 * s, .119, -.208),
			Vector2(.031, .018),
			m.ORANGE
		)
		m.box(p + Vector3(.287 * s, .046, -.139), Vector3(.063, .391, .078), m.SLATE, .022)
		m.box(p + Vector3(.279 * s, .093, -.159), Vector3(.082, .117, .086), m.GOLD, .015)
		m.box(p + Vector3(.341 * s, .027, .039), Vector3(.119, .296, .119), m.INK, .021)
		m.drum(p + Vector3(.333 * s, -.163, .044), .103, .151, m.NIGHT)
		m.drum(p + Vector3(.333 * s, -.234, .044), .08, .063, m.CYAN)
	m.drum(p + Vector3(0, -.012, -.225), .039, .021, m.RED, m.FACE)


static func _halo(m: CloudMetal03) -> void:
	m.spin(
		Vector3.ZERO,
		[
			Vector2(.248, -.4),
			Vector2(.231, -.207),
			Vector2(.347, .051),
			Vector2(.365, .182),
			Vector2(.295, .249),
			Vector2(.145, .316),
			Vector2(.094, .347)
		],
		[m.SLATE, m.MILK, m.CREAM, m.EDGE, m.MILK, m.GOLD]
	)
	m.drum(Vector3(0, .358, 0), .119, .29, m.TAR)
	m.drum(Vector3(0, -.277, 0), .265, .082, m.TAR)
	m.box(Vector3(0, -.275, .233), Vector3(.115, .087, .108), m.GOLD)
	for s: float in [-1., 1.]:
		m.bar(Vector3(0, .097, .346), Vector3(.168 * s, .186, .31), Vector2(.061, .036), m.ORANGE)
		m.drum(Vector3(.337 * s, .162, 0), .129, .105, m.INK, m.AXLE)
	m.box(Vector3(0, .006, -.29), Vector3(.325, .421, .23), m.SLATE)
	m.drum(Vector3(0, -.386, 0), .326, .105, m.CREAM)
	m.box(Vector3(-.344, -.379, .022), Vector3(.167, .303, .433), m.BRASS, .039)
	m.box(Vector3(-.412, -.342, .022), Vector3(.057, .153, .398), m.GOLD)
	m.box(Vector3(-.448, -.338, .022), Vector3(.021, .071, .104), m.INK)
	for s: float in [-1., 1.]:
		m.bar(
			Vector3(-.461, -.392, .021),
			Vector3(-.461, -.288, .191 * s),
			Vector2(.027, .024),
			m.CREAM
		)
		m.bar(
			Vector3(.071 * s, -.225, .201),
			Vector3(.182 * s, .053, .264),
			Vector2(.032, .023),
			m.EDGE
		)
		m.bolt(Vector3(.138 * s, .226, .261), .021)
	m.box(Vector3(.0, -.111, .264), Vector3(.091, .027, .027), m.GOLD)


static func _torque(m: CloudMetal03) -> void:
	m.spin(
		Vector3.ZERO,
		[
			Vector2(.439, -.517),
			Vector2(.67, -.297),
			Vector2(.712, -.171),
			Vector2(.707, .197),
			Vector2(.604, .393),
			Vector2(.483, .473),
			Vector2(.268, .514)
		],
		[m.RED, m.INK, m.PUMPKIN, m.RED, m.PUMPKIN, m.NIGHT]
	)
	m.drum(Vector3(0, .463, 0), .38, .175, m.TAR)
	m.drum(Vector3(0, -.19, 0), .732, .143, m.TAR)
	m.box(Vector3(0, -.19, .708), Vector3(.32, .213, .086), m.GOLD)
	m.box(Vector3(0, -.19, .746), Vector3(.23, .135, .044), m.TAR)
	for i: int in 2:
		m.box(Vector3(.013, .247 - i * .086, .691), Vector3(.16, .039, .043), m.TAR)
	for s: float in [-1., 1.]:
		m.bar(
			Vector3(.35 * s, .412, .333), Vector3(.447 * s, -.215, .54), Vector2(.139, .134), m.INK
		)
		m.box(Vector3(.457 * s, -.125, .553), Vector3(.135, .138, .101), m.LEMON)
		m.drum(Vector3(.612 * s, .246, 0), .226, .391, m.TAR, m.AXLE)
	_powerpack(m)


static func _powerpack(m: CloudMetal03) -> void:
	m.box(Vector3(0, .143, -.674), Vector3(1.17, .862, .578), m.NIGHT, .11)
	m.box(Vector3(0, .103, -.78), Vector3(1.116, .652, .481), m.BRASS, .08)
	m.box(Vector3(0, .103, -1.02), Vector3(.81, .573, .111), m.INK, .036)
	for j: int in 4:
		m.box(Vector3(0, j * .13 - .086, -1.084), Vector3(.631, .067, .042), m.NIGHT)
	for s: float in [-1., 1.]:
		m.box(Vector3(.356 * s, .151, -1.089), Vector3(.061, .632, .039), m.GOLD, .011)
		m.box(Vector3(.246 * s, .22, .635), Vector3(.183, .111, .084), m.INK, .026)
		m.box(Vector3(.223 * s, .218, .671), Vector3(.109, .033, .027), m.LEMON, .009)
		m.bolt(Vector3(.232 * s, -.009, .674), .029)
	m.drum(Vector3(0, .538, -.683), .224, 1.35, m.GOLD, m.AXLE)
	for s: float in [-1., 1.]:
		m.drum(Vector3(.387 * s, .538, -.683), .239, .126, m.INK, m.AXLE)
		m.drum(Vector3(.662 * s, .538, -.683), .189, .079, m.IRON, m.AXLE)
		m.drum(Vector3(.705 * s, .538, -.683), .131, .019, m.NIGHT, m.AXLE)


static func axle(rig: Node3D, paint: Material) -> void:
	var m := CloudMetal03.new()
	for s: float in [-1., 1.]:
		m.bar(Vector3(.356 * s, .544, 0), Vector3(.349 * s, 1.15, 0), Vector2(.115, .194), m.RED)
		m.drum(Vector3(.332 * s, .56, 0), .121, .122, m.INK, m.AXLE)
		m.drum(Vector3(.397 * s, .56, 0), .071, .033, m.GOLD, m.AXLE)
	var bracket := m.bake(rig, paint)
	bracket.name = "Axle"


static func wheel() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.drum(Vector3.ZERO, .525, .384, m.TAR, m.AXLE)
	for i: int in 28:
		var b := Basis(Vector3.RIGHT, TAU * i / 28.)
		m.box(b * Vector3(0, .522, 0), Vector3(.383, .073, .095), m.NIGHT, .021, b)
	for s: float in [-1., 1.]:
		m.drum(Vector3(s * .199, 0, 0), .445, .071, m.INK, m.AXLE)
		m.drum(Vector3(s * .239, 0, 0), .366, .018, m.SUN, m.AXLE)
		m.drum(Vector3(s * .259, 0, 0), .315, .042, m.IRON, m.AXLE)
		m.drum(Vector3(s * .281, 0, 0), .231, .043, m.TAR, m.AXLE)
		m.drum(Vector3(s * .304, 0, 0), .142, .059, m.CLAY, m.AXLE)
	return m.finish()
