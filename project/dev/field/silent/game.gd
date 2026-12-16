extends Node3D
## Silent Manifest. The dispatch host owns the mission clock and menu lifetime.
var outcome: StringName = &""
var state := SilentRun06.new()
var _roofs: Array[Node3D] = []
var _view := preload("res://dev/field/silent/view.gd").new()
var _bay := preload("res://dev/field/silent/skyline.gd").new()
var _actors := preload("res://dev/field/silent/company.gd").new()
var _lines := preload("res://dev/field/silent/marks.gd").new()
var _pilot := preload("res://dev/field/silent/pilot.gd").new()
var _moving: bool
var _hud := SilentHUD06.new()
var _effects := preload("res://dev/field/silent/sound.gd").new()
var _controls := preload("res://dev/field/silent/controls.gd").new()
var _msaa: Viewport.MSAA


func _ready() -> void:
	_moving = not PlayerSettings.shared().reduced_motion
	_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	_daylight()
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/field/silent/trim.gdshader")
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://dev/field/silent/coat.gdshader")
	paint.next_pass = ink
	add_child(_bay)
	_bay.build(paint, _moving)
	for i: int in state.roofs.size():
		var setpiece := preload("res://dev/field/silent/roof.gd").new()
		add_child(setpiece)
		setpiece.build(state.roofs[i], paint, i)
		_roofs.append(setpiece)
	add_child(_actors)
	_actors.build(paint, _moving)
	add_child(_lines)
	add_child(_effects)
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud.state = state
	_hud.lens = _view
	layer.add_child(_hud)
	_sync()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _msaa


func _input(event: InputEvent) -> void:
	_controls.feed(event)


func advance(pilot: bool) -> void:
	if not outcome.is_empty():
		return
	var cmd: SilentIntent06 = _pilot.read(state) if pilot else _controls.read(_hud)
	state.advance(cmd)
	_effects.sync(state)
	_sync()
	outcome = state.outcome


func report() -> Dictionary:
	return state.report()


func _sync() -> void:
	for i: int in _roofs.size():
		_roofs[i].visible = i == state.sector
	_view.sync(state)
	_roofs[state.sector].call(&"sync", state.tick / 60. if _moving else 0., state, _view.position)
	_bay.sync(state.tick)
	_actors.sync(state)
	_lines.sync(state)
	_hud.sync()


func _daylight() -> void:
	add_child(_view)
	_view.setup(_moving)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-54., 128., 0.)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 57.
	sun.shadow_blur = .89
	sun.shadow_bias = .046
	sun.shadow_normal_bias = .55
