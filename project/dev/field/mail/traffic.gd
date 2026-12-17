class_name MailTraffic
extends Node3D
## Six ordered streams of traffic. Pair each car with a lamp reflection in
## the same MultiMesh, with soft edges following the roughness of the roadway.

const ROWS := 30
const PERIOD := 592.
const VARIANTS := 3
const PAINT := Color("19ff11")
const WINDOW := Color("192373")
const TAIL := Color("ff1e0a")
const WHITE := Color("dfe9ff")
var _groups: Array[MultiMesh] = []
var _lights := ShaderMaterial.new()
var _body := ShaderMaterial.new()


func _ready() -> void:
	_lights.shader = preload("lamps.gdshader")
	_lights.set_shader_parameter(&"grain", MailMetal.GRAIN)
	_body.shader = preload("car.gdshader")
	_body.set_shader_parameter(&"glass", MailMetal.OFFICES)
	for kind: int in VARIANTS:
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.use_custom_data = true
		mesh.mesh = _model(kind)
		@warning_ignore("integer_division")
		mesh.instance_count = 6 * ROWS / VARIANTS
		for i: int in mesh.instance_count:
			var palette := MailDistrict.variation(i, kind)
			mesh.set_instance_custom_data(i, Color(palette, sin(i * 3.14), kind * .5, 1.))
		_groups.append(mesh)
		var layer := MultiMeshInstance3D.new()
		layer.multimesh = mesh
		layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(layer)


func update(f: MailFlight, t: float) -> void:
	_body.set_shader_parameter(&"clock", t)
	for i: int in 6:
		var lane := i - 3
		var s := signf(lane + .5)
		var rate := (21. + sin(i * 24.) * 6.) * s
		for j: int in ROWS:
			var r := j * 33.376 + i * 69.29
			var start := 17. * i + j * PERIOD / ROWS + 6.162 * sin(r)
			var z := f.p.z + 24. - fposmod(f.p.z + 24. + start + t * rate, PERIOD)
			var p := Vector3(MailCourse.center(z) + (lane + .5) * 4.21, MailCourse.Y, z)
			var yaw := atan2(MailCourse.center(z + 2.) - MailCourse.center(z - 2.), 4.)
			var rot := Basis(Vector3.UP, yaw + (PI if s < 0. else 0.))
			var length_factor := 1.013 + .117 * sin(r)
			rot = rot.scaled_local(Vector3(1., length_factor, length_factor))
			var index := (j + i * 7) % ROWS + i * ROWS
			@warning_ignore("integer_division")
			_groups[index % VARIANTS].set_instance_transform(index / VARIANTS, Transform3D(rot, p))


func _model(kind: int) -> ArrayMesh:
	var m := MailMetal.new()
	var spots := MailMetal.new()
	var h := .85 if kind != 2 else 1.12
	var length := 2.27 if kind != 2 else 2.82
	_slope(m, Vector3(.91, .182, length), Vector3(1., h - .12, length), .0, PAINT)
	_slope(m, Vector3(1., h - .12, length), Vector3(.874, h, length - .22), .0, PAINT)
	m.mark(Vector3.UP * h, Vector3.RIGHT * 1.747, Vector3.FORWARD * (2. * length - .436), PAINT)
	var tail := .12 if kind == 0 else .45
	var roof := .866 if kind == 0 else 1.244
	var crown := h + .591 + kind * .117
	_slope(m, Vector3(.892, h, roof + .527), Vector3(.761, crown, roof), tail, WINDOW)
	m.cuboid(Vector3(.0, crown, tail), Vector3(1.524, .083, roof * 2.), PAINT)
	for s: float in [-1., 1.]:
		var color := TAIL if s > 0 else WHITE
		var middle := Vector3(.0, h * .69, s * length)
		m.cuboid(middle + Vector3.DOWN * .29, Vector3(1.84, .12, .19), m.TIRES)
		m.cuboid(middle, Vector3(.819, .186, .073), m.CARBON)
		m.cuboid(Vector3(s * .814, h + .241, tail), Vector3(.097, .631, .105), m.TIRES)
		spots.mark(middle + Vector3.BACK * .074 * s, Vector3.RIGHT * 3.55, Vector3.UP * 2.7, color)
		spots.mark(
			Vector3(.0, .049, s * (length + 3.625)),
			Vector3.RIGHT * 3.747,
			Vector3.BACK * 7.82,
			color
		)
		for edge: float in [-1., 1.]:
			var lamp := middle + Vector3(edge * .693, 0., s * .049)
			m.cuboid(lamp, Vector3(.42, .156, .125), color)
			m.cuboid(lamp + Vector3(edge * .217, .0, -s * .112), Vector3(.163, .132, .297), color)
			var mirror := Vector3(edge, h + .136, tail - roof * .61)
			if s > 0.:
				m.cuboid(mirror, Vector3(.248, .128, .15), PAINT)
			var wheel := Vector3(edge * .894, .29, s * length * .636)
			m.cuboid(wheel, Vector3(.283, .561, .684), m.CARBON)
	return MailBlock.layer(spots, _lights, MailBlock.layer(m, _body))


func _slope(m: MailMetal, a: Vector3, b: Vector3, shift: float, ink: Color) -> void:
	var p := Vector3.BACK * shift
	for k: float in [-1., 1.]:
		var ax := Vector3(k, 1., 1.)
		var bx := Vector3(k, 1., -1.)
		m.quad(p + a * bx, p + a * ax, p + b * ax, p + b * bx, ink)
		var az := Vector3(1., 1., k)
		var bz := Vector3(-1., 1., k)
		m.quad(p + a * bz, p + a * az, p + b * az, p + b * bz, ink)
