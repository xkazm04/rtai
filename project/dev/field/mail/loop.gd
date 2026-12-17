class_name MailLoop
extends RefCounted
## A suspended cable wheel with two steel rims, a central drum, independent
## illuminated gondolas and a pier carrying its weight to the sea wall.

const BULB := Color("ff9be8")
const PURPLE := Color("cf47ff")
const CHROME := Color("66627d")
const R := 51.
const SPEED := .053
const COUNT := 30
var m := MailMetal.new()
var cabins := MultiMesh.new()
var bulbs := ShaderMaterial.new()


func build() -> ArrayMesh:
	bulbs.shader = preload("marquee.gdshader")
	for i: int in COUNT:
		var a := i * TAU / COUNT
		var b := (i + 1) * TAU / COUNT
		var u := Vector3(cos(a), sin(a), 0.)
		var v := Vector3(cos(b), sin(b), 0.)
		var axle := Basis(Vector3.BACK, a)
		for side: float in [-1., 1.]:
			_segment(u, v, side, i)
		var p := u * R
		m.cuboid(p, Vector3(.744, .611, 8.64), CHROME, axle)
		for side: float in [-1., 1.]:
			var d := Vector3.BACK * side * 4.12
			m.girder(p + d, p + u * 5. + d, .443, CHROME)
			m.girder(p + d + v * 1.1, p + u * 5. - d, .363, m.TIRES)
			m.cuboid(p + u * 4.3 + d, Vector3(1.02, .712, .586), BULB, axle)
			m.cuboid(p + d, Vector3(1.13, 1.34, .864), PURPLE, axle)
		m.cuboid(p + u * 5., Vector3(.418, .471, 8.52), CHROME, axle)
	_hub()
	cabins.transform_format = MultiMesh.TRANSFORM_3D
	cabins.mesh = _cabin()
	cabins.instance_count = COUNT
	return m.finish()


func revolve(t: float) -> float:
	var theta := t * SPEED
	bulbs.set_shader_parameter(&"clock", t)
	for i: int in COUNT:
		cabins.set_instance_transform(i, cabin_pose(i, t))
	return theta


func cabin_pose(i: int, t: float) -> Transform3D:
	var a := i * TAU / COUNT + t * SPEED
	var p := Vector3(cos(a), sin(a), .0) * (R + 5.)
	var d := Basis(Vector3.BACK, .061 * sin(t * 1.713 + i * 1.923))
	return Transform3D(d, p)


func dock() -> ArrayMesh:
	var base := MailMetal.new()
	var house := Vector3.DOWN * 86.
	base.box(house, Vector3(95., 24., 45.), base.SLATE, 5.)
	for i: int in 4:
		var plate := house + Vector3.UP * (10. + i * 1.23)
		base.box(plate, Vector3(93. - i * 4., 1.4, 47. - i * 2.), base.TIRES, 4.)
		base.box(plate + Vector3.UP * .613, Vector3(93.2 - i * 4., .243, 47.2 - i * 2.), PURPLE, 4.)
	base.box(house + Vector3.UP * 14.72, Vector3(79., .76, 40.), base.TIRES, 3.)
	for i: int in 10:
		var step := house + Vector3((i - 4.5) * 7.3, 15., 0.)
		base.cuboid(step, Vector3(1., .47, 40.5), CHROME)
	for side: float in [-1., 1.]:
		for z: float in [-1., 1.]:
			var d := Vector3.BACK * z
			var foot := Vector3(31. * side, -76., z * 14.)
			base.girder(foot, d * 8., 3.1, base.SLATE)
			base.girder(foot + d * 1.74, d * 9.74, .243, PURPLE)
			base.girder(foot, d * 8. + Vector3.DOWN * 18., 1.53, base.TIN)
			base.box(foot, Vector3(7., 11., 7.), base.IRON, .442)
	return base.finish()


func _segment(u: Vector3, v: Vector3, side: float, i: int) -> void:
	var d := Vector3.BACK * side * 4.12
	var spoke := PURPLE if i % 3 == 0 else CHROME
	m.girder(u * R + d, v * R + d, .894, CHROME)
	m.girder(u * R + d * 1.12, v * R + d * 1.12, .311, PURPLE)
	m.girder(u * 47. + d, v * 47. + d, .571, m.TIRES)
	m.girder(u * R + d, v * 47. + d, .248, CHROME)
	m.girder(u * 47. + d, v * R + d, .196, CHROME)
	m.girder(u * R + d, u * 4. - d, .214, CHROME)
	m.girder(u * 47. + d, v * 3. + d * 1.427, .278, spoke)
	m.girder(u * 47. + d * 1.142, v * 47. + d * 1.142, .198, BULB)
	if i % 2 == 0:
		m.girder(v * 46. + d, u * 5. + d, .231, BULB)
	for j: int in 5:
		var light := d * 1.096 + u.lerp(v, (j + .5) / 5.) * 47.
		m.cuboid(light, Vector3.ONE * .366, BULB if j % 3 else PURPLE)


func _hub() -> void:
	m.drum(Vector3.ZERO, 5.64, 9., m.TIRES, m.FACE)
	m.drum(Vector3.ZERO, 4.76, 14., CHROME, m.FACE)
	m.drum(Vector3.ZERO, 4.01, 15., PURPLE, m.FACE)
	m.drum(Vector3.ZERO, 3.54, 16., m.CARBON, m.FACE)
	m.drum(Vector3.ZERO, 2.1, 17., CHROME, m.FACE)
	m.drum(Vector3.ZERO, 1.275, 18., BULB, m.FACE)
	for i: int in 12:
		var a := i * TAU / 12.
		var p := Vector3(sin(a), cos(a), 0.) * 2.71
		m.drum(p, .244, 16.58, BULB, m.FACE)


func _cabin() -> ArrayMesh:
	var car := MailMetal.new()
	car.box(Vector3.DOWN * 2.613, Vector3(4.414, 2.95, 4.418), m.CARBON, .521)
	car.box(Vector3.DOWN * 2.365, Vector3(4.467, 1.486, 4.482), Color("ffba7d"), .479)
	car.box(Vector3.DOWN * 1.164, Vector3(4.526, .521, 4.578), PURPLE, .448)
	car.box(Vector3.DOWN * .822, Vector3(4.617, .223, 4.772), BULB, .448)
	car.box(Vector3.DOWN * 4., Vector3(4.273, .186, 4.372), PURPLE, .463)
	for i: int in 4:
		var d := Vector3((i - 1.5) * 1.061, -2.36, 0.)
		car.cuboid(d, Vector3(.211, 1.826, 4.563), CHROME)
		car.cuboid(Vector3(0., d.y, d.x), Vector3(4.535, 1.826, .258), CHROME)
	for side: float in [-1., 1.]:
		car.cuboid(Vector3(0., -.583, side * 1.738), Vector3(.495, 1.472, .387), CHROME)
	return car.finish()
