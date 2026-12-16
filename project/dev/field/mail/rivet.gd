class_name MailRivet
extends RefCounted
## Rounded two-shell head with a bolted spine, carrying loop, a service
## block and a pair of warm inset lights. The local nose is negative Z.

const STRIPE := Color("ea341b")
const EYES := Color("fff7a4")
const SEAMS := Color("57383a")
const CREAM := Color("ffe6be")
const STEPS := 24

var m := MailMetal.new()


func body() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.621, .495, .443), m.TIRES, .096)
	m.box(Vector3(0, 0, .137), Vector3(.622, .42, .242), CREAM, .075)
	m.box(Vector3(0, -.013, .248), Vector3(.396, .305, .054), m.TIRES, .025)
	for i: int in 3:
		m.box(Vector3(0, -.092 + i * .085, .279), Vector3(.302, .034, .023), m.TIN, .012)
	for x: float in [-.227, .227]:
		for y: float in [-.142, .142]:
			m.bolt(Vector3(x, y, .253), .024)
		# Shoulder sockets.
		m.drum(Vector3(x * 1.41, .05, 0), .161, .126, m.SLATE, m.AXLE)
		m.drum(Vector3(x * 1.61, .05, 0), .133, .118, m.TIRES, m.AXLE)
	_collar()
	return m.finish()


func _collar() -> void:
	m.drum(Vector3(0, .248, 0), .387, .239, m.CARBON)
	m.drum(Vector3(0, .25, 0), .393, .205, STRIPE)
	m.drum(Vector3(0, .374, 0), .229, .136, m.TIRES)
	var back := Vector3(0, 0, .396)
	for i: int in 11:
		var rot := Basis(Vector3.UP, i * TAU / 11.)
		var p := rot * back + Vector3.UP * .25
		var right := rot.x * .107
		var d := Vector3.UP * .096 + rot.x * .054
		var a := p - right * .5 - d
		var c := p + right * .5 + d
		m.quad(a, a + right, c, c - right, m.CARBON)


func head() -> ArrayMesh:
	_shell()
	m.box(Vector3(0, .273, -.018), Vector3(.219, .127, .218), m.TIRES, .033)
	m.box(Vector3(0, .308, -.021), Vector3(.206, .103, .224), CREAM, .029)
	m.bolt(Vector3(0, .302, .093), .019)
	m.box(Vector3(0, -.019, -.268), Vector3(.583, .22, .141), SEAMS, .04)
	m.box(Vector3(0, -.019, -.306), Vector3(.552, .19, .108), m.CARBON, .026)
	for s: float in [-1., 1.]:
		_ear(s)
	_handle()
	return m.finish()


func eye() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.158, .04, .026), EYES, .012)
	return m.finish()


func _shell() -> void:
	# Two halves close along the wide dark meridian. A short lower taper
	# keeps the jaw clear of the collar when the neck turns.
	var profile := PackedVector2Array(
		[
			Vector2(.0, -.306),
			Vector2(.153, -.303),
			Vector2(.226, -.229),
			Vector2(.298, -.077),
			Vector2(.302, .094),
			Vector2(.28, .183),
			Vector2(.207, .254),
			Vector2(.093, .285),
			Vector2(.0, .285)
		]
	)
	for j: int in range(1, profile.size()):
		var low := profile[j - 1]
		var high := profile[j]
		for i: int in STEPS:
			var a := i * TAU / STEPS
			var b := (i + 1) * TAU / STEPS
			var tint := CREAM if j > 1 else m.TIRES
			m.quad(_on(low, a), _on(low, b), _on(high, b), _on(high, a), tint)
		var lower := _on(low, 0.) + Vector3.BACK * .003
		var upper := _on(high, 0.) + Vector3.BACK * .003
		m.tube(lower, upper, .012, SEAMS)
		if j in [2, 3, 4, 5, 6]:
			m.bolt(upper, .022)


func _on(level: Vector2, angle: float) -> Vector3:
	return Vector3(sin(angle) * level.x, level.y, cos(angle) * level.x * .952)


func _ear(s: float) -> void:
	var ear := Vector3(.288 * s, .016, .026)
	var axis := m.AXLE
	m.drum(ear, .156, .118, m.TIRES, axis)
	m.drum(ear + Vector3(s * .056, 0, 0), .124, .077, SEAMS, axis)
	m.drum(ear + Vector3(s * .087, 0, 0), .107, .046, CREAM, axis)
	m.drum(ear + Vector3(s * .111, 0, 0), .067, .023, m.TIN, axis)
	m.bolt(ear + Vector3(s * .121, 0, 0), .033, axis)
	for y: float in [-.117, .102]:
		m.bolt(Vector3(s * .162, y, .247), .02)


func _handle() -> void:
	for s: float in [-1., 1.]:
		var a := Vector3(s * .324, .082, .118)
		var b := Vector3(s * .282, .354, .107)
		var c := Vector3(s * .167, .476, .068)
		m.tube(a, b, .029, m.TIRES)
		m.tube(b, c, .029, m.TIRES)
		m.drum(b, .032, .066, m.CARBON, m.FACE)
		m.drum(c, .048, .101, m.TIRES, m.FACE)
		m.bolt(c + Vector3.BACK * .058, .021)
	m.drum(Vector3(0, .476, .068), .035, .334, m.CARBON, m.AXLE)
	m.drum(Vector3(0, .476, .068), .043, .244, m.HONEY, m.AXLE)
