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


func test_the_last_phase_has_its_own_blow_and_runs_hot() -> void:
	var f: BossFight = _fight()
	var last: BossSpec.Phase = f.spec.phases[f.spec.phases.size() - 1]
	assert_true(last.attacks.has(&"frenzy_slam"), "the second slam is the last phase's")
	assert_false(f.spec.phases[1].attacks.has(&"frenzy_slam"), "and not the court's")
	assert_true(f.spec.attacks[&"duel_slam"].follows.has(&"frenzy_slam"), "it chains off the slam")
	var foot: KingFooting = KingFooting.new()
	f.phase = f.spec.phases.size() - 2
	f.state = BossFight.State.TRANSITION
	f.t = 1
	foot._rage(f)
	var kinds: Array[StringName] = []
	for m: Array in foot.motion.marks:
		var kind: StringName = m[0]
		kinds.append(kind)
	assert_true(kinds.has(&"land") and kinds.has(&"purse"), "the roar: a stomp and a spilled purse")
	foot.motion.marks.clear()
	f.phase = f.spec.phases.size() - 1
	f.state = BossFight.State.IDLE
	foot._rage(f)  # the fight's tick is 0: a steam tick
	assert_eq(foot.motion.marks.size(), 1, "the press runs hot")


func test_a_parried_blow_is_remembered_for_the_view() -> void:
	var f: BossFight = _fight()
	var km: KingMoves = f.moves as KingMoves
	var a: BossAttack = f.spec.attacks[&"press_jab"]
	f.attack = a
	f.state = BossFight.State.ACTIVE
	f.t = 2
	km.wits.watch(f)
	f.landed = true
	f.state = BossFight.State.RECOVER  # cut short at tick 2 of 7: a parry
	f.t = 1
	km.wits.watch(f)
	assert_eq(km.wits.met, KingMemory.PARRIED)
	assert_eq(km.wits.memory.tally[KingMemory.PARRIED], 1)


func test_his_defeat_is_a_beat_and_only_the_duels() -> void:
	var f: BossFight = _fight()
	var foot: KingFooting = KingFooting.new()
	f.state = BossFight.State.DEFEATED
	assert_false(foot.fallen(f.body, f), "he reels on his feet first")
	assert_eq(foot.motion.sag, KingFooting.FALL_SAG)
	assert_eq(foot.motion.marks.size(), KingFooting.FALL_PURSES, "his purses spill")
	var add: Fighter = Fighter.make(Fighter.Kind.BOSS, 901, Vector2.ZERO, 10.0)
	assert_true(foot.fallen(add, f), "the gang falls at once")
	var spec: BossSpec = BossSpec.shipped(&"king")
	var plain: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	assert_false(KingFooting.armed(plain), "the flag-off King is drawn as he always was")
	assert_true(KingFooting.new().fallen(plain.body, plain))
