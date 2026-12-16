class_name MailFleet
extends RefCounted
## High-altitude mail tender and pair of scout couriers.

var m := MailMetal.new()


func airship() -> ArrayMesh:
	m.ellipse(Vector3.ZERO, Vector3(26., 7.53, 7.53), m.IVORY, 40)
	m.ellipse(Vector3(15., 0, 0), Vector3(12.1, 5.87, 5.87), m.HONEY, 24)
	m.ellipse(Vector3(-24.6, 0., 0.), Vector3(4., 2., 2.), m.TIRES)
	m.drum(Vector3(26., 0, 0), 1.812, 1.8, m.HONEY, m.AXLE)
	for s: float in [-1., 1.]:
		m.drum(Vector3(s * 11.7, 0., 0), 6.82, .423, m.TIN, m.AXLE)
		m.drum(Vector3(s * 17.98, 0., 0), 5.622, .633, m.HONEY, m.AXLE)
		var rot := Basis(Vector3.RIGHT, s * .22)
		m.box(Vector3(-20., s * 4., 0.), Vector3(6., 6.6, .6), m.IVORY, .213, rot)
		m.box(Vector3(-21., s * 6., 0.), Vector3(4.72, 1.23, .67), m.HONEY, .14, rot)
		m.box(Vector3(-18., 0., s * 5.2), Vector3(8.86, .66, 6.), m.IVORY, .62)
		m.box(Vector3(-18., 0., s * 7.8), Vector3(8.86, .66, 2.), m.HONEY, .62)
		m.letter(
			Vector3(0., 0., s * 7.56), Vector3.RIGHT * 10.4 * s, Vector3.UP * 6.86, m.HONEY, m.IVORY
		)
		for y: float in [-1.76, 1.76]:
			m.cuboid(Vector3(-14.6, y, s * 5.91), Vector3(3.1, .624, .233), m.SLATE)
	m.box(Vector3(3., -7.9, 0), Vector3(14.67, 3.98, 4.7), m.TIRES, .787)
	m.box(Vector3(3., -8.8, 0), Vector3(14.27, 1.893, 5.3), m.TIN, .837)
	m.cuboid(Vector3(3., -7.841, 0), Vector3(13.71, .692, 5.2), m.AZURE)
	for i: int in 7:
		m.box(Vector3(9. - 2. * i, -8., 2.61), Vector3(1.46, .312, .31), m.JADE, .077)
	return m.finish()


func scout(paint: Color) -> ArrayMesh:
	m.ellipse(Vector3(0, 0, -.496), Vector3(.677, .66, 1.92), m.IVORY)
	m.ellipse(Vector3(0, .29, -.45), Vector3(.527, .782, .881), m.TIRES)
	m.ellipse(Vector3(0, .421, -.454), Vector3(.46, .693, .735), m.BLUE)
	m.box(Vector3(0, .066, .542), Vector3(1.212, 1., 1.75), m.TIRES, .254)
	for s: float in [-1., 1.]:
		var rot := Basis(Vector3.UP, -s * .147)
		var p := Vector3(s * 1.67, .008, .252)
		m.box(p, Vector3(2.94, .286, 1.249), paint, .213, rot)
		m.box(p + rot.x * .96 * s, Vector3(.323, .313, 1.271), m.IVORY, .027, rot)
		m.box(Vector3(.693 * s, .123, .456), Vector3(.589, .628, 1.78), m.IVORY, .112)
		m.drum(Vector3(.683 * s, 0., 1.232), .31, .887, m.SLATE, m.FACE)
		m.drum(Vector3(.683 * s, 0., 1.697), .23, .118, m.JADE, m.FACE)
		m.box(
			Vector3(s * .631, .619, .957),
			Vector3(.182, 1.173, .664),
			paint,
			.058,
			Basis(Vector3.BACK, -s * .348)
		)
		m.letter(p + Vector3.UP * .165, rot.x * .713, rot.z * -.56)
	m.drum(Vector3(0., 0., 1.395), .523, .53, m.CARBON, m.FACE)
	m.drum(Vector3(0., 0., 1.646), .416, .165, paint, m.FACE)
	m.drum(Vector3(0., 0., 1.729), .329, .138, m.JADE, m.FACE)
	return m.finish()
