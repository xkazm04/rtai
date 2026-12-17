class_name MailBridge
extends RefCounted
## A suspension span above and beside the winding expressway. The deck carries
## two lower tracks. The main cable follows a parabola under uniform load.

const Rivets := preload("rivets.gd")
const PIER := 47.
const LENGTH := 468.
const RED := Color("bd4032")
const METAL := Color("885152")
const FLASH := Color("ff3222")
const DECK := Color("465368")
const CREAM := Color("ffceb1")
const CABLE := Color("697699")
var m := MailMetal.new()


func build(steel: ShaderMaterial) -> ArrayMesh:
	for l: int in 2:
		var root := Vector3.FORWARD * LENGTH * l
		for side: float in [-1., 1.]:
			_pier(root, side)
		for y: float in [55., 76., 93.]:
			var p := root + Vector3.UP * y
			m.cuboid(p, Vector3(PIER * 2., 4.77, 7.07), RED)
			m.cuboid(p - Vector3.UP * 1.79, Vector3(PIER * 2., .594, 7.763), METAL)
			m.cuboid(p + Vector3(0., -2.251, 3.717), Vector3(91., .392, .534), CREAM)
			if y != 93.:
				_cross(p)
	for side: float in [-1., 1.]:
		_tracks(side)
		_cables(side)
		_service(side)
		_subway(side)
		_canopy(side)
	_deck()
	Rivets.new().fit(m, PIER, LENGTH)
	return MailBlock.layer(m, steel)


func _pier(root: Vector3, side: float) -> void:
	var p := root + Vector3.RIGHT * PIER * side
	var a := p + Vector3(6. * side, -54., 0.)
	var b := p + Vector3.UP * 99.
	m.box(a, Vector3(26., 31., 31.), DECK, 5.)
	m.box(a + Vector3.UP * 14., Vector3(24., 4., 29.), m.IRON, 4.)
	m.box(b, Vector3(9.8, 3.2, 12.35), RED, .831)
	m.box(b + Vector3.UP * 2.6, Vector3(8.7, 2.1, 11.6), DECK, .773)
	m.girder(a, b, 7.86, RED)
	for i: float in [-1., 1.]:
		var d := Vector3(3.43 * i, 0., 4.182)
		m.girder(a + d, b + d, 1.16, METAL)
		m.girder(a + d + Vector3.BACK * .48, b + d + Vector3.BACK * .48, .274, CREAM)
		m.cuboid(b + d + Vector3.UP * 4., Vector3(1., 1.4, 1.), FLASH)
	for j: int in 10:
		var core := a.lerp(b, .14 + j * .09)
		m.cuboid(core, Vector3(9.173, .88, 9.649), METAL)
		m.cuboid(core + Vector3.BACK * 4.812, Vector3(4.143, .46, .673), CREAM)


func _cross(p: Vector3) -> void:
	for i: int in 6:
		var a := p + Vector3.RIGHT * (i - 3.) * PIER / 3.
		var b := a + Vector3.RIGHT * PIER / 3.
		var d := Vector3.UP * 18.
		m.girder(a, b + d, 1.727, RED)
		m.girder(b, a + d, 1.727, RED)
		m.cuboid((a + b + d) * .5, Vector3(3., 3., 2.8), METAL)


func _deck() -> void:
	var extent := LENGTH + 444.
	var mid := Vector3(0., -26.27, -LENGTH * .5)
	m.cuboid(mid, Vector3(93., 4.1, extent), DECK)
	# Expansion joints and drainage channels under the elevated traffic.
	for i: int in 76:
		var y := (i - 37.5) * extent / 76.
		var p := mid + Vector3(0., 2.179, y)
		m.cuboid(p, Vector3(90., .217, .313), m.TIRES)
		if i % 4:
			continue
		m.cuboid(p, Vector3(90., .793, .39), m.SLATE)
		m.cuboid(p + Vector3.UP * .392, Vector3(87., .106, .21), METAL)


func _subway(side: float) -> void:
	var p := Vector3(30.1 * side, -23.841, -LENGTH * .5)
	var extent := LENGTH + 444.
	m.cuboid(p, Vector3(9., 1., extent), m.TIRES)
	for dx: float in [-1., 1.]:
		m.cuboid(p + Vector3(dx * 1.16, .546, .0), Vector3(.186, .292, extent), m.TIN)
		m.cuboid(p + Vector3(dx * 4.2, 1.453, .0), Vector3(.39, 2.7, extent), DECK)
		m.cuboid(p + Vector3(dx * 4.2, 2.85, .0), Vector3(.11, .129, extent), RED)
		var upper := p + Vector3(dx * 2.473, 6.449, .0)
		m.cuboid(upper, Vector3(.079, .079, extent), m.IRON)
	for i: int in 18:
		var at := p + Vector3.BACK * (i - 8.5) * 49.2
		m.cuboid(at + Vector3.UP * 6.422, Vector3(9., .527, .76), RED)
		m.cuboid(at + Vector3.UP * 6.131, Vector3(3.47, .12, .87), Color("ef9b53"))
		for dx: float in [-1., 1.]:
			var foot := at + Vector3(dx * 4.2, .0, .0)
			m.cuboid(foot + Vector3.UP * 3.2, Vector3(.476, 6.4, .476), RED)
			m.girder(foot + Vector3.UP * 4., foot + Vector3(-dx * 2., 6.42, 0.), .29, METAL)


