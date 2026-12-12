class_name LiveInput
extends InputSource
## Live devices into one TickInput per tick (SIM-05: the sim sees only these ints, so a recorded
## run replays bit-identically). The move stick from the move_* actions (keys, d-pad or the left
## stick), the buttons from the bit-carrying actions, and the aim heading from the right stick
## when it is pushed, else from the mouse relative to `origin_px` (Rivet on screen), unprojected
## onto the ground under a tilted --view (ViewMode.ground_of).

## n39 impact: the newest live input made with --impact on (latch_latest).
static var _latest: WeakRef = null

var actions: PlayerActions
## Rivet's position in viewport pixels; the mouse aim is the heading from here to the cursor.
var origin_px: Callable = func() -> Vector2: return Vector2.INF
## Lane gunplay: screen pixels per world metre (0 = the cursor's distance is not sent).
var px_per_m: Callable = func() -> float: return 0.0
var viewport: Viewport = null
## false while a menu is open: the sim then sees idle input.
var enabled: bool = true
## true once the mouse moved last, false once a pad was used last: a released right stick
## then faces the walk direction instead of snapping to wherever the cursor rests.
var mouse_aims: bool = true
## true once a pad was used last, false once a key or the mouse was: the prompts name the pad's
## buttons or the keys (aim is not affected; that is mouse_aims).
## UX-07: with input_glyphs=auto the app-wide InputDevice decides (GlyphPolicy).
var pad_last: bool = false:
	get:
		return GlyphPolicy.pad_prompts(pad_last)
## n9-handheld: on a handheld row only a click or a key hands the prompts to the keys; mouse motion
## (a Deck trackpad in Steam's default layout) still aims but leaves them on the pad (Valve's Deck
## recommendation: switch to mouse/keyboard mode only on a mouse click). The desktop: any mouse use.
var click_flips: bool = false
## n9-handheld: the pad aim assist (PadAimAssist.wire, an `aim_assist` device row); null = raw.
var assist: AimAssist = null
var aim_origin: Callable = func() -> Vector2: return Vector2.ZERO
var aim_targets: Callable = func() -> Array[RangeTarget]: return []
## n11 hero: the cursor in viewport px; a dev sweep scripts it through the same projection.
var cursor_px: Callable = func() -> Vector2: return viewport.get_mouse_position()
## rivet-arsenal: a wheel notch presses and releases inside one frame, so polling misses it; the
## notch's action bits are latched here and ride the next sampled tick as one press.
var _latched: int = 0
## n39 impact: the buttons down on the last process frame (latch_presses finds the new ones).
var _was_down: int = 0


func _init(p_actions: PlayerActions) -> void:
	actions = p_actions
	# n9-handheld: a handheld row starts pad-first (its pad is the device): the title card eats the
	# pad's first press before a session's input exists, so the first prompt named the keys.
	pad_last = DeviceProfile.shared().is_handheld()
	mouse_aims = not pad_last
	click_flips = pad_last
	if ImpactFlag.on():  # n39 impact (--impact): a tap inside a hit-stop is kept (latch_presses)
		_latest = weakref(self)


## n39 impact: the newest live input latches this frame's presses. Called once a process frame by
## the fight's impact layer (ImpactFx): a LiveInput is never freed while its own lambdas hold it,
## so it must not sit on a frame signal itself.
static func latch_latest() -> void:
	if _latest == null:
		return
	var ref: Object = _latest.get_ref()
	if ref is LiveInput:
		var live: LiveInput = ref
		live.latch_presses()


func sample(_tick: int) -> TickInput:
	if not enabled:
		return TickInput.new()
	var move: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var buttons: int = 0
	for action: StringName in actions.bits:
		if Input.is_action_pressed(action):
			buttons |= 1 << actions.bits[action]
	buttons = (buttons | _latched) & actions.live_mask
	_latched = 0
	buttons |= PlayerCommand.pack_aim(_aim(), actions, _reach_m())
	var k: float = float(TickInput.AXIS_MAX)
	return TickInput.new(buttons, roundi(move.x * k), roundi(move.y * k))


