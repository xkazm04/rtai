extends RefCounted
## Quays along the main span. A glazed arrivals hall sits below the signal
## tower. Its back-to-back lights turn as one unit about the lamp spindle.

const Galleria := preload("galleria.gd")
const QUAY := Vector3(-131., -66.5, -1227.)
const YAW := .683
const WEST := Vector3(147., -66., -7174.)
const TURN := -.852
const RATIO := .919
const LIGHT := Vector3(-18., 134., 4.)
const WHITE := Color("d1edff")
const TURQUOISE := Color("46fcde")
const SIGNAL := Color("8bddff")
const GOLD := Color("ffbe67")
const BRASS := Color("8d795f")
const WALL := Color("a39e9a")
const COAL := Color("263043")
const GREEN := Color("427977")
var _hall := Galleria.new()
var _steel := MailMetal.new()
var _windows := MailMetal.new()
var _balcony: Node3D
var _west: Node3D
var _ray := ShaderMaterial.new()


func build(
	host: Node3D, block: MailBlock, steel: ShaderMaterial, glazes: Array[ShaderMaterial]
) -> void:
	var model := landing(steel, glazes[0], glazes[1])
	var at := QUAY + LIGHT.rotated(Vector3.UP, YAW)
	block.add(model, QUAY, Vector3.ONE, YAW)
	block.add(model, WEST, Vector3.ONE * RATIO, TURN)
	_balcony = Node3D.new()
	host.add_child(_balcony)
	_balcony.position = at
	var cap := MailMetal.new()
	_ray.shader = preload("light.gdshader")
	_ray.set_shader_parameter(&"grain", MailMetal.GRAIN)
	_ray.set_shader_parameter(&"hue", Vector3(.186, 1.471, 1.931))
	var box := BoxMesh.new()
	box.size = Vector3(122., 39., 39.)
	for side: int in [-1, 1]:
		var radius := Vector3.RIGHT * side
		cap.drum(radius * 1.77, 3.07, 3.84, COAL, cap.AXLE)
		cap.drum(radius * 3.71, 3.26, .82, BRASS, cap.AXLE)
		cap.drum(radius * 4.12, 2.67, .527, WHITE, cap.AXLE)
		var beam := MailMetal.mount(_balcony, box, _ray, radius * 69.21)
		beam.rotation.y = PI if side > 0 else .0
		beam.scale = Vector3(1.59, 1.44, 1.44)
	@warning_ignore("return_value_discarded")
	MailMetal.mount(_balcony, cap.finish(), steel)
	_west = _balcony.duplicate() as Node3D
	host.add_child(_west)
	_west.position = WEST + RATIO * LIGHT.rotated(Vector3.UP, TURN)
	_west.scale = Vector3.ONE * RATIO


func update(t: float) -> void:
	_balcony.rotation.y = t * 1.172 + .327
	_west.rotation.y = -_balcony.rotation.y
	_ray.set_shader_parameter(&"clock", t)


func landing(steel: ShaderMaterial, windows: ShaderMaterial, lights: ShaderMaterial) -> ArrayMesh:
	_jetty()
	_station()
	_beacon()
	for i: int in 2:
		var mid := Vector3(9. + 21.3 * i, 41., 1.)
		_vault(mid)
	var hall := MailBlock.layer(_hall, lights)
	var shell := MailBlock.layer(_windows, windows, hall)
	return MailBlock.layer(_steel, steel, shell)


func _jetty() -> void:
	_steel.box(Vector3.DOWN * 5., Vector3(113., 12., 114.), COAL, 11.)
	_steel.box(Vector3.UP, Vector3(112., 1.411, 113.), WALL, 11.)
	for i: int in range(-5, 6):
		var p := Vector3(i * 8.47, 1.6, 55.)
		_steel.cuboid(p, Vector3(2., 7., 4.81), COAL)
		_steel.cuboid(p + Vector3.UP * 3.4, Vector3(2.16, .64, 4.86), TURQUOISE)
		var q := Vector3(55., 1.16, i * 8.47)
		_steel.cuboid(q, Vector3(4., 7., 2.26), COAL)
		_steel.cuboid(q + Vector3.UP * 3.414, Vector3(4.09, .426, 2.41), GOLD)


