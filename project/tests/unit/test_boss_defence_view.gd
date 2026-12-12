extends GutTest


func test_marker_clears_vehicles_and_tracks_the_print_rig_scale() -> void:
	var root: Node = autofree(Node.new())
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"actors")
	root.add_child(layer)
	var body: BossView = BossView.new()
	body.z_index = RenderLayers.z(&"actors")
	body.scale = Vector2.ONE * 0.5
	layer.add_child(body)
	body.stance = BossStance.new()
	BossDefenceView.mount(body, Callable())
	assert_eq(layer.get_child_count(), 1, "no marker with defence off")
	body.stance.defence = BossDefence.new(BossDefenceTable.shipped().rows[&"servo"], 1)
	BossDefenceView.mount(body, Callable())
	var cue: BossDefenceView = layer.get_child(1) as BossDefenceView
	assert_eq(cue.transform, body.transform)
	assert_gt(cue.z_index, RenderLayers.z(&"vehicles"))
	assert_eq(RenderLayers.shared().audit(root), [] as Array[String])


func test_unlayered_fight_keeps_the_cue_on_the_body() -> void:
	var root: Node2D = autofree(Node2D.new())
	var body: BossView = BossView.new()
	root.add_child(body)
	body.stance = BossStance.new()
	body.stance.defence = BossDefence.new(BossDefenceTable.shipped().rows[&"servo"], 1)
	BossDefenceView.mount(body, Callable())
	assert_eq(root.get_child_count(), 1)
	var cue: BossDefenceView = body.get_child(0) as BossDefenceView
	assert_gt(cue.z_index, BossParryFlash.OVER_RIGS)


func test_shield_is_already_split_on_contact_and_draws_in_before_expiry() -> void:
	assert_eq(BossDefenceView.opening(0, 60), 0.5)
	assert_eq(BossDefenceView.opening(3, 57), 0.75)
	assert_eq(BossDefenceView.opening(6, 54), 1.0)
	assert_eq(BossDefenceView.opening(42, 18), 1.0)
	assert_eq(BossDefenceView.opening(51, 9), 0.75)
	assert_eq(BossDefenceView.opening(60, 0), 0.5)


func test_closed_shield_springs_back_in_six_ticks() -> void:
	assert_eq(BossDefenceView.compression(0), 0.8)
	assert_eq(BossDefenceView.compression(3), 0.9)
	assert_eq(BossDefenceView.compression(6), 1.0)
	assert_eq(BossDefenceView.compression(99), 1.0)


func test_centre_spark_uses_finisher_reach_and_facing_until_committed() -> void:
	var r: Fighter = Fighter.make(Fighter.Kind.RIVET, 1, Vector2.ZERO, 100.0)
	var boss: Fighter = Fighter.make(Fighter.Kind.BOSS, 2, Vector2(4, 0), 100.0)
	boss.radius_m = 1.0
	r.facing = Vector2.RIGHT
	assert_true(BossDefenceView.lit(r, boss, false))
	boss.pos.x = 4.01
	assert_false(BossDefenceView.lit(r, boss, false))
	boss.pos.x = 2.0
	r.facing = Vector2.LEFT
	assert_false(BossDefenceView.lit(r, boss, false))
	assert_true(BossDefenceView.lit(r, boss, true))
	r.hp = 0.0
	assert_false(BossDefenceView.lit(r, boss, true))
	assert_false(BossDefenceView.lit(null, boss, false))
