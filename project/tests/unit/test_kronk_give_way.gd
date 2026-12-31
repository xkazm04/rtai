extends GutTest
## n45 kronk-scrap: scrap goes under or thins over the men, Kronk's paint goes quiet behind Rivet;
## off, nothing of it is there.

const RIVET: Vector4 = Vector4(0.0, 0.0, 0.4, 2.2)


func after_each() -> void:
	KronkSeen.forced = -1
	KronkGiveWay.forced = -1
	BossPoseFlag.forced = -1


func _seen(body: KronkBodyView) -> KronkSeen:
	var ground: Node2D = Node2D.new()
	var air: Node2D = Node2D.new()
	body.add_child(ground)
	body.add_child(air)
	autofree(body)
	return KronkSeen.attach(body, ground, air)


func test_off_adds_no_layer() -> void:
	KronkSeen.forced = 1
	KronkGiveWay.forced = 0
	var seen: KronkSeen = _seen(KronkBodyView.new())
	assert_null(seen.way)
	assert_eq(seen.layers.size(), 7)


func test_on_the_layers_under_the_men_come_first() -> void:
	KronkSeen.forced = 1
	KronkGiveWay.forced = 1
	var body: KronkBodyView = KronkBodyView.new()
	var seen: KronkSeen = _seen(body)
	assert_not_null(seen.way)
	assert_eq(seen.layers.size(), 9)
	assert_eq(seen.layers[7].get_index(), 0, "before the cultists behind Kronk")
	assert_same(seen.layers[8].get_parent(), body)
	assert_eq(seen.layers[8].get_index(), 0, "before the cultists in front of him")


func test_a_chunk_that_touches_nobody_is_whole() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(5.0, 0.0), [RIVET], false, -6.0)
	assert_eq(got, Vector2(1.0, 0.0))


func test_a_chunk_farther_up_the_floor_goes_under_him() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, -0.6), [RIVET], false, -6.0)
	assert_almost_eq(got.x, 0.0, 0.001)
	assert_eq(got.y, 1.0, "whole under him")


func test_a_chunk_in_front_of_him_thins() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, 0.8), [RIVET], false, -6.0)
	assert_almost_eq(got.x, KronkGiveWay.THIN, 0.001)


func test_a_chunk_behind_kronk_leaves_the_men_in_front_of_him_alone() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, -0.6), [RIVET], true, -0.3)
	assert_eq(got, Vector2(1.0, 0.0))


func test_a_guard_that_falls_throws_him_back_fast_and_he_comes_home() -> void:
	assert_eq(KronkGuardDrop.thrown(-1), 0.0)
	assert_eq(KronkGuardDrop.thrown(KronkGuardDrop.FAST), 1.0)
	assert_lt(KronkGuardDrop.thrown(KronkGuardDrop.TICKS - 1), 0.01)


func _fell() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(6).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(500, Vector2(4, 0), 0.6)
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(&"kronk")
	var d: BossDefence = BossDefence.new(cfg, f.body.id)
	d.own = BossDefenceOwn.new(BossDuelRow.shipped(&"kronk"))
	f.brain.defence = d
	f.attack = spec.attacks[&"magnet_slam"]
	f.state = BossFight.State.RECOVER
	f.t = 1
	d.released = f.now()
	return f


func test_only_a_guard_rivet_worked_open_shows() -> void:
	KronkGiveWay.forced = 1
	BossPoseFlag.forced = 1
	var f: BossFight = _fell()
	assert_eq(KronkGuardDrop.age(f), -1, "the brace ran out: no work of Rivet's")
	f.brain.defence.own.won = true
	assert_eq(KronkGuardDrop.age(f), 0, "he slipped the blow")
	assert_true(KronkTrunk.is_broken(f, null))
	assert_gt(KronkGuardDrop.lean(f, Vector2.RIGHT).x, 0.0, "back, away from Rivet")
	f.brain.defence.turned = f.now()
	assert_eq(KronkGuardDrop.age(f), -1, "a parry reels him already")
	f.brain.defence.turned = BossDefence.NEVER
	KronkGiveWay.forced = 0
	assert_eq(KronkGuardDrop.age(f), -1, "off")


func test_no_guard_no_drop() -> void:
	KronkGiveWay.forced = 1
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(6).stream(spec.rng), Vector2.ZERO)
	assert_eq(KronkGuardDrop.age(f), -1)
	assert_eq(KronkGuardDrop.lean(f, Vector2.RIGHT), Vector3.ZERO)
