extends SceneTree
## n36 testmenu (dev only): the menu's round trip, windowed (a headless mode simulates and quits).
## Opens the test menu, picks each mode by its number key, lets it run STAY frames, presses Esc
## and checks the menu is back. Exit 0 when all three came back, 1 otherwise.
##   godot --path project --position 0,1440 -s res://dev/test_menu/test_menu_flow.gd

const KNOWN_FLAGS: PackedStringArray = []
const STAY: int = 240
const SETTLE: int = 40

var _frame: int = 0
var _mode: int = 0
var _back: int = 0
var _phase_at: int = 0
var _phase: StringName = &"menu"


func _initialize() -> void:
	@warning_ignore("return_value_discarded")
	change_scene_to_file(TestModeLaunch.MENU)


func _process(_delta: float) -> bool:
	_frame += 1
	var age: int = _frame - _phase_at
	if _phase == &"menu" and age == SETTLE:
		if _mode >= 3:
			printerr("test-menu flow: %d of 3 modes came back to the menu" % _back)
			quit(0 if _back == 3 else 1)
			return false
		_press(str(_mode + 1))
		_next(&"mode")
	elif _phase == &"mode" and age == STAY:
		var path: String = current_scene.scene_file_path if current_scene != null else ""
		printerr("test-menu flow: mode %d is %s" % [_mode + 1, path])
		_press("Escape")
		_next(&"back")
	elif _phase == &"back" and age == SETTLE:
		var home: bool = (
			current_scene != null and current_scene.scene_file_path == TestModeLaunch.MENU
		)
		_back += int(home)
		printerr("test-menu flow: Esc from mode %d -> menu %s" % [_mode + 1, home])
		_mode += 1
		_next(&"menu")
	return false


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
