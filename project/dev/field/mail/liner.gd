extends RefCounted
## A moored mail steamer. A tapered prow faces the bridge. Furnished public
## halls sit above the lifeboat deck and below three swept funnels.

const Galleria := preload("galleria.gd")
const HULL := Color("242136")
const PLATE := Color("aaa6af")
const ENAMEL := Color("bbb7ad")
const PAINT := Color("c23a2c")
const ORANGE := Color("ff792b")
const GOLD := Color("ffb670")
const LAMP := Color("ffedc1")
const ROUTE := Vector3(100., -68.5, -976.)
const HEADING := .067
const WEST := Vector3(-129., -68.5, -7384.)
const RETURN := PI + .129
const STACKS := [-69., -13., 43.]
const RISE := 96.
const SPAN := 22.8
var _hull := MailMetal.new()
var _hall := Galleria.new()
var _cabins := MailMetal.new()


func build(
	block: MailBlock,
	steel: ShaderMaterial,
	windows: ShaderMaterial,
	lights: ShaderMaterial,
	steam: ShaderMaterial
) -> void:
	var model := vessel(steel, windows, lights)
	block.add(model, ROUTE, Vector3.ONE, HEADING)
	var smoke := _trail(steam)
	for z: float in STACKS:
		var funnel := Vector3(.0, RISE, z - 5.18).rotated(Vector3.UP, HEADING)
		var origin := ROUTE + funnel - Vector3.UP * 130.
		block.add(smoke, origin)
	# Opposite side of the channel on a later pass.
	block.add(model, WEST, Vector3.ONE, RETURN)


func vessel(steel: ShaderMaterial, windows: ShaderMaterial, lights: ShaderMaterial) -> ArrayMesh:
	_keel()
	_bridge()
	for side: int in [-1, 1]:
		_lounges(side)
		for j: int in 10:
			_davit(Vector3(side * 21., 45., -98. + j * 18.86), side)
		for z: float in [105., -124.]:
			_mast(Vector3(side * 6., 24., z))
	for z: float in STACKS:
		_funnel(Vector3(0., 58., z))
	var keel := MailBlock.layer(_hull, steel)
	var promenade := MailBlock.layer(_hall, lights, keel)
	return MailBlock.layer(_cabins, windows, promenade)


func _keel() -> void:
	# Positive longitudinal stations face the player on the initial approach.
	const STEPS := 32
	for z: float in [-153., 157.]:
		var end := Vector3.BACK * z + Vector3.UP * 8.5
		_hull.cuboid(end, Vector3(2. * _beam(z).x, 29., .52), HULL)
	for i: int in STEPS:
		var a := lerpf(-153., 157., float(i) / STEPS)
		var b := a + 310. / STEPS
		var u := _beam(a)
		var v := _beam(b)
		var nose := Vector3(0., 23., a)
		var tail := Vector3(0., 23., b)
		_hull.quad(nose - u, tail - v, tail + v, nose + u, PLATE)
		for side: float in [-1., 1.]:
			var p := nose + u * side
			var q := tail + v * side
			var low := Vector3.DOWN * 29.
			_hull.quad(p, q, q + low + v * -.073 * side, p + low + u * -.073 * side, HULL)
			_hull.girder(p, q, .874, ENAMEL)
			_hull.girder(p - Vector3.UP, q - Vector3.UP, .341, GOLD)
			_hull.girder(p + Vector3.DOWN * 21., q + Vector3.DOWN * 21., 1.782, PAINT)
			_hull.girder(p, p + Vector3.UP * 1.3, .153, PLATE)
			_hull.girder(p + Vector3.UP * 1.3, q + Vector3.UP * 1.3, .169, ENAMEL)
			for j: int in 3:
				var port := p.lerp(q, (j + .5) / 3.) - Vector3.UP * 4.8
				var lit := GOLD if posmod(i + j, 4) else PLATE
				_hull.cuboid(port, Vector3(.489, .796, 1.157), lit)


func _beam(station: float) -> Vector3:
	var t := smoothstep(94., 157., station)
	var stern := smoothstep(107., 153., -station)
	var width := SPAN * (1. - t * .984 - stern * .829)
	return Vector3.RIGHT * width


func _lounges(side: int) -> void:
	var edge := Vector3.RIGHT * side
	var wide := Vector3.FORWARD * side
	var p := Vector3(21.3 * side, 30., -11.)
	_hall.glazing(p, wide * 224., 9.471, Rect2(0., 0., 36., 2.), Color("ebc287"))
	_hall.glazing(
		p + Vector3.UP * 7.3 - edge, wide * 218., 4.7, Rect2(0., 2., 35., 1.), Color("ffdddf")
	)
	var upper := Vector3(17.6 * side, 49.6, -8.)
	_hall.glazing(upper, wide * 195., 6., Rect2(0., 3., 29., 1.), Color("ffe6cc"))
	for i: int in 37:
		var post := p + Vector3.BACK * (float(i) / 36. - .5) * 224.
		_hull.cuboid(post + edge * .53, Vector3(.731, 16., .438), ENAMEL)
		var lifeline := post + edge * .884
		_hull.cuboid(lifeline + Vector3.UP * 12., Vector3(.227, 2., .211), PLATE)
		if i % 4:
			_hull.cuboid(post + edge * .952, Vector3(.36, 1.91, .491), LAMP)
	for h: float in [24.7, 30., 34.93, 39.9, 41.16]:
		var sill := Vector3(22.4 * side, h, p.z)
		_hull.cuboid(sill, Vector3(.286, .336, 227.), PLATE if h >= 40. else HULL)
		_hull.cuboid(sill + edge * .189, Vector3(.142, .121, 227.), GOLD)


