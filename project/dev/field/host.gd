extends Node
## A side mission owns its input interpretation, simulation and presentation.
## This development host owns lifetime, pausing, settings and the measurement clock.
signal mission_finished(receipt: Dictionary)

const Roster = preload("res://dev/field/roster.gd")
const Screens = preload("res://dev/field/screens.gd")
const Proof = preload("res://dev/field/proof.gd")
const PILOT_RUNS: Array[String] = ["check", "review", "play-stills", "film", "bench"]
var _run: FieldSession
var _game: Node
var _ui := Screens.new()
var _id: String
var _pointer: Input.MouseMode
var _mode: String
var _proof := Proof.new()
var _previous_joke: bool
var _ending: bool = false
var _hold: int = 0


func _ready() -> void:
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	InputTap.mount(get_tree())
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()
	add_child(_ui)
	@warning_ignore("return_value_discarded")
	_ui.select.connect(_start, CONNECT_DEFERRED)
	@warning_ignore("return_value_discarded")
	_ui.back.connect(_menu, CONNECT_DEFERRED)
	@warning_ignore("return_value_discarded")
	_ui.resume.connect(_resume, CONNECT_DEFERRED)
	_mode = OS.get_environment("RTAI_FIELD_MODE")
	_id = OS.get_environment("RTAI_FIELD_ID")
	_previous_joke = Loc.joke
	if _mode in PILOT_RUNS or _mode in ["tour", "bench-board", "bench-120"]:
		Loc.joke = true
	if _mode in ["bench-board", "bench-120"] and Roster.available(_id):
		_menu()
		set_process_unhandled_input(false)
		_ui.process_mode = Node.PROCESS_MODE_DISABLED
		_from_board.call_deferred()
	elif _id.is_empty():
		_menu()
	else:
		_start(_id)


func _from_board() -> void:
	var saved: bool = await _proof.measure_board(_id, _mode == "bench-120")
	if not saved:
		Log.warn("field", "Cannot record board intervals")
		get_tree().quit(2)
		return
	_mode = "bench"
	_start.call_deferred(_id)


func _start(id: String) -> void:
	_clear()
	_id = id
	if not Roster.available(id):
		Log.warn("field", "Missing mission %s" % id)
		get_tree().quit(2)
		return
	var scene: PackedScene = load(Roster.path(id))
	_game = scene.instantiate()
	var pilot: bool = _mode in PILOT_RUNS
	_run = FieldSession.new()
	if not _run.begin(id, _game, pilot or _mode == "tour"):
		Log.warn("field", "Invalid adapter %s" % id)
		_game.free()
		_game = null
		get_tree().quit(2)
		return
	@warning_ignore("return_value_discarded")
	_run.settled.connect(_settled, CONNECT_ONE_SHOT)
	add_child(_game)
	if pilot:
		add_child(_proof)
		@warning_ignore("return_value_discarded")
		_proof.result.connect(_pause)
		_proof.begin(_run, _mode)
		_game = null
		set_physics_process(false)
	else:
		_hold = 2


func _settled(receipt: Dictionary) -> void:
	mission_finished.emit(receipt)


func _clear() -> void:
	if _run:
		_run.cancel()
		_run = null
	get_tree().paused = false
	_ui.close()
	if _game:
		remove_child(_game)
		_game.queue_free()
		_game = null
	_ending = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _menu() -> void:
	_clear()
	_ui.roster(_id)


func _physics_process(_dt: float) -> void:
	if not _game or _ending:
		return
	if _hold > 0:
		_hold -= 1
		return
	advance(false)


func advance(pilot: bool) -> void:
	if not _run or _ending:
		return
	var active: FieldSession = _run
	var result: StringName = active.advance(pilot)
	# A completion listener may already have returned to the board or started another job.
	if active != _run or result.is_empty():
		return
	if result == &"cancelled":
		_menu()
	else:
		_ending = true
		_pause(result)


func _pause(result: StringName) -> void:
	_pointer = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_ui.pause(_id, result, _game != null)


func _resume() -> void:
	if _ending:
		return
	_ui.close()
	Input.mouse_mode = _pointer
	get_tree().paused = false
	_hold = 2


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause") or _proof.is_inside_tree():
		return
	get_viewport().set_input_as_handled()
	if not _game:
		TestModeLaunch.back_to_menu(get_tree())
	else:
		_pause(&"")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _mode not in ["walk", "tour"]:
		_focus_lost()


func _focus_lost() -> void:
	if is_inside_tree() and _game and not get_tree().paused and not _ending:
		_pause(&"")


func _exit_tree() -> void:
	if _run:
		_run.cancel()
	Loc.joke = _previous_joke
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(_proof) and not _proof.get_parent():
		_proof.free()
