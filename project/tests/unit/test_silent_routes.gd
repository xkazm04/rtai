extends GutTest

const PILOT := preload("res://dev/field/silent/pilot.gd")


func test_pilot_receipt_includes_a_trade_and_two_attack_types() -> void:
	var s := SilentRun06.new()
	var pilot := PILOT.new()
	while s.tick < 6200 and s.outcome.is_empty():
		s.advance(pilot.read(s))
	assert_eq(s.outcome, &"win")
	assert_gt(s.orders.received, 0)
	assert_gt(s.orders.counters, 0)
	assert_gt(s.orders.shots, 1)
	assert_gt(s.orders.strikes, 0)
	assert_gt(s.orders.hp, 0)
	assert_gt(s.orders.turn, 10)
	assert_gte(s.tick, 3600)


func test_the_duct_and_two_decoys_can_keep_every_porter_alive_and_unaware() -> void:
	var s := SilentRun06.new()
	var path: Array[Variant] = [1, 0, 1, Vector2(-2., -3.48), 2, Vector2(5.3, -4.4), 0]
	for step: Variant in path:
		var cmd := SilentIntent06.new()
		if step is int:
			cmd.request = step
		else:
			cmd.ping = true
			cmd.lure_at = step
		s.advance(cmd)
		for i: int in 1800:
			var ready: bool = not s.orders.busy() and s.orders.available > .001
			var done: bool = s.operating < 0 and s.runner.target < 0 and s.runner.route.is_empty()
			if (ready and done) or not s.outcome.is_empty():
				break
			s.advance(SilentIntent06.new())
	assert_eq(s.outcome, &"win")
	assert_true(s.via_vent)
	assert_eq(s.papers, 2)
	assert_false(s.relayed)
	assert_eq(s.orders.shots, 0)
	assert_eq(s.orders.victims, 0)
	assert_eq(s.watch.shouts, 2)
	assert_eq(s.watch.reports, 0)
	assert_eq(s.scanned, 0)
	assert_eq(s.orders.hp, s.orders.MAX_HP)


func test_an_enemy_phase_can_cancel_the_next_leg_without_reversing_travel() -> void:
	var s := SilentRun06.new()
	var cmd := SilentIntent06.new()
	cmd.request = 0
	s.advance(cmd)
	cmd.request = -1
	for tick: int in 125:
		s.advance(cmd)
	assert_gt(s.orders.patrol, 0)
	assert_eq(s.runner.target, 0)
	var halted: Vector2 = s.runner.at
	cmd.stop = true
	s.advance(cmd)
	cmd.stop = false
	for tick: int in 112:
		s.advance(cmd)
	assert_eq(s.orders.patrol, 0)
	assert_eq(s.runner.target, -1)
	assert_eq(s.runner.at, halted)
	assert_eq(s.orders.available, s.orders.STEP * 2.)


func test_survey_predicts_actual_patrol_with_no_clock_or_route_mutation() -> void:
	var shooting: int = 0
	var safe: int = 0
	for tick: int in _decisions():
		var s := SilentRun06.new()
		var pilot := PILOT.new()
		for i: int in tick:
			s.advance(pilot.read(s))
		assert_false(s.orders.busy())
		var map := preload("res://dev/field/silent/future.gd").new()
		var old: Dictionary = s.report()
		var observer: SilentWarden06 = s.watch.guards[0]
		var route: PackedVector2Array = observer._walk.duplicate()
		map.wait_here(s)
		assert_eq(old, s.report())
		assert_eq(route, observer._walk)
		assert_eq(tick, s.tick)
		shooting += int(map.gun >= 0)
		safe += int(not map.spotted)
		var hp: int = s.orders.hp
		var seen: int = s.scanned
		var alarms: int = s.watch.reports
		var cmd := SilentIntent06.new()
		cmd.end_turn = true
		s.advance(cmd)
		cmd.end_turn = false
		while s.orders.patrol and s.outcome.is_empty():
			s.advance(cmd)
		assert_eq(map.lost, s.outcome == &"loss")
		assert_eq(map.spotted, s.scanned > seen)
		assert_eq(map.report, s.watch.reports > alarms)
		assert_eq(map.harm, hp - s.orders.hp)
		if not map.lost:
			for i: int in map.paths.size():
				assert_eq(map.paths[i][-1], s.watch.guards[i].at)
	assert_gt(shooting, 0)
	assert_gt(safe, 0)


func _decisions() -> Array[int]:
	var points: Array[int] = []
	var s := SilentRun06.new()
	var pilot := PILOT.new()
	while s.outcome.is_empty() and s.tick < 6200:
		var cmd: SilentIntent06 = pilot.read(s)
		if cmd.fire or cmd.ping or cmd.ambush or cmd.end_turn or cmd.request >= 0:
			points.append(s.tick)
		s.advance(cmd)
	return points


func test_previewing_a_decoy_does_not_consume_first_or_repeated_contact() -> void:
	var s := SilentRun06.new()
	var w: SilentWatch06 = s.watch
	var p: Vector2 = w.guards[0].at
	var radio: SilentDispatch06 = w.dispatch
	assert_eq(radio.prediction(w.guards, p, w.AUDIBLE), -1)
	assert_eq(radio.prediction(w.guards, p, w.AUDIBLE), -1)
	assert_eq(radio.choose(w.guards, p, w.AUDIBLE), -1)
	var response: int = radio.prediction(w.guards, p, w.AUDIBLE)
	assert_eq(response, 0)
	assert_eq(radio.repeats, 0)
	assert_eq(radio.choose(w.guards, p, w.AUDIBLE), response)
	assert_eq(radio.repeats, 1)
