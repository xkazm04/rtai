extends GutTest
## n45 kronk-seen: the switch only dresses Kronk's view; off, nothing of it is there.


func after_each() -> void:
	KronkSeen.forced = -1


func _dressed(body: KronkBodyView) -> KronkSeen:
	var ground: Node2D = Node2D.new()
	var air: Node2D = Node2D.new()
	body.add_child(ground)
	body.add_child(air)
	autofree(body)
	return KronkSeen.attach(body, ground, air)


func test_off_leaves_the_view_as_it_was() -> void:
	KronkSeen.forced = 0
	var body: KronkBodyView = KronkBodyView.new()
	assert_null(_dressed(body))
	assert_null(body.material)


func test_on_gives_the_body_soot_and_the_scrap_its_own_dull_paint() -> void:
	KronkSeen.forced = 1
	var body: KronkBodyView = KronkBodyView.new()
	var seen: KronkSeen = _dressed(body)
	assert_same(body.material, seen.soot)
	assert_eq(seen.paints.count(seen.dull), 3, "the heaps, the chunks behind him, those in front")
	assert_eq(seen.paints.count(seen.flung), 2, "what the hurl throws, on both sides of him")
	assert_true(seen.layers[0].show_behind_parent, "the heaps stay under his shadow")


func test_the_scrap_colours_up_only_through_the_hurls_tell() -> void:
	var halo: KronkHalo = KronkHalo.new()
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var rng: RandomNumberGenerator = RngRegistry.new(4).stream(spec.rng)
	var fight: BossFight = BossFight.new(spec, rng, Vector2.ZERO)
	assert_eq(KronkRing.gathered(fight, halo), 0.0, "it only orbits")
	fight.attack = spec.attacks[halo.tuning.hurl_attack]
	fight.state = BossFight.State.WINDUP
	fight.t = fight.attack.windup / 2
	assert_almost_eq(KronkRing.gathered(fight, halo), 0.5, 0.02)
	fight.state = BossFight.State.RECOVER
	assert_eq(KronkRing.gathered(fight, halo), 0.0, "thrown")
