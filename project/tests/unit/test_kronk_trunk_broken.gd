extends GutTest
## n39 bossart (--boss-poses): Kronk LOOKS broken when Rivet's defence pays: his trunk is drawn
## from the broken sheet while his stance is down, a parry has his recovery running long, or the
## parry is fresh.


func after_each() -> void:
	BossPoseFlag.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(6).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(300, Vector2(40, 0), 0.6)
	return f


func test_a_broken_stance_or_a_parried_blow_breaks_the_trunk() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	assert_false(KronkTrunk.is_broken(f, null), "standing: his own trunk")
	f.state = BossFight.State.DOWN
	assert_true(KronkTrunk.is_broken(f, null), "a broken stance")
	f.state = BossFight.State.RECOVER
	f.t = -10
	assert_true(KronkTrunk.is_broken(f, null), "the parry's long recovery (KronkPress.reel)")
	f.t = 4
	assert_false(KronkTrunk.is_broken(f, null), "an ordinary recovery")
	var stance: BossStance = BossStance.new()
	stance.parry_tick = f.now()
	assert_true(KronkTrunk.is_broken(f, stance), "a fresh perfect parry")


func test_off_he_never_looks_broken() -> void:
	BossPoseFlag.forced = 0
	var f: BossFight = _fight()
	f.state = BossFight.State.DOWN
	assert_false(KronkTrunk.is_broken(f, null))
	assert_false(KronkTrunk.is_broken(null, null))


func test_the_broken_sheet_is_the_trunk_sheet_again() -> void:
	var own: Texture2D = load(KronkTrunk.TORSO) as Texture2D
	var broken: Texture2D = load(KronkTrunk.BROKEN) as Texture2D
	assert_not_null(broken, KronkTrunk.BROKEN)
	assert_eq(broken.get_size(), own.get_size(), "five views of TORSO_CELL in a row")
	var trunk: KronkTrunk = KronkTrunk.new()
	trunk.load_art()
	assert_not_null(trunk.torso_broken)


func test_a_parry_throws_the_trunk_back_off_the_guard() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var stance: BossStance = BossStance.new()
	assert_eq(KronkCarriage.recoil(f, stance), Vector3.ZERO, "nothing to show")
	stance.parry_tick = f.now()
	stance.parry_at = f.body.pos - Vector2(3.0, 0.0)
	var thrown: Vector3 = KronkCarriage.recoil(f, stance)
	assert_almost_eq(thrown.x, KronkCarriage.RECOIL_PX * BossHurt.PLAIN_K, 0.01, "a plain parry")
	assert_gt(thrown.z, 0.0, "and sinks onto the legs")
	BossPoseFlag.forced = 0
	assert_eq(KronkCarriage.recoil(f, stance), Vector3.ZERO, "flag off: the n38 carriage")