func _station() -> void:
	_windows.box(Vector3.UP * 20., Vector3(91., 41., 74.), MailTower.DECO, 4.)
	_hall.glazing(
		Vector3(0., 21., 37.1), Vector3.RIGHT * 82., 29., Rect2(0., 0., 10., 4.), Color("ffc5ba")
	)
	_hall.glazing(
		Vector3(45.6, 21., 0.), Vector3.FORWARD * 66., 29., Rect2(0., 1., 8., 4.), Color("e2d9ce")
	)
	for k: int in 4:
		var p := Vector3.UP * (36. + k * 1.48)
		_steel.box(p, Vector3(96. - k, 1.4, 79. - k), WALL, 7.)
		_steel.box(
			p + Vector3.UP * .68, Vector3(96.2 - k, .34, 79.2 - k), GOLD if k == 1 else GREEN, 7.
		)
	for j: int in 11:
		var col := Vector3((j - 5.) * 8.2, 21., 38.)
		_steel.cuboid(col, Vector3(1.72, 39., 2.16), COAL)
		_steel.cuboid(col + Vector3.BACK, Vector3(.49, 37., .482), TURQUOISE)
		var canopy := col + Vector3(0., -14.9, 3.75)
		_steel.cuboid(canopy, Vector3(7.43, 1.13, 9.16), BRASS)
		_steel.cuboid(canopy + Vector3.BACK * 4.53, Vector3(7.54, .432, .3), GOLD)


func _beacon() -> void:
	var base := Vector3(LIGHT.x, .0, LIGHT.z)
	_windows.box(base + Vector3.UP * 72., Vector3(33., 91., 47.), MailTower.GLASS, 7.)
	_windows.box(base + Vector3.UP * 113., Vector3(18., 28., 24.), MailTower.GLASS, 5.)
	for i: int in 7:
		var top := 122. - 6. * absf(i - 3.)
		var p := base + Vector3((i - 3.) * 4.73, (top + 35.) * .5, 23.)
		var h := top - 35.
		_steel.box(p, Vector3(1.951, h, 5.37), GREEN, .436)
		_steel.cuboid(p + Vector3.BACK * 2.751, Vector3(.471, h - 4., .49), TURQUOISE)
		_steel.cuboid(p + Vector3.UP * h * .5, Vector3(2.14, 1.143, 5.471), WHITE)
	for y: float in [45., 69., 93., 117.]:
		var v := base + Vector3.UP * y
		_steel.box(v, Vector3(36., 2., 49.), COAL, 8.)
		_steel.box(v + Vector3.UP * .914, Vector3(36.4, .413, 49.27), BRASS, 8.)
		_steel.box(v - Vector3.UP * 1.07, Vector3(36.4, .3, 49.27), GOLD, 8.)
	for i: int in 3:
		var p := LIGHT + Vector3.UP * (9.6 - i * 1.946)
		_steel.drum(p, 6.1 + i * 2.41, 1.946, GREEN)
		_steel.drum(p - Vector3.UP * .857, 6.19 + i * 2.41, .42, SIGNAL)
	_steel.drum(LIGHT + Vector3.DOWN * 6., 12.26, 3., GREEN)
	_steel.drum(LIGHT + Vector3.DOWN * 5., 12.4, .671, GOLD)
	for z: float in [-1., 1.]:
		_steel.cuboid(LIGHT + Vector3.BACK * 9.81 * z, Vector3(1.7, 11., 1.5), BRASS)
	_steel.drum(LIGHT + Vector3.UP * 17., .48, 18., WALL)
	_steel.drum(LIGHT + Vector3.UP * 26., .921, 1.417, MailTower.DIODE)


func _vault(mid: Vector3) -> void:
	# Two barrel roofs with a lattice of steel over the glass.
	for k: int in 12:
		var a := Vector3.RIGHT.rotated(Vector3.BACK, float(k) * PI / 12.)
		var b := Vector3.RIGHT.rotated(Vector3.BACK, float(k + 1) * PI / 12.)
		var p := mid + a * 10.1
		var q := mid + b * 10.1
		var end := Vector3.BACK * 34.
		_windows.quad(p + end, p - end, q - end, q + end, MailTower.GLASS)
		_windows.quad(p + end, q + end, mid + b + end, mid + a + end, MailTower.GLASS)
		_steel.girder(p + end, p - end, .474, BRASS)
		for j: int in 7:
			var d := Vector3.BACK * (j - 3.) * 11.41
			var hue := TURQUOISE if j in [0, 6] else GREEN
			_steel.girder(p + d, q + d, .51, hue)
