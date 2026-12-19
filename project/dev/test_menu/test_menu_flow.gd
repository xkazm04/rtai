extends SceneTree
## Use number shortcuts to open all six modes, pause, confirm Leave and check the menu resumes.
## Run windowed via tools/dev/run.mjs test_menu_flow.

const KNOWN_FLAGS: PackedStringArray = []
const DIGITS: PackedStringArray = ["1", "2", "3", "4", "5", "6"]
const STAY: int = 240
const SETTLE: int = 40
const GAP: int = 8
## After Esc: reach Yes on "Leave this run?" from Resume.
const CONFIRM: Array[String] = ["Enter", "Down", "Enter"]

var _frame: int = 0
var _mode: int = 0
var _back: int = 0
var _paused: int = 0
var _phase_at: int = 0
var _phase: StringName = &"menu"
var _key: int = 0


func _initialize() -> void:
	SettingsStore.shared().override(&"ux_pause_menu", true)
	@warning_ignore("return_value_discarded")
	change_scene_to_file(TestModeLaunch.MENU)


func _process(_delta: float) -> bool:
	_frame += 1
	var age: int = _frame - _phase_at
	if _phase == &"menu" and age == SETTLE:
		if _mode >= DIGITS.size():
			printerr("test-menu flow: %d of 6 paused, %d of 6 back at the menu" % [_paused, _back])
			quit(0 if _back == DIGITS.size() and _paused == DIGITS.size() else 1)
			return false
		_press(DIGITS[_mode])
		_next(&"mode")
	elif _phase == &"mode" and age == STAY:
		var path: String = current_scene.scene_file_path if current_scene != null else ""
		printerr("test-menu flow: mode %d is %s" % [int(DIGITS[_mode]), path])
		if not TestModeLaunch.handed(path):
			quit(1)
			return false
		_press("Escape")
		_next(&"paused")
	elif _phase == &"paused" and age == SETTLE:
		_paused += int(paused)
		printerr("test-menu flow: Esc in mode %d -> paused %s" % [int(DIGITS[_mode]), paused])
		var extra: Array = current_scene.get_node(^"TestModePause").get(&"extra_rows")
		_key = -3 - extra.size()
		_next(&"leave")
	elif _phase == &"leave" and age == GAP:
		if _key < CONFIRM.size():
			_press("Down" if _key < 0 else CONFIRM[_key])
			_key += 1
			_next(&"leave")
		else:
			_next(&"back")
	elif _phase == &"back" and age == SETTLE:
		_check_home()
	return false


func _check_home() -> void:
	var home: bool = current_scene != null and current_scene.scene_file_path == TestModeLaunch.MENU
	_back += int(home and not paused)
	printerr("test-menu flow: mode %d back unpaused %s" % [_mode + 1, home and not paused])
	_mode += 1
	_next(&"menu")


func _next(phase: StringName) -> void:
	_phase = phase
	_phase_at = _frame


func _press(key: String) -> void:
	for down: bool in [true, false]:
		var ev: InputEventKey = InputEventKey.new()
		ev.physical_keycode = OS.find_keycode_from_string(key)
		ev.keycode = ev.physical_keycode
		ev.pressed = down
		Input.parse_input_event(ev)
