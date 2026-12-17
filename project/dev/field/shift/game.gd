extends Node3D
## Shift Change. World time, motion, audio and input advance with the dispatch host.
const CLOSE: Array[int] = [
	ShiftCase01.Page.CROSS,
	ShiftCase01.Page.BLOWBACK,
	ShiftCase01.Page.DENIED,
	ShiftCase01.Page.CALL,
	ShiftCase01.Page.PAID
]

var outcome: StringName = &""
var state := ShiftCase01.new()
var _crew := preload("res://dev/field/shift/crew.gd").new()
var _booth := preload("res://dev/field/shift/booth.gd").new()
var _port := preload("res://dev/field/shift/port.gd").new()
var _player := preload("res://dev/field/shift/controls.gd").new()
var _pilot := preload("res://dev/field/shift/pilot.gd").new()
var _sound := preload("res://dev/field/shift/sound.gd").new()
var _hud := ShiftHUD01.new()
var _lens := Camera3D.new()
var _sampling := preload("res://dev/field/lens.gd").new()
var _calm: bool
var _push: float = 0.
var _wide: float = 0.
var _focus := Vector3.ZERO


func _ready() -> void:
	_sampling.mount(get_window())
	_calm = PlayerSettings.shared().reduced_motion
	_light()
	var enamel := ShaderMaterial.new()
	enamel.shader = preload("res://dev/field/shift/casino.gdshader")
	enamel.set_shader_parameter(&"silk", preload("res://dev/field/shift/brocade.png"))
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/servo3d/outline.gdshader")
	enamel.next_pass = ink
	add_child(_port)
	_port.build(enamel)
	add_child(_booth)
	_booth.build(enamel)
	add_child(_crew)
	_crew.build(enamel, _calm)
	add_child(_sound)
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud.state = state
	_hud.lens = _lens
	layer.add_child(_hud)
	_focus = state.quay.position3(0)
	_sync()


func hide_capture_hud() -> void:
	_hud.hide()


func _exit_tree() -> void:
	_sampling.release()


func _input(event: InputEvent) -> void:
	_player.observe(event)


func advance(pilot: bool) -> void:
	if not outcome.is_empty():
		return
	var cmd: ShiftCommand01 = _pilot.read(state) if pilot else _player.read(state, _hud)
	state.advance(cmd)
	_sound.sync(state)
	_sync()
	outcome = state.outcome


func report() -> Dictionary:
	return {
		"records": state.count,
		"contract": str(ShiftCase01.Hire.keys()[state.employer]).to_lower(),
		"staff_freed": state.freed(),
		"kept_advance": state.carries_gold(),
		"key_copied_at": state.copied_key,
		"crew_size": 2 if state.debt else 3,
		"testimony": state.dossier.facts(),
		"broadcast": state.aired >= 0,
		"trials": state.rounds,
		"misses": state.misses,
		"distance_m": roundi(state.quay.travelled),
		"decisions": state.orders,
		"leader_changes": state.swaps,
		"witness": state.signer,
		"debt": state.debt,
		"staff_gate": state.quay.open and state.debt,
		"forgery_proved": state.quay.open and not state.debt
	}


func _sync() -> void:
	var walk: bool = state.mode == ShiftCase01.Mode.WALK
	var desk: bool = state.site == ShiftQuay01.Site.DESK
	var blend: float = 1. if walk else (0. if desk else .34)
	_wide = move_toward(_wide, blend, 1. if _calm else .032)
	var weight: float = smoothstep(0., 1., _wide)
	var pos: Vector2 = state.quay.at
	var mark := Vector3(pos.x, 0, pos.y) if walk else state.quay.position3(state.site)
	_focus = _focus.lerp(mark, .176 if not _calm else .35)
	var eye := Vector3(.156, 3.204, 7.72).lerp(Vector3(0, 14.22, 8.85), weight)
	var aim := Vector3(.074, 1.247, -.184).lerp(Vector3(0, .15, -.871), weight)
	var close_up: bool = not walk and desk and state.page in CLOSE
	_push = move_toward(_push, 1. if close_up else 0., 1. if _calm else .031)
	var spot: float = smoothstep(0., 1., _push)
	eye = eye.lerp(Vector3(1.727, 2.633, 6.249), spot)
	aim = aim.lerp(Vector3(1.132, 1.32, -.664), spot)
	if state.aired >= 0 and not _calm:
		var air: float = clampf((state.aired - 16.) / 48., 0., 1.)
		var settle := smoothstep(.651, 1., air)
		aim.y += .727 * sin(air * PI) - .594 * settle
		eye += Vector3(.162, .507, .942) * settle
	if state.freed() and not _calm:
		var release := smoothstep(0., 33., state.paid) * (1. - smoothstep(61., 117., state.paid))
		eye += Vector3(-.312, -.196, -.652) * release
		aim += Vector3(.92, .154, .176) * release
	_lens.position = _focus + eye
	_lens.look_at(_focus + aim)
	_lens.fov = lerpf(44., 48.5, weight)
	_booth.animate(state, weight)
	_crew.sync(state)
	_port.sync(state)
	_hud.sync()


func _light() -> void:
	add_child(_lens)
	_lens.current = true
	_lens.near = .054
	_lens.far = 409.
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("160c24")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d887db")
	env.ambient_light_energy = .041
	env.ssao_enabled = true
	env.ssao_radius = .38
	env.ssao_intensity = 2.45
	env.ssao_light_affect = .72
	env.glow_enabled = true
	env.glow_bloom = .008
	env.glow_intensity = .692
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 9.
	env.fog_depth_end = 68.
	env.fog_depth_curve = .714
	env.fog_light_color = Color("441143")
	env.fog_density = .427
	env.fog_sky_affect = .058
	_lens.environment = env
	var lamp := DirectionalLight3D.new()
	add_child(lamp)
	lamp.rotation_degrees = Vector3(-53, 47, 0)
	lamp.light_color = Color("ffce94")
	lamp.light_energy = .793
	lamp.shadow_enabled = true
	lamp.directional_shadow_max_distance = 56.
	lamp.shadow_blur = .92
	lamp.shadow_normal_bias = .57
	lamp.shadow_bias = .041
