extends Node3D
## Night Dispatch. The rain, splash normals and lightning use the combat clock so hit-stop
## also catches the rain in midair.
var _deck: ShaderMaterial = ShaderMaterial.new()
var _rain: ShaderMaterial = ShaderMaterial.new()
var _servo: ShaderMaterial
var _boots: Array[MeshInstance3D]
var _fans: Array[MeshInstance3D]
var _claws: Array[MeshInstance3D]
var _screen: Viewport
var _saved_aa: Viewport.ScreenSpaceAA
var _power: float = 0.
var _lamp: OmniLight3D
var _moon: DirectionalLight3D
var _glow: OmniLight3D
var _mist: DispatchWash = DispatchWash.new()


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_deck.shader = preload("res://dev/servo3d/night/deck.gdshader")
	deck.material_override = _deck
	for mat: ShaderMaterial in armor:
		mat.shader = preload("res://dev/servo3d/night/armor.gdshader")
		mat.next_pass = null
	_screen = camera.get_viewport()
	_saved_aa = _screen.screen_space_aa
	_screen.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_servo = armor[1]
	_boots = _parts(&"Boot", armor[0])
	_claws = _parts(&"Claw", _servo)
	for hub: MeshInstance3D in _parts(&"Hub", _servo):
		_visor(hub)
	_fans = _parts(&"Rotor", _servo)
	for fan: MeshInstance3D in _fans:
		fan.set_instance_shader_parameter(&"turbine", true)
	camera.environment = preload("res://dev/servo3d/night/weather.gd").sky()
	add_child(DispatchGantries.new().build())
	_lights()
	_key()
	_rainfall()
	add_child(_mist)
	_mist.setup(_boots, _fans, _parts(&"Drone", armor[2]))


func update(duel: DeliveryDuel) -> void:
	var t: float = duel.tick * SimClock.TICK_DT
	_mist.animate(t, duel.hull > 0 and duel.tick >= DeliveryIntro.CUT)
	if duel.freeze == 0:
		_power = move_toward(_power, float(duel.phase == 2), .016)
	_servo.set_shader_parameter(&"express", _power)
	_servo.set_shader_parameter(&"live", float(duel.hull > 0))
	if _lamp:
		_lamp.visible = duel.hull > 0
	_ground(duel)
	_deck.set_shader_parameter(&"drive", _power if duel.hull > 0 else -1.)
	_deck.set_shader_parameter(&"time_s", t)
	_deck.set_shader_parameter(&"player", duel.player)
	_deck.set_shader_parameter(&"boss", duel.boss)
	_rain.set_shader_parameter(&"time_s", t)
	_glow.position = (
		DeliveryKit.at(duel.player, 1.3) + DeliveryKit.at(duel.player.direction_to(duel.boss)) * .63
	)
	_glow.light_energy = .54 + 2.31 * float(duel.parry > 0) + duel.burst * .2
	var storm: float = fposmod(t + 2.35, 12.7)
	_moon.light_energy = 2.36 + (1. - smoothstep(.0, .44, storm)) * 1.87


func _exit_tree() -> void:
	if is_instance_valid(_screen):
		_screen.screen_space_aa = _saved_aa


func _parts(id: StringName, mat: ShaderMaterial) -> Array[MeshInstance3D]:
	var parts: Array[MeshInstance3D] = []
	for child: Node in get_tree().get_nodes_in_group(id):
		var part := child as MeshInstance3D
		if part and part.material_override == mat:
			parts.append(part)
	return parts


