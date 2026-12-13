extends GutTest
## n39 bossart: a perfect parry shows on the boss's body for a moment (BossHurt), under
## --boss-poses only, read from the stance the duel already keeps.


func after_each() -> void:
	BossPoseFlag.forced = -1


func _fight(tick: int) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(tick, Vector2(30, 0), 0.6)
	return f


func test_a_fresh_parry_reels_then_wears_off() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	var stance: BossStance = BossStance.new()
	stance.parry_tick = 500
	assert_true(BossHurt.parried(f, stance))
	assert_eq(BossHurt.parry_k(f, stance), 1.0, "full at the parry")
	stance.parry_tick = 500 - (BossHurt.PARRY_TICKS >> 1)
	var half: float = BossHurt.parry_k(f, stance)
	assert_gt(half, 0.0)
	assert_lt(half, 0.5, "a recoil: most of it is gone by half time")
	stance.parry_tick = 500 - BossHurt.PARRY_TICKS
	assert_false(BossHurt.parried(f, stance), "worn off")
	assert_eq(BossHurt.parry_k(f, stance), 0.0)


func test_no_stance_no_flag_no_reel() -> void:
	var f: BossFight = _fight(500)
	var stance: BossStance = BossStance.new()
	stance.parry_tick = 500
	BossPoseFlag.forced = 0
	assert_false(BossHurt.parried(f, stance), "flag off: the n38 look")
	BossPoseFlag.forced = 1
	assert_false(BossHurt.parried(f, null), "--stance off")
	assert_false(BossHurt.parried(null, stance))
	stance.parry_tick = 501
	assert_false(
		BossHurt.parried(f, stance), "a parry tick ahead of the fight's clock is not shown"
	)
