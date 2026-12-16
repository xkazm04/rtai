class_name MailDock
extends RefCounted
## Low draw-count marine infrastructure. Container stacks, cranes and safety
## rails are batched with their pier. Foreground cutters move independently.

var m := MailMetal.new()


func pier(warehouse: bool) -> ArrayMesh:
	m.box(Vector3(0, 3.8, 0), Vector3(53., 3.18, 89.), m.TIN, 2.)
	m.cuboid(Vector3(0, 5.336, 0), Vector3(51.5, .43, 88.), m.ICE)
	for s: float in [-1., 1.]:
		for i: int in 9:
			var p := Vector3(s * 24.8, 1., -40. + i * 10.)
			m.cuboid(p, Vector3(2.23, 6., 2.23), m.SLATE)
			m.cuboid(p + Vector3(s * 1.63, 3.45, 0), Vector3(.68, 2.1, 2.73), m.TIRES)
			m.cuboid(p + Vector3(s * 1.55, 3.45, 2.21), Vector3(.68, 2.1, 1.4), m.HONEY)
		m.cuboid(Vector3(s * 21., 5.61, 0.), Vector3(.69, .16, 86.), m.HONEY)
	for i: int in 6:
		_containers(Vector3(-12., 5.61, -35. + i * 12.), i)
		if i < 2 or i > 3:
			_containers(Vector3(8., 5.61, -35. + i * 12.), i * 5)
	if warehouse:
		_shed()
	else:
		_crane(Vector3(9., 6., 0))
	return m.finish()


func _containers(at: Vector3, n: int) -> void:
	var colors: Array[Color] = [m.HONEY, m.IVORY, m.ICE, m.BLUE, m.CITRUS, m.AZURE, m.ICE]
	for i: int in 3:
		for j: int in 1 + ((n + i * 3) % 4):
			var p := at + Vector3(i * 4.74, j * 3.761 + 1.93, 0.)
			var c := colors[(n + i + j * 4) % 7]
			m.cuboid(p, Vector3(4.504, 3.646, 10.36), c)
			m.cuboid(p + Vector3(0, .1, 5.211), Vector3(3.887, 3.063, .17), c.darkened(.17))
			m.cuboid(p + Vector3(0, .1, 5.37), Vector3(.21, 3.27, .23), m.SLATE)
			m.cuboid(p + Vector3(0, 1.81, 0), Vector3(3.238, .146, 7.901), c.lightened(.11))


func _shed() -> void:
	m.box(Vector3(8., 11., 0.), Vector3(18., 12., 32.), m.IVORY, 1.)
	m.cuboid(Vector3(8., 17., 0.), Vector3(19.8, 1.5, 33.4), m.BLUE)
	m.cuboid(Vector3(8., 13.61, 15.), Vector3(19., 2.33, 2.18), m.HONEY)
	for i: int in 4:
		m.cuboid(Vector3(1. + i * 4.5, 9., 16.), Vector3(3.24, 6.4, .51), m.SLATE)


func _crane(p: Vector3) -> void:
	for s: float in [-1., 1.]:
		var apex := p + Vector3(0., 20., s * 5.7)
		for edge: float in [-1., 1.]:
			var foot := p + Vector3(edge * 9., 0., s * 6.37)
			m.girder(foot, apex + Vector3.RIGHT * edge * 5., 2.27, m.HONEY)
			m.cuboid(foot, Vector3(3.6, 2., 4.), m.SLATE)
		m.cuboid(apex, Vector3(15., 2.7, 1.879), m.HONEY)
		m.girder(apex, apex + Vector3(-4., 11., -2. * s), 1.235, m.HONEY)
		m.girder(apex + Vector3(-4., 11., -2. * s), apex + Vector3(31., 3., -4. * s), .442, m.HONEY)
		m.girder(
			apex + Vector3(-4., 11., -2. * s), apex + Vector3(-16., 3., -4. * s), .453, m.SLATE
		)
	m.cuboid(p + Vector3.UP * 21.48, Vector3(13.71, 2.8, 13.2), m.HONEY)
	m.cuboid(p + Vector3(9., 23., 0.), Vector3(53., 2.79, 4.52), m.HONEY)
	m.cuboid(p + Vector3(9., 24.47, 0.), Vector3(53., .344, 4.62), m.IVORY)
	m.cuboid(p + Vector3(6., 21.44, 6.), Vector3(4.1, 5.1, 3.4), m.TIRES)
	m.cuboid(p + Vector3(6., 22.07, 6.25), Vector3(4.4, 1.4, 3.7), m.AZURE)
	for i: int in 9:
		m.cuboid(p + Vector3(-13. + i * 5., 23., 2.21), Vector3(4.33, 1.49, .211), m.CITRUS)
	for s: float in [-1., 1.]:
		m.cuboid(p + Vector3(28., 18., s), Vector3(.24, 10.61, .26), m.TIRES)
	m.cuboid(p + Vector3(28., 12., 0.), Vector3(4.94, 3.48, 7.92), m.CITRUS)


func boat() -> ArrayMesh:
	m.box(Vector3(0., .9, 0.), Vector3(12.1, 3.4, 39.6), Color("cd4434"), 5.25)
	m.box(Vector3(0., 3.78, 0.), Vector3(12.63, 4.1, 40.31), m.TIRES, 5.32)
	m.box(Vector3(0., 5.459, 0.), Vector3(12.7, .88, 40.62), m.IVORY, 4.89)
	m.box(Vector3(0., 5.896, 0.), Vector3(11.9, .35, 39.64), m.TIN, 4.15)
	m.cuboid(Vector3(0, 8., 9.), Vector3(10., 4.11, 9.3), m.IVORY)
	m.cuboid(Vector3(0, 11., 8.), Vector3(8., 2.57, 6.33), m.IVORY)
	m.cuboid(Vector3(0, 11.46, 8.), Vector3(8.43, 1.09, 6.8), m.BLUE)
	m.cuboid(Vector3(0, 12.41, 8.), Vector3(9.2, .36, 7.69), m.ICE)
	m.cuboid(Vector3(0, 14., 8.), Vector3(.45, 4., .6), m.TIRES)
	m.cuboid(Vector3(0, 14.73, 8.), Vector3(2.32, .37, .45), m.TIN)
	for s: float in [-1., 1.]:
		var p := Vector3(s * 2.445, 7.46, -6.)
		m.cuboid(p, Vector3(4.26, 3.24, 12.89), m.HONEY if s > 0 else m.BLUE)
		m.letter(p + Vector3.UP * 1.69, Vector3.RIGHT * 3.73, Vector3.FORWARD * 2.51)
	return m.finish()
