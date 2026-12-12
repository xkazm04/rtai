extends GutTest
## n38 gap 1, the throne-car: its coin rows are told by the cannon (recoil, a growing amber glow)
## and the spin by the car rocking on its wheels (KingCarTells, render only, the duel's only).


func _fight(armed: bool = true) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	if armed:
		(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(0)  # the hunt: on the throne-car
	return f


func _tell(f: BossFight, id: StringName, t: int) -> BossAttack:
	var a: BossAttack = f.spec.attacks[id]
	f.attack = a
	f.state = BossFight.State.WINDUP
	f.t = t
	return a


func test_a_coin_tell_draws_the_barrel_back_as_it_runs() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _tell(f, &"coin_volley", 0)
	assert_eq(KingCarTells.coin_row(f), a)
	assert_almost_eq(KingCarTells.recoil_k(f), 0.0, 0.0001)
	f.t = a.windup
	assert_almost_eq(KingCarTells.recoil_k(f), 1.0, 0.0001, "fully back as it fires")
	var tip: Vector2 = KingCarTells.recoiled(Vector2(100, 0), Vector2.RIGHT, 211.2, f)
	assert_almost_eq(tip.x, 100.0 - KingCarTells.RECOIL_M * 32.0, 0.01, "0.35 m at 32 px/m")


func test_the_spin_rocks_the_car_and_nothing_else_does() -> void:
	var f: BossFight = _fight()
	var spin: StringName = (f.moves as KingMoves).duel.spin
	var a: BossAttack = _tell(f, spin, 1)
	f.t = a.windup - 3
	assert_gt(KingCarTells.spin_rock(f).length(), 0.0)
	assert_lte(KingCarTells.spin_rock(f).length(), KingCarTells.ROCK_PX)
	assert_null(KingCarTells.coin_row(f), "the spin is no coin row")
	assert_not_null(_tell(f, &"hunt_ram", 5))
	assert_eq(KingCarTells.spin_rock(f), Vector2.ZERO)


func test_the_flag_off_fight_is_drawn_as_it_always_was() -> void:
	var f: BossFight = _fight(false)
	assert_not_null(_tell(f, &"coin_fan", 10))
	assert_null(KingCarTells.coin_row(f))
	assert_eq(KingCarTells.recoil_k(f), 0.0)
