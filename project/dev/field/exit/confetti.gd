extends Node3D
## Loose foil, pink and gold streamers drifting through the gates.
var _path: ExitRoad04
var _specks := MultiMesh.new()
var _calm: bool
var _foil: int
var _goal: Transform3D


func build(path: ExitRoad04, calm: bool) -> void:
	_path = path
	_calm = calm
	var stream := MultiMeshInstance3D.new()
	var sheet := QuadMesh.new()
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	sheet.size = Vector2(.078, .181)
	sheet.material = paint
	_specks.transform_format = MultiMesh.TRANSFORM_3D
	_specks.use_colors = true
	_specks.mesh = sheet
	_goal = path.frame(ExitRoad04.FINISH + 4.1)
	_foil = 28 if calm else 105
	_specks.instance_count = _foil if calm else _foil + 184
	_specks.visible_instance_count = _foil
	stream.multimesh = _specks
	stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stream)
	var inks: Array[Color] = [Color("ff2169"), Color("ff8113"), Color("ddff47"), Color("ffd986")]
	for i: int in _specks.instance_count:
		var shine: float = 1.13 if i < _foil else 4.27
		_specks.set_instance_color(i, inks[i % inks.size()].srgb_to_linear() * shine)


func sync(car: ExitChase04) -> void:
	var t: float = car.tick * SimClock.TICK_DT
	var release: float = .21 + .79 * smoothstep(-.316, .56, cos((car.s + 42.) * .022))
	_specks.visible_instance_count = floori(release * _foil)
	var basis_at: Transform3D = _path.frame(car.s, car.route)
	for i: int in _specks.visible_instance_count:
		var s: float = fposmod(i * 13.47 - car.s, 52.)
		var x: float = 7.24 * sin(i * 13.248) + sin(t * 3. + i)
		var y: float = fposmod(9.4 * i - t * 1.86, 8.75)
		var p := Vector3(x, y, -s)
		var spin: float = t * (1.3 if _calm else 6.27)
		var rot := Basis.from_euler(Vector3(i + spin, spin * .81 + i * 2., i * 9. + spin))
		_specks.set_instance_transform(i, Transform3D(rot, basis_at * p))
	if not _calm and car.s > ExitRoad04.FINISH - 92.:
		_finale(t)


func _finale(t: float) -> void:
	_specks.visible_instance_count = _specks.instance_count
	for i: int in range(_foil, _specks.instance_count):
		var age: float = fposmod(t + i * .7812, 1.33)
		var side: float = 1. if i % 2 else -1.
		var x: float = side * (7.442 - age * (1.71 + 1.94 * sin(i * 7.9)))
		var y: float = 1.14 + age * (15.38 + 4.719 * cos(i * 4.78) - 9.41 * age)
		var z: float = age * 3.8 * cos(i * 9.39)
		var p := Vector3(x, y, z)
		var rot := Basis.from_euler(Vector3(age * 5.77, i + age * 7.2, side * .26 + age * 4.11))
		rot = rot.scaled(Vector3(1.47, 2.834 - age, 1.))
		_specks.set_instance_transform(i, Transform3D(rot, _goal * p))
