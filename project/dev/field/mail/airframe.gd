class_name MailAirframe
extends RefCounted
## The three nozzles, tapered outer panels and the cockpit are one rigid airframe.
## Rivet and both flaperons have their own pivots.

const TAIL := Vector3(0., -.015, 1.237)
const POD := Vector3(.94, -.197, 1.025)
const TIP := Vector3(3.21, .117, .459)

var m := MailMetal.new()


func build() -> ArrayMesh:
	m.box(Vector3(0, -.095, -.175), Vector3(1.59, .929, 2.4), m.TIRES, .37)
	m.ellipse(Vector3(0, .01, -1.012), Vector3(.774, .561, .739), m.HONEY)
	m.box(Vector3(0, .09, .799), Vector3(1.361, .934, .65), m.IVORY, .268)
	m.box(Vector3(0, .537, .664), Vector3(.922, .10, .29), m.IVORY, .045)
	m.box(Vector3(0, -.034, .895), Vector3(1.281, .952, .449), m.IVORY, .258)
	m.box(Vector3(0, -.389, .484), Vector3(1.34, .286, 1.26), m.CARBON, .11)
	m.box(Vector3(0, .363, -.137), Vector3(1.25, .289, 1.489), m.CARBON, .212)
	m.box(Vector3(0, .498, -.135), Vector3(1.124, .068, 1.34), m.TIRES, .153)
	_motor(TAIL, .467)
	for s: float in [-1., 1.]:
		_socket(s)
		_wing(s)
		_motor(POD * Vector3(s, 1, 1), .271)
	return m.finish()


func _socket(s: float) -> void:
	var x := s * .711
	m.box(Vector3(x, .26, -.091), Vector3(.246, .452, 1.811), m.IVORY, .149)
	m.box(Vector3(x, .139, -.461), Vector3(.282, .432, 1.15), m.HONEY, .094)
	m.box(Vector3(s * .583, .502, -.17), Vector3(.156, .097, 1.54), m.IVORY, .052)
	m.box(Vector3(x, .433, .685), Vector3(.201, .112, .327), m.CARBON, .038)
	m.box(Vector3(s * .822, -.1, .07), Vector3(.571, .641, 1.926), m.IVORY, .172)
	m.box(Vector3(s * .91, -.144, .347), Vector3(.603, .643, 1.311), m.IVORY, .153)
	m.box(Vector3(s * .902, -.377, .243), Vector3(.572, .307, 1.431), m.CARBON, .135)
	for z: float in [-.61, .426]:
		m.bolt(Vector3(.605 * s, .564, z), .033, Basis.IDENTITY)
	m.box(Vector3(s * .542, -.42, 1.), Vector3(.193, .227, .259), m.TIRES, .031)
	m.bolt(Vector3(s * .54, -.414, 1.139), .057)
	m.box(Vector3(s * .542, .346, 1.089), Vector3(.185, .146, .105), m.HONEY, .046)
	for k: int in 3:
		m.box(Vector3(s * .768, .053, .689 - k * .144), Vector3(.402, .16, .069), m.CARBON, .02)


func _motor(center: Vector3, r: float) -> void:
	for row: Vector3 in [
		Vector3(1.06, -.6, .72),
		Vector3(1., -.37, .411),
		Vector3(.93, -.18, .19),
		Vector3(.91, .001, .209),
		Vector3(.82, .104, .137),
		Vector3(.69, .164, .119),
		Vector3(.514, .221, .063),
		Vector3(.464, .25, .108)
	]:
		var color := m.CARBON
		if row.x == 1.:
			color = m.SLATE
		elif is_equal_approx(row.x, .91):
			color = m.TIRES
		elif is_equal_approx(row.x, .69):
			color = Color("116968")
		elif row.x < .49:
			color = m.JADE
		elif row.x < .56:
			color = Color("abfff5")
		m.drum(center + Vector3.BACK * r * row.y, r * row.x, r * row.z, color, m.FACE)
	for i: int in 16:
		var a := i * TAU / 16.
		var rot := Basis(Vector3.BACK, a)
		var pin := center + rot * Vector3(0, r * .626, r * .248)
		m.box(pin, Vector3(.144, .102, .069) * r, m.JADE, .008, rot)
		if i % 4 == 0:
			m.bolt(center + rot * Vector3(0, r * .886, r * .114), r * .062)


func _point(x: float, f: float) -> Vector3:
	var t := (absf(x) - .85) / 2.4
	var edge := .472 + .114 * t
	var z := lerpf(edge, -1.028 + .558 * t, f)
	return Vector3(x, .104 + .091 * f - .012 * t, z)


