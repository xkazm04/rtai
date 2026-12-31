extends GutTest
## --no-boards-n45 (LooseLie): the stiff last drawing of a fall gives way to a loose one of the same
## man, on the same spot; with the switch off every fall draws what it drew.

const DIR: String = "res://features/characters/art/view/"


func after_each() -> void:
	LooseLie.set_on(-1)


func _cells(file: String, rows: int, col: int, flip: bool) -> Sprite2D:
	var c: Sprite2D = Sprite2D.new()
	add_child_autofree(c)
	c.texture = StreetStrips.get_tex(DIR + file)
	c.hframes = RigHeadCard.FRAMES
	c.vframes = rows
	c.frame_coords = Vector2i(col, rows - 1)
	c.flip_h = flip
	return c


func test_the_switch_is_off_by_default() -> void:
	assert_false(LaunchArgs.on(LooseLie.FLAG))


func test_off_changes_no_drawing() -> void:
	LooseLie.set_on(0)
	assert_eq(LooseLie.row(4, 5), 4)
	assert_eq(LooseLie.size("p70/swat_between_fall.png", 4, 1.0), 1.0)
	assert_eq(LooseLie.rim(0.16), 0.16)
	var c: Sprite2D = _cells("p70/swat_pistol_snap.png", 4, 2, false)
	var own: Texture2D = c.texture
	LooseLie.lay(c)
	assert_eq(c.texture, own)
	assert_eq(c.frame_coords, Vector2i(2, 3))


func test_every_pistol_fall_ends_curled_on_the_same_spot() -> void:
	LooseLie.set_on(1)
	for stiff: String in LooseLie.CURLED:
		for art: String in ["p70/", "p55/"]:
			if not ResourceLoader.exists(DIR + art + stiff):
				continue
			for col: int in RigHeadCard.FRAMES:
				for flip: bool in [false, true]:
					var c: Sprite2D = _cells(art + stiff, 4, col, flip)
					var was: Vector2 = KillCellBody.centroid(c)
					LooseLie.lay(c)
					var file: String = c.texture.resource_path.get_file()
					assert_eq(file, LooseLie.CURLED[stiff])
					assert_eq(c.frame_coords.y, LooseLie.CURLED_ROWS - 1)
					var off: float = was.distance_to(KillCellBody.centroid(c))
					assert_lt(off, 12.0, "%s%s col %d flip %s" % [art, stiff, col, flip])


func test_every_stiff_sheet_has_a_place_in_each_facing() -> void:
	for stiff: String in LooseLie.CURLED:
		for art: String in ["p70/", "p55/"]:
			if not ResourceLoader.exists(DIR + art + stiff):
				continue
			for col: int in RigHeadCard.FRAMES:
				assert_between(LooseLieTable.entry(DIR + art + stiff, col).x, 0, 4, art + stiff)
	assert_eq(LooseLieTable.entry(DIR + "p70/no_such_sheet.png", 0).x, -1)


func test_his_head_stays_at_the_end_he_pitched_to() -> void:
	LooseLie.set_on(1)
	var c: Sprite2D = _cells("p70/cop_patrol_pistol_snap.png", 4, 3, false)
	LooseLie.lay(c)
	assert_true(c.flip_h, "his curl is drawn with the head at the other end: mirrored")
	c = _cells("p70/cop_patrol_pistol_snap.png", 4, 3, true)
	LooseLie.lay(c)
	assert_false(c.flip_h)


func test_a_finale_gets_its_own_sheet_back() -> void:
	LooseLie.set_on(1)
	var c: Sprite2D = _cells("p70/cop_riot_pistol_snap.png", 4, 3, true)
	var own: Texture2D = c.texture
	LooseLie.lay(c)
	assert_true(LooseLie.done(c))
	LooseLie.undo(c)
	assert_eq(c.texture, own)
	assert_eq(c.vframes, 4)
	assert_eq(c.offset, Vector2.ZERO)


func test_the_ordinary_fall_stays_chest_down_and_as_long_as_he_stood() -> void:
	LooseLie.set_on(1)
	assert_eq(StreetWalkerFall.fall_frame(1.0, StreetFallBetween.FRAMES), LooseLie.CHEST_DOWN)
	assert_eq(StreetWalkerFall.fall_frame(1.0, StreetWalkerFall.FALL_FRAMES), 2)
	var c: Sprite2D = _cells("p70/cop_patrol_between_fall.png", 5, 2, false)
	assert_eq(StreetFallFit.k(c), LooseLie.LENGTH_K)
	c.frame_coords.y = 0
	assert_almost_eq(StreetFallFit.k(c), 0.96, 0.001)


func test_the_claw_leaves_a_contractor_his_clothes() -> void:
	for art: String in ["p70", "p55"]:
		var old: String = art + "/contractor_fall.png"
		LooseLie.set_on(0)
		assert_eq(LooseLie.own_fall(old), old)
		LooseLie.set_on(1)
		var own: String = LooseLie.own_fall(old)
		assert_ne(own, old)
		var tex: Texture2D = StreetStrips.get_tex(DIR + own)
		assert_true(KillCardFall.splits(Vector2i(tex.get_size()), 3), own)


func test_oil_has_no_pale_line() -> void:
	LooseLie.set_on(1)
	assert_eq(LooseLie.rim(0.16), 0.0)


func _fall_node() -> Node2D:
	var fall: Node2D = Node2D.new()
	var c: Sprite2D = Sprite2D.new()
	c.texture = StreetStrips.get_tex(DIR + "p70/cop_patrol_between_fall.png")
	c.hframes = RigHeadCard.FRAMES
	c.vframes = 5
	c.frame_coords = Vector2i(2, 0)
	fall.add_child(c)
	fall.set_meta(LooseLie.SHOCKED, c)
	return fall


func test_a_man_with_the_plasma_hole_falls_and_does_not_lie_in_his_standing_card() -> void:
	LooseLie.set_on(1)
	var root: Node2D = Node2D.new()
	add_child_autofree(root)
	var bend: Node2D = Node2D.new()
	root.add_child(bend)
	var card: Node2D = Node2D.new()
	bend.add_child(card)
	bend.add_child(Node2D.new())
	var fall: Node2D = _fall_node()
	assert_eq(LooseLie.hang(root, fall, Vector2(3, 4)), root)
	assert_false(LooseLie.topples(root, bend, 0.0, Vector2.ZERO), "he stands with the hole in him")
	assert_true(card.visible)
	root.rotation = 0.4
	assert_true(LooseLie.topples(root, bend, 1.0, Vector2(9, 0)))
	assert_false(card.visible)
	assert_true(fall.visible)
	assert_almost_eq(bend.global_rotation, 0.0, 0.001, "his own fall is not turned")
	var cells: Sprite2D = fall.get_meta(LooseLie.SHOCKED)
	assert_eq(cells.frame_coords.y, LooseLie.CHEST_DOWN)
	assert_eq(KillCellShadow.lying_row(cells), LooseLie.CHEST_DOWN, "no standing shadow there")
	LooseLie.set_on(0)
	assert_eq(KillCellShadow.lying_row(cells), 4)


func test_without_a_fall_of_his_own_the_topple_stays_as_it_was() -> void:
	var root: Node2D = Node2D.new()
	add_child_autofree(root)
	var bend: Node2D = Node2D.new()
	root.add_child(bend)
	assert_eq(LooseLie.hang(root, null, Vector2.ZERO), root)
	assert_false(LooseLie.topples(root, bend, 1.0, Vector2.ZERO))
	assert_eq(bend.transform, Transform2D.IDENTITY)
