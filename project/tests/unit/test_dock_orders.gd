extends GutTest

const Commands = preload("res://dev/field/dock/input.gd")
const R = DockPiece08.Role
const DISPLAY := Vector2(1920, 1080)

var _temporary: Array[StringName] = []


func before_each() -> void:
	var actions := PlayerActions.shipped(true)
	var controls: Array[StringName] = [
		&"weapon_prev",
		&"menu_tab_next",
		&"weapon_next",
		&"menu_tab_prev",
		&"fire",
		&"interact",
		&"melee",
		&"guard",
		&"handbrake",
		&"dash",
		&"move_left",
		&"move_right",
		&"move_up",
		&"move_down"
	]
	controls.append_array(Commands.HOT)
	for row: Dictionary in actions.rows:
		var id := StringName(str(row.id))
		if id not in controls or InputMap.has_action(id):
			continue
		_temporary.append(id)
		InputMap.add_action(id, PlayerActions.ACTION_DEADZONE)
		for event: InputEvent in actions.events_of(row):
			InputMap.action_add_event(id, event)


func after_each() -> void:
	for id: StringName in _temporary:
		InputMap.erase_action(id)
	_temporary.clear()


func _aim(ui: Commands, position: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = position * 1.35 + Vector2(96, 0)
	ui.listen(move, DISPLAY)


func _button(ui: Commands, action: StringName, down: bool) -> void:
	var button := InputEventAction.new()
	button.action = action
	button.pressed = down
	ui.listen(button, DISPLAY)


func test_selection_and_a_move_preserve_both_points_between_ticks() -> void:
	var ui := Commands.new()
	var s := DockFront08.new()
	_aim(ui, Vector2(343, 284))
	_button(ui, &"fire", true)
	_aim(ui, Vector2(215, 136))
	_button(ui, &"fire", false)
	_aim(ui, Vector2(415, 241))
	_button(ui, &"guard", true)
	_button(ui, &"guard", false)
	_aim(ui, Vector2(800, 360))
	ui.advance(s)
	assert_true(ui.launched)
	assert_eq(s.ops.group(s).size(), 2)
	assert_eq(s.order_count, 1)
	assert_true(s.placed.is_equal_approx(Vector2(415, 241)))
	assert_eq(s.tick, 0)
	for member: DockPiece08 in s.ops.group(s):
		assert_false(member.path.is_empty())


func test_same_controller_confirm_handles_selection_purchase_and_emp() -> void:
	var s := DockFront08.new()
	var ui := Commands.new()
	s.ops.select_one(s, 3)
	for point: Vector2 in [
		ui.ALL.get_center(), ui.box(1).get_center(), ui.box(3).get_center(), s.units[1].center()
	]:
		ui.pointer = point
		_button(ui, &"interact", true)
		_button(ui, &"interact", false)
	ui.advance(s)
	assert_eq(s.ops.group(s).size(), 7)
	assert_eq(s.money, 55)
	assert_eq(s.pulses, 1)
	assert_eq(s.order_count, 0)
	assert_eq(s.battery.active(s), 0)
	assert_eq(s.bench, [1])


func test_capture_and_emp_have_independent_duration_and_mitigation() -> void:
	var s := DockFront08.new()
	assert_eq(s.battery.shell(s, 100), 18)
	s.pumps[1] = 1
	assert_eq(s.battery.shell(s, 100), 59)
	s.ops.action(s, DockOrders08.Card.EMP)
	s.ops.place(s, s.units[1].at)
	assert_eq(s.battery.shell(s, 100), 100)
	s.tick = s.units[1].stun
	assert_eq(s.battery.shell(s, 100), 59)
	s.pumps[0] = 1
	assert_eq(s.battery.shell(s, 100), 100)
	s.pumps[1] = -1
	assert_eq(s.battery.shell(s, 100), 59)


func test_one_blind_order_cannot_bypass_the_radio_garrison() -> void:
	var s := DockFront08.new()
	s.ops.all(s)
	s.ops.issue(s, s.units[1].center(), 1)
	while not s.outcome and s.tick < s.END:
		s.advance()
	assert_eq(s.outcome, &"loss")
	assert_gt(s.battery.salvos, 1)
	assert_gt(s.battery.absorbed, 0)
	assert_gt(s.units[1].hp, 0)


func test_mortar_aim_is_locked_and_capture_stops_further_fire() -> void:
	var s := DockFront08.new()
	var scout := s.put(R.SCOUT, Vector2(996, 269))
	s.tick = 100
	s.battery.guard(s)
	assert_eq(s.fire.traces.size(), 2)
	var hp := scout.hp
	scout.at += Vector2(0, 160)
	s.pumps.fill(1)
	for i: int in 228:
		s.tick += 1
		s.fire.step(s)
		s.battery.guard(s)
	assert_eq(s.battery.salvos, 2)
	assert_eq(scout.hp, hp)
	assert_true(s.fire.traces.is_empty())


func test_both_mortar_crews_belong_to_the_live_radio() -> void:
	var s := DockFront08.new()
	for i: int in 2:
		var sight := s.battery.post(s, i) - Vector2(0, 24)
		assert_eq(s.ops.pick(s, sight, false), 1)
		assert_ne(s.ops.pick(s, sight, true), 1)
	s.units[1].hp = 0
	for i: int in 2:
		var sight := s.battery.post(s, i) - Vector2(0, 24)
		assert_ne(s.ops.pick(s, sight, false), 1)
		assert_false(s.battery.live(s, i))


func _click(ui: Commands, action: StringName, p: Vector2) -> void:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventMouseButton:
			var mouse := event.duplicate() as InputEventMouseButton
			mouse.position = p * 1.35 + Vector2(96, 0)
			mouse.pressed = true
			ui.listen(mouse, DISPLAY)
			mouse.pressed = false
			ui.listen(mouse, DISPLAY)
			return
	fail_test("No mouse binding for %s" % action)


func test_northern_flank_can_win_with_mouse_alone() -> void:
	var ui := Commands.new()
	var s := DockFront08.new()
	for t: int in s.END:
		if t < 1200 and t % 199 == 0:
			_click(ui, &"fire", ui.box(0).get_center())
			_click(ui, &"fire", ui.ALL.get_center())
			# Rally on the near lip, away from the soldiers standing on the pump.
			_click(ui, &"melee", Vector2(586, 242))
		elif t == 1360:
			_click(ui, &"fire", ui.ALL.get_center())
			_click(ui, &"melee", s.units[1].center())
		elif t == 1694:
			_click(ui, &"fire", ui.box(3).get_center())
			_click(ui, &"fire", s.units[1].center())
		ui.advance(s)
		if not ui.launched:
			break
		s.advance()
		if s.outcome:
			break
	assert_true(ui.launched)
	assert_eq(s.pulses, 1)
	assert_eq(s.outcome, &"win")
	assert_gt(s.order_count, 4)
	assert_lt(s.tick, 3600)
