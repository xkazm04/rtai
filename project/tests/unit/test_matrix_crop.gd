extends GutTest

const FIRST: Rect2i = Rect2i(-48, -70, 96, 96)


func test_lethal_take_keeps_the_first_five_samples_and_follows_the_late_collapse() -> void:
	assert_eq(MatrixTake.HIT, [0, 2, 6, 12, 24])
	assert_eq(MatrixTake.DEATH, [0, 6, 15, 30, 50, 70, 90])


func test_still_or_missing_body_keeps_the_first_ground_frame() -> void:
	var bodies: Array[Rect2i] = [Rect2i(), Rect2i(-20, -60, 40, 60)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), FIRST)


func test_ground_frame_grows_for_body_travel_in_every_sample() -> void:
	var bodies: Array[Rect2i] = [Rect2i(-60, -40, 24, 50), Rect2i(72, -82, 30, 58), Rect2i()]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), Rect2i(-60, -82, 162, 108))


func test_surviving_strip_caps_each_axis_and_keeps_the_first_ground_frame() -> void:
	var bodies: Array[Rect2i] = [Rect2i(200, -210, 90, 40)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), Rect2i(-48, -166, 192, 192))


func test_kill_strip_keeps_the_contact_and_distant_halves_without_a_cap() -> void:
	var bodies: Array[Rect2i] = [Rect2i(65, -220, 92, 110), Rect2i(218, -50, 78, 120)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, true), Rect2i(-48, -220, 344, 290))


func test_procedurally_drawn_wreck_contributes_its_transformed_bounds() -> void:
	var holder: Node2D = Node2D.new()
	add_child_autofree(holder)
	var mount: Node2D = Node2D.new()
	holder.add_child(mount)
	mount.position = Vector2(23, 61)
	mount.rotation = PI * 0.25
	var plate: Rect2 = Rect2(-40, -30, 80, 60)
	RenderingServer.canvas_item_add_rect(mount.get_canvas_item(), plate, Color.WHITE)
	var expected: Rect2 = mount.get_global_transform_with_canvas() * plate
	assert_true(MatrixCrop.new()._bounds(holder).is_equal_approx(expected))


func test_lethal_melee_takes_stand_the_victim_round_toward_the_camera() -> void:
	assert_eq(MatrixTake.turn_deg(true, true, false), 40.0)
	assert_eq(MatrixTake.turn_deg(true, true, true), 0.0, "--matrix-frame=line: the before")
	assert_eq(MatrixTake.turn_deg(true, false, false), 0.0, "hit rows keep their framing")
	assert_eq(MatrixTake.turn_deg(false, true, false), 0.0, "guns keep their framing")
