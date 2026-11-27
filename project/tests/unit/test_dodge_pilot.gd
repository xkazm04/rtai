extends GutTest


func _pilot() -> DodgePilot:
	var p: DodgePilot = DodgePilot.new()
	p.target = Vector2(5, 0)
	p.aim = Vector2(-1, 0)
	return p


func test_walks_in_then_stands() -> void:
	var p: DodgePilot = _pilot()
	assert_eq(p.plan(Vector2.ZERO), Vector2.RIGHT)
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)


func test_dodge_waits_for_the_react_window() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS + 1
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)
	assert_eq(p.dodges, 0)


func test_dodge_goes_sideways_for_dodge_ticks_then_back_in() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS
	var first: Vector2 = p.plan(Vector2(4, 0))
	assert_almost_eq(absf(first.y), 1.0, 0.001)
	assert_almost_eq(first.x, 0.0, 0.001)
	p.swing_left = 0
	for i: int in DodgePilot.DODGE_TICKS - 1:
		assert_eq(p.plan(Vector2(4, 0)), first)
	assert_eq(p.dodges, 1)
	assert_eq(p.plan(Vector2(4, 3)).x > 0.0, true)


func _fighter(id: int, left: int, hp: float, x: float) -> Fighter:
	var f: Fighter = Fighter.make(Fighter.Kind.RIVET, id, Vector2(x, 0.0), hp)
	f.swing_left = left
	return f


func _run(log: SwingLog, lefts: Array[int], hps: Array[float], dodge_at: int) -> void:
	for i: int in lefts.size():
		var foe: Fighter = _fighter(7, lefts[i], 5.0, 0.0)
		@warning_ignore("return_value_discarded")
		log.step(100 + i, foe, _fighter(1, 0, hps[i], 1.5), dodge_at)


func test_swing_log_row_on_the_strike_tick_with_a_hit() -> void:
	var log: SwingLog = SwingLog.new()
	_run(log, [0, 3, 2, 1, 0], [10.0, 10.0, 10.0, 10.0, 8.0], 101)
	assert_eq(log.rows.size(), 1)
	assert_eq(log.rows[0], "swing foe=7 start=101 strike=104 dodge=101 dist=1.50 hit=1")


func test_swing_log_miss_and_no_dodge_in_this_swing() -> void:
	var log: SwingLog = SwingLog.new()
	_run(log, [0, 2, 1, 0], [10.0, 10.0, 10.0, 10.0], 50)
	assert_eq(log.rows[0], "swing foe=7 start=101 strike=103 dodge=-1 dist=1.50 hit=0")


func test_swing_log_ignores_idle_ticks() -> void:
	var log: SwingLog = SwingLog.new()
	_run(log, [0, 0, 0], [10.0, 9.0, 8.0], -1)
	assert_eq(log.rows.size(), 0)
