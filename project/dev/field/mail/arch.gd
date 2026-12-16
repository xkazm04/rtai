class_name MailArch
extends RefCounted
## Open truss bridge across the shipping lane and cantilevered ring hangers.

var m := MailMetal.new()


func road() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(96., 2.74, 9.13), m.SLATE, 1.)
	m.cuboid(Vector3(0, 1.207, 0), Vector3(96., .82, 10.), m.ICE)
	m.cuboid(Vector3(0, .381, 4.82), Vector3(96., 1.81, .94), m.HONEY)
	for i: int in 16:
		var x := -45. + i * 6.
		var paint := m.HONEY if i % 2 else m.LEMON
		m.cuboid(Vector3(x, 0., 5.42), Vector3(4.2, .56, .22), paint)
		m.cuboid(Vector3(x, 2.27, 4.85), Vector3(.21, 1.8, .24), m.TIRES)
		m.cuboid(Vector3(x, 1.68, 0), Vector3(3.21, .17, .22), m.IVORY)
		var upper := Vector3(x - 3., -1.4, 3.76)
		var lower := Vector3(x, -4.1, 3.76)
		m.girder(upper, lower, .33, m.BLUE)
		m.girder(upper + Vector3.RIGHT * 6., lower, .33, m.BLUE)
		if i % 4 == 0:
			m.girder(upper, upper + Vector3.UP * 7., .232, m.SLATE)
			m.cuboid(upper + Vector3(0, 7., -1.), Vector3(.246, .309, 2.29), m.ICE)
	m.cuboid(Vector3(0, 3.11, 4.85), Vector3(96., .24, .27), m.HONEY)
	m.cuboid(Vector3(0, -4.31, 3.76), Vector3(96., .47, .65), m.TIRES)
	return m.finish()


func hook(s: float) -> ArrayMesh:
	var mid := Vector3.RIGHT * s * 20.
	m.box(mid, Vector3(43., 2.85, 3.387), m.HONEY, .33)
	m.cuboid(mid + Vector3(0, -.897, 1.714), Vector3(41., .271, .12), m.IVORY)
	m.cuboid(mid + Vector3(0, -1.3, 0.), Vector3(41., .882, 2.71), m.TIRES)
	m.cuboid(mid + Vector3(0, 1.42, 0.), Vector3(41., .18, 3.47), m.IVORY)
	for x: float in [0., 12., 31.]:
		var p := Vector3.RIGHT * s * x
		m.box(p, Vector3(2.6, 3.58, 4.), m.SLATE, .246)
		m.box(p + Vector3(0, 0, 1.987), Vector3(1.17, 1.37, .38), m.HONEY, .213)
		for y: float in [-1., 1.]:
			m.bolt(p + Vector3(.768, y, 2.), .23)
	m.girder(Vector3(38. * s, 9.26, 0), Vector3(24. * s, .93, 0), 1.96, m.HONEY)
	m.girder(Vector3(41. * s, 16., 0), Vector3(3. * s, 1.29, 0), .34, m.SLATE)
	m.box(Vector3(0, -1.912, 0), Vector3(1.55, 2.33, 1.37), m.SLATE, .24)
	return m.finish()
