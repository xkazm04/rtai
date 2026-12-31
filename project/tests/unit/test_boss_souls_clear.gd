extends GutTest
## n45 wanted-sign: the souls' panel sinks for a boss under it (BossSoulsClear) and leaves its top
## up; and the damage numbers written whole.


func _strip() -> GhostFormHud:
	var hud: GhostFormHud = GhostFormHud.new()
	hud.order.assign([&"dent", &"tonnage", &"kerf", &"ohm"])
	add_child_autofree(hud)
	return hud


func test_the_strip_can_be_found_and_its_box_is_the_drawn_panel() -> void:
	var hud: GhostFormHud = _strip()
	assert_eq(get_tree().get_first_node_in_group(BossSoulsClear.GROUP), hud)
	var box: Rect2 = BossSoulsClear.box(hud)
	assert_true(box.has_point(hud.chip_at(0)))
	assert_true(box.has_point(hud.chip_at(3)))


func test_it_sinks_only_part_of_the_way() -> void:
	var hud: GhostFormHud = _strip()
	assert_eq(BossSoulsClear.sink(hud, 0.0), 0.0)
	var top: float = hud.corner().y + BossSoulsClear.sink(hud, 1.0)
	var left: float = hud.get_viewport_rect().size.y - top
	assert_almost_eq(left, hud.layout.card_h * BossSoulsClear.STAYS, 0.01)


func test_a_number_written_whole_has_no_point() -> void:
	for amount: float in [0.02, 0.3, 0.5, 1.1, 2.4, 99.0]:
		assert_false("." in DamageNumberFeed.whole_of(amount))
	assert_eq(DamageNumberFeed.whole_of(0.5), "5")
	assert_eq(DamageNumberFeed.whole_of(2.4), "24")
	assert_eq(DamageNumberFeed.whole_of(0.02), "1", "a hit is never a nought")


func test_the_switch_off_writes_them_as_before() -> void:
	var numbers: DamageNumbers = DamageNumbers.new()
	autofree(numbers)
	assert_false(numbers.whole)
	assert_eq(numbers._words(0.5), "0.5")
	numbers.whole = true
	assert_eq(numbers._words(0.5), "5")


func test_no_story_mode_asks_for_whole_numbers() -> void:
	for path: String in ["res://boot/quest1_game.gd", "res://boot/prologue/prologue_game.gd"]:
		var code: String = FileAccess.get_file_as_string(path)
		assert_true("CombatOverlays." in code, path)
		assert_false("write_whole" in code or "mount_beside" in code, path)
