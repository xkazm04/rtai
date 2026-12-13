extends GutTest
## n39: the one definition of a perfect defence (Perfect, PerfectTiming, perfect.json).


func _steps(t: PerfectTiming, up: bool, ticks: int) -> void:
	for i: int in ticks:
		t.step(up)


## A guard that was down long enough, then raised: the ticks of that raise that are perfect.
func _perfect_ticks(t: PerfectTiming, held: int) -> int:
	var seen: int = 0
	for i: int in held:
		t.step(true)
		seen += int(Perfect.parry(t))
	return seen


func test_the_one_function_counts_the_first_ticks() -> void:
	var row: Perfect = Perfect.row()
	assert_true(Perfect.timed(Perfect.PARRY, 0), "the tick the guard came up")
	assert_true(Perfect.timed(Perfect.PARRY, row.parry_ticks - 1))
	assert_false(Perfect.timed(Perfect.PARRY, row.parry_ticks))
	assert_false(Perfect.timed(Perfect.PARRY, -1), "nothing armed")
	assert_true(Perfect.timed(Perfect.DODGE, row.dodge_ticks - 1))
	assert_false(Perfect.timed(Perfect.DODGE, row.dodge_ticks))
	assert_false(Perfect.parry(null))
	assert_false(Perfect.dodge(null))


func test_a_fresh_raise_is_perfect_for_its_first_ticks_only() -> void:
	var t: PerfectTiming = PerfectTiming.new()
	assert_eq(_perfect_ticks(t, 30), Perfect.row().parry_ticks)
	assert_false(Perfect.parry(t), "a held guard is a block")
	assert_false(t.land(), "the block it turns is no perfect parry")
	_steps(t, false, Perfect.row().rearm_ticks)
	assert_eq(_perfect_ticks(t, 30), Perfect.row().parry_ticks, "and again after the rearm")


func test_a_whiff_doubles_the_wait_until_the_guard_turns_something() -> void:
	var row: Perfect = Perfect.row()
	var t: PerfectTiming = PerfectTiming.new()
	_steps(t, true, 3)  # a fresh raise that meets nothing
	_steps(t, false, row.rearm_ticks)
	assert_eq(_perfect_ticks(t, 3), 0, "the usual wait is not enough after a whiff")
	_steps(t, false, row.rearm_ticks * 2)
	assert_eq(_perfect_ticks(t, 3), 3, "twice the wait is")
	_steps(t, false, row.rearm_ticks * 2)
	assert_eq(_perfect_ticks(t, 3), 0, "a second whiff doubled it again")
	_steps(t, false, row.whiff_max_ticks)
	assert_eq(_perfect_ticks(t, 1), 1, "fresh at the cap")
	assert_true(t.land(), "and a parry that lands")
	_steps(t, false, row.rearm_ticks)
	assert_eq(_perfect_ticks(t, 1), 1, "puts the wait back")


func test_one_tick_short_of_the_rearm_never_arms() -> void:
	var t: PerfectTiming = PerfectTiming.new()
	_steps(t, true, 10)
	_steps(t, false, Perfect.row().rearm_ticks - 1)
	assert_eq(_perfect_ticks(t, 10), 0)


func test_mashing_and_tapping_never_qualify() -> void:
	var edge: Vector2i = Vector2i(Perfect.row().parry_ticks, Perfect.row().rearm_ticks)
	for period: Vector2i in [Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 20), edge]:
		var t: PerfectTiming = PerfectTiming.new()
		_steps(t, true, 6)  # the first raise of a fight is fresh; it is spent here
		var seen: int = 0
		for i: int in 40:
			_steps(t, false, period.y)
			seen += _perfect_ticks(t, period.x)
		assert_eq(seen, 0, "up %d / down %d" % [period.x, period.y])


func test_one_raise_gives_one_perfect_parry_and_nothing_waives_the_wait() -> void:
	var t: PerfectTiming = PerfectTiming.new()
	t.step(true)
	assert_true(t.land())
	assert_true(t.land(), "a second blow of the same tick shares it")
	assert_eq(t.landed, 1)
	t.step(true)
	assert_false(t.land(), "the raise is spent")
	t.step(false)
	t.step(true)
	assert_false(t.land(), "a landed parry does not arm the next raise")
	assert_eq(t.landed, 1)


