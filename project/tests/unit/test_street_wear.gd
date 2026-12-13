extends GutTest
## n39 gfx: the look switch and the street wear layer's world lock.


func after_each() -> void:
	LookN39.forced = -1


func test_the_lane_flag_turns_the_look_on() -> void:
	assert_true(LookN39.decide(true, false, true, "on"))


func test_the_umbrella_turns_the_look_on() -> void:
	assert_true(LookN39.decide(false, true, false, ""))


func test_an_explicit_off_wins_over_the_umbrella() -> void:
	assert_false(LookN39.decide(false, true, true, "off"))


func test_both_off_is_the_base_game() -> void:
	assert_false(LookN39.decide(false, false, false, ""))


func test_the_look_is_on_by_default_but_not_asked() -> void:
	assert_true(LookN39.on(), "round-4 verdict: the row is an arm, default on")
	assert_false(LookN39.asked(), "no --look-n39 or --n39 on the test run's command line")
	LookN39.forced = 1
	assert_true(LookN39.asked())


func test_no_layer_is_mounted_when_the_look_is_off() -> void:
	LookN39.forced = 0
	var parent: Node = autofree(Node.new())
	assert_null(StreetWear.mount(parent))
	assert_eq(parent.get_child_count(), 0)


func test_the_layer_mounts_under_the_host_when_the_look_is_on() -> void:
	LookN39.forced = 1
	var parent: Node = autofree(Node.new())
	var wear: StreetWear = StreetWear.mount(parent)
	assert_not_null(wear)
	assert_eq(wear.get_parent(), parent)
	assert_eq(wear.z_index, RenderLayers.z(&"print_overlay"))


func test_a_fragment_maps_back_to_its_world_point() -> void:
	# a camera at 48 px/m (zoom 1.5), the window stretched x2, a tilt squashing y
	var canvas: Transform2D = Transform2D(
		Vector2(1.5, 0.0), Vector2(0.0, 1.2), Vector2(-320.0, -80.0)
	)
	var final_xf: Transform2D = Transform2D(0.0, Vector2(2.0, 2.0), 0.0, Vector2(4.0, 6.0))
	var fc: Transform2D = final_xf * canvas
	var world: Vector2 = Vector2(700.0, 300.0)
	assert_almost_eq(StreetWear.world_of(fc * world, fc), world, Vector2(0.001, 0.001))


func test_the_lock_is_the_print_shaders_world_px() -> void:
	# FRAGCOORD + lock is the same value for one world point wherever the camera stands
	var a: Transform2D = Transform2D(0.0, Vector2(1.5, 1.5), 0.0, Vector2(-320.0, -80.0))
	var b: Transform2D = Transform2D(0.0, Vector2(1.5, 1.5), 0.0, Vector2(500.0, 40.0))
	var world: Vector2 = Vector2(700.0, 300.0)
	assert_almost_eq(
		a * world + StreetWear.lock_px(a), b * world + StreetWear.lock_px(b), Vector2(0.001, 0.001)
	)


func test_px_per_m_follows_zoom_and_stretch() -> void:
	var canvas: Transform2D = Transform2D(0.0, Vector2(1.5, 1.5), 0.0, Vector2.ZERO)
	var final_xf: Transform2D = Transform2D(0.0, Vector2(2.0, 2.0), 0.0, Vector2.ZERO)
	var inv: Transform2D = (final_xf * canvas).affine_inverse()
	assert_almost_eq(StreetWear.px_per_m(inv), FxPool.PX_PER_M * 3.0, 0.001)


func test_the_pavement_dirt_is_lighter_at_the_gameplay_zoom_and_gone_far_out() -> void:
	assert_almost_eq(StreetWear.grime_at(32.0), 0.6, 0.08)
	assert_eq(StreetWear.grime_at(48.0), 1.0)
	assert_eq(StreetWear.grime_at(64.0), 1.0)
	assert_eq(StreetWear.grime_at(16.0), 0.0)
	assert_gt(StreetWear.grime_at(41.0), StreetWear.grime_at(32.0))


func test_the_road_tint_moves_the_charcoal_away_from_warm_bodies() -> void:
	# the base road (80, 70, 70) against Rivet's mean (94, 65, 49): the tint must widen the gap
	var road: Vector3 = Vector3(80.0, 70.0, 70.0)
	var rivet: Vector3 = Vector3(94.0, 65.0, 49.0)
	var tinted: Vector3 = road * StreetWear.ROAD_TINT
	assert_gt(tinted.distance_to(rivet), road.distance_to(rivet))
	assert_gt(StreetWear.ROAD_TINT.z, StreetWear.ROAD_TINT.x, "cool, never warm")
	LookN39.forced = 1
	var parent: Node = autofree(Node.new())
	var wear: StreetWear = StreetWear.mount(parent)
	var set_tint: Vector3 = wear._mat.get_shader_parameter(&"road_tint")
	assert_eq(set_tint, StreetWear.ROAD_TINT)


func test_a_new_machine_stands_on_the_same_hatched_shadow() -> void:
	LookN39.forced = 1
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.setup(NewFoes.WINCH)
	assert_not_null(card._shadow.material)
	assert_eq(card._shadow.material, ContactHatch.material())
	LookN39.forced = 0
	var plain: NewFoeCard = autofree(NewFoeCard.new())
	plain.setup(NewFoes.WINCH)
	assert_null(plain._shadow.material, "flag off: the lane's own soft disc")
