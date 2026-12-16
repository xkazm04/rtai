extends Node2D
const Case = preload("res://dev/field/minutes/case.gd")
const Paper = preload("res://dev/field/minutes/paper.gd")
const Office = preload("res://dev/field/minutes/office.gd")
const CasePanel = preload("res://dev/field/minutes/inspect.gd")
const Pilot = preload("res://dev/field/minutes/pilot.gd")
const Lens = preload("res://dev/field/minutes/focus.gd")
const FRAME: Vector2 = Vector2(1672, 1045)
var outcome: StringName
var state := Case.new()
var office := Office.new()
var panel := CasePanel.new()
var replay := Pilot.new()
var audio: AudioService = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
var step: int = 0
var cursor: Vector2 = Vector2(888, 608)
var _mouse: Vector2
var _age: int = 0
var _note_age: int = 0
var _impact: int = 0
var _flash: int = 0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_fit()
	@warning_ignore("return_value_discarded")
	get_viewport().size_changed.connect(_fit)
	for layer: Paper in [office, panel]:
		layer.state = state
		add_child(layer)
	add_child(audio)
	audio.loops.set_on(&"city_ambience", true, -16.)


func _fit() -> void:
	var size: Vector2 = get_viewport_rect().size
	scale = Vector2.ONE * minf(size.x / FRAME.x, size.y / FRAME.y)
	position = (size - FRAME * scale) * .5


func _control() -> bool:
	var motion: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_up", &"move_down", .2
	)
	if motion.is_zero_approx():
		motion = Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down", .2)
	var advance_focus: bool = Input.is_action_just_pressed(&"menu_tab_next")
	if advance_focus or Input.is_action_just_pressed(&"menu_tab_prev"):
		cursor = Lens.next_point(state, cursor, 1 if advance_focus else -1)
		_mouse = get_local_mouse_position()
	elif not motion.is_zero_approx():
		cursor = (cursor + motion * 13).clamp(Vector2.ZERO, FRAME)
	elif _mouse != get_local_mouse_position():
		_mouse = get_local_mouse_position()
		cursor = _mouse.clamp(Vector2.ZERO, FRAME)
	return (
		Input.is_action_just_pressed(&"fire")
		or Input.is_action_just_pressed(&"ui_accept")
		or Input.is_action_just_pressed(&"interact")
	)


func advance(pilot: bool) -> void:
	step += 1
	_note_age += 1
	_age += 1
	_impact = maxi(0, _impact - 1)
	_flash = maxi(0, _flash - 1)
	if state.room == "solved":
		if _age >= 135:
			outcome = &"win"
	elif pilot:
		var touch: bool = replay.update(state)
		cursor = replay.cursor
		if touch:
			_touch()
	elif _control():
		_touch()
	_render(office)
	_render(panel)


func _touch() -> void:
	var id: String = state.hit(cursor)
	_impact = 18
	if id.is_empty():
		return
	var before: String = state.room
	var wrong: int = state.wrong
	state.click(id)
	if before != state.room:
		_age = 0
	_note_age = 0
	_flash = 113 if state.wrong != wrong else 0
	@warning_ignore("return_value_discarded")
	audio.cue(state.sound, Vector2.ZERO, step)


func _render(layer: Paper) -> void:
	layer.step = step
	layer.age = _age
	layer.note_age = _note_age
	layer.flash = _flash
	layer.impact = _impact
	layer.hover = state.hit(cursor)
	layer.pos = cursor
	layer.queue_redraw()


func report() -> Dictionary:
	return {
		"inspections": state.moves,
		"hints": state.hints,
		"mismatches": state.wrong,
		"items": state.bag,
		"minute": state.minute,
		"recording": state.channel + 1,
		"filed": state.verdict,
		"facts": state.dossier.facts(),
		"identified": state.dossier.has(&"identified"),
	}
