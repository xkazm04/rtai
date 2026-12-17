extends DuelStyle3D
## Express Blue. Mount all scenery and the sun here to free them on a style swap.

var _armor: Array[ShaderMaterial]
var _pulse: float
var _contacted: bool
var _tram: Node3D
var _yard: ShaderMaterial = ShaderMaterial.new()
var _env: Environment
var _speed: ColorRect = ColorRect.new()
var _brush: ShaderMaterial = ShaderMaterial.new()
var _deck: ShaderMaterial
var _hubs: Array[Node3D] = []
var _trails: Array[MeshInstance3D] = []


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_armor = armor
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
	_yard.shader = preload("res://dev/servo3d/express/airport.gdshader")
	add_child(apron)
	for section: MeshInstance3D in apron.find_children("*", "MeshInstance3D", true, false):
		section.material_override = _yard
		match section.name:
			&"Tram":
				_tram = section
				_tram.scale.y = .729
			&"Skyway":
				section.rotation.y = .119
				section.scale.y = .729
			&"Gantry":
				section.set_instance_shader_parameter(&"hoist", 1.)
				section.rotation.y = .114
				section.scale = Vector3(1.18, .86, 1.18)


func update(duel: DuelState3D) -> void:
	var seconds: float = duel.tick * SimClock.TICK_DT
	_reveal(duel)
	_contact(duel.tick >= DuelIntro3D.CUT)
	_surge(duel)
	if duel.gear:
		_glint(duel)
	_tram.rotation.y = .74 - seconds * .19
	_env.sky_rotation = Vector3(0, -seconds * .0043, 0)
	_deck.set_shader_parameter(&"pulse", seconds)
	_yard.set_shader_parameter(&"seconds", seconds)
	for i: int in _hubs.size():
		if duel.gear and _hubs[i] is MeshInstance3D:
			_trails[i].transparency = (_hubs[i] as MeshInstance3D).transparency
		_trails[i].visible = duel.tick >= DuelIntro3D.CUT and duel.hull > 0 and duel.broken == 0
		_trails[i].global_transform = _hubs[i].global_transform.translated_local(Vector3.UP * .319)


## Tint nearby armor at the muzzle and strike point. The material uses the
## distance and normal of each surface, and leaves distant plates untouched.
func _glint(d: DuelState3D) -> void:
	var fresh: bool = &"fire" in d.cues or &"slash" in d.cues or &"spray" in d.cues
	if not fresh and _pulse <= 0.:
		return
	var rapid: bool = d.gear.id == &"machine_gun"
	var blade: bool = d.gear.id == &"sword"
	if fresh:
		_contacted = &"hit" in d.cues or &"clang" in d.cues
		_pulse = .61 if rapid else 1.
		if SettingsStore.shared().b(&"reduced_motion"):
			_pulse *= .31
		var tint := Vector3(.016, 1., .733) if blade or d.gear.precise else Vector3(.04, .36, 1.)
		if rapid:
			tint = Vector3(1., .296, .031)
		for index: int in 2:
			_armor[index].set_shader_parameter(&"tint", tint)
	else:
		_pulse = maxf(0., _pulse * .786 - .062)
	var grip := hero.grip
	var origin := grip.root.lerp(grip.edge, .48) if blade else grip.muzzle
	_armor[0].set_shader_parameter(&"pulse", Vector4(origin.x, origin.y, origin.z, _pulse))
	var p := grip.impact
	_armor[1].set_shader_parameter(&"pulse", Vector4(p.x, p.y, p.z, _pulse if _contacted else 0.))


# Land briefly on the box-art angle at the end of the dive. DuelCamera3D supplies
# a fresh pose each tick. Leave its lock framing intact once the attack commits.
func _reveal(d: DuelState3D) -> void:
	if preview or d.tick <= 51 or d.tick >= 108:
		return
	var hold: float = smoothstep(51, 77, d.tick) * (1. - smoothstep(80, 108, d.tick))
	hold *= smoothstep(5., 11., d.distance()) * (1. - smoothstep(11., 18., d.distance()))
	if hold <= 0.:
		return
	var camera: DuelCamera3D = lens
	var side: Vector2 = Vector2(camera.back.y, -camera.back.x)
	var eye: Vector3 = DuelKit3D.at(
		d.player + camera.back * 5.84 + side * 4.09, 1.42 + d.height() * .5
	)
	var aim: Vector3 = DuelKit3D.at(d.player.lerp(d.boss, .52) + side * .07, 1.68 + d.height() * .5)
	var range_to_aim: float = camera.position.distance_to(aim)
	var current: Vector3 = camera.position - camera.basis.z * range_to_aim
	camera.position = camera.position.lerp(eye, hold)
	camera.look_at(current.lerp(aim, hold))
	camera.fov = lerpf(camera.fov, 34.05, hold)


func _contact(active: bool) -> void:
	if not active:
		return
	var toes: Vector3 = Vector3(0, -.441, .062)
	var claws: Vector3 = Vector3(0, 0, .13)
	_deck.set_shader_parameter(&"boot_l", hero.boot[0].to_global(toes))
	_deck.set_shader_parameter(&"boot_r", hero.boot[1].to_global(toes))
	_deck.set_shader_parameter(&"claw_l", rig.feet[0].to_global(claws))
	_deck.set_shader_parameter(&"claw_r", rig.feet[1].to_global(claws))


func _streaks() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(_speed)
	_speed.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_speed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brush.shader = preload("res://dev/servo3d/express/speed.gdshader")
	_speed.material = _brush


func _surge(duel: DuelState3D) -> void:
	var dive: float = smoothstep(39., 57., duel.tick) * (1. - smoothstep(63., 79., duel.tick))
	var shock: float = smoothstep(2., 22., duel.burst)
	var dash: float = smoothstep(1., 12., duel.dodge)
	var surge: float = maxf(dive, maxf(shock, dash))
	_speed.visible = surge > .01 and not preview and not SettingsStore.shared().b(&"reduced_motion")
	if _speed.visible:
		_brush.set_shader_parameter(&"surge", surge)
		_brush.set_shader_parameter(&"sweep", duel.tick * .041)


func _wind() -> void:
	for rotor: Node3D in rig.rotors:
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
	_env.ambient_light_energy = .045
	_env.ssr_enabled = true
	_env.ssr_max_steps = 24
	_env.ssr_depth_tolerance = .37
	_env.ssao_enabled = true
	_env.ssao_radius = .48
	_env.ssao_intensity = 2.1
	_env.ssao_light_affect = .85
	_env.glow_enabled = true
	_env.glow_bloom = .012
	_env.glow_intensity = .87
	_env.glow_strength = .93
	camera.environment = _env
	var key: DirectionalLight3D = DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees = Vector3(-41, -74, 0)
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 74.
	key.shadow_blur = .86
	key.shadow_normal_bias = .54
	key.shadow_bias = .035
