extends GutTest


func test_marks_the_drawn_muzzle_on_the_current_grid_and_mirrors_with_the_gun() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.centered = false
	card.offset = Vector2(-128, -224)
	card.hframes = 5
	card.vframes = 8
	for pitch: String in ["p55", "p70"]:
		for file: String in [StreetCopWalk.EIGHT, CastSwatAnchors.EIGHT]:
			card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + pitch + "/" + file)
			card.frame_coords = Vector2i(1, 3)
			card.flip_h = false
			CopAimGlint.place(card, true)
			var glint: CopAimGlint = card.get_node(CopAimGlint.MOUNT)
			assert_true(glint.visible)
			assert_eq(card.frame_coords, Vector2i(1, 0))
			var tip: Vector2 = _diagonal_tip(file, pitch) / 150.0
			var rect: Rect2 = card.get_rect()
			assert_almost_eq(glint.position, rect.position + tip * rect.size, Vector2.ONE * 0.01)
			card.frame_coords.y = 5
			CopAimGlint.place(card, true, true)
			assert_eq(card.frame_coords.y, 5, "a walking gunner keeps the planted stride")
			card.flip_h = true
			CopAimGlint.place(card, true)
			tip.x = 1.0 - tip.x
			assert_almost_eq(glint.position, rect.position + tip * rect.size, Vector2.ONE * 0.01)
			card.frame_coords = Vector2i(4, 1)
			CopAimGlint.place(card, true)
			assert_eq(glint.visible, file == CastSwatAnchors.EIGHT)
			CopAimGlint.place(card, false)
			assert_false(glint.visible)


func _diagonal_tip(file: String, pitch: String) -> Vector2:
	if file == StreetCopWalk.EIGHT:
		return Vector2(104, 93) if pitch == "p55" else Vector2(109, 102)
	return Vector2(131, 32) if pitch == "p55" else Vector2(128, 40)


func test_every_facing_reaches_the_visible_barrel_on_the_shipped_drawings() -> void:
	var patrol: String = StreetCopWalk.EIGHT
	var swat: String = CastSwatAnchors.EIGHT
	var card: Sprite2D = autofree(Sprite2D.new())
	card.hframes = 5
	card.vframes = 8
	for kit: Array in [
		["p55", patrol, [83, 95, 104, 93, 119, 72, 101, 59, 0, 0]],
		["p70", patrol, [78, 114, 109, 102, 125, 70, 107, 56, 0, 0]],
		["p55", swat, [125, 26, 131, 32, 140, 32, 128, 32, 110, 10]],
		["p70", swat, [119, 39, 128, 40, 138, 37, 126, 35, 99, 17]]
	]:
		var pitch: String = kit[0]
		var file: String = kit[1]
		card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + pitch + "/" + file)
		var rect: Rect2 = card.get_rect()
		for facing: int in 5:
			card.frame_coords = Vector2i(facing, 4)
			CopAimGlint.place(card, true)
			var glint: CopAimGlint = card.get_node(CopAimGlint.MOUNT)
			var x: int = kit[2][2 * facing]
			var y: int = kit[2][2 * facing + 1]
			var muzzle: Vector2 = Vector2(x, y)
			assert_eq(glint.visible, muzzle != Vector2.ZERO)
			if glint.visible:
				var tip: Vector2 = rect.position + rect.size * muzzle / 150.0
				assert_almost_eq(glint.position, tip, Vector2.ONE * 0.01)
				assert_almost_eq(glint.scale, rect.size / 150.0, Vector2.ONE * 0.01)
