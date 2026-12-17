extends GutTest
## Steering and contact outcomes run in the same fixed tick for both drivers.
const GAME := preload("res://dev/field/exit/game.gd")

var _temporary: Array[StringName] = []


func _bind_controls() -> void:
	var actions := PlayerActions.shipped(true)
	var controls: Array[StringName] = [
		&"move_left",
		&"move_right",
		&"move_up",
		&"move_down",
		&"fire",
		&"guard",
		&"handbrake",
		&"interact",
		&"melee"
	]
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


func test_driver_can_scatter_a_group_with_the_horn_once_per_charge() -> void:
	var race := ExitChase04.new()
	var crowd := race.crowd
	crowd.step(race, true)
	assert_eq(crowd.horns, 1)
	assert_eq(crowd.horn, crowd.RELOAD)
	assert_gt(crowd.count, 2)
	assert_gt(absf(crowd.flee[0]), 6.)
	for i: int in crowd.RELOAD - 1:
		crowd.step(race, true)
	assert_eq(crowd.horns, 1)
	crowd.step(race, true)
	assert_eq(crowd.horns, 2)


func test_contact_consumes_boost_and_one_impact_sends_the_performer_flying() -> void:
	var race := _crossing(.17)
	var speed: float = race.speed
	race.dash = 60
	race.charge = .77
	race.crowd.step(race)
	assert_eq(race.crowd.hits, 1)
	assert_eq(race.dash, 0)
	assert_eq(race.charge, .0)
	assert_lt(race.speed, speed)
	for i: int in 18:
		race.crowd.step(race)
	assert_eq(race.crowd.hits, 1)
	assert_gt(race.crowd.height[0], 1.5)
	assert_gt(race.crowd.s[0], race.s + 7.)


func test_a_wheel_strike_stays_low_and_a_jump_clears_the_group() -> void:
	var race := _crossing(1.37)
	race.crowd.step(race)
	assert_eq(race.crowd.crushed, 1)
	for i: int in 7:
		race.crowd.step(race)
	assert_lt(race.crowd.height[0], -.57)
	var jump := _crossing(.0)
	jump.lift = 1.94
	jump.crowd.step(jump)
	assert_eq(jump.crowd.hits, 0)


func test_other_road_and_rivals_do_not_charge_the_player_for_a_hit() -> void:
	var race := _crossing(.07)
	var speed: float = race.speed
	race.crowd.route[0] = 1
	race.crowd.step(race)
	assert_eq(race.crowd.hits, 0)
	race.crowd.route[0] = 0
	race.crowd.s[0] = race.rivals.pink + .63
	race.crowd.x[0] = race.rivals.lane(0)
	race.crowd.step(race)
	assert_eq(race.crowd.rival_hits, 1)
	assert_eq(race.crowd.hits, 0)
	assert_eq(race.speed, speed)


func test_side_contact_sets_one_spinout_and_leaves_a_clear_lane() -> void:
	var race := ExitChase04.new()
	race.x = race.rivals.lane(0) - .44
	race.s = race.rivals.pink
	race.rivals.step(race)
	assert_eq(race.rivals.spinouts, 1)
	assert_eq(race.contact, &"rival")
	for i: int in 18:
		race.rivals.step(race)
	assert_eq(race.rivals.spinouts, 1)
	assert_gt(race.rivals.lane(0), race.x + 2.6)


func test_runner_up_needs_the_entire_bribe_to_buy_the_finish() -> void:
	for count: int in [ExitChase04.PACKETS - 1, ExitChase04.PACKETS]:
		var race := ExitChase04.new()
		race.s = ExitRoad04.FINISH - .22
		race.freight.next = race.freight.items.size()
		race.rivals.cyan = ExitRoad04.FINISH + 12.
		race.collected = count
		var outcome: StringName = race.advance(Vector3.ZERO)
		assert_eq(outcome, &"win" if count == race.PACKETS else &"loss")
		assert_eq(race.rivals.place, 2)


func test_pilot_gets_multiple_overtakes_and_crowd_reacts_on_both_sides() -> void:
	var race := ExitChase04.new()
	var outcome: StringName
	while not outcome and race.tick < race.TIME:
		outcome = race.advance(race.pilot(), race.drivers.horn(race))
	assert_eq(outcome, &"win")
	assert_eq(race.rivals.place, 1)
	assert_gt(race.rivals.overtakes, 2)
	assert_gt(race.crowd.horns, 0)
	assert_gt(race.crowd.hits, 0)
	assert_gt(race.crowd.crushed, 0)
	assert_gt(race.crowd.dodges, race.crowd.hits)
	assert_gt(race.crowd.rival_hits, 0)
	assert_gt(race.slides, 3)


func test_full_lock_taps_every_nine_ticks_can_win() -> void:
	var race := ExitChase04.new()
	var result: StringName
	var command := Vector3.ZERO
	while result.is_empty() and race.tick < race.TIME:
		if race.tick % 9 == 0:
			command = race.pilot()
			command.x = signf(command.x) if absf(command.x) > .212 else 0.
		result = race.advance(command)
	assert_eq(result, &"win")
	assert_gte(race.tick, 3600)


func test_glancing_fender_contact_stays_grounded_unless_boosting() -> void:
	for boost: int in [0, 60]:
		var race := ExitChase04.new()
		race.x = race.rivals.lane(0) - 2.31
		race.s = race.rivals.pink
		race.dash = boost
		race.rivals.step(race)
		assert_eq(race.rivals.spinouts, 1)
		assert_eq(race.rivals.flipped[0], boost > 0)


func test_gas_and_drift_stay_pressed_at_full_digital_lock() -> void:
	_bind_controls()
	var keys: Array[StringName] = [&"move_left", &"move_up", &"handbrake"]
	for key: StringName in keys:
		Input.action_press(key)
	var cmd: Vector3 = GAME.controls(false)
	for key: StringName in keys:
		Input.action_release(key)
	assert_eq(cmd, Vector3(-1., 1., 1.))
	assert_eq(GAME.controls(false), Vector3.ZERO)


func test_partial_stick_and_triggers_can_be_used_independently() -> void:
	_bind_controls()
	Input.action_press(&"move_right", .63)
	Input.action_press(&"fire", .84)
	var throttle: Vector3 = GAME.controls(true)
	Input.action_release(&"fire")
	Input.action_press(&"guard", .42)
	var brake: Vector3 = GAME.controls(true)
	Input.action_release(&"guard")
	Input.action_release(&"move_right")
	assert_between(throttle.x, .42, .6)
	assert_almost_eq(throttle.y, .84, .005)
	assert_almost_eq(brake.y, -.42, .005)
	assert_almost_eq(brake.x, throttle.x, .005)
	assert_eq(GAME.controls(true), Vector3.ZERO)


func _crossing(dx: float) -> ExitChase04:
	var race := ExitChase04.new()
	race.crowd.step(race)
	race.crowd.count = 1
	race.crowd.x[0] = race.x + dx
	race.crowd.s[0] = race.s + 1.732
	return race
