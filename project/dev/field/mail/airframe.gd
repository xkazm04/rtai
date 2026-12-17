class_name MailAirframe
extends RefCounted
## Section lofts run from nose (-Z) to tail. The swept paint and all
## inspection panels share the planform, including the small tip dihedral.

const POD := Vector3(1.194, -.056, 2.463)
const PAINT := Color("fb6909")
const KEEL := MailWing.KEEL
const WARM := Color("ede2df")
const GLASS := Color("142343")
const MARK := MailWing.MARK
const THRUST := Color("ffe6ff")
const SEAMS := MailWing.SEAMS
var m := MailMetal.new()
var paint := PAINT
var base := WARM
var enemy: bool
var commander: bool


func build(hostile: bool, ace: bool = false) -> ArrayMesh:
	enemy = hostile
	commander = ace
	if enemy:
		base = Color("302634") if not ace else Color("6d1021")
		paint = Color("ff2c12") if not ace else Color("ffd25b")
	_body()
	_canopy()
	if hostile:
		_overwatch(ace)
	if ace:
		MailCommander.new().build(m)
	var wing := MailWing.new(m, base, paint, enemy)
	wing.ace = ace
	for s: float in [-1., 1.]:
		wing.build(s)
		if not enemy:
			_engine(s)
	if enemy:
		_nozzle(Vector3(0., -.056, -.4), .92)  # Lighter single engine on the interceptor.
	else:
		_brake()
	return m.finish()


func _body() -> void:
	# A station is (width, height, elevation, depth).
	var hull: Array[Vector4] = [
		Vector4(.015, .015, -.173, -5.34),
		Vector4(.225, .227, -.086, -4.59),
		Vector4(.448, .389, -.05, -3.76),
		Vector4(.649, .524, -.028, -2.61),
		Vector4(.845, .69, .005, -1.05),
		Vector4(.957, .701, .015, -.416),
		Vector4(.953, .696, .02, -.369),
		Vector4(.904, .637, .04, .45),
		Vector4(.894, .598, .045, 1.14),
		Vector4(.849, .535, .013, 1.357),
		Vector4(.781, .44, .0, 1.57),
		Vector4(.622, .403, .0, 1.935),
		Vector4(.562, .358, .0, 1.99),
		Vector4(.02, .02, .0, 2.01)
	]
	for i: int in range(1, hull.size()):
		var tone := base
		if i in [1, 6, 12, 13]:
			tone = KEEL
		if i == 2 or i == 10:
			tone = paint
		_loft(Vector3.ZERO, hull[i - 1], hull[i], tone)
	m.box(Vector3(.0, .596, .346), Vector3(.482, .223, 1.858), base, .13)
	m.box(Vector3(.0, .696, .963), Vector3(.463, .08, .512), paint, .06)
	for i: int in 6:
		m.box(Vector3(.0, .714, -.213 + .102 * i), Vector3(.314, .028, .064), KEEL, .012)


func _brake() -> void:
	var p := Vector3(0., -.017, 1.914)
	m.box(p, Vector3(1.11, .593, .498), m.TIRES, .183)
	m.box(p + Vector3.BACK * .133, Vector3(.874, .432, .492), SEAMS, .089)
	for s: float in [-1., 1.]:
		var d := Vector3(s * .253, .0, .0)
		m.box(p + d + Vector3.BACK * .244, Vector3(.342, .34, .284), KEEL, .029)
		m.box(p + d + Vector3.UP * .238, Vector3(.301, .187, .464), paint, .042)
		m.drum(p + d + Vector3.BACK * .395, .131, .091, m.TIN, m.FACE)
		m.drum(p + d + Vector3.BACK * .443, .095, .026, KEEL, m.FACE)
		for j: int in 3:
			var screw := d + Vector3(.182 * s, .048 + j * .077, .393)
			m.bolt(p + screw, .029)


func _overwatch(lead: bool) -> void:
	var p := Vector3(0., .506, -2.111)
	var light_strip := Color("ff1b12") if not lead else Color("fff094")
	for side: int in [-1, 1]:
		var sill := p + Vector3.RIGHT * .458 * side
		m.box(sill, Vector3(.147, .125, 1.3), KEEL, .044)
		m.box(sill + Vector3.UP * .063, Vector3(.069, .091, .964), light_strip, .019)
		var intake := Vector3(side * .776, .0, -1.592)
		m.box(intake, Vector3(.456, .557, .12), MARK, .047)
		m.box(intake + Vector3.FORWARD * .061, Vector3(.397, .44, .037), KEEL, .037)
		for j: int in 3:
			var blade := intake + Vector3(.0, (j - 1.) * .133, -.092)
			m.cuboid(blade, Vector3(.337, .023, .029), m.IRON)


