class_name CloudRivet03
extends RefCounted
## Ivory service block, cable loop, inset paired lenses and striped safety collar.
## One surface per assembly so the head and chest inherit the same recoil light.

const POSTER: Texture2D = preload("res://features/characters/art/d5/portraits/rivet_neutral.png")
const GLASS := Color("181328")
const PAINT := Color("ff4216")
const STEAM := Color("fffaca")
const CUT: Array[Vector2] = [
	Vector2(151, 99),
	Vector2(167, 74),
	Vector2(209, 40),
	Vector2(243, 17),
	Vector2(289, 17),
	Vector2(327, 37),
	Vector2(377, 46),
	Vector2(410, 80),
	Vector2(431, 120),
	Vector2(428, 173),
	Vector2(409, 200),
	Vector2(379, 222),
	Vector2(363, 223),
	Vector2(384, 244),
	Vector2(393, 283),
	Vector2(386, 319),
	Vector2(439, 341),
	Vector2(475, 388),
	Vector2(490, 437),
	Vector2(449, 456),
	Vector2(79, 448),
	Vector2(92, 404),
	Vector2(131, 371),
	Vector2(151, 351),
	Vector2(149, 299),
	Vector2(167, 275),
	Vector2(150, 225),
	Vector2(139, 222),
	Vector2(125, 170),
	Vector2(132, 163),
	Vector2(125, 126)
]


static func badge(canvas: CanvasItem, origin: Vector2, width: float, tint: Color) -> void:
	var pixels := PackedVector2Array()
	var uv := PackedVector2Array()
	for point: Vector2 in CUT:
		@warning_ignore("return_value_discarded")
		pixels.append(origin + Vector2(510 - point.x, point.y - 7) * (width / 450.))
		@warning_ignore("return_value_discarded")
		uv.append(point / 512.)
	canvas.draw_polygon(pixels, PackedColorArray([tint]), uv, POSTER)
	@warning_ignore("return_value_discarded")
	pixels.append(pixels[0])
	canvas.draw_polyline(pixels, GLASS, maxf(1., width * .025), true)


static func helmet() -> ArrayMesh:
	var m := CloudMetal03.new()
	var tilt := Basis(Vector3.RIGHT, -.071)
	m.box(Vector3.ZERO, Vector3(.704, .666, .691), m.INK, .146)
	m.box(Vector3(0, .026, .072), Vector3(.691, .656, .625), m.CREAM, .099, tilt)
	m.box(Vector3(0, -.099, .356), Vector3(.533, .349, .086), Color("d4b8a2"), .061, tilt)
	m.box(Vector3(0, .059, .401), Vector3(.655, .227, .135), m.TAR, .043, tilt)
	m.box(Vector3(0, .057, .469), Vector3(.613, .182, .047), m.STEEL, .021, tilt)
	m.box(Vector3(0, .056, .491), Vector3(.575, .143, .037), GLASS, .012, tilt)
	m.box(Vector3(0, .251, .316), Vector3(.641, .128, .203), m.CREAM, .03, tilt)
	m.box(Vector3(0, .352, .023), Vector3(.327, .077, .395), m.INK, .027)
	m.box(Vector3(0, .406, .023), Vector3(.302, .107, .342), m.CREAM, .027)
	m.box(Vector3(0, .409, .198), Vector3(.183, .043, .018), m.IRON, .006)
	for side: float in [-1., 1.]:
		var slant := Basis(Vector3.BACK, .065 * side)
		m.box(Vector3(.139 * side, .058, .515), Vector3(.168, .046, .017), STEAM, .006, slant)
		m.bolt(Vector3(.248 * side, .248, .412), .021)
		m.bolt(Vector3(.218 * side, -.228, .387), .021)
		m.bolt(Vector3(.101 * side, .453, .123), .016)
		m.drum(Vector3(.343 * side, .027, -.046), .188, .106, m.NIGHT, m.AXLE)
		m.drum(Vector3(.406 * side, .027, -.046), .142, .042, m.STEEL, m.AXLE)
		m.drum(Vector3(.434 * side, .027, -.046), .103, .026, m.INK, m.AXLE)
		m.drum(Vector3(.451 * side, .027, -.046), .078, .026, m.MILK, m.AXLE)
		m.drum(Vector3(.459 * side, .027, -.046), .041, .033, m.IRON, m.AXLE)
		_cable(m, side)
	_back(m)
	return m.finish()


static func _cable(m: CloudMetal03, s: float) -> void:
	var pts: Array[Vector3] = [
		Vector3(.116, .426, -.021),
		Vector3(.217, .426, -.163),
		Vector3(.296, .377, -.271),
		Vector3(.341, .275, -.351),
		Vector3(.36, .134, -.404),
		Vector3(.37, .026, -.391),
		Vector3(.388, -.053, -.311),
		Vector3(.389, -.033, -.161)
	]
	for j: int in range(1, pts.size()):
		var side := Vector3(s, 1., 1.)
		m.tube(pts[j - 1] * side, pts[j] * side, .034, GLASS)
		m.drum(pts[j] * side, .037, .058, m.IRON if j in [1, 6] else GLASS)


static func collar(m: CloudMetal03) -> void:
	m.drum(Vector3(0, .383, 0), .474, .246, m.TAR)
	m.drum(Vector3(0, .387, 0), .481, .19, GLASS)
	for j: int in 12:
		var basis := Basis(Vector3.UP, j * TAU / 12.)
		var p := basis.z * .478 + Vector3.UP * .386
		m.box(p, Vector3(.106, .222, .037), PAINT, .01, basis * Basis(Vector3.BACK, -.606))
	m.drum(Vector3(0, .501, 0), .435, .035, m.INK)
	m.drum(Vector3(0, .53, 0), .345, .061, m.IRON)


static func _back(m: CloudMetal03) -> void:
	m.box(Vector3(0, .015, -.325), Vector3(.574, .467, .091), m.CREAM, .061)
	m.box(Vector3(0, .047, -.371), Vector3(.402, .221, .042), m.INK, .034)
	for i: int in 3:
		m.box(Vector3(0, .107 - .06 * i, -.396), Vector3(.286, .028, .024), m.STEEL, .011)
	for side: float in [-1., 1.]:
		for h: float in [-.135, .169]:
			m.bolt(Vector3(side * .222, h, -.384), .021)
	m.box(Vector3(0, -.139, -.381), Vector3(.271, .05, .024), m.TAR, .011)
	m.box(Vector3(0, -.139, -.396), Vector3(.196, .026, .014), m.CYAN, .006)
