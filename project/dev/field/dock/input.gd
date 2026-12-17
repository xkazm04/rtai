extends RefCounted
## Preserve both endpoints of a drag even if the click starts and ends
## between ticks. All pointer tests use the same letterboxed plane as the HUD.
const HOT: Array[StringName] = [
	&"ghost_deploy_1", &"ghost_deploy_2", &"ghost_deploy_3", &"ghost_deploy_4"
]
const PORTRAITS := Rect2(203, 694, 208, 68)
const ALL := Rect2(27, 676, 168, 79)
const FIELD := Rect2(0, 68, 1280, 570)
const CARD_SIZE := Vector2(188, 94)
var scope := preload("res://dev/field/dock/scope.gd").new()
var pointer := Vector2(340, 376)
var pad: bool = false
var drag := Vector2.INF
var launched: bool = false
var _queue: Array[Vector3] = []
var _add: bool = false


func box(id: int) -> Rect2:
	return Rect2(Vector2(449 + 201 * id, 663), CARD_SIZE)


func portrait(index: int) -> Vector2:
	return PORTRAITS.position + Vector2(13. + 26 * (index % 8), 30. + floori(index / 8.) * 34)


func picked(s: DockFront08, p: Vector2) -> int:
	if not PORTRAITS.has_point(p):
		return -1
	var offset := p - PORTRAITS.position
	var i := floori(offset.y / 34.) * 8 + floori(offset.x / 26.)
	var units := s.ops.group(s)
	return units[i].id if i < units.size() else -1


func over(p: Vector2) -> int:
	if ALL.has_point(p):
		return 4
	for i: int in 4:
		if box(i).has_point(p):
			return i
	return -1


func local(point: Vector2, port: Vector2) -> Vector2:
	var scale: float = minf(port.x / 1280., port.y / 800.)
	return (point - port * .5) / scale + Vector2(640, 400)


func listen(event: InputEvent, port: Vector2) -> void:
	if event is InputEventMouse:
		pointer = local((event as InputEventMouse).position, port)
		pad = false
	elif event is InputEventJoypadButton:
		pad = true
	if event.is_action_pressed(&"weapon_prev") or event.is_action_pressed(&"menu_tab_next"):
		scope.wheel(1., pointer)
	elif event.is_action_pressed(&"weapon_next") or event.is_action_pressed(&"menu_tab_prev"):
		scope.wheel(-1., pointer)
	var extend := Input.is_action_pressed(&"dash") or Input.is_action_pressed(&"card_reroll")
	if event.is_action_pressed(&"fire") or event.is_action_pressed(&"interact"):
		_queue.append(Vector3(pointer.x, pointer.y, -1 if extend else 1))
	if event.is_action_released(&"fire") or event.is_action_released(&"interact"):
		_queue.append(Vector3(pointer.x, pointer.y, 2))
	if event.is_action_pressed(&"melee") or event.is_action_pressed(&"guard"):
		_queue.append(Vector3(pointer.x, pointer.y, -3 if extend else 3))
	if event.is_action_pressed(&"handbrake"):
		_queue.append(Vector3(pointer.x, pointer.y, 4))
	for i: int in HOT.size():
		if event.is_action_pressed(HOT[i]):
			_queue.append(Vector3(pointer.x, pointer.y, i + 5))


func _down(s: DockFront08, p: Vector2, additive: bool = false) -> void:
	if scope.zoom > 1.08 and scope.WINDOW.has_point(p):
		scope.jump(p)
		return
	var index: int = over(p)
	var id := picked(s, p)
	if id >= 0:
		s.ops.select_one(s, id, additive)
	elif index == 4:
		s.ops.all(s)
	elif index >= 0:
		s.ops.action(s, index)
		launched = true
	elif FIELD.has_point(p):
		if s.ops.armed == DockOrders08.Card.RALLY:
			s.ops.forge.set_flag(s, scope.ground(p))
		elif s.ops.armed >= 0:
			s.ops.place(s, scope.ground(p))
			launched = true
		else:
			drag = scope.ground(p)
			_add = additive


func _up(s: DockFront08, p: Vector2) -> void:
	if not drag.is_finite():
		return
	var inside: bool = FIELD.has_point(p)
	p = scope.ground(p)
	var start: Vector2 = drag
	drag = Vector2.INF
	if start.distance_to(p) > 10:
		@warning_ignore("return_value_discarded")
		s.ops.choose(s, Rect2(start, p - start), _add)
		return
	var who: int = s.ops.pick(s, p, true)
	var target: int = s.ops.pick(s, p, false)
	if who >= 0:
		s.ops.select_one(s, who, _add)
	elif inside and s.ops.forge.hit(s, p):
		s.ops.armed = DockOrders08.Card.RALLY
		s.notice(&"DOCK__SET_FLAG")
	elif inside:
		s.ops.issue(s, p, target)
		launched = true


func _command(s: DockFront08, point: Vector2, extend: bool) -> void:
	drag = Vector2.INF
	if s.ops.armed >= 0:
		s.ops.armed = -1
		s.notice(&"DOCK__CANCEL", 50)
		return
	var unit := picked(s, point)
	if unit >= 0:
		for p: DockPiece08 in s.units:
			p.selected = p.selectable() and p.role == s.units[unit].role
		return
	if FIELD.has_point(point):
		var overview := scope.zoom > 1.08 and scope.WINDOW.has_point(point)
		var dest := scope.map_point(point) if overview else scope.ground(point)
		s.ops.issue(s, dest, s.ops.pick(s, dest, false), extend)
		launched = true


func advance(s: DockFront08) -> void:
	var stick: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_up", &"move_down", .18
	)
	if stick.length_squared() > .001:
		pad = true
		pointer = (pointer + stick * 9.).clamp(Vector2(5, 5), Vector2(1275, 795))
	for command: Vector3 in _queue:
		var point := Vector2(command.x, command.y)
		match int(command.z):
			-1, 1:
				_down(s, point, command.z < 0.)
			2:
				_up(s, point)
			-3, 3:
				_command(s, point, command.z < 0.)
			4:
				s.ops.all(s)
			_:
				s.ops.action(s, int(command.z) - 5)
				launched = true
	_queue.clear()
	scope.manual(pointer, drag.is_finite())
