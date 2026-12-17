extends Control
## Thin foreground exhaust and expanding, depth-tested smoke stay connected to the axle.
const NOISE := preload("res://dev/field/exit/wet_street.png")
var calm: bool = false
var path: ExitRoad04
var _state: ExitChase04
var _camera: Camera3D
var _coach: Node3D
var _vehicle: Node3D
var _sparks := preload("res://dev/field/exit/sparks.gd").new()
var _beads := preload("res://dev/field/exit/impact.gd").new()
var _afterburn := ShaderMaterial.new()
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
	_beads.build(self, camera, path)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_edge)
	_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brush.shader = preload("res://dev/field/exit/rush.gdshader")
	_edge.material = _brush
	_edge.visible = not calm
	_nozzles()
	if not calm:
		_sparks.build(car)
	var puff := QuadMesh.new()
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/field/exit/puff.gdshader")
	ink.set_shader_parameter(&"mist", NOISE)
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
	_brush.set_shader_parameter(&"surge", .043 + rpm * .139 + dash * .134)
	_brush.set_shader_parameter(&"sweep", _state.tick * .014)
	_afterburn.set_shader_parameter(&"time", 0. if calm else _state.tick * SimClock.TICK_DT)
	_afterburn.set_shader_parameter(&"drive", rpm * (1. - _state.grip.pedal))
	_afterburn.set_shader_parameter(&"boost", dash)
	_sparks.sync(_state)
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
			_wind[_index] = (
				_vehicle.basis
				* Vector3(
					(.047 + .056 * sin(sim.tick * .23)) * side,
					.034 + absf(sin(sim.tick * .22)) * .06,
					-.323
				)
			)
			_index = (_index + 1) % _smoke.size()
	for i: int in _smoke.size():
		var puff: MeshInstance3D = _smoke[i]
		var age: float = (sim.tick - _birth[i]) * .056
		puff.visible = age < 1.
		if age >= 1.:
			continue
		puff.position += _wind[i] + Vector3.UP * absf(sin(i * 2.7)) * .023
		puff.basis = _camera.basis.scaled(Vector3.ONE * (.643 + age * 1.628))
		puff.set_instance_shader_parameter(&"age", age)


func _draw() -> void:
	if not _state:
		return
	_mark()
	_reward()
	if not calm:
		_beads.draw(_state, _vehicle)


func _nozzles() -> void:
	var shape := preload("res://dev/field/exit/loft.gd").new()
	shape.coat(shape.Finish.SIGNAL)
	var plume: Array[PackedVector3Array] = []
	for i: int in 18:
		var t: float = i / 17.
		var profile := PackedVector3Array()
		for j: int in 12:
			var a: float = j * TAU / 12.
			@warning_ignore("return_value_discarded")
			profile.append(Vector3(cos(a), sin(a), t))
		plume.append(profile)
	shape.skin(plume, Color.WHITE, true)
	var mesh := shape.finish()
	_afterburn.shader = preload("res://dev/field/exit/afterburn.gdshader")
	_afterburn.set_shader_parameter(&"flame", NOISE)
	for side: int in [-1, 1]:
		var jet := ExitCast04.mount(_coach, mesh, _afterburn)
		jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jet.position = Vector3(.894 * side, .302, 2.594)
		jet.extra_cull_margin = 1.3
		jet.set_instance_shader_parameter(&"side", float(side))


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


func _reward() -> void:
	if _state.caught == 0:
		return
	var u: float = (32. - _state.caught) / 32.
	var origin := Vector3(_state.last_packet, .903, -1.7)
	var p: Vector2 = _camera.unproject_position(_vehicle.to_global(origin))
	var unit: float = minf(size.x / 1280., size.y / 800.)
	var dest := (size - Vector2(1280., 800.) * unit) * .5 + Vector2(1129., 41.) * unit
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
