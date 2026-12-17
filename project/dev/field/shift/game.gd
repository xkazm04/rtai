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
var _coverage := preload("res://dev/field/shift/coverage.gd").new()
var _sampling := preload("res://dev/field/lens.gd").new()
var _calm: bool
var _push: float = 0.
var _wide: float = 0.
var _focus := Vector3.ZERO


func _ready() -> void:
	_sampling.mount(get_window(), 1280. * 800.)
	_calm = PlayerSettings.shared().reduced_motion
	_light()
	var enamel := ShaderMaterial.new()
	enamel.shader = preload("res://dev/field/shift/casino.gdshader")
	enamel.set_shader_parameter(&"finish", preload("res://dev/field/shift/finishes.png"))
	enamel.set_shader_parameter(&"gallery", preload("res://dev/field/shift/reservoir.png"))
	add_child(_port)
	_port.build(enamel)
	add_child(_booth)
	_booth.build(enamel)
	add_child(_crew)
	var worn := enamel.duplicate() as ShaderMaterial
	worn.set_shader_parameter(&"crew", true)
	worn.set_shader_parameter(&"painted", preload("res://dev/field/shift/enamel.png"))
	_crew.build(worn, _calm)
	add_child(_sound)
	var layer := CanvasLayer.new()
	add_child(layer)
	_iris(layer)
	_hud.state = state
	_hud.lens = _lens
	layer.add_child(_hud)
	_focus = state.quay.position3(0)
	_sync()


func _iris(layer: CanvasLayer) -> void:
	var frame := ColorRect.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://dev/field/shift/iris.gdshader")
	frame.material = glass
	layer.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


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
	var blend: float = 1. if walk else (0. if desk else .257)
	_wide = move_toward(_wide, blend, 1. if _calm else .032)
	var weight: float = smoothstep(0., 1., _wide)
	var pos: Vector2 = state.quay.at
	var mark := Vector3(pos.x, 0, pos.y) if walk else state.quay.position3(state.site)
	_focus = _focus.lerp(mark, .176 if not _calm else .35)
	var eye := Vector3(.24, 2.89, 8.16).lerp(Vector3(1.367, 6.342, 10.294), weight)
	var aim := Vector3(.115, 1.162, -.173).lerp(Vector3(.051, .694, -1.054), weight)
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
		eye += Vector3(-.463, .146, -1.587) * release
		aim += Vector3(.136, .264, .305) * release
	_lens.position = _focus + eye
	_lens.look_at(_focus + aim)
	_lens.fov = lerpf(41.8, 48.5, weight)
	if not _calm:
		_coverage.view(state, _lens, _focus)
	var focus := _lens.attributes as CameraAttributesPractical
	focus.dof_blur_amount = lerpf(.028, .011, weight)
	focus.dof_blur_far_distance = lerpf(14.31, 20.48, weight)
	_crew.sync(state)
	_booth.animate(state, weight, _crew.actors[0].body)
	_port.sync(state, _lens.position, _crew.actors[state.leader].position + Vector3.UP)
	_hud.sync()


func _light() -> void:
	add_child(_lens)
	_lens.current = true
	_lens.near = .054
	_lens.far = 409.
	var stage := preload("res://dev/field/shift/footlights.gd").new()
	add_child(stage)
	stage.install(_lens)
	_engrave()


func _engrave() -> void:
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://dev/field/shift/ink.gdshader")
	glass.render_priority = -14
	var sheet := QuadMesh.new()
	sheet.size = Vector2(2., 2.)
	var filter := ShiftKit01.mount(_lens, sheet, glass, Vector3.FORWARD)
	filter.extra_cull_margin = 14.
	filter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
