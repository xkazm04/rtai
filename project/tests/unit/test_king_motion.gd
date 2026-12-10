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
	assert_almost_eq(
		KingMotion.bound_hop(0.5), KingMotion.BOUND_HOP_M, 0.0001, "mid-stride he is up"
	)
	assert_almost_eq(KingMotion.bound_hop(1.0), 0.0, 0.0001, "on a footfall he is down")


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
	var want: float = KingMotion.GRAVITY * pow(float(a.windup) * DT, 2.0) / 8.0
	assert_almost_eq(top, minf(want, KingMotion.HOP_MAX_M), 0.03, "the height a 0.9 s jump needs")
	var spot: BossFight = _fight()
	spot.attack = a
	spot.state = BossFight.State.WINDUP
	spot.locked = true
	spot.origin = spot.body.pos
	spot.t = a.windup / 2
	assert_almost_eq(
		KingMotion.hop_of(spot), top * KingMotion.HOP_SPOT_K, 0.03, "a slam on the spot still jumps"
	)
	f.state = BossFight.State.ACTIVE
	f.t = 0
	m.marks.clear()
	m.step(f)
	assert_eq(m.hop_m, 0.0, "down")
	assert_eq(_kind(m, 0), &"land")


func test_the_pose_is_laid_about_his_feet() -> void:
	var host: Node2D = autofree(Node2D.new())
	add_child(host)
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	rig.torso = Node2D.new()
	rig.add_child(rig.torso)
	rig.plan = BodyPlan.new()
	rig.global_position = Vector2(100.0, 200.0)
	rig.torso.global_position = Vector2(100.0, 150.0)
	var foot: KingFooting = KingFooting.new()
	var m: KingMotion = foot.motion
	m.squash = 0.8
	m.legs_row = 0
	foot.apply(rig)
	assert_almost_eq(
		rig.torso.global_position.y, 160.0, 0.001, "50 px over his feet, squashed to 40"
	)
	assert_almost_eq(rig.torso.global_position.x, 100.0, 0.001)
	var forced: int = rig.get_meta(KingLegsCard.META_FORCE)
	assert_eq(forced, 0)
	m.squash = 1.0
	m.lean = PI * 0.5
	rig.torso.global_position = Vector2(100.0, 150.0)
	rig.torso.rotation = 0.0
	foot.apply(rig)
	assert_almost_eq(rig.torso.global_position.x, 150.0, 0.001, "he turns about his feet")
	assert_almost_eq(rig.torso.global_position.y, 200.0, 0.001)


func test_the_ground_fx_keeps_the_marks() -> void:
	var fx: KingGroundFx = autofree(KingGroundFx.new())
	var marks: Array[Array] = [
		[&"step", Vector2(1, 1), Vector2.RIGHT],
		[&"skid", Vector2(2, 1), Vector2.LEFT],
		[&"land", Vector2(3, 1), Vector2.ZERO],
	]
	fx.take(marks, 10)
	assert_true(marks.is_empty(), "taken")
	assert_eq(fx.puffs(), 3 + 2 + 12)
	assert_eq(fx.scuffs(), 2, "a skid scuffs under both feet; a footfall and a landing do not")
	var hit: Array[Array] = [
		[&"coins", Vector2(1, 1), Vector2.LEFT], [&"purse", Vector2(1, 1), Vector2.UP]
	]
	fx.take(hit, 12)
	assert_eq(fx.coins(), 3 + 14, "a hit knocks three coins off him, a stance break spills a purse")
	assert_eq(fx.puffs(), 3 + 2 + 12, "coins are not dust")
