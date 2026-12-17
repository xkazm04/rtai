class_name MailLoop
extends RefCounted
## The fairground's 96 m observation wheel, two rims and a lit cable net.

const BULB := Color("ff89fc")
const PURPLE := Color("a34cfa")
const CHROME := Color("64648b")
const R := 48.
const COUNT := 36
var m := MailMetal.new()
var cabins := MultiMesh.new()


func build() -> ArrayMesh:
	for i: int in COUNT:
		var a := i * TAU / COUNT
		var b := (i + 1) * TAU / COUNT
		var u := Vector3(cos(a), sin(a), 0.)
		var v := Vector3(cos(b), sin(b), 0.)
		var axle := Basis(Vector3.BACK, a)
		for side: float in [-1., 1.]:
			var d := Vector3.BACK * side * 3.
			m.girder(u * R + d, v * R + d, .577, CHROME)
			m.girder(u * R + d * 1.17, v * R + d * 1.17, .264, PURPLE)
			m.girder(u * 43.91 + d, v * 43.91 + d, .189, BULB)
			m.girder(u * R + d, v * 43.91 + d, .286, CHROME)
			m.girder(u * 43.91 + d, v * R + d, .186, PURPLE)
			m.girder(u * R + d, u * 4. - d, .273, CHROME)
			m.girder(u * R + d, v * 2. + d * 1.427, .161, BULB if i % 3 else PURPLE)
		var p := u * R
		m.cuboid(p, Vector3(.573, .52, 8.09), CHROME, axle)
		for side: float in [-1., 1.]:
			m.girder(
				p + Vector3.BACK * side * 3., p + u * 5. + Vector3.BACK * side * 3., .364, CHROME
			)
		m.cuboid(p + u * 5., Vector3(.418, .471, 6.52), BULB, axle)
	m.drum(Vector3.ZERO, 4.93, 13., CHROME, m.FACE)
	m.drum(Vector3.ZERO, 3.949, 14., PURPLE, m.FACE)
	m.drum(Vector3.ZERO, 2.898, 15., BULB, m.FACE)
	cabins.transform_format = MultiMesh.TRANSFORM_3D
	cabins.mesh = _cabin()
	cabins.instance_count = COUNT
	return m.finish()


func revolve(t: float) -> float:
	var theta := t * .077
	for i: int in COUNT:
		var a := i * TAU / COUNT + theta
		var p := Vector3(cos(a), sin(a), .0) * (R + 5.)
		var d := Basis(Vector3.BACK, .061 * sin(t * 1.713 + i * 1.923))
		cabins.set_instance_transform(i, Transform3D(d, p))
	return theta


func _cabin() -> ArrayMesh:
	var car := MailMetal.new()
	car.box(Vector3.DOWN * 2.613, Vector3(4.414, 2.95, 4.418), m.CARBON, .521)
	car.box(Vector3.DOWN * 2.365, Vector3(4.467, 1.486, 4.482), PURPLE, .479)
	car.box(Vector3.DOWN * 1.164, Vector3(4.526, .521, 4.578), BULB, .448)
	car.box(Vector3.DOWN * 3.93, Vector3(4.273, .354, 4.372), PURPLE, .463)
	for i: int in 3:
		car.cuboid(Vector3((i - 1) * 1.322, -2.36, .0), Vector3(.231, 1.826, 4.563), CHROME)
	for side: float in [-1., 1.]:
		car.cuboid(Vector3(0., -.583, side * 1.738), Vector3(.495, 1.472, .387), CHROME)
	return car.finish()
