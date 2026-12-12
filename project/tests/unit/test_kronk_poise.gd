extends GutTest
## Kronk's stance in the duel (kronk.json duel.stance, n38 gap 4): laid over bosses.json's row on
## the fight's first tick under --boss-brain only, so a stream of hits wears it down slowly and a
## parry and the hits in the punish window after it are what break him; a parried blow staggers
## him (press.reel_s) inside the punish window.

var _t: KronkTuning = KronkTuning.shipped()


func _fight(brain: bool) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, reg)
	f.start()
	if brain:
		f.brain = BossBrain.new(f, reg.stream(&"poise_test"))
	@warning_ignore("return_value_discarded")
	f.step(1, Vector2(20.0, 0.0), 0.6)
	return f


func _k(f: BossFight, key: String) -> float:
	return BossAttack.opt(f.spec.stance, key, 0.0)


func test_the_duel_lays_its_stance_over_the_row_under_the_brain() -> void:
	var f: BossFight = _fight(true)
	for key: Variant in _t.duel_stance:
		var want: float = BossAttack.opt(_t.duel_stance, str(key), -1.0)
		assert_eq(BossAttack.opt(f.spec.stance, str(key), 0.0), want, "%s from kronk.json" % key)
	assert_almost_eq(_k(f, "melee_k"), 0.6, 0.0001)
	var stream: float = 8.0 * _k(f, "melee_k")
	var parry: float = _k(f, "parry")
	var punished: float = stream * _k(f, "punish_k")
	assert_gt(parry, stream * 4.0, "a parry is worth more than four free hits")
	assert_gt(punished, stream * 2.0, "a hit in the punish window, more than two")


func test_without_the_brain_the_stance_is_the_bases() -> void:
	var f: BossFight = _fight(false)
	var base: BossSpec = BossSpec.shipped(&"kronk")
	assert_eq(f.spec.stance, base.stance)


func test_a_parried_blow_staggers_him_inside_the_punish_window() -> void:
	var f: BossFight = _fight(true)
	var p: KronkPress = (f.moves as KronkMoves).press
	f.begin(f.spec.attacks[&"claw_jab"], Vector2(4.0, 0.0))
	var tick: int = 1
	while f.state != BossFight.State.ACTIVE:
		tick += 1
		@warning_ignore("return_value_discarded")
		f.step(tick, Vector2(4.0, 0.0), 0.6)
	f.cut_short()  # the parry (BossStance.meet)
	p.reel(f)
	var reel: int = roundi(p.tuning.reel_s * 60.0)
	assert_eq(f.t, -reel, "set back by reel_s")
	assert_eq(p.reels, 1)
	var ticks: int = 0
	while f.state == BossFight.State.RECOVER:
		tick += 1
		ticks += 1
		@warning_ignore("return_value_discarded")
		f.step(tick, Vector2(4.0, 0.0), 0.6)
	assert_eq(ticks, f.attack.recovery + reel, "he reels, then recovers")
	f.state = BossFight.State.RECOVER
	f.t = -10
	var hp: float = f.body.hp
	@warning_ignore("return_value_discarded")
	f.hurt(10.0)
	assert_almost_eq(hp - f.body.hp, 10.0 * f.attack.punish_k, 0.001, "all of it is the punish")


func test_a_parried_giant_stumbles_a_step_back_off_rivet() -> void:
	var f: BossFight = _fight(true)
	var p: KronkPress = (f.moves as KronkMoves).press
	f.begin(f.spec.attacks[&"claw_jab"], Vector2(4.0, 0.0))
	var tick: int = 1
	while f.state != BossFight.State.ACTIVE:
		tick += 1
		@warning_ignore("return_value_discarded")
		f.step(tick, Vector2(4.0, 0.0), 0.6)
	f.cut_short()
	p.reel(f)
	var from: Vector2 = f.body.pos
	while f.t < 0:
		tick += 1
		@warning_ignore("return_value_discarded")
		f.step(tick, Vector2(4.0, 0.0), 0.6)
	assert_almost_eq(
		from.x - f.body.pos.x, p.tuning.stumble_m, 0.001, "one step back, away from him"
	)


func test_a_hit_in_the_reel_is_a_counter_that_bites_deeper() -> void:
	var f: BossFight = _fight(true)
	var p: KronkPress = (f.moves as KronkMoves).press
	assert_almost_eq(p.tuning.counter_k, 1.6, 0.0001)
	var hook: KronkHook = KronkHook.new()
	hook._boss = BossHook.new()
	hook._boss.fight = f
	f.state = BossFight.State.RECOVER
	f.t = -10
	f.body.hp = 300.0
	hook._counter(f.body, 10.0)
	assert_almost_eq(f.body.hp, 294.0, 0.001, "0.6 more of the hit")
	f.t = 5
	hook._counter(f.body, 10.0)
	assert_almost_eq(f.body.hp, 294.0, 0.001, "an ordinary recovery: no counter")
