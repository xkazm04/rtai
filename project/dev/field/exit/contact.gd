extends Node3D
## Grounded shadows and streaks stay in world space while the road bends away.
const SPOTS := 10
var _path: ExitRoad04
var _draw := MultiMesh.new()
var _brush := ShaderMaterial.new()
var _stains: Array[Transform3D] = []
var _birth: Array[int] = []
var _index: int = 0
var _visible: int = 0
var _calm: bool


func build(path: ExitRoad04, calm: bool) -> void:
	_path = path
	_calm = calm
	_brush.shader = preload("res://dev/field/exit/decal.gdshader")
	_brush.set_shader_parameter(&"road", preload("res://dev/field/exit/wet_street.png"))
	_brush.set_shader_parameter(&"ink", LaunchArgs.value("--blood") == "ink")
	var sheet := PlaneMesh.new()
	sheet.size = Vector2.ONE
	var holder := MultiMeshInstance3D.new()
	holder.material_override = _brush
	holder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_draw.transform_format = MultiMesh.TRANSFORM_3D
	_draw.use_custom_data = true
	_draw.mesh = sheet
	_draw.instance_count = 64
	holder.multimesh = _draw
	add_child(holder)
	for i: int in SPOTS:
		_stains.append(Transform3D.IDENTITY)
		_birth.append(-500)


func sync(race: ExitChase04) -> void:
	_visible = 0
	var car := _path.frame(race.s, race.route, race.x)
	car = car.rotated_local(Vector3.UP, -race.grip.yaw - race.bend * .067)
	_car(car, race.lift)
	for i: int in 2:
		var s: float = race.rivals.dist(i)
		var pose := _path.frame(s, race.rivals.route(i), race.rivals.lane(i))
		var roll: float = race.rivals.roll[i] / 85.
		_car(pose, sin(roll * PI) * 2.814 if race.rivals.flipped[i] else 0.)
	var crowd := race.crowd
	for i: int in crowd.count:
		var d: float = crowd.s[i] - race.s
		if d < -6. or d > 45.:
			continue
		var point := _path.frame(crowd.s[i], crowd.route[i], crowd.x[i])
		var rise: float = maxf(0., crowd.height[i])
		_stamp(point, Vector2(1.536, 1.52), .92 / (1. + rise), false)
		if crowd.impact[i] in [1, 6, 12, 44, 47] and not _calm:
			_stains[_index] = point
			_birth[_index] = race.tick
			_index = (_index + 1) % SPOTS
	for i: int in SPOTS:
		var n: int = race.tick - _birth[i]
		if n < 70:
			_stamp(_stains[i], Vector2(2.82, 5.97), .974, true)
	_draw.visible_instance_count = _visible


func _car(pos: Transform3D, lift: float) -> void:
	var strength: float = 1. / (1. + lift)
	_stamp(pos, Vector2(5.77, 8.24), .98 * strength, false)
	if lift < .36:
		for side: int in [-1, 1]:
			var axle := pos.translated_local(Vector3(1.397 * side, 0, 1.514))
			_stamp(axle, Vector2(1.617, 2.4), .978, false)


func _stamp(pose: Transform3D, span: Vector2, strength: float, stain: bool) -> void:
	pose.origin += pose.basis.y * (.079 if stain else .056)
	pose = pose.scaled_local(Vector3(span.x, 1., span.y))
	_draw.set_instance_transform(_visible, pose)
	_draw.set_instance_custom_data(_visible, Color(float(stain), strength, .0))
	_visible += 1
