class_name MailLoop
extends RefCounted
## Indexed radial profile, one rigid assembly per sorting gate.
## Radius ten is the playable inside edge in local space.

const PIECES := 96
const RIM := Color("2a364c")
const LIGHT := Color("74ffca")
const EXPRESS := Color("fff937")
var m := MailMetal.new()


func build(gold: bool, hatch: bool = false) -> ArrayMesh:
	var accent := m.CITRUS if gold else m.TIN
	var glow := EXPRESS if gold else LIGHT
	if hatch:
		accent = MailHanger.PLUM
		glow = MailHanger.LILAC
	_face(Vector3(9.96, .41, 10.08), .67, m.TIRES)
	_face(Vector3(10.08, .67, 10.24), .67, m.CARBON)
	_face(Vector3(10.24, .67, 10.36), .689, accent)
	_face(Vector3(10.36, .689, 11.46), .714, glow)
	_face(Vector3(11.46, .714, 11.59), .69, accent)
	_face(Vector3(11.59, .69, 11.77), .662, m.CARBON)
	_face(Vector3(11.77, .662, 11.89), .475, m.SLATE)
	_face(Vector3(11.89, .475, 11.89), -.662, RIM)
	_face(Vector3(11.89, -.662, 9.96), -.662, m.CARBON)
	_face(Vector3(9.96, -.662, 9.96), .41, m.BLUE)
	for i: int in 8:
		_boot(i, accent, glow)
	return m.finish()


func _face(edge: Vector3, depth: float, tone: Color) -> void:
	var z := Vector3.BACK
	for i: int in PIECES:
		var a := i * TAU / PIECES
		var b := (i + 1) * TAU / PIECES
		var u := Vector3(sin(a), cos(a), 0)
		var v := Vector3(sin(b), cos(b), 0)
		m.quad(
			u * edge.x + z * edge.y,
			v * edge.x + z * edge.y,
			v * edge.z + z * depth,
			u * edge.z + z * depth,
			tone
		)


func _boot(i: int, accent: Color, glow: Color) -> void:
	var axes := Basis(Vector3.BACK, i * PI * .25)
	var p := axes.y * 10.922
	var top := i == 0
	var width := 4.46 if top else 1.53
	m.box(p, Vector3(width, 2.38, 1.79), m.CARBON, .145, axes)
	m.box(p + Vector3.BACK * .34, Vector3(width - .16, 2.17, 1.329), RIM, .143, axes)
	var plate := p + Vector3.BACK
	if top:
		m.box(plate, Vector3(3.55, 1.532, .637), m.HONEY, .134, axes)
		m.box(plate + Vector3.BACK * .293, Vector3(2.84, .93, .236), m.LEMON, .119, axes)
		m.box(p + Vector3.UP * 1.14, Vector3(2.46, .46, 1.118), accent, .16, axes)
		return
	m.drum(plate, .322, .183, m.CARBON, m.FACE)
	m.drum(plate + Vector3.BACK * .116, .196, .137, glow, m.FACE)
	for s: float in [-1., 1.]:
		m.bolt(plate + axes.x * .448 * s + axes.y * .726, .094)
		m.bolt(plate + axes.x * .448 * s - axes.y * .726, .094)
