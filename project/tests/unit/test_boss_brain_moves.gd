extends GutTest
## --boss-brain: the default movement between attacks (BossBrainMoves), the read's geometry
## (BossBrain.feed) and the idle meter (BossMeter).

var _fight: BossFight
var _brain: BossBrain
var _table: BossBrainTable = BossBrainTable.shipped()


func before_each() -> void:
	_enter(&"king", 2)


func _enter(boss: StringName, phase: int) -> void:
	var spec: BossSpec = BossSpec.shipped(boss)
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start(phase)
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"boss_brain_test"))
	_fight.brain = _brain


func _far() -> BossRead:
	var r: BossRead = BossRead.new()
	r.dist = _table.when["kite_min_m"] + 1.0
	r.rel = Vector2(r.dist, 0.0)
	return r


func _teach(read: BossRead, ticks: int) -> void:
	for i: int in ticks:
		_brain.habits.step(read)


func _only(attacks: Array[StringName]) -> void:
	_fight.spec.phases[_fight.phase].attacks = attacks


func test_the_default_movement_dashes_at_a_far_rivet() -> void:
	_fight.moves = BossMoves.new()
	_fight.body.pos = Vector2.ZERO
	_only([])
	var dash: Dictionary = _fight.spec.brain["dash"]
	var mps: float = dash["mps"]
	var when_m: float = dash["when_m"]
	var at: Vector2 = Vector2(when_m + 4.0, 0.0)
	@warning_ignore("return_value_discarded")
	_fight.step(1, at, 0.5)
	assert_true(_brain.mover.dashing())
	assert_eq(_brain.mover.dashes, 1)
	var before: float = _fight.body.pos.x
	@warning_ignore("return_value_discarded")
	_fight.step(2, at, 0.5)
	assert_almost_eq(_fight.body.pos.x - before, mps * SimClock.TICK_DT, 0.001)
	assert_gt(mps, _fight.spec.move_mps * 3.0, "a dash, not a walk")
	assert_eq(_fight.body.facing, Vector2.RIGHT, "it faces Rivet")


func test_a_boss_without_a_brain_block_walks_as_today() -> void:
	_enter(&"king_gang", 0)  # servo gained a brain block on the boss-duels night
	assert_true(_fight.spec.brain.is_empty())
	_fight.moves = BossMoves.new()
	_only([])
	var before: Vector2 = _fight.body.pos
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(30, 0), 0.5)
	var walked: float = _fight.body.pos.distance_to(before)
	assert_almost_eq(walked, _fight.spec.move_mps * SimClock.TICK_DT, 0.001)


func test_the_read_knows_where_rivet_is_going() -> void:
	_fight.body.pos = Vector2.ZERO
	_fight.body.facing = Vector2.RIGHT
	_brain.feed(_fight, Vector2(10, 0))
	_brain.feed(_fight, Vector2(10, 0) + Vector2(-0.1, 0.1))
	var s: BossRead = _brain.seen
	assert_almost_eq(s.closing, 0.1 / SimClock.TICK_DT, 0.1)
	assert_gt(s.orbit_dps, 0.0)
	assert_false(s.behind)
	_fight.body.facing = Vector2.LEFT
	_brain.feed(_fight, Vector2(10, 0))
	assert_true(_brain.seen.behind)


func test_the_meter_counts_the_longest_calm_run() -> void:
	var meter: BossMeter = BossMeter.new()
	var r: Fighter = Fighter.make(Fighter.Kind.RIVET, 1, Vector2(_table.far_m + 5.0, 0), 100.0)
	for i: int in 7:
		meter.step(_fight, r)
	_fight.state = BossFight.State.WINDUP
	meter.step(_fight, r)
	_fight.state = BossFight.State.IDLE
	for i: int in 3:
		meter.step(_fight, r)
	var t: Dictionary = meter.telemetry(_brain)
	var longest: int = t["idle_longest"]
	var far: float = t["far_share"]
	var off: Dictionary = meter.telemetry(null)
	assert_eq(longest, 7)
	assert_eq(far, 1.0)
	var on: bool = t["on"]
	var was_off: bool = not off["on"]
	assert_true(on and t.has("picks_by_habit") and t.has("habit_peaks"))
	assert_true(was_off and not off.has("picks_by_habit"))


func test_idle_stretches_do_not_join_across_a_break() -> void:
	var meter: BossMeter = BossMeter.new()
	var r: Fighter = Fighter.make(Fighter.Kind.RIVET, 1, Vector2(_table.far_m + 5.0, 0), 100.0)
	for i: int in 5:
		meter.step(_fight, r)
	_fight.state = BossFight.State.DOWN
	meter.step(_fight, r)
	_fight.state = BossFight.State.IDLE
	for i: int in 5:
		meter.step(_fight, r)
	var t: Dictionary = meter.telemetry(_brain)
	var longest: int = t["idle_longest"]
	var feel: Dictionary = t["feel"]
	var hist: Array = feel["dead_hist"]
	assert_eq(longest, 5, "5 + 5 across a break is not 10")
	var short: int = hist[0]
	assert_eq(short, 2, "two stretches, both under half a second")