## n39 impact: a press that starts and ends while the sim holds still (a hit-stop samples no tick)
## was never seen by sample(): the tap that asks for the counter-strike vanished inside the stop
## that rewards the parry. Run every process frame (latch_latest): a button that went down since
## the last frame is latched like a wheel notch and rides the next sampled tick as one press. A
## held button reads as before.
func latch_presses() -> void:
	var down: int = 0
	if enabled:
		for action: StringName in actions.bits:
			if InputMap.has_action(action) and Input.is_action_pressed(action):
				down |= 1 << actions.bits[action]
	else:
		_latched = 0
	_latched |= down & ~_was_down
	_was_down = down


## The game forwards its input events here to track which device aims.
func note_event(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		mouse_aims = true
		if not (click_flips and event is InputEventMouseMotion):
			pad_last = false
		_latch_wheel(event as InputEventMouseButton)
	elif event is InputEventKey:
		pad_last = false
	elif event is InputEventJoypadMotion or event is InputEventJoypadButton:
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		if motion == null or absf(motion.axis_value) >= actions.stick_deadzone:
			mouse_aims = false
			pad_last = true


func _aim() -> Vector2:
	var stick: Vector2 = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if stick.length() >= actions.stick_deadzone:
		if assist != null:
			var targets: Array[RangeTarget] = aim_targets.call()
			var at: Vector2 = aim_origin.call()
			return assist.bend(stick.normalized(), at, targets, true).normalized()
		return stick.normalized()
	var from: Vector2 = origin_px.call()
	if not mouse_aims or viewport == null or from == Vector2.INF:
		return Vector2.ZERO
	var at: Vector2 = cursor_px.call()
	var ppm: float = px_per_m.call()
	var d: Vector2 = ViewMode.shared().ground_of(at - from - aim_lift_px(ppm))
	return d.normalized() if d.length() > 4.0 else Vector2.ZERO


func _latch_wheel(event: InputEventMouseButton) -> void:
	if event == null or not event.pressed:
		return
	if (
		event.button_index != MOUSE_BUTTON_WHEEL_UP
		and event.button_index != MOUSE_BUTTON_WHEEL_DOWN
	):
		return
	for action: StringName in actions.bits:
		if event.is_action(action):
			_latched |= 1 << actions.bits[action]


## The cursor's distance from Rivet in metres while the mouse aims; with the pad, how far the right
## stick is pushed (0 with no scale or a released stick).
func _reach_m() -> float:
	var stick: Vector2 = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if stick.length() >= actions.stick_deadzone:
		return stick_reach_m(stick.length(), actions)
	var from: Vector2 = origin_px.call()
	var ppm: float = px_per_m.call()
	if not mouse_aims or viewport == null or from == Vector2.INF or ppm <= 0.0:
		return 0.0
	var at: Vector2 = cursor_px.call()
	return ViewMode.shared().ground_of(at - from).length() / ppm


## n11: the aim is measured from his gun height, not his feet: under a tilt the gun and the rounds
## ride GUN_H_M above the ground, so the cursor on a body's chest lies straight along the line.
static func aim_lift_px(ppm: float) -> Vector2:
	var view: ViewMode = ViewMode.shared()
	return Vector2(0.0, -ShotLift.GUN_H_M * ppm * view.lift_k())


## Lane gunplay: a pad throws by how far the right stick is pushed: just past the deadzone lands
## one reach step out, a full push the fixed aim_range_m lob (so a pad player who flicks the
## stick all the way throws as before). 0 when the reach bits are off.
static func stick_reach_m(deflection: float, a: PlayerActions) -> float:
	if a.aim_reach_step_m <= 0.0:
		return 0.0
	var t: float = clampf((deflection - a.stick_deadzone) / (1.0 - a.stick_deadzone), 0.0, 1.0)
	return lerpf(a.aim_reach_step_m, a.aim_range_m, t)
