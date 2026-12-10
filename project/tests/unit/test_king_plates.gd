extends GutTest
## n37 visual: the King's blows and the hits he takes show on his body (KingPlates, KingMotion).

const DT: float = SimClock.TICK_DT


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	return f


func _run(m: KingMotion, f: BossFight, mps: Vector2, ticks: int) -> void:
	for i: int in ticks:
		f.body.pos += mps * DT
		m.step(f)


func test_a_hit_rocks_him_away_and_the_break_sags_him() -> void:
	var f: BossFight = _fight()
	var m: KingMotion = KingMotion.new()
	_run(m, f, Vector2.ZERO, 3)
	m.rock(Vector2.LEFT)
	var most: float = 0.0
	for i: int in 20:
		_run(m, f, Vector2.ZERO, 1)
		most = minf(most, m.lean)
	assert_lt(rad_to_deg(most), -3.0, "struck from his right he rocks left")
	m.slump = true
	_run(m, f, Vector2.ZERO, 120)
	assert_almost_eq(m.squash, KingMotion.SLUMP, 0.005, "down, he sags")
	m.slump = false
	_run(m, f, Vector2.ZERO, 120)
	assert_almost_eq(m.squash, 1.0, 0.005, "and stands up again")


func test_a_jab_throws_one_plate_out_to_its_reach_and_back() -> void:
	var reach: float = 3.0
	var tell: Vector2 = KingPlates.throw_m(&"jab", BossFight.State.WINDUP, 1.0, reach)
	assert_almost_eq(tell.x, -KingPlates.BACK_M, 0.0001, "drawn back through the tell")
	var hit: Vector2 = KingPlates.throw_m(&"jab", BossFight.State.ACTIVE, 1.0, reach)
	assert_almost_eq(hit.x, reach, 0.0001, "out at its reach as the blow ends")
	var back: Vector2 = KingPlates.throw_m(&"jab", BossFight.State.RECOVER, 1.0, reach)
	assert_almost_eq(back.x, 0.0, 0.0001, "home again")
	var crush: Vector2 = KingPlates.throw_m(&"crush", BossFight.State.WINDUP, 1.0, reach)
	assert_gt(crush.y, tell.y, "the crush draws its plates back wider")
	for id: StringName in [
		&"press_jab", &"press_jab_b", &"press_crush", &"turn_sweep", &"duel_slam"
	]:
		assert_true(KingPlates.STYLES.has(id), "%s shows on his body" % id)
