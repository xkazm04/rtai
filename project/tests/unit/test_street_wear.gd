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
	assert_false(LookN39.on(), "no flag on the test run's command line")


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
	# a camera at 48 px/m (zoom 1.5) looking at world px (640, 320), the window stretched x2
	var origin: Vector2 = Vector2(-320.0, -80.0)
	var canvas: Transform2D = Transform2D(0.0, Vector2(1.5, 1.5), 0.0, origin)
	var final_xf: Transform2D = Transform2D(0.0, Vector2(2.0, 2.0), 0.0, Vector2.ZERO)
	var inv: Transform2D = StreetWear.frag_to_world(final_xf, canvas)
	var world: Vector2 = Vector2(700.0, 300.0)
	var frag: Vector2 = final_xf * (canvas * world)
	assert_almost_eq(inv * frag, world, Vector2(0.001, 0.001))


func test_px_per_m_follows_zoom_and_stretch() -> void:
	var canvas: Transform2D = Transform2D(0.0, Vector2(1.5, 1.5), 0.0, Vector2.ZERO)
	var final_xf: Transform2D = Transform2D(0.0, Vector2(2.0, 2.0), 0.0, Vector2.ZERO)
	var inv: Transform2D = StreetWear.frag_to_world(final_xf, canvas)
	assert_almost_eq(StreetWear.px_per_m(inv), FxPool.PX_PER_M * 3.0, 0.001)
