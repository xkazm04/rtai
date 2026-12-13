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


func _pose(f: BossFight, id: StringName, state: BossFight.State, t: int = 1) -> StringName:
	f.attack = f.spec.attacks[id]
	f.state = state
	f.t = t
	return KronkTrunk.pose_of(f)


func test_each_blow_family_has_its_own_trunk() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var w: BossFight.State = BossFight.State.WINDUP
	assert_eq(_pose(f, &"claw_jab", w), &"brace", "the jab coils low")
	assert_eq(_pose(f, &"magnet_pull", w), &"reach", "the pull throws the magnet out")
	assert_ne(_pose(f, &"claw_jab", w), _pose(f, &"magnet_pull", w), "the pair that measured 0.08")
	assert_eq(_pose(f, &"magnet_slam", w), &"rear", "the slam rears up")
	assert_eq(_pose(f, &"crane_sweep", w), &"wind", "the sweep winds")
	assert_eq(_pose(f, &"scrap_hurl", w), &"", "the hurl tells on his own trunk")
	assert_eq(_pose(f, &"claw_jab", BossFight.State.ACTIVE), &"reach", "and lunges")
	assert_eq(_pose(f, &"magnet_slam", BossFight.State.ACTIVE), &"brace", "and drops")
	var held: BossFight.State = BossFight.State.RECOVER
	assert_eq(
		_pose(f, &"claw_jab", held, KronkTrunk.HOLD_TICKS), &"reach", "held into the recovery"
	)
	assert_eq(_pose(f, &"claw_jab", held, KronkTrunk.HOLD_TICKS + 1), &"")
	assert_eq(_pose(f, &"claw_jab", held, -5), &"", "a parried blow reels on the broken trunk")
	f.state = BossFight.State.IDLE
	assert_eq(KronkTrunk.pose_of(f), &"")
	BossPoseFlag.forced = 0
	assert_eq(_pose(f, &"claw_jab", w), &"", "flag off: his own trunk")


func test_the_pose_sheets_are_the_trunk_sheet_again() -> void:
	var own: Texture2D = load(KronkTrunk.TORSO) as Texture2D
	for id: StringName in KronkTrunk.POSES:
		var tex: Texture2D = load(KronkTrunk.POSE_DIR % id) as Texture2D
		assert_not_null(tex, String(id))
		assert_eq(tex.get_size(), own.get_size(), "%s: five cells of the trunk's size" % id)
	for id: StringName in KronkTrunk.TELL_POSE.values() + KronkTrunk.BLOW_POSE.values():
		assert_true(KronkTrunk.POSES.has(id), "%s names a pose sheet" % id)


func test_a_perfect_parry_and_the_counter_have_their_own_trunks() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	f.brain.defence.earned = f.now()
	assert_eq(_pose(f, &"claw_jab", BossFight.State.RECOVER, -5), &"recoil", "thrown back")
	f.brain.defence.earned = f.now() - 3
	f.body.hurt_tick = f.now()
	assert_eq(KronkTrunk.pose_of(f), &"struck", "the counter-strike caves him in")
	for id: StringName in KronkTrunk.HURT_POSES:
		assert_true(KronkTrunk.POSES.has(id), "%s has a sheet" % id)
