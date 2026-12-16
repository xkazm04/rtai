extends GutTest

const Relay = preload("res://dev/field/relay/run.gd")
const Rewind = preload("res://dev/field/relay/rewind.gd")
const Operator = preload("res://dev/field/relay/pilot.gd")
const RelayInput = preload("res://dev/field/relay/command.gd")


func test_relay_requires_tracking_and_steering() -> void:
	var runner := Relay.new()
	var cmd := RelayInput.new()
	cmd.pulse = true
	for tick: int in 6000:
		runner.advance(cmd)
		if not runner.outcome.is_empty():
			break
	assert_eq(runner.outcome, &"loss")
	assert_lt(runner.tagged, Relay.Route.NEED)


func test_relay_recovers_the_actual_core_in_a_minute_of_play() -> void:
	var runner := Relay.new()
	var cmd := RelayInput.new()
	var pilot := Operator.new()
	while runner.outcome.is_empty() and runner.tick < 6000:
		pilot.steer(runner, cmd)
		runner.advance(cmd)
	assert_eq(runner.outcome, &"win")
	assert_gte(runner.tick, 3600)
	assert_gte(runner.tagged, Relay.Route.NEED)
	assert_eq(runner.link.progress, Relay.Retrieval.TICKS)
	assert_gt(runner.opened, 0)
	assert_gt(runner.leaps, 0)


func test_rewind_only_grants_one_bonus_and_an_early_press_locks_out_mashing() -> void:
	var runner := Relay.new()
	var cmd := RelayInput.new()
	runner.cells = 0
	runner.vent = Rewind.START + 1
	cmd.wind = true
	runner.advance(cmd)
	runner.advance(cmd)
	assert_eq(runner.cells, 0)
	assert_false(runner.rewind.armed)
	runner.rewind.spend(false)
	runner.vent = Rewind.END
	runner.advance(cmd)
	assert_eq(runner.cells, Relay.CELLS)
	assert_true(runner.rewind.armed)
	runner.rewind.spend(false)
	assert_true(runner.rewind.amplified)
	runner.rewind.spend(false)
	assert_false(runner.rewind.amplified)


func test_last_exit_idle_exhausts_the_pursuit_gap() -> void:
	var chase := ExitChase04.new()
	var outcome: StringName
	while outcome.is_empty() and chase.tick < ExitChase04.TIME:
		outcome = chase.advance(Vector3.ZERO)
	assert_eq(outcome, &"loss")
	assert_gt(chase.truck - chase.s, ExitChase04.LOST)


func test_last_exit_skilled_route_earns_both_finish_conditions() -> void:
	var chase := ExitChase04.new()
	var outcome: StringName
	while outcome.is_empty() and chase.tick < ExitChase04.TIME:
		outcome = chase.advance(chase.pilot())
	assert_eq(outcome, &"win")
	assert_gte(chase.tick, 3600)
	assert_gte(chase.s, ExitRoad04.FINISH)
	assert_lte(chase.truck - chase.s, ExitChase04.TAIL)
	assert_gte(chase.collected, ExitChase04.PACKETS)
	assert_gt(chase.jumps, 0)
	assert_gt(chase.boosts, 0)
