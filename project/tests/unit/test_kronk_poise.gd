extends GutTest
## Kronk's stance in the duel (kronk.json duel.stance, n38 gap 4): laid over bosses.json's row on
## the fight's first tick under --boss-brain only, so a stream of hits wears it down slowly and a
## parry and the hits in the punish window after it are what break him.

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
