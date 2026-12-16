extends Control
## Thin foreground exhaust and expanding, depth-tested smoke stay connected to the axle.
var calm: bool = false
var path: ExitRoad04
var _state: ExitChase04
var _camera: Camera3D
var _coach: Node3D
var _vehicle: Node3D
var _brush := ShaderMaterial.new()
var _edge := ColorRect.new()
var _smoke: Array[MeshInstance3D] = []
var _wind: Array[Vector3] = []
var _birth: Array[int] = []
var _index: int = 0


func build(car: Node3D, rear: Node3D, camera: Camera3D, chase: ExitChase04) -> void:
	_camera = camera
	_coach = rear
	_vehicle = car
	_state = chase
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_edge)
	_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brush.shader = preload("res://dev/servo3d/express/speed.gdshader")
	_edge.material = _brush
	_edge.visible = not calm
	var puff := QuadMesh.new()
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/field/exit/puff.gdshader")
	for i: int in 32:
		var cloud := ExitCast04.mount(car, puff, ink)
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cloud.visible = false
		cloud.top_level = true
		cloud.set_instance_shader_parameter(&"index", i * 1.713)
		_smoke.append(cloud)
		_birth.append(-200)
		_wind.append(Vector3.ZERO)


func sync() -> void:
	var dash: float = minf(1., _state.dash * .067)
	var rpm: float = smoothstep(25., 44., _state.speed)
	_brush.set_shader_parameter(&"surge", .125 + rpm * .276 + dash * .241)
	_brush.set_shader_parameter(&"sweep", _state.tick * .014)
	_dust()
	queue_redraw()


func _dust() -> void:
	var sim: ExitChase04 = _state
	if (
		(sim.grip.scrub > .24 or sim.braking or sim.impact or sim.landing > 4)
		and not calm
		and sim.lift < .13
		and sim.tick % 2 == 0
	):
		for side: int in [-1, 1]:
			var v := Vector3((1.413 + sin(sim.tick * 3.1) * .19) * side, .201, 1.187)
			var cloud: MeshInstance3D = _smoke[_index]
			cloud.position = _vehicle.to_global(v)
			_birth[_index] = sim.tick
			_wind[_index] = _vehicle.basis * Vector3(.067 * side, .038, -.278)
			_index = (_index + 1) % _smoke.size()
	for i: int in _smoke.size():
		var puff: MeshInstance3D = _smoke[i]
		var age: float = (sim.tick - _birth[i]) * .056
		puff.visible = age < 1.
		if age >= 1.:
			continue
		puff.position += _wind[i] + Vector3.UP * absf(sin(i * 2.7)) * .023
		puff.basis = _camera.basis.scaled(Vector3.ONE * (.608 + age * 1.194))
		puff.set_instance_shader_parameter(&"age", age)


func _draw() -> void:
	if not _state:
		return
	for side: float in [-1., 1.]:
		_jet(side)
	_mark()
	_impact()
	_reward()


func _jet(side: float) -> void:
	var p := Vector3(.194 * side, .369, 1.601)
	var flicker: float = 0. if calm else .106 * sin(_state.tick * .793 + side)
	var boost: float = minf(1., _state.dash * .063)
	var distance: float = smoothstep(14., 42., _state.speed) * .857 + .38 + flicker + boost * .38
	distance *= (1. - .77 * _state.grip.pedal)
	var nozzle: Vector2 = _camera.unproject_position(_coach.to_global(p))
	var tip: Vector2 = _camera.unproject_position(_coach.to_global(p + Vector3.BACK * distance))
	var normal: Vector2 = nozzle.direction_to(tip).orthogonal()
	if _state.grip.pedal > .98:
		return
	for i: int in 5:
		var width: float = (24. - i * 4.68 + boost * 1.63) * size.y / 800.
		var dir: Vector2 = (tip - nozzle) * (1. - i * .11)
		var ribbon: PackedVector2Array = [
			nozzle - normal * width, nozzle + normal * width, nozzle + dir
		]
		var tint := Color(.156, 1., .817, .119 + i * .074)
		if i == 4:
			tint = Color("c2fff5")
		draw_colored_polygon(ribbon, tint)
	if calm:
		return
	for i: int in 3:
		var offset: Vector2 = normal * (i - 1) * 7.
		var end: Vector2 = nozzle.lerp(tip, 1.1 + .26 * sin(_state.tick * .307 + i))
		draw_line(nozzle + offset * .55, end + offset, Color(.223, 1., .844, .63), 1.4, true)


func _mark() -> void:
	var sim: ExitChase04 = _state
	for i: int in range(sim.freight.next, sim.freight.items.size()):
		var d: ExitFreight04.Drop = sim.freight.items[i]
		var ahead: float = d.s - sim.s
		if ahead > 78.:
			break
		if ahead < 14. or d.kind != ExitFreight04.Kind.PARCEL or d.side != sim.route:
			continue
		var point: Vector3 = path.point(d.s, d.side, d.x) + Vector3.UP * 2.7
		if _camera.is_position_behind(point):
			continue
		var ink: float = smoothstep(14., 21., ahead) * (1. - smoothstep(59., 78., ahead))
		var p: Vector2 = _camera.unproject_position(point)
		var unit: float = size.y / 800.
		_badge(p, unit * ink)
		break


func _badge(p: Vector2, unit: float) -> void:
	if unit < .05:
		return
	var edge: PackedVector2Array = []
	for v: Vector2 in [
		Vector2(-13, -12), Vector2(-4, -7), Vector2(0, -5), Vector2(13, -12), Vector2(0, 4)
	]:
		@warning_ignore("return_value_discarded")
		edge.append(p + v * unit)
	draw_colored_polygon(edge, Color("ffb01a"))
	@warning_ignore("return_value_discarded")
	edge.append(edge[0])
	draw_polyline(edge, Color("151e40"), 2.8 * unit, true)


func _impact() -> void:
	if _state.impact <= 7 or calm:
		return
	var t: float = (34 - _state.impact) / 27.
	var center: Vector2 = _camera.unproject_position(
		_vehicle.to_global(Vector3(_state.contact_side * 1.424, .64, -.77))
	)
	for i: int in 18:
		var ray := Vector2.from_angle(i * 2.39)
		var start: Vector2 = (
			center + ray * (96. + 72. * sin(i * 1.77)) * t + Vector2.DOWN * t * t * 151.
		)
		draw_line(start, start + ray * 46. * (1. - t), Color("ffc64b"), 3.7 * (1. - t), true)


func _reward() -> void:
	if _state.caught == 0:
		return
	var u: float = (32. - _state.caught) / 32.
	var origin := Vector3(_state.last_packet, .903, -1.7)
	var p: Vector2 = _camera.unproject_position(_vehicle.to_global(origin))
	var unit: float = minf(size.x / 1280., size.y / 800.)
	var dest := (size - Vector2(1280., 800.) * unit) * .5 + Vector2(63., 43.) * unit
	var gold := Color("ffbe26")
	if calm:
		return
	for i: int in 12:
		var ray := Vector2.from_angle(i * 2.39)
		var start: Vector2 = p + ray * (64. + 26. * sin(i * 2.347)) * sqrt(u)
		draw_line(start, start + ray * 19. * (1. - u), Color(gold, 1. - u), 3. * (1. - u), true)
	var trail: Vector2 = p.lerp(dest, u)
	trail.y -= sin(u * PI) * 99.
	draw_circle(trail, 8., Color("3a2640"), true, -1., true)
	draw_circle(trail, 6., gold, true, -1., true)
	draw_circle(trail, 3., Color("fff5be"), true, -1., true)
