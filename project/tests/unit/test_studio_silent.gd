extends GutTest

const PILOT := preload("res://dev/field/silent/pilot.gd")


func test_last_seen_point_is_not_a_live_beacon() -> void:
	var s := SilentRun06.new()
	var a: SilentWarden06 = s.watch.guards[0]
	var b: SilentWarden06 = s.watch.guards[1]
	var radio: SilentDispatch06 = s.watch.dispatch
	a.at = Vector2(.53, 3.)
	b.at = Vector2(1.43, 4.)
	a.sees = true
	a.certainty = .35
	var point := Vector2(.6, 1.8)
	radio.observe(s.roof, s.watch.guards, point)
	assert_eq(radio.relays, 0)
	a.certainty = .71
	radio.observe(s.roof, s.watch.guards, point)
	assert_eq(radio.relays, 1)
	assert_eq(radio.responder, 1)
	assert_eq(b.mode, SilentWarden06.Mode.LISTEN)
	a.sees = false
	for i: int in 190:
		radio.observe(s.roof, s.watch.guards, Vector2(6., 1.))
	assert_eq(radio.shared, point)
	assert_eq(radio.shared_for, 0)
	s.watch.prepare(s.roofs[1])
	assert_false(radio.shared.is_finite())


func test_repeat_lure_assigns_only_an_available_porter() -> void:
	var s := SilentRun06.new()
	var radio: SilentDispatch06 = s.watch.dispatch
	var guards: Array[SilentWarden06] = s.watch.guards
	var p := Vector2(.81, 3.27)
	guards[0].at = p + Vector2.UP
	guards[1].at = p + Vector2.RIGHT * 2.
	assert_eq(radio.choose(guards, p, 6.), -1)
	assert_eq(radio.choose(guards, p + Vector2.DOWN * .08, 6.), 0)
	guards[0].sees = true
	assert_eq(radio.choose(guards, p, 6.), 1)
	guards[1].scrapped = true
	assert_eq(radio.choose(guards, p, 6.), -2)
	radio.reset()
	assert_eq(radio.choose(guards, p, 6.), -1)


func test_release_on_the_last_tick_cancels_the_press() -> void:
	var s := SilentRun06.new()
	var cmd := SilentIntent06.new()
	s.sector = 2
	s.roof = s.roofs[2]
	s.watch.prepare(s.roof)
	s.runner.spawn(s.roof.marks[1].at)
	s.operating = 1
	s.press = s.roof.marks[1].duration - 1
	for i: int in 50:
		s.recall.charge(true)
	s.advance(cmd)
	assert_true(s.relayed)
	assert_eq(s.recall.target, -1)
	assert_eq(s.watch.disabled, 504)


func test_both_terminal_choices_are_viable_and_have_distinct_costs() -> void:
	for scrap: bool in [true, false]:
		var s := SilentRun06.new()
		var pilot := PILOT.new()
		var impacts: int = 0
		while s.tick < 6200 and s.outcome.is_empty():
			var cmd: SilentIntent06 = pilot.read(s)
			if s.sector == 2 and s.operating == 1:
				cmd.quick = scrap
			s.advance(cmd)
			if s.sound == &"impact_wreck_thud":
				impacts += 1
			if s.recall.age == 0:
				assert_eq(s.watch.disabled, 283)
		assert_true(s.relayed)
		assert_eq(s.outcome, &"win")
		assert_gte(s.tick, 3600)
		assert_eq(impacts, 1 if scrap else 0)
		assert_eq(s.recall.target >= 0, scrap)
		if scrap:
			var porter: SilentWarden06 = s.watch.guards[s.recall.target]
			assert_eq(porter.at, s.recall.point)
			assert_false(porter.sees)
			assert_false(porter.listen(s.roof, s.runner.at, true))
