extends RefCounted
## Working details share the static iron surface. The gantry has separate
## hoists and stays clear of the trolley between freighter and wharf.

const RUST := Color("bd5929")
const WARNING := Color("ff722c")
const LIGHT := Color("57f7d1")


static func gantry(m: MailMetal) -> void:
	var pod := Vector3(38., 91.66, .0)
	m.cuboid(pod, Vector3(31., .79, 18.18), m.TIRES)
	m.cuboid(pod + Vector3.UP * .47, Vector3(31., .23, 18.21), RUST)
	for side: int in [-1, 1]:
		var apex := Vector3(4., 126., side * 7.)
		# Two redundant stays from the crown and two from the shoulder.
		m.girder(apex, Vector3(-34., 81., side * 7.), .53, m.TIN)
		m.girder(
			apex.lerp(Vector3(-17., 81., side * 7.), .34),
			Vector3(-61., 81., side * 7.),
			.39,
			m.TIRES
		)
		var way := Vector3(.0, 79.51, 9.41 * side)
		m.cuboid(way, Vector3(129., .59, 2.71), m.TIRES)
		m.cuboid(way + Vector3(.0, .35, 1.21 * side), Vector3(129., .25, .26), RUST)
		for j: int in 8:
			var p := way + Vector3((j - 3.5) * 16., .0, 1.29 * side)
			m.cuboid(p, Vector3(2.31, .75, .41), MailTower.LINER)
			m.girder(p, p + Vector3(.0, 3.17, -2.94 * side), .31, m.TIN)
		for y: float in [21., 51., 79.]:
			var plate := Vector3(.0, y, 11.46 * side)
			m.cuboid(plate, Vector3(49., 4.74, .96), RUST)
			m.cuboid(plate + Vector3.BACK * (.56 * side), Vector3(48., 2.39, .29), m.SLATE)
			for sign_x: int in [-1, 1]:
				var lamp := plate + Vector3(sign_x * 18., .0, .74 * side)
				m.cuboid(lamp, Vector3(6., 1.09, .57), WARNING)
		_cab(m, side)
	m.cuboid(Vector3(4., 125., .0), Vector3(6., 1.67, 16.), RUST)
	m.cuboid(Vector3(4., 126., .0), Vector3(3.2, 1.4, 12.), m.TIRES)


static func _cab(m: MailMetal, side: int) -> void:
	# The machinery house is on the landward end and never crosses the hoist.
	var sidewall := Vector3(38., 87., 8.53 * side)
	for i: int in 7:
		var mullion := sidewall + Vector3.RIGHT * (i - 3.) * 4.77
		m.cuboid(mullion, Vector3(.55, 8.8, .74), m.SLATE)
		m.cuboid(mullion - Vector3.UP * 4., Vector3(2.87, 2.21, .87), m.TIRES)
	m.cuboid(Vector3(38. + 7.31 * side, 93.37, .0), Vector3(7., 2.71, 9.74), m.SLATE)


static func walk(m: MailMetal, from: Vector3, to: Vector3, index: int) -> void:
	# A tangential service gallery with outriggers and sodium lamps. Vertical
	# ladder hoops sit in the open space between the deck and handrail.
	var radial := Vector3(1., .0, 1.)
	var p := from + (from * radial).normalized() * 3.49
	var q := to + (to * radial).normalized() * 3.49
	var rail := Vector3.UP * 1.73
	m.quad(from, to, q, p, m.TIN)
	m.girder(p, q, .76, m.TIRES)
	m.girder(p, p + rail, .17, m.TIN)
	m.girder(p + rail, q + rail, .22, m.TIN)
	if not index % 2:
		m.girder(p, from - Vector3.UP * 2.64, .45, m.SLATE)
		var light := p + Vector3.UP * .34
		m.cuboid(light, Vector3(.89, 1.13, .85), LIGHT if index % 4 else MailTower.LINER)
