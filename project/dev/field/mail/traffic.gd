class_name MailTraffic
extends MultiMeshInstance3D
## Red tail lamps towards the wheel and white traffic in the other direction.
## One shared draw carries all six lanes, with pools of light on the deck.

const ROWS := 30
const PERIOD := 592.


func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _saloon()
	multimesh.instance_count = 6 * ROWS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("lights.gdshader")
	material_override = mat


func update(f: MailFlight, t: float) -> void:
	for i: int in 6:
		var lane := i - 3
		var s := signf(lane + .5)
		var rate := (21. + sin(i * 24.) * 6.) * s
		for j: int in ROWS:
			var r := j * 33.376 + i * 69.29
			var start := 17. * i + j * PERIOD / ROWS + 6.162 * sin(r)
			var z := f.p.z + 24. - fposmod(f.p.z + 24. + start + t * rate, PERIOD)
			var p := Vector3(MailChart.road(z) + (lane + .5) * 4.21, MailCourse.Y, z)
			var yaw := atan2(MailChart.road(z + 2.) - MailChart.road(z - 2.), 4.)
			var rot := Basis(Vector3.UP, yaw + (PI if s < 0. else 0.))
			var length_factor := .963 + .221 * sin(r)
			rot = rot.scaled_local(Vector3(1., length_factor, length_factor))
			multimesh.set_instance_transform(i * ROWS + j, Transform3D(rot, p))


func _saloon() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3(.0, .546, .0), Vector3(1.967, .813, 4.54), m.TIRES)
	m.cuboid(Vector3(.0, 1.079, .0), Vector3(1.786, .533, 2.77), m.SLATE)
	m.cuboid(Vector3(.0, 1.061, .0), Vector3(1.793, .378, 2.83), m.CARBON)
	for s: float in [-1., 1.]:
		for side: float in [-1., 1.]:
			var tone := Color("ff2115") if s > 0 else Color("cfe1ff")
			var p := Vector3(side * .664, .621, s * 2.34)
			m.cuboid(p, Vector3(.658, .433, .295), tone)
			m.mark(
				p + Vector3(0., -.56, 1.393 * s), Vector3.RIGHT * .269, Vector3.BACK * 3.193, tone
			)
			m.mark(
				p + Vector3(0., -.57, 2.411 * s),
				Vector3.RIGHT * .91,
				Vector3.BACK * 4.771,
				tone.darkened(.42)
			)
	return m.finish()
