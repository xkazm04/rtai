class_name MailProjector
extends RefCounted
## Each searchlight pans as one rigid assembly. A cone of suspended rain
## connects the lamp to the wet road. Its axis also lights the aircraft.

const MARKS: Array[float] = [
	134.,
	239.,
	528.,
	1870.,
	2210.,
	2790.,
	3230.,
	4340.,
	4860.,
	5520.,
	5860.,
	6590.,
	8130.,
	9540.,
	713.35,
	994.15,
	1239.85,
	1510.39
]
const MAST_X := 44.35
const AMBER := Color("ff9f3a")
const WHITE := Color("ffe486")
const COPPER := Color("ae652a")
var _lamps: Array[Node3D] = []
var _beam := ShaderMaterial.new()


func build(parent: Node3D, steel: ShaderMaterial) -> void:
	var volume := BoxMesh.new()
	volume.size = Vector3(122., 39., 39.)
	_beam.shader = preload("light.gdshader")
	_beam.set_shader_parameter(&"grain", MailMetal.GRAIN)
	var mast := _tower()
	var lantern := _barrel()
	for i: int in MARKS.size():
		var side := -1. if i % 2 == 0 else 1.
		var at := Vector3(MAST_X * side, 12. + 7. * cos(i * 2.451), -MARKS[i])
		var stand := MailMetal.mount(parent, mast, steel, at)
		stand.rotation.y = PI if side < 0 else .0
		var head := MailMetal.mount(stand, lantern, steel)
		_lamps.append(head)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(head, volume, _beam, Vector3.LEFT * 43.8)


func update(t: float, z: float) -> Vector4:
	var nearest := 98.
	var spot := Vector4(0., 0., 2048., 0.)
	_beam.set_shader_parameter(&"clock", t)
	for i: int in _lamps.size():
		var lamp := _lamps[i]
		var angle := .49 + .238 * sin(t * 1.017 + i * 3.59)
		lamp.rotation.z = angle
		if absf(z + MARKS[i]) >= nearest:
			continue
		nearest = absf(z + MARKS[i])
		var q := lamp.global_position
		spot = Vector4(q.x, q.y, q.z, tan(angle))
	return spot


func _tower() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.DOWN * 48., Vector3(1.37, 92., 1.37), m.TIRES)
	for side: int in [-1, 1]:
		var arm := Vector3.BACK * 2.646 * side
		m.cuboid(arm + Vector3.DOWN * 1.114, Vector3(1.04, 4.87, .71), m.SLATE)
		m.drum(arm + Vector3.BACK * side * .456, .74, .347, COPPER, m.FACE)
		m.drum(arm + Vector3.BACK * side * .661, .391, .121, m.TIN, m.FACE)
		m.cuboid(arm + Vector3.DOWN * 45., Vector3(.412, 82., .366), m.SLATE)
		for j: int in 10:
			var p := arm + Vector3.DOWN * (4. + j * 7.7)
			m.girder(p, p - 2. * arm + Vector3.DOWN * 7.7, .276, m.TIRES)
			m.cuboid(p, Vector3(.519, .376, .531), COPPER)
	m.cuboid(Vector3.DOWN * 4., Vector3(3.35, 1.97, 7.67), m.TIRES)
	m.cuboid(Vector3.DOWN * 3.04, Vector3(3.44, .264, 7.73), COPPER)
	m.cuboid(Vector3.DOWN * 7.18, Vector3(2.18, 1.73, 2.01), m.SLATE)
	m.cuboid(Vector3.DOWN * 7.23, Vector3(2.26, .396, 2.13), AMBER)
	return m.finish()


func _barrel() -> ArrayMesh:
	var m := MailMetal.new()
	m.drum(Vector3.ZERO, 2.29, 3.8, m.SLATE, m.AXLE)
	m.drum(Vector3.RIGHT * 1.62, 2.051, .863, m.TIRES, m.AXLE)
	m.drum(Vector3.LEFT * 1.926, 2.076, 1.671, m.TIRES, m.AXLE)
	m.drum(Vector3.LEFT * 2.74, 2.13, .207, COPPER, m.AXLE)
	m.drum(Vector3.LEFT * 2.81, 1.884, .147, AMBER, m.AXLE)
	m.drum(Vector3.LEFT * 2.92, 1.61, .14, WHITE, m.AXLE)
	for i: int in 16:
		var rot := Basis(Vector3.RIGHT, i * TAU / 16.)
		var d := rot.y
		m.cuboid(d * 2.3, Vector3(3.616, .163, .187), m.TIRES, rot)
		m.cuboid(d * 2.047 + Vector3.LEFT * 2.866, Vector3(.17, .18, .317), m.IRON, rot)
	return m.finish()