func _canopy() -> void:
	var p := Vector3(0., .401, -2.116)
	m.ellipse(p, Vector3(.536, .658, 1.411), KEEL, 28)
	m.ellipse(p + Vector3.UP * .021, Vector3(.471, .666, 1.317), GLASS, 28)
	for i: int in 2:
		var frame := p + Vector3.BACK * (.166 + i * .572)
		m.ellipse(frame, Vector3(.485 - i * .049, .727 - i * .126, .113), m.TIN, 28)
		m.ellipse(
			frame + Vector3.BACK * .041, Vector3(.477 - i * .05, .726 - i * .124, .114), KEEL, 28
		)


func _engine(s: float) -> void:
	var p := Vector3(POD.x * s, POD.y, .0)
	var shell: Array[Vector4] = [
		Vector4(.03, .03, .0, -2.361),
		Vector4(.35, .351, .0, -2.283),
		Vector4(.427, .437, .0, -2.212),
		Vector4(.503, .461, .0, -1.857),
		Vector4(.61, .55, .0, -1.022),
		Vector4(.616, .55, .0, -.933),
		Vector4(.627, .57, .0, -.31),
		Vector4(.627, .574, .0, .421),
		Vector4(.643, .592, .0, .578),
		Vector4(.66, .613, .0, 1.337),
		Vector4(.644, .595, .0, 1.753),
		Vector4(.605, .542, .0, 1.833)
	]
	for i: int in range(1, shell.size()):
		var tone := base
		if i in [1, 5, 8, 11]:
			tone = KEEL
		if i == 2:
			tone = paint
		_loft(p, shell[i - 1], shell[i], tone)
	MailNozzle.new().build(m, p + Vector3.BACK * 1.839)
	for i: int in 10:
		var a := i * TAU / 10.
		var d := Vector3(sin(a), cos(a), 0.)
		m.box(
			p + d * Vector3(.643, .593, 0.) + Vector3.BACK * 1.168,
			Vector3(.023, .017, 1.071),
			SEAMS,
			.009,
			Basis(Vector3.BACK, -a)
		)


func _nozzle(offset: Vector3, k: float) -> void:
	var p := offset + Vector3.BACK * 1.839
	m.drum(p, .564 * k, .267, m.TIRES, m.FACE)
	m.drum(p + Vector3.BACK * .163, .523 * k, .082, MARK, m.FACE)
	m.drum(p + Vector3.BACK * .313, .476 * k, .416, KEEL, m.FACE)
	m.drum(p + Vector3.BACK * .489, .477 * k, .041, MARK, m.FACE)
	m.drum(p + Vector3.BACK * .513, .462 * k, .023, KEEL, m.FACE)
	m.drum(p + Vector3.BACK * .542, .454 * k, .065, MARK, m.FACE)
	m.drum(p + Vector3.BACK * .576, .408 * k, .085, m.CITRUS if enemy else m.VIOLET, m.FACE)
	m.drum(p + Vector3.BACK * .602, .342 * k, .064, THRUST, m.FACE)
	for i: int in 12 if enemy else 24:
		var a := i * TAU / (12. if enemy else 24.)
		var d := Vector3(sin(a), cos(a), 0.)
		var tone := m.TIN if i % 3 else m.SLATE
		m.box(
			p + d * .486 * k + Vector3.BACK * .324,
			Vector3(.118, .06, .298),
			tone,
			.026,
			Basis(Vector3.BACK, -a)
		)


func _loft(p: Vector3, a: Vector4, b: Vector4, tone: Color) -> void:
	var n := 16 if enemy and not commander else 24
	for i: int in n:
		var u := i * TAU / n
		var v := (i + 1) * TAU / n
		var a0 := _radial(a, u)
		var a1 := _radial(a, v)
		var b0 := _radial(b, u)
		var b1 := _radial(b, v)
		var nu := (b0 - a0).cross(Vector3(cos(u), -sin(u), 0.)).normalized()
		var nv := (b1 - a1).cross(Vector3(cos(v), -sin(v), 0.)).normalized()
		m.curved(
			PackedVector3Array([p + a0, p + b0, p + b1, p + a1]),
			PackedVector3Array([nu, nu, nv, nv]),
			tone
		)


func _radial(station: Vector4, angle: float) -> Vector3:
	return Vector3(sin(angle) * station.x, cos(angle) * station.y + station.z, station.w)
