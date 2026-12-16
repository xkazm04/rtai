extends RefCounted
## Capture the location of each mapped button press before the next tick.
## The last pointer position may already be on a different cargo stack.
var _click := Vector2.INF
var _sound := Vector2.INF


func feed(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null:
		return
	if event.is_action_pressed(&"fire"):
		_click = button.position
	if event.is_action_pressed(&"guard"):
		_sound = button.position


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
	cmd.use = Input.is_action_just_pressed(&"interact")
	cmd.ping = Input.is_action_just_pressed(&"melee")
	if Input.is_action_just_pressed(&"fire"):
		if _click.is_finite():
			_walk(h, cmd)
		else:
			cmd.use = true
	if Input.is_action_just_pressed(&"guard"):
		cmd.ping = true
		if _sound.is_finite():
			_aim(h, cmd)
	if cmd.use and h.state.roof.nearest(h.state.runner.at) < 0:
		h.report_problem(tr(&"SILENT__NEAR"))
	if cmd.ping:
		h.notice_until = 0
		if h.state.watch.charge > 0:
			h.report_problem(tr(&"SILENT__COOL"))
			h.notice_until = mini(h.notice_until, h.state.tick + h.state.watch.charge)
	_click = Vector2.INF
	_sound = Vector2.INF
	return cmd


func _walk(h: SilentHUD06, cmd: SilentIntent06) -> void:
	h.notice_until = 0
	cmd.request = h.pick(_click)
	if cmd.request >= 0:
		return
	cmd.walk_to = _landing(h.state.roof, _floor(h.lens, _click))
	if not cmd.walk_to.is_finite():
		h.report_problem(tr(&"SILENT__DECK"))
		return
	cmd.stop = cmd.walk_to.distance_to(h.state.runner.at) < .613


func _aim(h: SilentHUD06, cmd: SilentIntent06) -> void:
	h.notice_until = 0
	cmd.lure_at = _landing(h.state.roof, _floor(h.lens, _sound))
	if not cmd.lure_at.is_finite():
		cmd.ping = false
		h.report_problem(tr(&"SILENT__DECK"))
	elif cmd.lure_at.distance_to(h.state.runner.at) > SilentWatch06.CHIME_RANGE:
		cmd.ping = false
		h.report_problem(tr(&"SILENT__RANGE"))


# Forgive a click on the narrow margin where a parcel leaves too little
# room for Rivet. A click deep inside a stack never replaces a pending order.
func _landing(deck: SilentDeck06, at: Vector2) -> Vector2:
	if not at.is_finite() or deck.accessible(at):
		return at
	var anchor: Vector2 = (at * 2.).round() * .5
	var candidate := Vector2.INF
	var distance: float = .787
	for x: int in range(-2, 3):
		for z: int in range(-2, 3):
			var p := anchor + Vector2(x, z) * .5
			var d: float = p.distance_to(at)
			if d < distance and deck.accessible(p):
				candidate = p
				distance = d
	return candidate


func _floor(lens: Camera3D, p: Vector2) -> Vector2:
	var eye: Vector3 = lens.project_ray_origin(p)
	var dir: Vector3 = lens.project_ray_normal(p)
	if dir.y > -.017:
		return Vector2.INF
	var dest: Vector3 = eye - dir * (eye.y / dir.y)
	return Vector2(dest.x, dest.z)
