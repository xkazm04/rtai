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
