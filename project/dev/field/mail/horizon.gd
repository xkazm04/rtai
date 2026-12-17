class_name MailHorizon
extends Node3D
## Storm lighting is part of the world. The lens overlay adds rain and speed
## streaks without blurring the sights.

var _storm := ShaderMaterial.new()
var _dome := ShaderMaterial.new()
var _coat := ColorRect.new()


func setup(camera: Camera3D, ui: CanvasLayer) -> void:
	_dome.shader = preload("dome.gdshader")
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = _dome
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7e96ce")
	env.ambient_light_energy = .1
	env.glow_enabled = true
	env.glow_intensity = .797
	env.glow_strength = .783
	env.glow_bloom = .017
	env.glow_hdr_threshold = .846
	camera.environment = env
	ui.add_child(_coat)
	_coat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_storm.shader = preload("squall.gdshader")
	_coat.material = _storm


func update(f: MailFlight, calm: bool) -> void:
	var hit := f.hurt / 30. if PlayerSettings.shared().hit_reaction else 0.
	if f.tick % 3 == 0:
		_dome.set_shader_parameter(&"clock", .0 if calm else f.tick / 60.)
	_storm.set_shader_parameter(&"clock", f.tick / 60.)
	_storm.set_shader_parameter(&"surge", f.roll.strength())
	_storm.set_shader_parameter(&"bank", f.bank.x)
	_storm.set_shader_parameter(&"damage", hit)
	_storm.set_shader_parameter(&"calm", calm)
