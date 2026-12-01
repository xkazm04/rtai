extends SceneTree
## UX-03 bar (dev only), windowed: survival opened as the test menu opens it (seed 1, plus
## --bot=novice so the run ends by itself), ux_results on in memory. Measures the frames from the
## run's end (waves.done) to the results card, holds the card HOLD frames (the tree pause must
## freeze the mode), presses Retry and checks the same seed rebuilt the same first-wave roster,
## then Back reaches the menu unpaused. Exit 0 when every check passed.
##   godot --path project --position 0,1440 -s res://dev/test_menu/results_flow.gd

const KNOWN_FLAGS: PackedStringArray = []
const HOLD: int = 300
const GIVE_UP: int = 60 * 60 * 8

var _frame: int = 0
var _phase: StringName = &"open"
var _at: int = 0
var _done_at: int = -1
var _roster: Variant = null
var _checks: Dictionary = {}


func _initialize() -> void:
	SettingsStore.shared().override(&"ux_results", true)
	TestModeLaunch.choose(TestModeLaunch.SURVIVAL, 1)
	TestModeLaunch.flags = TestModeLaunch.flags + PackedStringArray(["--bot=novice"])
	@warning_ignore("return_value_discarded")
	change_scene_to_file(TestModeLaunch.SURVIVAL)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame > GIVE_UP:
		_finish("gave up after %d frames in phase %s" % [_frame, _phase])
		return false
	var mode: Node = current_scene
	match _phase:
		&"open":
			_watch_run(mode)
		&"hold":
			if _frame - _at >= HOLD:
				_checks["paused_through_hold"] = paused
				@warning_ignore("return_value_discarded")
				_page(mode).emit_signal(&"retry_pressed")
				_next(&"retry")
		&"retry":
			_check_retry(mode)
		&"back":
			if _frame - _at >= 30:
				var home: bool = mode != null and mode.scene_file_path == TestModeLaunch.MENU
				_checks["back_at_menu_unpaused"] = home and not paused
				_finish("")
	return false


func _watch_run(mode: Node) -> void:
	var waves: Object = mode.get(&"waves") if mode != null else null
	var first: Variant = _first_wave(mode)
	if _roster == null and first != null:
		_roster = first
	if _done_at < 0 and waves != null and waves.get(&"done") == true:
		_done_at = _frame
	if _page(mode) != null:
		_checks["frames_end_to_card"] = _frame - _done_at
		var lines: PackedStringArray = _page(mode).get(&"lines")
		_checks["lines"] = Array(lines)
		_next(&"hold")


func _check_retry(mode: Node) -> void:
	if mode == null or _frame - _at < 30:
		return
	var first: Variant = _first_wave(mode)
	if first == null:
		return
	_checks["retry_same_roster"] = first == _roster
	_checks["retry_unpaused"] = not paused
	TestModeLaunch.back_to_menu(self)
	_next(&"back")


## The results card under `mode` (named by its page id: this -s script compiles before the
## autoloads exist, so it names no features class).
func _page(mode: Node) -> Node:
	if mode == null:
		return null
	for n: Node in mode.find_children("*", "PanelContainer", true, false):
		if n.get(&"page_id") == &"results":
			return n
	return null


## The first wave's enemy roster of the mode's run, or null before it began.
func _first_wave(mode: Node) -> Variant:
	var run: Object = mode.get(&"run") if mode != null else null
	var waves: Array = run.get(&"waves") if run != null else []
	if waves.is_empty():
		return null
	var first: Dictionary = waves[0]
	return first.get("enemies")


func _next(phase: StringName) -> void:
	_phase = phase
	_at = _frame


func _finish(problem: String) -> void:
	var ok: bool = problem == "" and _checks.get("retry_same_roster", false)
	ok = (
		ok
		and _checks.get("paused_through_hold", false)
		and _checks.get("back_at_menu_unpaused", false)
	)
	printerr("results flow: %s %s" % [JSON.stringify(_checks), problem])
	paused = false
	quit(0 if ok else 1)