func _panel(a: float, b: float, tone: Color) -> void:
	var u := _point(a, 0.)
	var v := _point(b, 0.)
	var w := _point(b, 1.)
	var y := _point(a, 1.)
	var drop := Vector3.DOWN * .204
	m.quad(u, v, w, y, tone)
	m.quad(y, w, w + drop, y + drop, m.HONEY)
	m.quad(u + drop, v + drop, v, u, tone.darkened(.16))
	m.quad(u + drop, y + drop, w + drop, v + drop, m.SLATE)
	m.quad(u, y, y + drop, u + drop, m.SLATE)
	m.quad(v, v + drop, w + drop, w, m.SLATE)


func _wing(s: float) -> void:
	var xs: Array[float] = [.721, 1.21, 1.277, 2.686, 2.71, 3.051, 3.227]
	for i: int in range(1, xs.size()):
		var c: Color = [m.TIRES, m.TIRES, m.IVORY, m.CITRUS, m.HONEY, m.IVORY, m.TIRES][i]
		var a: float = xs[i - 1] * s
		var b: float = xs[i] * s
		_panel(minf(a, b), maxf(a, b), c)
	var p := _point(2.197 * s, .548) + Vector3.UP * .009
	m.letter(p, Vector3(.514, -.002 * s, .076 * s), Vector3(0, .042, -.507))
	var line := _point(1.27 * s, .196)
	m.stripe(
		line + Vector3.UP * .007,
		_point(3.086 * s, .196) + Vector3.UP * .007,
		Vector3.UP,
		.014,
		m.TIRES
	)
	for i: int in 8:
		m.bolt(_point((1.343 + i * .226) * s, .244) + Vector3.UP * .003, .017, Basis.IDENTITY)
	m.box(_point(1.31 * s, .174), Vector3(.348, .135, .44), m.TIRES, .045)
	m.box(_point(1.31 * s, .192) + Vector3.UP * .086, Vector3(.169, .037, .139), m.SLATE, .026)
	m.box(_point(3.144 * s, .62) + Vector3.UP * .027, Vector3(.086, .042, .575), m.JADE, .018)


func aileron(s: float) -> ArrayMesh:
	var span := Vector3(1.433, .103, .313)
	m.box(Vector3(s * .693, -.057, .128), span, m.IVORY, .044)
	m.box(Vector3(s * .693, -.111, .131), Vector3(1.433, .087, .313), m.SLATE, .03)
	for x: float in [.054, 1.34]:
		m.box(Vector3(s * x, -.019, .098), Vector3(.087, .132, .368), m.CARBON, .035)
	return m.finish()


## Vented underside and registration plates exposed by a score roll.
func registration() -> ArrayMesh:
	m.box(Vector3(0, -.489, -.01), Vector3(1.05, .216, 1.751), m.TIRES, .123)
	m.box(Vector3(0, -.611, -.023), Vector3(.874, .078, 1.368), m.HONEY, .131)
	m.box(Vector3(0, -.644, .291), Vector3(.729, .068, .625), m.CARBON, .073)
	for i: int in 4:
		var z := .059 + i * .146
		m.box(Vector3(0, -.681, z), Vector3(.61, .038, .067), m.TIN, .018)
	m.box(Vector3(0, -.66, -.34), Vector3(.755, .053, .364), m.IVORY, .041)
	m.box(Vector3(0, -.697, -.34), Vector3(.384, .039, .159), m.CARBON, .026)
	m.box(Vector3(0, -.724, -.34), Vector3(.303, .036, .076), m.JADE, .022)
	for s: float in [-1., 1.]:
		m.box(Vector3(.916 * s, -.491, .026), Vector3(.389, .131, 1.505), m.IVORY, .072)
		m.box(Vector3(.916 * s, -.551, .145), Vector3(.325, .08, .597), m.SLATE, .049)
		_registration(s)
	return m.finish()


func _registration(s: float) -> void:
	var band := Vector3.DOWN * .225
	var xs: Array[float] = [1.13, 1.4, 1.47, 2.788, 3.012, 3.18]
	var colors: Array[Color] = [m.CARBON, m.IVORY, m.SLATE, m.CITRUS, m.IVORY, m.TIRES]
	for i: int in range(1, xs.size()):
		var low := minf(s * xs[i], s * xs[i - 1])
		var high := maxf(s * xs[i], s * xs[i - 1])
		m.quad(
			_point(low, .117) + band,
			_point(low, .96) + band,
			_point(high, .96) + band,
			_point(high, .117) + band,
			colors[i]
		)
	var at := _point(2.167 * s, .538) + Vector3.DOWN * .251
	m.letter(at, Vector3(.75, -.004 * s, .11 * s), Vector3(0., -.039, .524))
	m.box(_point(3.127 * s, .571) + band, Vector3(.068, .06, .667), m.JADE, .018)
	for x: float in [1.32, 2.893]:
		var a := _point(s * x, .88) + Vector3.DOWN * .243
		var b := _point(s * x, .233) + Vector3.DOWN * .243
		m.stripe(a, b, Vector3.DOWN, .043, m.HONEY)
