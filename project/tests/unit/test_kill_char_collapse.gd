extends GutTest
## n16 kills-polish item 3 (asset lane A8): a burnt man of a kind with the drawn collapse plays its
## three cells over the crumble (crumbling, on his knees with the skull, the ash heap) instead of
## fading; a kind still being drawn keeps the fade.


func _body(row: String) -> Node2D:
	var body: Node2D = Node2D.new()
	var card: Sprite2D = Sprite2D.new()
	card.name = String(KillCharCells.CARD)
	card.texture = KillCharCells.COLLAPSE["ped/head_hood"]
	card.hframes = RigHeadCard.FRAMES
	body.add_child(card)
	body.set_meta(KillCharCells.META, row)
	return body


func test_the_frames_follow_the_crumble() -> void:
	assert_eq(KillCharCells.collapse_frame(0.0), -1, "standing: the char cell")
	assert_eq(KillCharCells.collapse_frame(0.1), 0)
	assert_eq(KillCharCells.collapse_frame(0.5), 1)
	assert_eq(KillCharCells.collapse_frame(1.0), 2, "the heap stays")


func test_a_drawn_kind_collapses_and_holds_the_heap() -> void:
	var body: Node2D = _body("ped/head_hood")
	assert_true(KillCharCells.collapse(body, 1.0))
	var card: Sprite2D = body.get_node(NodePath(String(KillCharCells.CARD)))
	assert_eq(card.hframes, KillCharCells.COLLAPSE_FRAMES)
	assert_eq(card.frame, 2)
	body.free()


func test_every_kind_with_a_char_cell_collapses() -> void:
	for row: String in KillCharCells.GRIDS:
		assert_true(KillCharCells.COLLAPSE.has(row), row)


func test_a_kind_without_the_drawing_keeps_the_fade() -> void:
	var row: String = "ped/head_shopper"
	var rig: CutRig = autofree(CutRig.new())
	rig.head_card = autofree(Sprite2D.new())
	rig.head_card.set_meta(&"street_row", row)
	var body: Node2D = _body(row)
	body.remove_meta(KillCharCells.META)
	KillCharCells.tag(body, rig)
	assert_false(body.has_meta(KillCharCells.META))
	assert_null(KillCharCells.swap(body))
	assert_false(KillCharCells.collapse(body, 0.5))
	body.free()


func test_every_strip_is_three_char_cells() -> void:
	for row: String in KillCharCells.COLLAPSE:
		var tex: Texture2D = KillCharCells.COLLAPSE[row]
		assert_eq(tex.get_width(), 344 * KillCharCells.COLLAPSE_FRAMES, row)
		assert_eq(tex.get_height(), 256, row)


func test_the_street_uniform_supplies_its_own_blast_char_and_ash(
	kit: Array = use_parameters(
		[
			["cop/head_cap", "cop_patrol", ""],
			["cop/head_swat", "swat", "_kit"],
			["cop/head_helmet", "cop_riot", "_kit"],
		]
	)
) -> void:
	var rig: CutRig = autofree(CutRig.new())
	rig.head_card = autofree(Sprite2D.new())
	rig.head_card.set_meta(&"street_row", kit[0])
	var tex: Texture2D = GibCardPieces.grid_of(GibCardPieces.row_of(rig))
	assert_eq(tex.resource_path.get_file(), "%s_gib.png" % kit[1])
	for arm: String in ["on", "off"]:
		LaunchArgs.parse(["--own-pieces=" + arm])
		var body: Node2D = autofree(_body(str(kit[0])))
		body.remove_meta(KillCharCells.META)
		KillCharCells.tag(body, rig)
		var card: Sprite2D = KillCharCells.swap(body)
		assert_eq(card.texture.resource_path.get_file(), "%s_char_hit.png" % kit[1])
		assert_true(KillCharCells.collapse(body, 1.0))
		var suffix: String = kit[2] if arm == "on" else ""
		assert_eq(
			card.texture.resource_path.get_file(), "char_collapse_%s%s.png" % [kit[1], suffix]
		)
		assert_eq(card.frame, 2)
	LaunchArgs.parse()
