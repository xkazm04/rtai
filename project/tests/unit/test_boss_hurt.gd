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


## The fight's clock moved on to `tick`, the boss between blows.
func _on(f: BossFight, tick: int) -> void:
	f.state = BossFight.State.IDLE
	@warning_ignore("return_value_discarded")
	f.step(tick, Vector2(30, 0), 0.6)
	f.state = BossFight.State.IDLE


## A defence that says its last perfect answer was at tick `at` (BossDuelState.perfect_age).
func _perfect(f: BossFight, at: int) -> void:
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	f.brain.defence.earned = at


func test_a_perfect_parry_recoils_harder_than_a_plain_one() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	var stance: BossStance = BossStance.new()
	stance.parry_tick = 500
	assert_eq(BossHurt.perfect_age(f), -1, "no perfect answer yet")
	assert_almost_eq(BossHurt.recoil_k(f, stance), BossHurt.PLAIN_K, 0.001, "a plain timed parry")
	_perfect(f, 500)
	assert_eq(BossHurt.perfect_age(f), 0)
	assert_eq(BossHurt.recoil_k(f, stance), 1.0, "full on the tick the impact layer holds")
	_perfect(f, 500 - BossHurt.PARRY_TICKS)
	assert_eq(BossHurt.perfect_age(f), -1, "the same 0.6 s as a plain parry")
	BossPoseFlag.forced = 0
	_perfect(f, 500)
	assert_eq(BossHurt.recoil_k(f, stance), 0.0, "flag off: nothing moves")


func test_the_first_hit_of_an_opening_is_the_counter_strike() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	_perfect(f, 498)
	assert_eq(BossHurt.counter_age(f), -1, "open, not yet struck")
	f.body.hurt_tick = 500
	assert_eq(BossHurt.counter_age(f), 0, "the hit lands in the opening")
	assert_eq(BossHurt.counter_k(f), 1.0)
	_on(f, 503)
	f.body.hurt_tick = 503
	assert_eq(BossHurt.counter_age(f), 3, "a second hit in the same opening is an ordinary hit")


func test_a_hit_on_a_closed_boss_or_the_parry_tick_itself_is_no_counter() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	assert_eq(BossHurt.counter_age(f), -1)
	f.body.hurt_tick = 500
	assert_eq(BossHurt.counter_age(f), -1, "no opening: an ordinary hit")
	_perfect(f, 500)
	assert_eq(BossHurt.counter_age(f), -1)
	_on(f, 501)
	f.body.hurt_tick = 501
	assert_eq(BossHurt.counter_age(f), -1, "a blade already in the air at the parry is not it")
	f.state = BossFight.State.WINDUP
	@warning_ignore("return_value_discarded")
	BossHurt.counter_age(f)
	f.body.hurt_tick = 501
	assert_eq(BossHurt.opening(f), BossHurt.NEVER, "his next tell closes the opening")


func test_the_finisher_counts_though_it_lifts_him_out_of_down() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	f.state = BossFight.State.DOWN
	f.t = 20
	assert_eq(BossHurt.opening(f), 480, "a broken stance opened him 20 ticks ago")
	assert_eq(BossHurt.counter_age(f), -1)
	f.state = BossFight.State.IDLE  # StanceBreak.release on the finisher's own tick
	f.body.hurt_tick = 500
	assert_eq(BossHurt.counter_age(f), 0)


func test_the_body_is_thrown_away_from_the_guard_and_folded_by_the_blow() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	var stance: BossStance = BossStance.new()
	assert_eq(BossRecoilPose.bend(f, stance), Transform2D.IDENTITY, "nothing shows: no bend")
	assert_eq(BossRecoilPose.shove_m(f, stance), Vector2.ZERO)
	stance.parry_tick = 500
	stance.parry_at = f.body.pos - Vector2(2.0, 0.0)  # the guard is on his left
	_perfect(f, 500)
	assert_gt(BossRecoilPose.shove_m(f, stance).x, 0.0, "slid away from the guard")
	var top: Vector2 = BossRecoilPose.bend(f, stance) * Vector2(0.0, -100.0)
	assert_gt(top.x, 10.0, "the card's top goes the way he is thrown")
	assert_almost_eq(top.y, -100.0, 0.01, "a parry shears, it does not squash")
	@warning_ignore("return_value_discarded")
	BossHurt.counter_age(f)
	_on(f, 502)
	f.body.hurt_tick = 502
	f.body.hurt_dir = Vector2.RIGHT
	assert_eq(BossHurt.counter_age(f), 0)
	var struck: Vector2 = BossRecoilPose.bend(f, stance) * Vector2(0.0, -100.0)
	assert_gt(struck.y, -90.0, "the counter-strike drives him down")
	assert_gt(struck.x, top.x, "and throws him further than the parry did")
	assert_ne(BossRecoilPose.twist(f), 0.0, "a top-down rig twists with the blow")


func test_a_mark_never_keeps_a_fight_or_its_stance_alive() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	var stance: BossStance = BossStance.new()
	BossHurt.note(f, stance)
	stance.parry_tick = 500
	assert_true(BossHurt.parried(f, null), "a drawer with the fight alone is answered")
	var seen: WeakRef = weakref(stance)
	stance = null
	assert_true(seen.get_ref() == null, "the mark held it weakly")
	assert_false(BossHurt.parried(f, null))


func test_he_covers_up_when_a_hit_glances_off_his_brace_between_blows() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight(500)
	assert_false(BossHurt.guarding(f), "no brain, no brace")
	_perfect(f, BossHurt.NEVER)
	var d: BossDefence = f.brain.defence
	f.state = BossFight.State.IDLE
	assert_false(BossHurt.guarding(f), "not braced")
	d.braced = true
	d.glanced = 500
	assert_true(BossHurt.guarding(f), "the hit glanced off")
	assert_eq(KronkTrunk.pose_of(f), &"brace", "Kronk hunches behind his shoulders")
	assert_eq(TorqueActs.hurt_row(f, -1), TorqueCard.TUCK, "Torque's guard comes up")
	assert_lt(ServoRecoil.wings(f, null, 0.8), 0.0, "Servo's racks close in front of him")
	f.state = BossFight.State.RECOVER
	assert_true(BossHurt.guarding(f), "braced, his recovery is no opening: he stays covered")
	f.state = BossFight.State.WINDUP
	assert_false(BossHurt.guarding(f), "a tell is never hidden by the guard")
	f.state = BossFight.State.ACTIVE
	assert_false(BossHurt.guarding(f), "nor a live blow")
	f.state = BossFight.State.IDLE
	d.glanced = 500 - BossHurt.GUARD_TICKS
	assert_false(BossHurt.guarding(f), "and he opens up again")
	BossPoseFlag.forced = 0
	d.glanced = 500
	assert_false(BossHurt.guarding(f), "flag off")
