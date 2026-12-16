class_name MailRider
extends RefCounted
## Customs passenger. The live load and the figure in each gate share
## lilac ear caps, two round running lamps and a pair of aerials.

const INK := Color("180f2d")
const SUIT := Color("6b20bb")
const TRIM := Color("ab4bec")
const SPARK := Color("ffa5ff")
const PAPER := Color("ffe6bd")
var m := MailMetal.new()


func head() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.687, .52, .518), INK, .112)
	m.box(Vector3(0, .026, .008), Vector3(.693, .499, .537), TRIM, .105)
	m.box(Vector3(0, .021, .141), Vector3(.658, .432, .314), SUIT, .088)
	m.box(Vector3(0, .018, .231), Vector3(.612, .356, .213), INK, .074)
	m.box(Vector3(0, -.196, .294), Vector3(.439, .029, .035), SPARK, .014)
	m.box(Vector3(0, .246, .151), Vector3(.58, .066, .312), m.HONEY, .072)
	for s: float in [-1., 1.]:
		var ear := Vector3(s * .341, .02, .061)
		m.drum(ear, .139, .118, INK, m.AXLE)
		m.drum(ear + Vector3.RIGHT * .046 * s, .103, .08, SPARK, m.AXLE)
		var pin := Vector3(s * .152, .256, .052)
		var tip := pin + Vector3(s * .094, .178, 0)
		m.tube(pin, tip, .024, INK)
		m.drum(tip, .052, .086, SPARK, m.FACE)
		m.bolt(Vector3(s * .247, .151, .323), .017)
	return m.finish()


func lamps(broken: bool) -> ArrayMesh:
	for side: float in [-1., 1.]:
		var p := Vector3(side * .132, .0, .345)
		if broken:
			for slope: float in [-1., 1.]:
				var stroke := Basis(Vector3.BACK, slope * PI * .25)
				m.box(p, Vector3(.044, .193, .038), m.LEMON, .014, stroke)
		else:
			m.drum(p, .082, .038, m.LEMON, m.FACE)
			m.drum(p + Vector3(0, .012, .019), .048, .021, PAPER, m.FACE)
	return m.finish()


func shell() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.458, .31, .397), INK, .092)
	m.box(Vector3(0, -.016, .031), Vector3(.441, .282, .397), SUIT, .068)
	m.box(Vector3(0, -.021, .17), Vector3(.394, .261, .174), m.HONEY, .037)
	m.letter(Vector3(0, -.023, .261), Vector3.RIGHT * .281, Vector3.UP * .172, PAPER, m.TIRES)
	m.drum(Vector3(0, .17, 0), .127, .074, INK)
	return m.finish()


func arm(side: float) -> ArrayMesh:
	var elbow := Vector3(side * .112, -.128, 0)
	var palm := elbow + Vector3(side * .016, -.138, .061)
	m.drum(Vector3.ZERO, .097, .142, INK, m.AXLE)
	m.tube(Vector3.ZERO, elbow, .064, TRIM)
	m.tube(elbow, palm, .049, INK)
	m.drum(palm, .084, .093, m.HONEY, m.FACE)
	for s: float in [-1., 1.]:
		var p := palm + Vector3(s * .062, -.018, .012)
		m.tube(p, p + Vector3(s * .024, -.083, 0), .026, m.TIRES)
	return m.finish()


func boot() -> ArrayMesh:
	m.drum(Vector3.DOWN * .074, .054, .143, INK)
	m.box(Vector3(0, -.137, .042), Vector3(.175, .137, .263), INK, .034)
	m.box(Vector3(0, -.11, .047), Vector3(.18, .108, .263), TRIM, .036)
	m.box(Vector3(0, -.138, .182), Vector3(.179, .068, .054), m.HONEY, .026)
	return m.finish()


func ticket() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.243, .147, .025), m.PEACH, .021)
	m.letter(Vector3.BACK * .015, Vector3.RIGHT * .228, Vector3.UP * .136, PAPER, SUIT)
	return m.finish()


func glider(side: float) -> ArrayMesh:
	# The same three horizontal strokes as the violet gate. Fold from
	# short to long and finish each in one luminous tip.
	for i: int in 3:
		var width := .52 + i * .23
		var p := Vector3(side * width * .5, .13 * i, .0)
		m.box(p, Vector3(width, .123, .261), INK, .043)
		m.box(p + Vector3.BACK * .057, Vector3(width - .017, .112, .209), TRIM, .036)
		m.box(p + Vector3.BACK * .127, Vector3(width - .031, .067, .111), PAPER, .032)
		m.box(Vector3(side * width, p.y, .0), Vector3(.058, .125, .274), SPARK, .037)
	m.drum(Vector3.UP * .129, .141, .104, m.HONEY, m.FACE)
	return m.finish()


func spring() -> ArrayMesh:
	m.drum(Vector3.ZERO, .069, .118, m.TIRES)
	m.drum(Vector3.UP * .029, .091, .052, m.TIN)
	m.drum(Vector3.DOWN * .046, .086, .029, m.HONEY)
	return m.finish()
