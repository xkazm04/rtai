extends Node3D
## Relay Run. Movement and aim are in carriage space while the harbor flies past.

const Dashboard := preload("guide.gd")
const Sound := preload("sound.gd")
const Spool := preload("spool.gd")
const Line := preload("line.gd")
const Traffic := preload("traffic.gd")
const Core := preload("core.gd")
const Current := preload("current.gd")
const Run := preload("run.gd")
const Command := preload("command.gd")
const Pilot := preload("pilot.gd")

var outcome: StringName = &""

var _sound := Sound.new()
var _wind := ColorRect.new()
var _speed := ShaderMaterial.new()
var _dash := Dashboard.new()
var _camera := Camera3D.new()
var _line := Line.new()
var _spool := Spool.new()
var _traffic := Traffic.new()
var _core := Core.new()
var _current := Current.new()
var _state := Run.new()
var _command := Command.new()
var _runner := Pilot.new()
var _pilot: bool
var _msaa: Viewport.MSAA


func set_pilot(enabled: bool) -> void:
	_pilot = enabled


func _ready() -> void:
	if not _pilot:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_2X
	add_child(_camera)
	_camera.fov = 66.
	_camera.near = .029
	_camera.far = 336.
	_camera.current = true
	add_child(_line)
	_line.setup(_camera)
	add_child(_traffic)
	_traffic.setup(_state.course)
	_camera.add_child(_spool)
	add_child(_core)
	add_child(_current)
	add_child(_sound)
	var ui := CanvasLayer.new()
	add_child(ui)
	_speed.shader = preload("res://dev/servo3d/express/speed.gdshader")
	_wind.material = _speed
	_wind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_wind)
	_wind.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dash.state = _state
	ui.add_child(_dash)
	_pose()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _msaa


func _unhandled_input(event: InputEvent) -> void:
	if not _pilot and outcome.is_empty():
		_command.absorb(event)


func advance(pilot: bool) -> void:
	if not outcome.is_empty():
		return
	if pilot:
		_runner.steer(_state, _command)
	else:
		_command.sample(_state.aim)
	_command.calm = PlayerSettings.shared().reduced_motion
	_state.advance(_command)
	_sound.update(_state)
	outcome = _state.outcome
	_pose()


func report() -> Dictionary:
	var summary := _state.report()
	if _state.rewind.wins:
		summary["rewinds"] = _state.rewind.wins
	return summary


func _pose() -> void:
	var d := _state
	_camera.position = d.eye
	var roll := -d.slide * .0028 + .036 * pow(d.hurt / 36., 2.) * sin(d.hurt * .44)
	if _command.calm:
		roll = 0.
	elif not PlayerSettings.shared().hit_reaction:
		roll = -d.slide * .0028
	_camera.rotation = Vector3(d.aim.y, -d.aim.x, roll)
	_spool.pose(d, _command.aim, _command.calm)
	_wind.visible = not _command.calm
	_line.scroll(d.meters, d.tick / 60.)
	_traffic.arrange(d.course)
	_core.update(d)
	_current.update(d, _camera, _spool.muzzle.global_position)
	_speed.set_shader_parameter(&"sweep", d.meters * .52)
	_speed.set_shader_parameter(&"surge", .064 + maxf(0., d.speed - 4.85) * .21 + d.jump * .164)
	_dash.queue_redraw()