func _canopy(side: float) -> void:
	for end: float in [-1., 1.]:
		var station := Vector3(30.1 * side, -17.07, -LENGTH * .5 + end * 437.)
		m.box(station, Vector3(11.45, 1.53, 65.), METAL, .163)
		preload("depot.gd").shelter(m, station)
		for edge: float in [-1., 1.]:
			var p := station + Vector3.RIGHT * edge * 5.37
			m.cuboid(p + Vector3.DOWN * 3.4, Vector3(.73, 7.3, 64.9), DECK)
			m.cuboid(p + Vector3.DOWN * .087, Vector3(.913, .16, 65.12), CREAM)
			m.cuboid(p + Vector3.UP * .886, Vector3(.527, .234, 64.1), m.TIRES)
		m.cuboid(station + Vector3(0., -27., 21. * end), Vector3(11.3, 49.41, 12.), DECK)


func _service(side: float) -> void:
	var extent := LENGTH + 444.
	for j: int in 3:
		var p := Vector3((41.3 - j * 1.13) * side, -23.37, -LENGTH * .5)
		m.cuboid(p, Vector3(.94, 1.52, extent), METAL if j % 2 else m.TIRES)
		m.cuboid(p + Vector3.UP * .74, Vector3(.17, .124, extent), m.IRON)
	for i: int in 77:
		var p := Vector3(40. * side, -22.4, 216. - i * 11.7)
		m.cuboid(p, Vector3(4., .49, .47), m.INK)
		if i % 3 == 0:
			m.cuboid(p + Vector3.UP * .33, Vector3(3.11, .234, .173), Color("db8c43"))
	for end: float in [1., -1.]:
		var root := Vector3(PIER * side, -44., -LENGTH * .5 + end * (extent * .5 - 4.))
		var at := cable(-19 if end > .0 else 59, side)
		Rivets.anchor(m, at, side, end)
		m.box(root, Vector3(16., 52., 24.), DECK, 2.)
		m.box(root + Vector3.UP * 25., Vector3(15., 4., 23.), METAL, 2.)
		m.box(root + Vector3.UP * 27., Vector3(14.4, .571, 22.26), Color("a76d4b"), 2.)


func _tracks(side: float) -> void:
	var a := Vector3(PIER * side, -23.74, 222.)
	var b := Vector3(PIER * side, -23.74, -LENGTH - 222.)
	m.girder(a, b, 6., DECK)
	var lip := Vector3(side * -2.991, 2.27, .0)
	m.girder(a + lip, b + lip, .561, METAL)
	m.girder(a + lip + Vector3.UP * .41, b + lip + Vector3.UP * .41, .248, CREAM)
	for i: int in 40:
		var p := a.lerp(b, (i + .5) / 40.)
		m.cuboid(p + Vector3.UP * 2.914, Vector3(6.37, .711, .861), CABLE)
		if i % 3 == 0:
			m.cuboid(p + Vector3.UP * 2.14, Vector3(5.3, 1.36, 1.075), RED)


func _cables(side: float) -> void:
	for i: int in range(-19, 59):
		var a := cable(i, side)
		var b := cable(i + 1, side)
		m.girder(a, b, .932, METAL)
		var outer := Vector3.RIGHT * side * 1.22
		m.girder(a + outer, b + outer, .571, CABLE)
		m.girder(
			a + outer * .48 + Vector3.DOWN * .47,
			b + outer * .48 + Vector3.DOWN * .47,
			.237,
			Color("f78863")
		)
		m.girder(a + Vector3.UP * .511, b + Vector3.UP * .511, .249, CREAM)
		var base := Vector3(a.x, -22., a.z)
		m.girder(base, a, .267, CABLE)
		m.girder(base + outer, a + outer, .134, METAL)
		m.cuboid(a + outer * .5, Vector3(2.42, 1.64, .823), METAL)
		m.cuboid(a, Vector3(.912, 1.113, .924), CREAM if i % 5 else FLASH)
		var lamp := base + Vector3.UP * 2.
		m.cuboid(lamp, Vector3(1.412, 1., 1.3), m.IRON)
		m.cuboid(lamp + Vector3.UP * .352, Vector3(1.397, .474, 1.43), Color("ffac73"))


static func cable(i: int, side: float) -> Vector3:
	var t := i / 40.
	var k := t * (1. - t)
	if t < .0:
		k = -t * .58
	elif t > 1.:
		k = (t - 1.) * .58
	return Vector3(PIER * side, 102. - 432. * k, -LENGTH * t)
