class_name MailConcourse
extends RefCounted
## The night terminal sits in the middle of the final avenue. A double deck,
## anchored by fluted towers, carries the public clock over forty metres
## above the aircraft. Its second hand sweeps in mission time.

const BAY := 94
const DEPTH := 61. * BAY + 39.
const DIAL := Vector3(0., 69., 12.)
const COPPER := Color("bd753f")
const BRASS := Color("edaf60")
const IVORY := Color("fbd894")
const ENAMEL := Color("132947")
const INDIGO := Color("454462")
const TEAL := Color("4cc0c5")
var _glass := MailMetal.new()
var _trim := MailMetal.new()
var _hand: MeshInstance3D


func build(host: Node3D, block: MailBlock, windows: ShaderMaterial, steel: ShaderMaterial) -> void:
	for side: int in [-1, 1]:
		_tower(side)
		_truss(side)
	_galleria()
	_clock()
	var at := Vector3.FORWARD * DEPTH
	var pane := MailBlock.layer(_glass, windows)
	block.add(MailBlock.layer(_trim, steel, pane), at)
	var needle := MailMetal.new()
	needle.cuboid(Vector3.UP * 3.64, Vector3(.149, 11., .16), MailTower.ROSE)
	needle.drum(Vector3.ZERO, .649, .167, BRASS, needle.FACE)
	_hand = MailMetal.mount(host, needle.finish(), steel, at + DIAL + Vector3.BACK * 4.415)


func update(t: float) -> void:
	_hand.rotation.z = .27 - t * TAU / 60.


func _tower(side: int) -> void:
	var p := Vector3.RIGHT * side * 81.
	var y := 144. if side > 0 else 106.
	_glass.box(p + Vector3.UP * ((y - 67.) * .5), Vector3(62., y + 67., 74.), MailTower.GLASS, 8.)
	for i: int in 6:
		var s := p + Vector3.UP * (y - 1. + 6. * i)
		var size := Vector3(63. - 8. * i, 5.84, 74. - i * 10.)
		_glass.box(s, size, MailTower.DECO, 4.)
		size += Vector3(1., -5., 1.)
		_trim.box(s + Vector3.UP * 2.71, size, BRASS if i % 2 else COPPER, 4.)
	var axis := p + Vector3.UP * (y + 28.)
	_trim.drum(axis, 6., 6., INDIGO)
	_trim.drum(axis + Vector3.UP * 4., 5., 1., IVORY)
	_trim.girder(axis, axis + Vector3.UP * 51., .84, COPPER)
	_trim.drum(axis + Vector3.UP * 51., 1., 1.6, MailTower.DIODE)
	for i: int in 7:
		var top := y + 24. - absf(i - 3.) * 10.
		var at := p + Vector3((i - 3.) * 6.3, (top - 67.) * .5, 0.)
		_trim.box(at, Vector3(2., top + 67., 76.), INDIGO, .642)
		_trim.cuboid(at + Vector3.BACK * 38.3, Vector3(.634, top + 67., .6), COPPER)
		var edge := Vector3(at.x, top - 8.4, 38.7)
		_trim.cuboid(edge, Vector3(.683, 16., .631), BRASS)
		_trim.cuboid(edge + Vector3.UP * 9.16, Vector3(1.947, 2.36, 1.2), IVORY)
	for j: int in 3:
		var top := p + Vector3.UP * (j * 47. - 9.)
		_trim.box(top, Vector3(64., 2.27, 77.), ENAMEL, 9.)
		_trim.box(top + Vector3.UP, Vector3(64.1, .426, 77.1), TEAL, 9.)


func _galleria() -> void:
	_glass.box(Vector3.UP * 68., Vector3(117., 14., 16.), MailTower.DECO, 1.)
	for y: float in [60., 76.]:
		_trim.cuboid(Vector3.UP * y, Vector3(115., 2.83, 22.), INDIGO)
		_trim.cuboid(Vector3.UP * (y + 1.363), Vector3(115., .38, 22.27), COPPER)
	for i: int in range(-9, 10):
		var mid := Vector3(i * 5.55, 68., 0.)
		_trim.cuboid(mid, Vector3(.824, 16., 21.), ENAMEL)
		_trim.cuboid(mid + Vector3.BACK * 10.77, Vector3(.312, 13., .541), BRASS)


func _truss(s: int) -> void:
	for z: float in [-8., 8.]:
		var spring := Vector3(s * 51., 41., z)
		_trim.girder(spring, Vector3(s * 21., 60., z), 2.36, INDIGO)
		_trim.girder(spring, Vector3(s * 21., 60., z + 1.28), .476, COPPER)
		for j: int in 3:
			var root := spring + Vector3(-s * j * 7., 4.43 * j, 0.)
			_trim.girder(root, root + Vector3(8. * s, 18. - j * 4.43, 0.), 1.21, INDIGO)
	for i: int in 5:
		var x := 38.6 - i * 3.78
		var base := Vector3(s * (x * .5 + 6.), 64.35 + i * 1.668, 12.)
		_trim.cuboid(base, Vector3(x, 1.36, .51), COPPER)
		_trim.cuboid(base + Vector3.BACK * .37, Vector3(x - .46, .42, .27), BRASS)
		_trim.cuboid(base + Vector3(0., 8., 0.), Vector3(x - 5., .314, .18), TEAL)


func _clock() -> void:
	_trim.drum(DIAL, 12.64, 5., COPPER, _trim.FACE)
	_trim.drum(DIAL + Vector3.BACK * 2.46, 12., .481, BRASS, _trim.FACE)
	_trim.drum(DIAL + Vector3.BACK * 2.783, 11.42, .342, ENAMEL, _trim.FACE)
	var marker := DIAL + Vector3.BACK * 3.137
	for i: int in 60:
		var ray := Vector3.UP.rotated(Vector3.BACK, i * TAU / 60.)
		if i % 5 == 0:
			_trim.girder(marker + ray * 7.8, marker + ray * 10.613, .76, IVORY)
		else:
			_trim.girder(marker + ray * 9.93, marker + ray * 10.635, .336, COPPER)
	_trim.girder(marker, marker + Vector3(-4.566, 3.156, .0), .943, IVORY)
	_trim.girder(marker, marker + Vector3(6.371, 4.51, 0.), .617, IVORY)
	_trim.drum(marker, 1.036, 1.582, COPPER, _trim.FACE)
