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
var hover := RewireGrid09.EMPTY
var aiming: bool
var _toggle: bool
var _click: bool
var _confirm: bool
var _move: int
var _end: bool
var _back: bool
var _tilted: Dictionary[int,bool] = {}


static func _pressed(event: InputEvent, action: StringName) -> bool:
	if event is InputEventAction:
		var tap_event := event as InputEventAction
		return tap_event.action == action and tap_event.pressed
	return InputMap.has_action(action) and event.is_action_pressed(action)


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
	if event is InputEventMouseButton and _pressed(event, &"fire"):
		_click = true
	elif _pressed(event, &"melee"):
		_toggle = true
	elif _pressed(event, &"ui_accept") or _pressed(event, &"interact"):
		_confirm = true
	elif _pressed(event, &"move_left") or _pressed(event, &"ui_left"):
		_move = -1
	elif _pressed(event, &"move_right") or _pressed(event, &"ui_right"):
		_move = 1
	elif _pressed(event, &"move_down") or _pressed(event, &"ui_down"):
		_end = true
	elif _pressed(event, &"move_up") or _pressed(event, &"ui_up"):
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
	if _confirm or _move or _end or _back or _toggle:
		mouse = false
	var timing: bool = d.stage in [STAGE.PLAY, STAGE.REPLY]
	tap = _confirm or (click and (timing or option >= 0))
	if d.stage == STAGE.DRAFT and (_end or (click and PAWN.has_point(point))):
		option = RewirePledge09.OPTION
		tap = false
	elif _board(d, point, click):
		pass
	elif _peek(d, point, click):
		option = -1
		tap = false
	elif d.stage in [STAGE.HAND, STAGE.DRAFT]:
		_navigate(d)
	_confirm = false
	_toggle = false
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
	var deck: bool = Rect2(13, 498, 129, 83).has_point(point)
	deck = deck or Rect2(111, 638, 72, 122).has_point(point)
	deck = deck or Rect2(1157, 634, 85, 123).has_point(point)
	var back_to_hand: bool = d.pick == d.END_TURN and not d.shoe.hand.is_empty()
	inspect = (deck and click and option < 0) or (_back and not back_to_hand)
	return inspect


func _navigate(d: RewireClock09) -> void:
	if _move:
		var size: int = d.cards().size()
		if not size:
			return
		var start: int = -1 if d.pick == d.END_TURN and _move > 0 else mini(d.pick, size)
		option = posmod(start + _move, size)
	if _end and d.stage == STAGE.HAND:
		option = d.END_TURN
	if _back and d.pick == d.END_TURN:
		option = maxi(0, d.shoe.legal(d.energy))


func _board(d: RewireClock09, point: Vector2, click: bool) -> bool:
	var g: RewireGrid09 = d.grid
	if d.stage != STAGE.HAND or inspect or not g.left:
		aiming = false
		hover = g.EMPTY
		return false
	if _toggle:
		aiming = not aiming
		hover = g.hero if aiming else g.EMPTY
		return true
	if mouse and point.is_finite():
		aiming = false
		hover = RewireCircuit09.pick(g, point)
		if option >= 0 or g.order(hover) < 0:
			hover = g.EMPTY
			return false
		option = g.order(hover)
		tap = click
		return true
	if not aiming:
		if not mouse:
			hover = g.EMPTY
		return false
	if _move or _end or _back:
		_shift(g, Vector2(_move, int(_end) - int(_back)))
	if tap:
		option = g.order(hover)
		aiming = false
		hover = g.EMPTY
		if option < 0:
			tap = false
	return true


## Walk across a rank with left/right. Up/down always change by the
## nearest available rank. A screen-space nearest-neighbour search can skip
## both diagonal hexes in favour of a two-step straight line on this board.
func _shift(g: RewireGrid09, axis: Vector2) -> void:
	var nearest: float = INF
	var target: Vector2i = hover
	for tile: Vector2i in g.costs:
		var step: Vector2 = RewireCircuit09.cell(tile) - RewireCircuit09.cell(hover)
		var distance: float = absf(step.x)
		if axis.y:
			if step.y * axis.y <= 0.:
				continue
			distance = 32. * absf(step.y) + absf(step.x - axis.x * RewireCircuit09.SIZE.x)
		elif step.y or step.x * axis.x <= 0.:
			continue
		if distance < nearest:
			nearest = distance
			target = tile
	hover = target