func test_a_broken_guard_coming_back_is_not_a_parry() -> void:
	var guard: PlayerGuard = PlayerGuard.new()
	guard.strain(100000.0, false)
	assert_true(guard.broken())
	var perfect: int = 0
	for i: int in 600:
		guard.step(true, true)
		perfect += int(Perfect.parry(guard.perfect))
	assert_true(guard.up(), "the held guard came back")
	assert_eq(perfect, 0)
	for i: int in Perfect.row().rearm_ticks:
		guard.step(false, true)
	guard.step(true, true)
	assert_true(Perfect.parry(guard.perfect), "the raise after that one is fresh again")


func test_the_guard_counts_what_it_turns() -> void:
	var guard: PlayerGuard = PlayerGuard.new()
	guard.step(true, true)
	guard.strain(0.0, true)
	assert_eq(guard.perfect.landed, 1)
	for i: int in 10:
		guard.step(true, true)
	guard.strain(0.0, true)
	assert_eq(guard.perfect.landed, 1, "the tenth tick of a held guard")
	assert_eq(guard.turned(), 2)


func test_a_timed_parry_shares_the_guards_timing_and_a_lone_one_keeps_its_own() -> void:
	var guard: PlayerGuard = PlayerGuard.new()
	guard.parry = ParryTiming.new(StanceTable.shipped())
	assert_same(guard.parry.perfect, guard.perfect)
	guard.step(true, true)
	guard.parry.landed()
	assert_eq(guard.perfect.landed, 1, "a parry that lands is counted like any turned contact")
	assert_eq(guard.turned(), 1, "and the squad's answer sees it")
	var lone: ParryTiming = ParryTiming.new(StanceTable.shipped())
	lone.step(true)
	assert_true(Perfect.parry(lone.perfect))


func test_the_roll_is_perfect_in_its_first_invulnerable_ticks() -> void:
	var actions: PlayerActions = PlayerActions.shipped()
	var motion: PlayerMotion = PlayerMotion.new()
	var c: PlayerCommand = PlayerCommand.new()
	c.pressed = 1 << actions.bit(&"roll")
	c.move = Vector2.RIGHT
	var perfect: int = 0
	var safe: int = 0
	for i: int in motion.roll_ticks:
		@warning_ignore("return_value_discarded")
		motion.step(c, 5.0, actions)
		c.pressed = 0
		perfect += int(Perfect.dodge(motion))
		safe += int(motion.invulnerable())
	assert_eq(perfect, Perfect.row().dodge_ticks)
	assert_eq(safe, motion.iframe_to - motion.iframe_from + 1, "the rest only keep him safe")


func test_the_other_tables_mirror_the_row() -> void:
	var row: Perfect = Perfect.row()
	var bosses: BossDefenceTable = BossDefenceTable.shipped()
	for id: StringName in BossDefenceTable.IDS:
		assert_eq(bosses.rows[id].parry_ticks, row.parry_ticks, "boss_defence.json %s" % id)
		assert_eq(bosses.rows[id].dodge_ticks, row.dodge_ticks, "boss_defence.json %s" % id)
	var souls: SoulsN39 = SoulsN39.shipped()
	assert_eq(souls.answer_window_ticks, row.parry_ticks, "ghost_n39.json answer")
	assert_eq(souls.answer_rearm_ticks, row.rearm_ticks, "ghost_n39.json answer")


func test_the_timing_is_hashed_only_once_the_sim_asked() -> void:
	var guard: PlayerGuard = PlayerGuard.new()
	guard.step(true, true)
	guard.strain(0.0, true)
	var before: StreamPeerBuffer = StreamPeerBuffer.new()
	guard.write_state(before)
	var base: PlayerGuard = PlayerGuard.new()
	base.step(true, true)
	base.strain(0.0, true)
	@warning_ignore("return_value_discarded")
	base.perfect.asked()
	var after: StreamPeerBuffer = StreamPeerBuffer.new()
	base.write_state(after)
	assert_eq(after.get_size() - before.get_size(), 29, "seven ints and a byte, once asked")
