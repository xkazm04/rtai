extends GutTest
## King under --boss-brain (KingDuel): arming retunes the fight, he comes down in the court, the
## car turns at its rate and spins, a hail outlasts a roll, and the flag-off fight is untouched.

var _duel: KingDuel = KingDuel.shipped()


func _fight(phase: int, armed: bool = true) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	if armed:
		(f.moves as KingMoves).arm(f, _duel)
	f.start(phase)
	return f


func _brained(phase: int) -> BossFight:
	var f: BossFight = _fight(phase)
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"king_duel_test"))
	return f


func test_armed_king_comes_down_in_the_court() -> void:
	var f: BossFight = _fight(1)
	var km: KingMoves = f.moves as KingMoves
	assert_eq(km.foot_phase, 1, "the court is the step-down")
	assert_eq(km.car_at, Vector2(10, 4), "the car rests where it stalled")
	assert_eq(f.body.pos, Vector2(10, 4) + KingMoves.step_down(f.body.facing), "King beside it")
	assert_eq(f.body.radius_m, f.spec.radius_m, "his own body, not the car's")
	assert_eq(km.solids().size(), 3, "the wreck is cover from the court on")
	assert_eq(KingBeats.foot(f), 1)
	var court: Dictionary = _duel.phases[&"court"]["brain"]
	var block: Dictionary = f.spec.brain.duplicate()
	assert_true(
		block.erase("turn_dps") and block.erase("face_deg"), "on foot he turns (bosses.json)"
	)
	assert_eq(block, court, "the court's movement block")


func test_armed_king_has_the_duel_hp_and_stance() -> void:
	var f: BossFight = _fight(0)
	assert_eq(f.spec.hp, _duel.hp)
	assert_eq(f.body.hp, _duel.hp, "the fight starts on the duel's hp")
	assert_eq(f.body.max_hp, _duel.hp)
	assert_eq(f.spec.stance, _duel.stance)
	assert_gt(BossAttack.opt(f.spec.stance, "finish_hp", 0.0), 0.0, "he can be finished")


func test_the_car_turns_at_its_rate_and_not_at_once() -> void:
	var f: BossFight = _brained(0)
	f.body.facing = Vector2.RIGHT
	f.brain.idle(f, f.body.pos + Vector2(0, -6.0))  # Rivet at the car's side
	var pivot: float = BossAttack.opt(_duel.car, "pivot_k", 1.0)  # n37: standing, it steers slower
	assert_almost_eq(absf(Vector2.RIGHT.angle_to(f.body.facing)), _duel.turn * pivot, 0.0001)
	for i: int in ceili(PI * 0.5 / (_duel.turn * pivot)) + 2:
		f.state = BossFight.State.IDLE
		f.brain.idle(f, f.body.pos + Vector2(0, -6.0))
	assert_gt(f.body.facing.dot(Vector2.UP), 0.99, "it has turned its nose to him")


func test_the_spin_whips_the_car_round_once() -> void:
	var f: BossFight = _brained(0)
	var a: BossAttack = f.spec.attacks[_duel.spin]
	f.begin(a, f.body.pos + Vector2(3, 0))
	var swept: float = 0.0
	var was: Vector2 = f.body.facing
	for i: int in a.windup + a.active:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, f.body.pos + Vector2(30, 0), 0.6)
		swept += absf(was.angle_to(f.body.facing))
		was = f.body.facing
	assert_almost_eq(swept, TAU, 0.2, "one full turn")
	assert_true(BossZone.hits(a, f.origin, f.aim, f.body.pos - f.aim * 4.0, 0.6), "it hits behind")


func test_a_hail_is_held_by_the_fight_not_by_the_boss_script() -> void:
	var f: BossFight = _brained(2)
	var at: Vector2 = f.body.pos + Vector2(12, 0)
	for id: StringName in [&"coin_toss", &"royal_charge"]:
		var a: BossAttack = f.spec.attacks[id]
		f.begin(a, at)
		f.state = BossFight.State.ACTIVE
		f.origin = f.body.pos
		f.body.pos = at - Vector2(1.5, 0) if a.shape == BossAttack.Shape.CHARGE else f.body.pos
		f.brain.seen.rolling = true
		assert_true(f.moves.active_step(f, at, 0.6), "%s: his script spends nothing on a roll" % id)
		assert_eq(f.step(f.now() + 1, at, 0.6, false), 0.0, "%s: met by i-frames, held" % id)
		assert_true(f.met)
		assert_eq(f.step(f.now() + 1, at, 0.6, true), a.damage, "%s lands as the roll ends" % id)
	assert_true(f.spec.attacks[&"coin_toss"].blockable, "the coin fan: the guard takes a hail")


func test_the_court_is_never_out_of_reach() -> void:
	var f: BossFight = _brained(1)
	var gone: Vector2 = f.body.pos + Vector2(17, 0)
	var began: int = -1
	for i: int in BossAttack.ticks(2.5):
		@warning_ignore("return_value_discarded")
		f.step(i + 1, gone, 0.6)
		if f.state == BossFight.State.WINDUP:
			began = i
			break
	assert_gt(began, -1, "a tell starts inside 2.5 s against a Rivet 17 m off")


func test_unarmed_king_is_todays_fight() -> void:
	var f: BossFight = _fight(1, false)
	f.moves.bind(f, RngRegistry.new(5))  # the flag is off in the test run: bind arms nothing
	var plain: BossSpec = BossSpec.shipped(&"king")
	var km: KingMoves = f.moves as KingMoves
	assert_null(km.duel)
	assert_eq(km.foot_phase, 2)
	assert_eq(km.car_at, Vector2.INF, "he rules from the stalled car")
	assert_eq(f.spec.hp, plain.hp)
	for i: int in plain.phases.size():
		assert_eq(f.spec.phases[i].attacks, plain.phases[i].attacks)
		assert_eq(f.spec.phases[i].adds_count, plain.phases[i].adds_count)
	assert_eq(f.spec.brain, plain.brain)
	assert_eq(f.spec.stance, plain.stance)
