extends RefCounted
## Capture the location of each mapped button press before the next tick.
## The last pointer position may already be on a different cargo stack.
const ACTIONS: Array[StringName] = [
	&"fire", &"guard", &"interact", &"melee", &"car", &"reload", &"cover", &"menu_tab_prev"
]
var _pressed: Dictionary[StringName, bool] = {}
var _axis: Dictionary[int, bool] = {}
var _click := Vector2.INF
var _sound := Vector2.INF
var _aiming: bool
var _pointer := Vector2.INF


func feed(event: InputEvent) -> void:
	if event is InputEventMouse:
		_pointer = (event as InputEventMouse).position
	elif event is InputEventJoypadButton or event is InputEventKey:
		_pointer = Vector2.INF
	if event is InputEventJoypadMotion:
		var stick := event as InputEventJoypadMotion
		if absf(stick.axis_value) < .31:
			_axis[stick.axis] = false
		if absf(stick.axis_value) < .57 or _axis.get(stick.axis, false):
			return
		_axis[stick.axis] = true
		_pointer = Vector2.INF
	if event is InputEventAction:
		var tap := event as InputEventAction
		if tap.pressed and tap.action in ACTIONS:
			_pressed[tap.action] = true
		return
	if event is InputEventMouseMotion:
		return
	var button := event as InputEventMouseButton
	if button != null:
		if event.is_action_pressed(&"fire"):
			if not _aiming:
				_click = button.position
			_aiming = false
			return
		if event.is_action_pressed(&"guard"):
			_aiming = true
			return
		if _aiming and event.is_action_released(&"guard"):
			_sound = button.position
			_aiming = false
			return
	for action: StringName in ACTIONS:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			_pressed[action] = true


func read(h: SilentHUD06) -> SilentIntent06:
	var cmd := SilentIntent06.new()
	var lens: Camera3D = h.lens
	var v: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", .16)
	cmd.move = v.rotated(-lens.rotation.y)
	cmd.quick = (
		Input.is_action_pressed(&"handbrake")
		or Input.is_action_pressed(&"sprint")
		or Input.is_action_pressed(&"dash")
	)
	cmd.survey = (
		Input.is_action_pressed(&"weapon_next") or Input.is_action_pressed(&"menu_tab_next")
	)
	consume(h, cmd)
	return cmd


func consume(h: SilentHUD06, cmd: SilentIntent06) -> void:
	if h.state.orders.busy():
		_aiming = false
	h.aiming = _aiming
	_preview(h)
	if not h.state.orders.busy():
		_actions(h, cmd)
		_validate(h, cmd)
	elif h.state.orders.patrol > 0 and not h.state.orders.shot.active():
		var halt: bool = _pressed.has(&"cover") or _pressed.has(&"menu_tab_prev")
		cmd.stop = halt or (_click.is_finite() and h.action_at(_click) == 4)
	_click = Vector2.INF
	_sound = Vector2.INF
	_pressed.clear()


func _preview(h: SilentHUD06) -> void:
	h.slot = -1
	h.target = -1
	h.cursor = Vector2.INF
	if not _pointer.is_finite() or h.state.orders.busy():
		return
	h.slot = h.action_at(_pointer)
	if _aiming:
		if h.slot < 0:
			h.cursor = h.state.roof.landing(h.floor_point(_pointer))
		h.slot = 2
		return
	if h.slot >= 0:
		return
	h.target = h.guard_at(_pointer)
	if h.target >= 0:
		return
	var post: int = h.pick(_pointer)
	h.cursor = (
		h.state.roof.marks[post].at if post >= 0 else h.state.roof.landing(h.floor_point(_pointer))
	)


func _actions(h: SilentHUD06, cmd: SilentIntent06) -> void:
	# A native mouse event can arrive one physics tick before just_pressed.
	# Its screen coordinate and its action must be consumed together, once.
	cmd.use = _pressed.has(&"interact")
	cmd.ping = _pressed.has(&"melee") or _pressed.has(&"guard")
	cmd.ambush = _pressed.has(&"car")
	cmd.fire = _pressed.has(&"reload") or _pressed.has(&"fire")
	cmd.end_turn = _pressed.has(&"cover") or _pressed.has(&"menu_tab_prev")
	if _click.is_finite():
		_click_order(h, cmd)
	if _sound.is_finite():
		cmd.ping = true
		_aim(h, cmd)


func _validate(h: SilentHUD06, cmd: SilentIntent06) -> void:
	var s: SilentRun06 = h.state
	if cmd.use and s.roof.nearest(s.runner.at) < 0:
		h.report_problem(tr(&"SILENT__NEAR"))
	if cmd.end_turn or cmd.fire or cmd.ping or cmd.ambush:
		h.notice_until = 0
		if s.operating >= 0:
			cmd.stop = true
			return
	if (cmd.fire or cmd.ping or cmd.ambush) and not s.orders.can_act():
		h.report_problem(tr(&"SILENT__LOW"))
	elif cmd.ping and s.watch.charge > 0:
		h.report_problem(tr(&"SILENT__COOL"))
		h.notice_until = mini(h.notice_until, s.tick + s.watch.charge)
	elif cmd.fire or cmd.ambush:
		var i: int = s.orders.shot.nearest(s) if cmd.aim < 0 else cmd.aim
		if s.orders.rounds == 0 and (cmd.ambush or not s.orders.shot.viable(s, i)):
			h.report_problem(tr(&"SILENT__DRY"))
		elif cmd.fire and not s.orders.shot.viable(s, i):
			h.report_problem(tr(&"SILENT__BLOCKED"))


func _click_order(h: SilentHUD06, cmd: SilentIntent06) -> void:
	match h.action_at(_click):
		0:
			cmd.fire = true
		1:
			cmd.ambush = true
		2:
			cmd.ping = true
		3:
			cmd.use = true
		4:
			cmd.end_turn = true
		_:
			cmd.aim = h.guard_at(_click)
			if cmd.aim >= 0:
				cmd.fire = true
			else:
				_walk(h, cmd)


func _walk(h: SilentHUD06, cmd: SilentIntent06) -> void:
	h.notice_until = 0
	cmd.request = h.pick(_click)
	if cmd.request >= 0:
		return
	cmd.walk_to = h.state.roof.landing(h.floor_point(_click))
	if not cmd.walk_to.is_finite():
		h.report_problem(tr(&"SILENT__DECK"))
		return
	cmd.stop = cmd.walk_to.distance_to(h.state.runner.at) < .613


func _aim(h: SilentHUD06, cmd: SilentIntent06) -> void:
	h.notice_until = 0
	if h.action_at(_sound) >= 0:
		cmd.ping = false
		return
	cmd.lure_at = h.state.roof.landing(h.floor_point(_sound))
	if not cmd.lure_at.is_finite():
		cmd.ping = false
		h.report_problem(tr(&"SILENT__DECK"))
	elif cmd.lure_at.distance_to(h.state.runner.at) > SilentWatch06.CHIME_RANGE:
		cmd.ping = false
		h.report_problem(tr(&"SILENT__RANGE"))