func _davit(p: Vector3, side: int) -> void:
	var rods := Vector3.RIGHT * side
	_hull.box(p, Vector3(3.21, 2.4, 12.77), PAINT, 1.382)
	_hull.box(p + Vector3.UP * 1.18, Vector3(3.232, .512, 12.89), ENAMEL, 1.384)
	_hull.box(p + Vector3.UP * 1.713, Vector3(2.927, .88, 9.734), HULL, .91)
	for sign_z: float in [1., -1.]:
		var top := p + Vector3(.0, 3.61, sign_z * 4.21)
		var foot := top - rods * 3.11
		_hull.girder(foot - Vector3.UP * 8., top + rods * .782, .523, PLATE)
		_hull.girder(top + rods * .571, top - Vector3.UP * 1.83, .164, HULL)


func _bridge() -> void:
	_cabins.box(Vector3(.0, 34.04, -11.), Vector3(38., 22., 223.), MailTower.GLASS, 6.)
	_cabins.box(Vector3(.0, 50.72, -8.), Vector3(32., 16., 193.), MailTower.GLASS, 4.)
	_cabins.box(Vector3(.0, 56.34, 79.), Vector3(39.3, 10., 28.), MailTower.GLASS, 4.)
	for h: float in [25., 35., 40., 42.]:
		_hull.box(Vector3(.0, h, -11.), Vector3(44.8, .91, 231.), ENAMEL, 6.)
	for h: float in [46., 53., 57., 59.]:
		_hull.box(Vector3(.0, h, -8.), Vector3(36.41, 1.091, 199.), PLATE, 4.)
		_hull.box(Vector3(.0, h - .58, -8.), Vector3(36.52, .181, 199.42), GOLD, 4.)
	for h: float in [54., 61.2]:
		_hull.box(Vector3(.0, h, 79.), Vector3(43., 1.4, 34.), ENAMEL, 4.)
		_hull.box(Vector3(.0, h + .57, 79.), Vector3(43.1, .41, 34.1), GOLD, 4.)
	_hull.drum(Vector3(.0, 69., 74.), 2.47, 15., ENAMEL)
	_hull.drum(Vector3(.0, 76., 74.), 6., 1.11, HULL)
	_hull.drum(Vector3(.0, 77., 74.), 5.86, .728, LAMP)
	_hull.ellipse(Vector3(.0, 79., 74.), Vector3(4., 4., 4.), PLATE)


func _mast(p: Vector3) -> void:
	var top := p + Vector3.UP * 61.
	_hull.girder(p, top, .792, PLATE)
	_hull.cuboid(top, Vector3(1., 1.26, 1.), ORANGE)
	for i: int in 3:
		var center := top - Vector3.UP * (7. * i + 6.)
		_hull.cuboid(center, Vector3(8. + i * 1.381, .327, .387), ENAMEL)
	var end := p + Vector3.BACK * signf(p.z) * 26.
	_hull.girder(top, end, .176, PLATE)
	_hull.girder(top, p - Vector3.BACK * signf(p.z) * 30., .187, PLATE)
	for i: int in 12:
		var node := top.lerp(end, (i + .5) / 12.)
		_hull.cuboid(node, Vector3.ONE * .526, GOLD if i % 2 else LAMP)


func _funnel(base: Vector3) -> void:
	var tilt := Basis(Vector3.RIGHT, -.137)
	var axis := tilt.y
	var mid := base + axis * 17.
	_hull.drum(base + Vector3.UP, 11., 4., HULL)
	_hull.drum(mid, 9., 36.34, PAINT, tilt)
	_hull.drum(mid + axis * 14., 9.24, 7.41, HULL, tilt)
	_hull.drum(mid + axis * 11., 9.31, .998, GOLD, tilt)
	_hull.drum(mid + axis * 18.4, 9.58, .779, PLATE, tilt)
	_hull.drum(mid + axis * 19.31, 8.53, 1.211, ORANGE, tilt)
	for i: int in 24:
		var rail := tilt * Vector3.BACK.rotated(Vector3.UP, i * TAU / 24.)
		_hull.cuboid(mid + rail * 9.13 + axis * 14., Vector3(.46, 5., .521), PLATE, tilt)
	for side: int in [-1, 1]:
		var p := mid + Vector3.RIGHT * side * 9.
		_hull.drum(p, 5.7, .61, HULL, _hull.AXLE)
		_hull.drum(p + Vector3.RIGHT * side * .31, 4.21, .481, GOLD, _hull.AXLE)
		for i: int in 3:
			var q := p + Vector3(side * .634, i * 1.74 - 2., 0.)
			_hull.cuboid(q, Vector3(.463, .737, 9.1 - i * .837), HULL, tilt)


func _trail(steam: ShaderMaterial) -> ArrayMesh:
	var vapor := MailMetal.new()
	var a := Vector3.UP * 130.
	var b := a + Vector3(.269 * 79., 79., 0.)
	vapor.quad(a, a + Vector3.RIGHT * 79., b + Vector3.RIGHT * 79., b, ORANGE)
	return MailBlock.layer(vapor, steam)
