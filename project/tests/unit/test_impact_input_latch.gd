extends GutTest
## n39 impact: a hit-stop holds the sim (no tick is sampled), so a tap that starts and ends inside
## it was lost. With --impact, LiveInput latches a press on the frame it begins and the next
## sampled tick carries it once. Off, the base's polling is unchanged.

const AXES: Array[StringName] = [
	&"move_left",
	&"move_right",
	&"move_up",
	&"move_down",
	&"aim_left",
	&"aim_right",
	&"aim_up",
	&"aim_down",
]

var _action: StringName = &""
var _added: Array[StringName] = []


func before_each() -> void:
	_action = &""


func after_each() -> void:
	ImpactFlag.mode = &""
	if _action != &"":
		Input.action_release(_action)
	for action: StringName in _added:
		InputMap.erase_action(action)
	_added.clear()


func _live() -> LiveInput:
	var live: LiveInput = LiveInput.new(PlayerActions.shipped())
	for action: StringName in live.actions.bits:
		var bit: int = 1 << live.actions.bits[action]
		if live.actions.live_mask & bit != 0:
			_action = action
			break
	var rows: Array[StringName] = AXES.duplicate()
	rows.append_array(live.actions.bits.keys())
	for action: StringName in rows:  # the game's map rows, taken back in after_each
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			_added.append(action)
	return live


func _has(live: LiveInput, input: TickInput) -> bool:
	return input.buttons & (1 << live.actions.bits[_action]) != 0


func test_a_tap_inside_a_hold_rides_the_next_tick_once() -> void:
	ImpactFlag.mode = &"on"
	var live: LiveInput = _live()
	assert_ne(_action, &"", "an action with a live bit")
	Input.action_press(_action)
	live.latch_presses()  # the frame the press began: the sim is held, nothing is sampled
	Input.action_release(_action)
	live.latch_presses()  # more held frames
	assert_true(_has(live, live.sample(10)), "the hold ends: the tap is there")
	assert_false(_has(live, live.sample(11)), "once")


func test_a_closed_input_drops_the_latch() -> void:
	ImpactFlag.mode = &"on"
	var live: LiveInput = _live()
	Input.action_press(_action)
	live.latch_presses()
	Input.action_release(_action)
	live.enabled = false  # a menu opened
	live.latch_presses()
	live.enabled = true
	assert_false(_has(live, live.sample(10)))


func test_the_impact_layer_latches_the_newest_live_input_and_only_with_the_flag() -> void:
	ImpactFlag.mode = &"off"
	var base: LiveInput = _live()
	Input.action_press(_action)
	LiveInput.latch_latest()  # off: this input never registered, nothing is latched
	Input.action_release(_action)
	assert_false(_has(base, base.sample(5)), "the base's polling, unchanged")
	ImpactFlag.mode = &"on"
	var live: LiveInput = _live()
	Input.action_press(_action)
	LiveInput.latch_latest()
	Input.action_release(_action)
	assert_true(_has(live, live.sample(5)))
