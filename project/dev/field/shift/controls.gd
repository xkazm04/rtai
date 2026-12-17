extends RefCounted
## A click on a pennant or the ground orders a route. A steering input immediately
## takes control back. Menu hover only changes selection when the pointer moves.
var _mouse := Vector2.INF
var _choice: int = 0
var _hover := Vector2.INF
var _click := Vector2.INF
var _pointing: bool = false


# Sample the viewport coordinates when a button goes down. A fast cursor can
# leave a reply before the next physics tick, or change the active input device.
func observe(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover = (event as InputEventMouse).position
		if event.is_action_pressed(&"fire"):
			_click = _hover
			_pointing = true
	elif event.is_pressed():
		_pointing = false


func read(c: ShiftCase01, hud: ShiftHUD01) -> ShiftCommand01:
	var cmd := ShiftCommand01.new()
	var fire: bool = Input.is_action_just_pressed(&"fire")
	var click: bool = fire and _click.is_finite()
	var mouse: Vector2 = _click if click else _hover
	_click = Vector2.INF
	hud.pointing = _pointing
	var p: Vector2 = hud.local(mouse)
	var changed: bool = mouse != _mouse and mouse.is_finite()
	_mouse = mouse
	cmd.press = (
		Input.is_action_just_pressed(&"interact") or Input.is_action_just_pressed(&"ui_accept")
	)
	cmd.hold = Input.is_action_pressed(&"interact") or Input.is_action_pressed(&"ui_accept")
	cmd.back = (
		Input.is_action_just_pressed(&"guard")
		or Input.is_action_just_pressed(&"handbrake") and InputDevice.shared().pad
	)
	cmd.motion = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", .16)
	var axis: float = cmd.motion.y
	if hud.book.active and absf(cmd.motion.x) > absf(axis):
		axis = cmd.motion.x
	cmd.step = _navigation(axis)
	if c.mode == ShiftCase01.Mode.TALK:
		if changed or click:
			cmd.row = hud.option(p)
		cmd.press = cmd.press or (fire and (not click or cmd.row >= 0))
	elif c.mode == ShiftCase01.Mode.WORK:
		_work(cmd, p, c.site, click, fire)
	else:
		hud.book.manual = true
		cmd.toggle_book = Input.is_action_just_pressed(&"card_reroll")
		if hud.book.inspect(hud, cmd, p, click, changed):
			return cmd
		_field(cmd, hud, p, click)
		cmd.press = cmd.press or (fire and not click)
	return cmd


# ui_down and a mapped movement axis reach full strength at different points
# during one tilt. A single move must return near centre before it can repeat.
func _navigation(y: float) -> int:
	if absf(y) < .24:
		_choice = 0
	if _choice != 1 and (y > .55 or Input.is_action_just_pressed(&"ui_down")):
		_choice = 1
		return 1
	if _choice != -1 and (y < -.55 or Input.is_action_just_pressed(&"ui_up")):
		_choice = -1
		return -1
	return 0


func _field(cmd: ShiftCommand01, hud: ShiftHUD01, p: Vector2, click: bool) -> void:
	hud.hovered = (
		hud.site_at(p) if p.is_finite() and (click or not InputDevice.shared().pad) else -1
	)
	if (
		Input.is_action_just_pressed(&"menu_tab_next")
		or Input.is_action_just_pressed(&"weapon_next")
	):
		cmd.member = hud.state.next_leader(1)
	if Input.is_action_just_pressed(&"menu_tab_prev"):
		cmd.member = hud.state.next_leader(-1)
	if not click:
		return
	cmd.member = hud.member_at(p)
	if cmd.member >= 0:
		return
	cmd.site = hud.hovered
	if cmd.site >= 0:
		return
	var camera: Camera3D = hud.lens
	var eye: Vector3 = camera.project_ray_origin(_mouse)
	var ray: Vector3 = camera.project_ray_normal(_mouse)
	if ray.y < -.01:
		var dest: Vector3 = eye - ray * eye.y / ray.y
		cmd.destination = Vector2(dest.x, dest.z)


func _work(cmd: ShiftCommand01, p: Vector2, site: int, click: bool, fire: bool) -> void:
	cmd.hold = cmd.hold or Input.is_action_pressed(&"fire")
	if click and site == ShiftQuay01.Site.TRAM:
		if Rect2(297, 613, 686, 95).has_point(p):
			cmd.destination = Vector2((p.x - 318.) / 644., 0.)
			cmd.press = true
	else:
		cmd.press = cmd.press or fire
