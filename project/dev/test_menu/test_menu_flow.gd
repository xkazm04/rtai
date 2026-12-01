extends SceneTree
## n36 testmenu (dev only): the menu's round trip, windowed (a headless mode simulates and quits).
## Opens the test menu, picks each mode by its number key, lets it run STAY frames, then (UX-02,
## the pause menu on in memory) presses Esc: the tree must pause with the pause page up; then
## Down x3 to "Back to the test menu", Enter, Down to Yes, Enter: the menu must be back and the
## tree unpaused. Exit 0 when all three came back, 1 otherwise.
##   godot --path project --position 0,1440 -s res://dev/test_menu/test_menu_flow.gd

const KNOWN_FLAGS: PackedStringArray = []
const STAY: int = 240
const SETTLE: int = 40
const GAP: int = 8
## After Esc: the keys that reach Yes on "Leave this run?" from Resume.
const LEAVE_KEYS: Array[String] = ["Down", "Down", "Down", "Enter", "Down", "Enter"]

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
		if _mode >= 3:
			printerr("test-menu flow: %d of 3 paused, %d of 3 back at the menu" % [_paused, _back])
			quit(0 if _back == 3 and _paused == 3 else 1)
			return false
		_press(str(_mode + 1))
		_next(&"mode")
	elif _phase == &"mode" and age == STAY:
		var path: String = current_scene.scene_file_path if current_scene != null else ""
		printerr("test-menu flow: mode %d is %s" % [_mode + 1, path])
		_press("Escape")
		_next(&"paused")
	elif _phase == &"paused" and age == SETTLE:
		_paused += int(paused)
		printerr("test-menu flow: Esc in mode %d -> paused %s" % [_mode + 1, paused])
		_key = 0
		_next(&"leave")
	elif _phase == &"leave" and age == GAP:
		if _key < LEAVE_KEYS.size():
			_press(LEAVE_KEYS[_key])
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
	printerr("test-menu flow: Back from mode %d -> menu %s, paused %s" % [_mode + 1, home, paused])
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
