extends GutTest
## n38 gap 1: his body coils through a tell, sets and trembles at his lock, stretches into the blow
## and sags in the recovery (KingCoil, render only).


func _fight(id: StringName) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	f.attack = spec.attacks[id]
	f.aim = Vector2.RIGHT  # a blow to the right of the screen: the lean shows in full
	return f


func test_between_blows_he_stands_as_drawn() -> void:
	var f: BossFight = _fight(&"press_crush")
	f.attack = null
	assert_eq(KingCoil.lean_deg(f), 0.0)
	assert_eq(KingCoil.rest(f), 1.0)


func test_the_tell_coils_him_back_and_down_until_the_set() -> void:
	var f: BossFight = _fight(&"press_crush")
	f.state = BossFight.State.WINDUP
	f.t = 0
	assert_almost_eq(KingCoil.lean_deg(f), 0.0, 0.001)
	assert_almost_eq(KingCoil.rest(f), 1.0, 0.001)
	var set_at: int = KingTrack.set_at(f)
	f.t = set_at - 1
	assert_lt(KingCoil.lean_deg(f), -KingCoil.COIL_DEG * 0.9, "leaned back off the aim")
	assert_lt(KingCoil.rest(f), 0.91, "crouched")
	f.t = set_at
	assert_eq(KingCoil.rest(f), KingCoil.SET_CROUCH, "set: lowest")
	var lean: float = KingCoil.lean_deg(f)
	assert_almost_eq(
		lean,
		-KingCoil.SET_DEG + sin(float(set_at) * KingCoil.TREMBLE_RATE) * KingCoil.TREMBLE_DEG,
		0.001
	)


func test_the_blow_stretches_him_into_it_and_the_recovery_sags() -> void:
	var f: BossFight = _fight(&"press_crush")
	f.state = BossFight.State.ACTIVE
	assert_eq(KingCoil.lean_deg(f), KingCoil.BLOW_DEG)
	assert_eq(KingCoil.rest(f), KingCoil.EXTEND)
	f.state = BossFight.State.RECOVER
	f.t = 0
	assert_eq(KingCoil.rest(f), KingCoil.SAG)
	assert_almost_eq(KingCoil.lean_deg(f), KingCoil.SAG_DEG, 0.001)
	f.t = f.attack.recovery
	assert_almost_eq(KingCoil.rest(f), 1.0, 0.001, "up again by the recovery's end")
	assert_almost_eq(KingCoil.lean_deg(f), 0.0, 0.001)


func test_a_blow_with_no_shape_does_not_coil() -> void:
	var f: BossFight = _fight(&"decree")
	f.state = BossFight.State.WINDUP
	f.t = 10
	assert_eq(KingCoil.lean_deg(f), 0.0)
	assert_eq(KingCoil.rest(f), 1.0)
