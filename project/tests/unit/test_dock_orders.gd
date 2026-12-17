extends GutTest

const Commands = preload("res://dev/field/dock/input.gd")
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
		&"card_reroll",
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
			_click(ui, &"guard", Vector2(586, 242))
		elif t == 1360:
			_click(ui, &"fire", ui.ALL.get_center())
			_click(ui, &"guard", s.units[1].center())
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


func test_selected_portrait_can_pick_one_or_a_whole_class_without_starting() -> void:
	var ui := Commands.new()
	var s := DockFront08.new()
	assert_eq(ui.picked(s, ui.portrait(0)), 3)
	assert_eq(ui.picked(s, ui.portrait(7)), -1)
	_click(ui, &"guard", ui.portrait(0))
	ui.advance(s)
	assert_eq(s.ops.group(s).size(), 6)
	var scout := s.ops.group(s)[4]
	_click(ui, &"fire", ui.portrait(4))
	ui.advance(s)
	assert_eq(s.ops.group(s), [scout])
	assert_false(ui.launched)
	assert_eq(s.order_count, 0)
	scout.hp = 0
	assert_eq(ui.picked(s, ui.portrait(0)), -1)


func test_waypoint_modifier_is_sampled_with_the_order_event() -> void:
	for key: StringName in [&"dash", &"card_reroll"]:
		var ui := Commands.new()
		var s := DockFront08.new()
		s.ops.select_one(s, 3)
		_click(ui, &"guard", Vector2(457, 216))
		Input.action_press(key)
		_click(ui, &"guard", Vector2(540, 323))
		Input.action_release(key)
		ui.advance(s)
		assert_eq(s.units[3].queued.size(), 1)
		assert_lt(s.units[3].goal.distance_to(Vector2(457, 216)), 14.)
		_click(ui, &"guard", Vector2(643, 367))
		ui.advance(s)
		assert_true(s.units[3].queued.is_empty())
		assert_eq(s.order_count, 3)


func test_invalid_or_cancelled_flag_preserves_rally_and_double_forge_resets() -> void:
	var ui := Commands.new()
	var s := DockFront08.new()
	var factory: Vector2 = s.units[0].at
	var south := DockLanes08.PUMPS[1]
	_click(ui, &"fire", s.units[0].center())
	_click(ui, &"fire", south)
	_click(ui, &"fire", factory)
	_click(ui, &"fire", s.units[2].at)
	ui.advance(s)
	assert_eq(s.ops.armed, DockOrders08.Card.RALLY)
	assert_eq(s.banner, &"DOCK__BLOCKED")
	assert_eq(s.ops.forge.flag, s.ops.forge.target(south))
	_click(ui, &"guard", south)
	ui.advance(s)
	assert_eq(s.ops.armed, -1)
	assert_eq(s.ops.forge.flag, s.ops.forge.target(south))
	_click(ui, &"fire", factory)
	_click(ui, &"fire", factory)
	ui.advance(s)
	assert_false(s.ops.forge.flag.is_finite())
	assert_eq(s.order_count, 0)
	assert_eq(s.money, 125)
	assert_false(ui.launched)
