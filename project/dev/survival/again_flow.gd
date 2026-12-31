extends SceneTree
## n45 survival-look (dev only), windowed: the yard opened as the play page opens it (no menu, no
## bot), Rivet felled after two seconds; then real key presses on the card. Enter at once must do
## nothing (a key left over from the fight), Enter a second later must open the next yard: another
## seed, not paused, its clock running. Exit 0 when all of it held.
##   node tools/dev/run.mjs project/dev/survival/again_flow.gd --windowed --survival-look-n45=on

const KNOWN_FLAGS: PackedStringArray = []
const SCENE: String = "res://dev/survival/survival.tscn"
const GIVE_UP: int = 60 * 60

var _frame: int = 0
var _phase: StringName = &"fight"
var _at: int = 0
var _checks: Dictionary[String, bool] = {}


func _initialize() -> void:
	@warning_ignore("return_value_discarded")
	change_scene_to_file(SCENE)


func _process(_delta: float) -> bool:
	_frame += 1
	var tick: int = _tick()
	match _phase:
		&"fight":
			if tick >= 120:
				var arena: Object = _of(_of(_of(current_scene, &"session"), &"stage"), &"arena")
				var rivet: Object = arena.get(&"rivet")
				arena.call(&"damage", rivet, 9999.0, -1, &"stomp", &"blown")
				_next(&"fall")
		&"fall":
			if paused:
				_checks["he_fell_first"] = tick >= 170
				_enter()
				_next(&"early")
		&"early":
			if _frame - _at == 60:
				_checks["a_key_from_the_fight_is_ignored"] = paused
				_enter()
				_next(&"again")
		&"again":
			if _frame - _at > 30 and tick >= 60:
				_checks["not_paused"] = not paused
				_checks["another_seed"] = _of(current_scene, &"run").get(&"seed") == 1
				_finish()
	if _frame > GIVE_UP:
		_checks["gave_up_in_%s" % _phase] = false
		_finish()
	return false


static func _of(owner: Object, part: StringName) -> Object:
	var found: Object = owner.get(part)
	return found


func _tick() -> int:
	var session: Object = current_scene.get(&"session") if current_scene != null else null
	if session == null:
		return -1
	var now: int = session.call(&"tick")
	return now


func _next(phase: StringName) -> void:
	_phase = phase
	_at = _frame


func _enter() -> void:
	for down: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = down
		Input.parse_input_event(key)


func _finish() -> void:
	_phase = &"over"
	var good: bool = not _checks.values().has(false)
	push_warning("again-flow: %s %s" % ["OK" if good else "FAIL", _checks])
	quit(0 if good else 1)
