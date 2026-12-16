extends Node3D
## Express Blue. Mount all scenery and the sun here to free them on a style swap.

var _tram: Node3D
var _env: Environment
var _speed: ColorRect = ColorRect.new()
var _brush: ShaderMaterial = ShaderMaterial.new()
var _deck: ShaderMaterial
var _hubs: Array[Node3D] = []
var _trails: Array[MeshInstance3D] = []


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_daylight(camera)
	_streaks()
	_wind()
	for coat: ShaderMaterial in armor:
		coat.shader = preload("res://dev/servo3d/express/enamel.gdshader")
	_deck = ShaderMaterial.new()
	_deck.shader = preload("res://dev/servo3d/express/runway.gdshader")
	deck.material_override = _deck
	var pavement: MeshInstance3D = MeshInstance3D.new()
	pavement.mesh = deck.mesh
	pavement.material_override = _deck
	pavement.scale = Vector3(6, 1, 6)
	pavement.position.y = -.035
	add_child(pavement)
	var apron: Node3D = preload("res://dev/servo3d/express/apron.glb").instantiate()
	var enamel: ShaderMaterial = ShaderMaterial.new()
	enamel.shader = preload("res://dev/servo3d/express/airport.gdshader")
	add_child(apron)
	for section: MeshInstance3D in apron.find_children("*", "MeshInstance3D", true, false):
		section.material_override = enamel
		if section.name == &"Tram":
			_tram = section


func update(duel: DeliveryDuel) -> void:
	var seconds: float = duel.tick * SimClock.TICK_DT
	_surge(duel)
	_tram.rotation.y = .94 - seconds * .183
	_env.sky_rotation = Vector3(0, -seconds * .0043, 0)
	_deck.set_shader_parameter(&"pulse", seconds)
	for i: int in _hubs.size():
		_trails[i].visible = duel.tick >= DeliveryIntro.CUT and duel.hull > 0 and duel.broken == 0
		_trails[i].global_transform = _hubs[i].global_transform.translated_local(Vector3.UP * .319)


func _streaks() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(_speed)
	_speed.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_speed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brush.shader = preload("res://dev/servo3d/express/speed.gdshader")
	_speed.material = _brush


func _surge(duel: DeliveryDuel) -> void:
	var dive: float = smoothstep(75., 110., duel.tick) * (1. - smoothstep(119., 155., duel.tick))
	var shock: float = smoothstep(2., 22., duel.burst)
	var dash: float = smoothstep(1., 12., duel.dodge)
	var surge: float = maxf(dive, maxf(shock, dash))
	_speed.visible = surge > .01
	if _speed.visible:
		_brush.set_shader_parameter(&"surge", surge)
		_brush.set_shader_parameter(&"sweep", duel.tick * .041)


func _wind() -> void:
	for rotor: Node3D in get_tree().get_nodes_in_group(&"Rotor"):
		if not get_parent().is_ancestor_of(rotor):
			continue
		var disc: PlaneMesh = PlaneMesh.new()
		disc.size = Vector2(3.42, 3.42)
		var ribbon: MeshInstance3D = MeshInstance3D.new()
		ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var brush: ShaderMaterial = ShaderMaterial.new()
		brush.shader = preload("res://dev/servo3d/express/rotor.gdshader")
		brush.set_shader_parameter(&"side", 1. if _hubs.is_empty() else -1.)
		ribbon.material_override = brush
		ribbon.mesh = disc
		add_child(ribbon)
		_hubs.append(rotor)
		_trails.append(ribbon)


func _daylight(camera: Camera3D) -> void:
	var sky: ShaderMaterial = ShaderMaterial.new()
	sky.shader = preload("res://dev/servo3d/express/summer.gdshader")
	sky.set_shader_parameter(&"skyline", preload("res://dev/servo3d/express/cumulus.png"))
	_env = Environment.new()
	_env.sky = Sky.new()
	_env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	_env.sky.sky_material = sky
	_env.background_mode = Environment.BG_SKY
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("bed7ff")
	_env.ambient_light_energy = .079
	_env.ssr_enabled = true
	_env.ssr_max_steps = 32
	_env.ssr_depth_tolerance = .4
	_env.ssao_enabled = true
	_env.ssao_radius = .41
	_env.ssao_intensity = 1.74
	_env.ssao_light_affect = .85
	_env.glow_enabled = true
	_env.glow_bloom = .02
	_env.glow_intensity = .55
	_env.glow_strength = .81
	camera.environment = _env
	var key: DirectionalLight3D = DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees = Vector3(-41, -74, 0)
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 74.
	key.shadow_blur = .55
	key.shadow_normal_bias = .66
	key.shadow_bias = .035
