class_name RewireInput09
extends RefCounted
## Input events are buffered only until the next live physics tick.
const STAGE = RewireClock09.Stage
const SWITCH := Rect2(125, 705, 1030, 65)
const PAWN := Rect2(1051, 446, 213, 147)
const END := Rect2(1132, 530, 134, 91)
var pointer := Vector2.INF
var mouse: bool
var pad: bool
var inspect: bool
var change_rules: bool
var option: int
var tap: bool
var _click: bool
var _confirm: bool
var _move: int
var _end: bool
var _back: bool
var _tilted: Dictionary[int,bool] = {}


func listen(event: InputEvent) -> void:
	if event is InputEventMouse and not _click:
		pointer = (event as InputEventMouse).position
	if event is InputEventJoypadButton or event is InputEventKey:
		pad = event is InputEventJoypadButton
	if event is InputEventJoypadMotion:
		var axis := event as InputEventJoypadMotion
		if absf(axis.axis_value) < .35:
			_tilted[axis.axis] = false
		if absf(axis.axis_value) < .63 or _tilted.get(axis.axis, false):
			return
		_tilted[axis.axis] = true
		pad = true
	if event is InputEventMouseButton and event.is_action_pressed(&"fire"):
		_click = true
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		_confirm = true
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"ui_left"):
		_move = -1
	elif event.is_action_pressed(&"move_right") or event.is_action_pressed(&"ui_right"):
		_move = 1
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		_end = true
	elif event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		_back = true


func read(d: RewireClock09, layout: RewireTheatre09, hand: RewireHand09) -> void:
	option = -1
	change_rules = false
	# A buffered press can still be just_pressed on the following physics tick.
	# Consume the event once so closing the deck never also plays the next card.
	var click: bool = _click
	var point: Vector2 = layout.point(pointer) if pointer.is_finite() else Vector2.INF
	if pointer.is_finite() or click:
		mouse = true
		option = hand.ray(point)
		if END.has_point(point) and d.stage == STAGE.HAND:
			option = d.END_TURN
	if _confirm or _move or _end or _back:
		mouse = false
	var timing: bool = d.stage in [STAGE.PLAY, STAGE.REPLY]
	tap = _confirm or (click and (timing or option >= 0))
	if d.stage == STAGE.DRAFT and (_end or (click and PAWN.has_point(point))):
		option = RewirePledge09.OPTION
		tap = false
	elif _peek(d, point, click):
		option = -1
		tap = false
	elif d.stage in [STAGE.HAND, STAGE.DRAFT]:
		_navigate(d)
	_confirm = false
	_click = false
	_back = false
	_move = 0
	_end = false
	pointer = Vector2.INF


func _peek(d: RewireClock09, point: Vector2, click: bool) -> bool:
	if inspect:
		if d.first_choice() and (_move or (click and SWITCH.has_point(point))):
			change_rules = true
		elif click or _back or _end or tap:
			inspect = false
		return true
	if d.stage != STAGE.HAND:
		return false
	var deck: bool = Rect2(13, 491, 129, 79).has_point(point)
	deck = deck or Rect2(111, 638, 72, 122).has_point(point)
	deck = deck or Rect2(1157, 634, 85, 123).has_point(point)
	if (deck and click and option < 0) or (_back and d.pick != d.END_TURN):
		inspect = true
	return inspect


func _navigate(d: RewireClock09) -> void:
	if _move:
		var size: int = d.cards().size()
		var start: int = -1 if d.pick == d.END_TURN and _move > 0 else mini(d.pick, size)
		option = posmod(start + _move, size)
	if _end and d.stage == STAGE.HAND:
		option = d.END_TURN
	if _back and d.pick == d.END_TURN:
		option = d.shoe.legal(d.energy)
