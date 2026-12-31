extends SceneTree
## n45 gauntlet-end (dev only), windowed: the gauntlet (GTAI_END_MODE=yard: the yard) played by
## nobody, opened straight or from the test menu, to its end; stills of the end, and with the
## switch on real key presses on the card.
## GTAI_END_BY=blow (he walks to the first wave; one blow three seconds later, the default) |
## foes (he stands until they fell him) | limit (every foe falls, a card is taken; --waves=1) |
## second (the yard: the first wave falls, a card is taken, he falls in the next);
## GTAI_END_FROM=direct | menu; GTAI_END_OUT=<folder for the stills>; GTAI_END_LONG=1 puts twelve
## cards and some scrap into the run, for the longest card; GTAI_END_KEY=esc goes back instead;
## GTAI_END_SIZE=1920x1080 the window's size. Off: says on which tick the window closes. On: exit 0
## when he fell first, a key left from the fight did nothing, the panel's clock stood, the card's
## time was the time he stood and Enter a second later opened the next street (Esc: the menu).
##   node tools/dev/run.mjs project/dev/gauntlet/end_flow.gd --windowed --gauntlet-end-n45=on

const KNOWN_FLAGS: PackedStringArray = ["--waves", "--seed", "--pick-view"]
const YARD: String = "res://dev/survival/survival.tscn"
const GIVE_UP: int = 60 * 60
const GIVE_UP_MS: int = 45000

var _frame: int = 0
var _phase: StringName = &"fight"
var _at: int = 0
var _over: int = -1
var _last: int = -1
var _wave_at: int = -1
var _seed: int = -1
var _clock: String = ""
var _checks: Dictionary[String, bool] = {}


func _initialize() -> void:
	var yard: bool = OS.get_environment("GTAI_END_MODE") == "yard"
	var scene: String = YARD if yard else TestModeLaunch.WAVES
	if OS.get_environment("GTAI_END_FROM") == "menu":
		TestModeLaunch.choose(scene, 1)
	@warning_ignore("return_value_discarded")
	change_scene_to_file(scene)


func _process(_delta: float) -> bool:
	_frame += 1
	match _phase:
		&"fight":
			_fight()
		&"fall":
			_fall()
		&"early":
			_early(_frame - _at)
		&"back":
			if _frame - _at >= 40:
				var home: bool = current_scene.scene_file_path == TestModeLaunch.MENU
				_checks["esc_goes_back"] = home and not paused
				_finish()
		&"again":
			if _frame - _at > 30 and _tick() >= 60:
				_checks["not_paused"] = not paused
				_checks["another_seed"] = _part([&"run"]).get(&"seed") == _seed + 1
				_finish()
	if _frame > GIVE_UP or Time.get_ticks_msec() > GIVE_UP_MS:
		_still("gave_up")
		_checks["gave_up_in_%s" % _phase] = false
		_finish()
	return false


func _early(frames: int) -> void:
	match frames:
		60:
			_checks["a_key_from_the_fight_is_ignored"] = paused
			_still("card")
		65:
			var esc: bool = OS.get_environment("GTAI_END_KEY") == "esc"
			_press(KEY_ESCAPE if esc else KEY_ENTER)
			_next(&"back" if esc else &"again")


func _finalize() -> void:
	if _phase != &"over":
		push_warning("end-flow: closed in %s, tick %d, over at %d" % [_phase, _last, _over])


func _fight() -> void:
	var waves: Object = _part([&"waves"])
	if waves == null:
		return
	var wide: PackedStringArray = OS.get_environment("GTAI_END_SIZE").split("x")
	if _last < 0 and wide.size() == 2:  # the boot has set its own size by now
		root.size = Vector2i(wide[0].to_int(), wide[1].to_int())
	_last = maxi(_last, _tick())
	var wave: int = _part([&"run"]).get(&"wave")
	var fighting: bool = wave > 0
	if not fighting and _last >= 5:
		Input.action_press(&"move_right")
	if fighting and _wave_at < 0:
		_wave_at = _last
		Input.action_release(&"move_right")
	if waves.get(&"done") == true:
		_over = _last
		_seed = _part([&"run"]).get(&"seed")
		_next(&"fall")
	elif waves.call(&"choosing"):
		if _frame % 40 == 0:
			_enter()
	elif fighting and _last >= _wave_at + 180:
		if OS.get_environment("GTAI_END_LONG") != "":
			_lengthen()
		_hurry(OS.get_environment("GTAI_END_BY"))


