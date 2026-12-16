extends GutTest


func test_only_a_detached_panel_slides_and_the_source_cell_returns_intact() -> void:
	var card: Sprite2D = Sprite2D.new()
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/shield_robot_fall.png")
	card.hframes = 5
	card.vframes = 3
	card.flip_h = true
	var panel: FinaleShield = FinaleShield.new()
	card.add_child(panel)
	card.frame_coords = Vector2i(1, 1)
	panel.slide(card, 14)
	assert_eq(panel._from, -1)
	assert_eq(card.self_modulate, Color.WHITE)
	card.frame_coords = Vector2i(1, 2)
	panel.slide(card, 15)
	assert_eq(panel._from, 15)
	assert_true(panel.visible)
	assert_eq(panel.scale.x, -1.0)
	assert_eq(card.self_modulate.a, 0.0)
	assert_eq(panel._atlas, card.texture)
	assert_eq(panel._cell, card.frame_coords)
	var last: Vector2 = panel._travel
	for age: int in range(16, 21):
		panel.slide(card, age)
		assert_gt(panel._travel.x, last.x)
		assert_lt(panel._travel.y, 0.0)
		last = panel._travel
	panel.slide(card, 21)
	assert_false(panel.visible)
	assert_eq(card.self_modulate, Color.WHITE)
	assert_true(card.flip_h)
	assert_eq(card.frame_coords, Vector2i(1, 2))
	card.free()


func test_each_high_angle_face_leaves_a_clear_seam_through_the_last_cell() -> void:
	var sheet: Texture2D = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/shield_robot_fall.png")
	var im: Image = sheet.get_image()
	if im.is_compressed():
		assert_eq(im.decompress(), OK)
	assert_eq(im.get_size(), Vector2i(2340, 1254))
	for face: int in 5:
		for y: int in range(112, 329):
			var x: int = roundi(FinaleShield.seam(face, y).x)
			var sample: Color = im.get_pixel(face * 468 + x, 836 + y)
			if sample.a > 0.33:
				fail_test("The seam clips ink at face %s, %s,%s" % [face, x, y])
				return
