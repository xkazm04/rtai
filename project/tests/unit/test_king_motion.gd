extends GutTest
## n37 grounding: the King's drawn body answers his sim body (KingMotion), render only.

const DT: float = SimClock.TICK_DT


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	return f


func _kind(m: KingMotion, i: int) -> StringName:
	var kind: StringName = m.marks[i][0]
	return kind


func _run(m: KingMotion, f: BossFight, mps: Vector2, ticks: int) -> void:
	for i: int in ticks:
		f.body.pos += mps * DT
		m.step(f)


func test_standing_he_is_as_drawn() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	_run(m, f, Vector2.ZERO, 30)
	assert_eq(m.mode, KingMotion.Mode.STAND)
	assert_almost_eq(m.lean, 0.0, 0.0001)
	assert_almost_eq(m.squash, 1.0, 0.0001)
	assert_eq(m.hop_m, 0.0)
	assert_eq(m.legs_row, -1, "the walk cycle's own row")
	assert_true(m.marks.is_empty())


func test_a_walk_leans_a_little_into_its_way() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	_run(m, f, Vector2(5.0, 0.0), 60)
	assert_eq(m.mode, KingMotion.Mode.WALK)
	assert_almost_eq(rad_to_deg(m.lean), KingMotion.LEAN_WALK_DEG, 0.2, "4 degrees at 5 m/s")
	assert_eq(m.legs_row, -1)
	_run(m, f, Vector2(-5.0, 0.0), 60)
	assert_almost_eq(rad_to_deg(m.lean), -KingMotion.LEAN_WALK_DEG, 0.2, "and the other way")


func test_a_blow_while_he_walks_is_a_skid_too() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	_run(m, f, Vector2(3.0, 0.0), 10)
	assert_eq(m.mode, KingMotion.Mode.WALK)
	_run(m, f, Vector2(-12.0, 0.0), 2)  # no push-off gains 15 m/s in a tick
	assert_eq(m.mode, KingMotion.Mode.SKID)
	assert_eq(m.legs_row, 0)
	_run(m, f, Vector2(3.0, 0.0), KingMotion.KICK_TICKS + 1)
	assert_eq(m.mode, KingMotion.Mode.WALK, "then he walks again")


func test_the_dash_is_a_bounding_run_with_footfalls() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	for v: float in [0.0, 3.0, 6.0, 9.0, 12.0, 15.0]:  # he gets up to speed (KingStride)
		_run(m, f, Vector2(v, 0.0), 1)
	m.marks.clear()
	_run(m, f, Vector2(16.0, 0.0), 30)  # 8 m
	assert_eq(m.mode, KingMotion.Mode.BOUND)
	assert_almost_eq(rad_to_deg(m.lean), KingMotion.LEAN_RUN_DEG, 1.5)
	assert_between(m.legs_row, 1, 4)
	var kinds: Array[StringName] = []
	for mark: Array in m.marks:
		var kind: StringName = mark[0]
		kinds.append(kind)
	assert_eq(kinds.count(&"step"), 4, "8 m at 1.9 m a footfall")
	assert_almost_eq(KingHop.bound_hop(0.5), KingHop.BOUND_HOP_M, 0.0001, "mid-stride he is up")
	assert_almost_eq(KingHop.bound_hop(1.0), 0.0, 0.0001, "on a footfall he is down")


func test_stopping_from_a_run_rocks_him_and_marks_the_street() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	for v: float in [0.0, 3.0, 6.0, 9.0, 12.0, 15.0]:
		_run(m, f, Vector2(v, 0.0), 1)
	_run(m, f, Vector2(16.0, 0.0), 30)
	m.marks.clear()
	_run(m, f, Vector2.ZERO, 1)
	assert_eq(m.marks.size(), 1)
	assert_eq(_kind(m, 0), &"stop")
	var least: float = 1.0
	var back: float = 0.0
	for i: int in 40:
		_run(m, f, Vector2.ZERO, 1)
		least = minf(least, m.squash)
		back = minf(back, m.lean)
	assert_lt(least, 0.97, "the stop squashes him")
	assert_lt(back, 0.0, "the lean swings back past upright before it settles")
	_run(m, f, Vector2.ZERO, 120)
	assert_almost_eq(m.lean, 0.0, 0.002)
	assert_almost_eq(m.squash, 1.0, 0.002)


func test_a_shove_is_a_braced_skid_not_a_walk() -> void:
	var f: BossFight = _fight()
	f.attack = f.spec.attacks[&"press_jab"]
	f.state = BossFight.State.RECOVER
	var m: KingMotion = KingMotion.new()
	_run(m, f, Vector2.ZERO, 2)
	_run(m, f, Vector2(-9.0, 0.0), 4)
	assert_eq(m.mode, KingMotion.Mode.SKID, "he did not move himself")
	assert_eq(m.legs_row, 0, "standing legs, never the walk cycle")
	assert_lt(m.lean, 0.0, "thrown the way he slides")
	assert_eq(_kind(m, 0), &"skid")


func test_the_slams_leap_is_an_arc_and_lands() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = f.spec.attacks[&"duel_slam"]
	f.attack = a
	f.state = BossFight.State.WINDUP
	f.locked = true
	f.origin = f.body.pos + Vector2(6.0, 0.0)
	var m: KingMotion = KingMotion.new()
	m.step(f)
	var top: float = 0.0
	for t: int in range(1, a.windup):
		f.t = t
		f.body.pos += (f.origin - f.body.pos) / float(maxi(a.windup - t, 1))
		m.step(f)
		top = maxf(top, m.hop_m)
		assert_eq(m.mode, KingMotion.Mode.HOP)
	var set_at: int = (f.moves as KingMoves).track.lock_at(a)  # n38: he leaps at the lock
	var want: float = KingHop.GRAVITY * pow(float(a.windup - set_at) * DT, 2.0) / 8.0
	assert_almost_eq(top, minf(want, KingHop.HOP_MAX_M), 0.03, "the height a 0.45 s jump needs")
	var spot: BossFight = _fight()
	spot.attack = a
	spot.state = BossFight.State.WINDUP
	spot.locked = true
	spot.origin = spot.body.pos
	spot.t = set_at + (a.windup - set_at) / 2
	assert_almost_eq(
		KingHop.hop_of(spot), top * KingHop.HOP_SPOT_K, 0.03, "a slam on the spot still jumps"
	)
	f.state = BossFight.State.ACTIVE
	f.t = 0
	m.marks.clear()
	m.step(f)
	assert_eq(m.hop_m, 0.0, "down")
	assert_eq(_kind(m, 0), &"land")