func _lengthen() -> void:
	var run: Object = _part([&"run"])
	var picks: Array = run.get(&"picks")
	if picks.size() >= 12:
		return
	while picks.size() < 12:
		picks.append({"taken": "stat_regen_10" if picks.size() % 2 == 0 else "weapon_katana"})
	if run.get(&"purse") != null:
		_part([&"run", &"purse"]).call(&"add", 34, &"wave")


## What the panel's clock says ("" = no panel).
func _panel_clock() -> String:
	for node: Node in current_scene.find_children("GauntletHud", "CanvasLayer", true, false):
		var label: Label = node.get(&"_time")
		return label.text
	return ""


func _hurry(by: String) -> void:
	var arena: Object = _part([&"session", &"stage", &"arena"])
	if arena == null or by == "foes":
		return
	var foes: Array = arena.get(&"hostiles")
	if by != "limit" and (by != "second" or _part([&"run"]).get(&"wave") >= 2):
		var foe: Object = foes[0]
		arena.call(&"damage", arena.get(&"rivet"), 9999.0, foe.get(&"id"), &"pistol", &"shot")
		return
	for foe: Object in foes.duplicate():
		if foe.call(&"alive"):
			arena.call(&"damage", foe, 9999.0, 0, &"pistol", &"shot")


func _fall() -> void:
	_last = maxi(_last, _tick())
	if _frame - _at in [1, 20, 45, 70]:
		_still("over_%02d" % (_frame - _at))
	if _frame - _at == 1:
		_clock = _panel_clock()
	if not paused:
		return
	var card: Node = _card()
	push_warning("end-flow: over at tick %d, card after tick %d" % [_over, _last])
	if card == null or card.get(&"page_id") != &"run_end":
		_still("card_before")
		_checks["the_old_card"] = card != null
		@warning_ignore("return_value_discarded")
		create_timer(0.5).timeout.connect(_finish)
		_next(&"wait")
		return
	push_warning("end-flow: %s" % [card.get(&"lines")])
	var alive: bool = _part([&"run"]).get(&"alive")
	push_warning("end-flow: clock '%s', then '%s'" % [_clock, _panel_clock()])
	if not alive:
		_checks["the_clock_stands"] = _clock == _panel_clock() and _clock != "0.0 s"
		var stood: int = roundi((_over - _wave_at) / 60.0)
		_checks["the_time_he_stood"] = str(card.get(&"lines")).contains("0:%02d" % stood)
	_checks["he_fell_first"] = alive or _last - _over >= 50
	_enter()
	_next(&"early")


func _card() -> Node:
	for node: Node in current_scene.find_children("*", "PanelContainer", true, false):
		if node.get(&"page_id") in [&"run_end", &"results"]:
			return node
	return null


func _part(path: Array[StringName]) -> Object:
	var found: Object = current_scene
	for step: StringName in path:
		if found != null:
			found = found.get(step)
	return found


func _tick() -> int:
	var session: Object = _part([&"session"])
	if session == null:
		return -1
	var now: int = session.call(&"tick")
	return now


func _still(title: String) -> void:
	var folder: String = OS.get_environment("GTAI_END_OUT")
	if folder.is_empty():
		return
	var path: String = folder.path_join(title + ".png")
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_save.bind(path), CONNECT_ONE_SHOT)


func _save(path: String) -> void:
	@warning_ignore("return_value_discarded")
	root.get_texture().get_image().save_png(path)


func _next(phase: StringName) -> void:
	_phase = phase
	_at = _frame


func _enter() -> void:
	_press(KEY_ENTER)


func _press(code: Key) -> void:
	for down: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = down
		Input.parse_input_event(key)


func _finish() -> void:
	_phase = &"over"
	var good: bool = not _checks.values().has(false)
	var told: Array = ["OK" if good else "FAIL", _checks, _last, _wave_at]
	push_warning("end-flow: %s %s, tick %d, wave from tick %d" % told)
	await create_timer(0.2).timeout
	paused = false
	quit(0 if good else 1)