func _ground(d: DeliveryDuel) -> void:
	var visible_3d: bool = d.tick >= DeliveryIntro.CUT
	_deck.set_shader_parameter(&"landed", float(visible_3d))
	_deck.set_shader_parameter(&"lift", d.height())
	if visible_3d and _boots.size() == 2 and _claws.size() == 2:
		var sole := Vector3(0, -.435, .05)
		var pad := Vector3(0, .01, .16)
		_deck.set_shader_parameter(&"boot_l", _boots[0].to_global(sole))
		_deck.set_shader_parameter(&"boot_r", _boots[1].to_global(sole))
		_deck.set_shader_parameter(&"pad_l", _claws[0].to_global(pad))
		_deck.set_shader_parameter(&"pad_r", _claws[1].to_global(pad))
	if visible_3d and _fans.size() == 2 and _lamp:
		_deck.set_shader_parameter(&"lamp", _lamp.global_position)
		_deck.set_shader_parameter(&"jet_l", _fans[0].global_position)
		_deck.set_shader_parameter(&"jet_r", _fans[1].global_position)
	_mark(d)


func _mark(d: DeliveryDuel) -> void:
	# Lower specular glare in the band under the active combat mark.
	var origin: Vector2 = d.boss
	var end: Vector2 = origin
	var radius: float = d.move.reach
	if d.move.id == &"rush":
		end = d.destination()
	elif d.move.id == &"drop":
		origin = d.target
		end = origin
	elif d.move.id == &"pulse":
		radius = 3.6 if d.left > 0 else d.wave()
	var rush: bool = d.move.id == &"rush" and d.left >= -d.RUSH_TICKS
	var active: bool = d.left > 0 or d.move.id == &"pulse" or rush
	if d.tick < d.INTRO or d.ended() or d.broken or not active:
		radius = -4.
	_deck.set_shader_parameter(&"track", Vector4(origin.x, origin.y, end.x, end.y))
	_deck.set_shader_parameter(&"reach", radius)


func _visor(hub: MeshInstance3D) -> void:
	_lamp = OmniLight3D.new()
	hub.add_child(_lamp)
	_lamp.position = Vector3(0, .54, 1.4)
	_lamp.light_color = Color("ff930b")
	_lamp.omni_range = 1.46
	_lamp.light_energy = .63
	_lamp.light_specular = .11
	_lamp.light_volumetric_fog_energy = .14


func _lights() -> void:
	_moon = DirectionalLight3D.new()
	add_child(_moon)
	_moon.rotation_degrees = Vector3(-37, 142, 0)
	_moon.light_color = Color("a9cbef")
	_moon.light_energy = 2.1
	_moon.light_specular = .24
	_moon.shadow_enabled = true
	_moon.directional_shadow_max_distance = 43.
	_moon.light_volumetric_fog_energy = .14
	_moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_glow = OmniLight3D.new()
	add_child(_glow)
	_glow.light_color = Color("43fcea")
	_glow.omni_range = 2.18
	_glow.light_energy = .36
	_glow.light_volumetric_fog_energy = .2
	for i: int in 4:
		var light: SpotLight3D = SpotLight3D.new()
		add_child(light)
		var radial: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + .65) / 4.)
		light.position = radial * 21.4 + Vector3.UP * 8.83
		light.look_at(radial * 5., Vector3.UP)
		light.light_color = Color("ffaf5e")
		light.spot_range = 30.
		light.spot_angle = 24.
		light.spot_angle_attenuation = 1.4
		light.light_energy = 10.
		light.light_size = .41
		light.light_specular = .36
		light.light_volumetric_fog_energy = .94


func _key() -> void:
	var rim: DirectionalLight3D = DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees = Vector3(-21, -71, 0)
	rim.light_color = Color("ffc477")
	rim.light_energy = .77
	rim.light_specular = .54
	rim.light_volumetric_fog_energy = 0.
	rim.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	rim.shadow_enabled = true
	rim.directional_shadow_max_distance = 36.


func _rainfall() -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = 26000
	for i: int in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
	mm.custom_aabb = AABB(Vector3(-29, -1, -29), Vector3(58, 18, 58))
	var item: MultiMeshInstance3D = MultiMeshInstance3D.new()
	item.multimesh = mm
	_rain.shader = preload("res://dev/servo3d/night/rain.gdshader")
	item.material_override = _rain
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
