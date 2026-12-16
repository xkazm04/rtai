extends Node3D
## Signal Lost. Only surface treatment, lighting, and props change. The common HUD stays crisp.
var _bay: ShaderMaterial = ShaderMaterial.new()
var _lines: ShaderMaterial = ShaderMaterial.new()
var _yard: ShaderMaterial = ShaderMaterial.new()
var _fans: ShaderMaterial
var _racks: ShaderMaterial
var _quads: ShaderMaterial
var _pads: Array[MeshInstance3D] = []
var _feet: Array[MeshInstance3D] = []
var _station: RelayStation = RelayStation.new()
var _express: float = 0.
var _shock: float = 0.


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_bay.shader = preload("res://dev/servo3d/signal_lost/apron.gdshader")
	deck.material_override = _bay
	_yard.shader = preload("res://dev/servo3d/signal_lost/relay.gdshader")
	for i: int in armor.size():
		armor[i].next_pass = null
		armor[i].shader = preload("res://dev/servo3d/signal_lost/weathering.gdshader")
		armor[i].set_shader_parameter(&"texels", 21. if i == 1 else 43.)
	_pads = _parts(&"Rotor", armor[1])
	_feet = _parts(&"Claw", armor[1])
	_fans = _surface(_pads, armor[1], &"rotor")
	_racks = _surface(_parts(&"Rack", armor[1]), armor[1], &"rack")
	_quads = armor[2]
	_quads.set_shader_parameter(&"quad", true)
	_light(camera)
	_station.build(self, _yard)
	RelayPort.new().build(self, _yard)
	_tube()


func update(duel: DeliveryDuel) -> void:
	var seconds: float = duel.tick * SimClock.TICK_DT
	_broadcast(duel, seconds)
	_station.pan(seconds, _express)
	_yard.set_shader_parameter(&"time", seconds)
	_quads.set_shader_parameter(&"time", seconds)
	_yard.set_shader_parameter(&"alarm", _express)
	var flash: float = smoothstep(6, 10, duel.recoil) if duel.hull > 0 else 0.
	_fans.set_shader_parameter(&"flash", flash)
	_fans.set_shader_parameter(&"dark", duel.hull <= 0)
	_racks.set_shader_parameter(&"flash", flash)
	_racks.set_shader_parameter(&"time", seconds)
	_racks.set_shader_parameter(&"bay_state", _rack_state(duel))
	if _feet.size() == 2:
		_bay.set_shader_parameter(&"foot_l", _feet[0].global_position)
		_bay.set_shader_parameter(&"foot_r", _feet[1].global_position)
	if _pads.size() == 2:
		_bay.set_shader_parameter(&"pad_l", _pads[0].global_position)
		_bay.set_shader_parameter(&"pad_r", _pads[1].global_position)
	_bay.set_shader_parameter(&"worker", duel.player)
	_bay.set_shader_parameter(&"sweep", _express)
	var power: float = maxi(duel.parry, duel.burst) / 15.
	_bay.set_shader_parameter(&"charge", power + duel.charge * .002)


func _broadcast(d: DeliveryDuel, seconds: float) -> void:
	if d.tick <= 1:
		_shock = 0.
		_express = 0.
	_express = move_toward(_express, 1. if d.phase == 2 else 0., .013)
	_shock = maxf(0., _shock - .055)
	if &"break" in d.cues or &"phase" in d.cues:
		_shock = 1.
	elif &"counter" in d.cues:
		_shock = .58
	_lines.set_shader_parameter(&"time", seconds)
	_lines.set_shader_parameter(&"echo", _shock)
	_lines.set_shader_parameter(&"alarm", _express)
	_bay.set_shader_parameter(&"awake", smoothstep(25., 156., d.tick))
	_bay.set_shader_parameter(&"time", seconds)


func _rack_state(d: DeliveryDuel) -> float:
	if d.hull == 0 or d.broken:
		return -1.
	if d.tick < d.INTRO or d.left <= 0:
		return .0
	return 1. - float(d.left) / d.duration


func _parts(group: StringName, armor: ShaderMaterial) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	for part: Node in get_tree().get_nodes_in_group(group):
		var pad: MeshInstance3D = part as MeshInstance3D
		if pad and pad.material_override == armor:
			meshes.append(pad)
	return meshes


func _surface(
	meshes: Array[MeshInstance3D], armor: ShaderMaterial, role: StringName
) -> ShaderMaterial:
	var mat: ShaderMaterial = armor.duplicate() as ShaderMaterial
	mat.set_shader_parameter(role, true)
	for mesh: MeshInstance3D in meshes:
		mesh.material_override = mat
	return mat


func _light(camera: Camera3D) -> void:
	var world: Environment = Environment.new()
	var sky: Sky = Sky.new()
	var clouds: ShaderMaterial = ShaderMaterial.new()
	clouds.shader = preload("res://dev/servo3d/signal_lost/basin.gdshader")
	sky.sky_material = clouds
	world.sky = sky
	world.background_mode = Environment.BG_SKY
	world.glow_enabled = true
	world.glow_intensity = .87
	world.glow_strength = .87
	world.glow_hdr_threshold = .95
	world.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	camera.environment = world
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-39, 38, 0)
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 43.
	key.shadow_blur = .36
	add_child(key)


func _tube() -> void:
	var band: CanvasLayer = CanvasLayer.new()
	band.layer = -2
	add_child(band)
	var screen: ColorRect = ColorRect.new()
	_lines.shader = preload("res://dev/servo3d/signal_lost/broadcast.gdshader")
	screen.material = _lines
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
