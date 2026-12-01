extends GutTest
## Which shipped sheets take the padded 256/192 cell ratio.


func test_contractor_attack_and_hit_are_padded_like_his_walk() -> void:
	for pitch: String in ["p55", "p70"]:
		var dir: String = "res://features/characters/art/view/%s/" % pitch
		assert_true(CastCardKinds.padded(dir + "contractor_attack.png"), pitch)
		assert_true(CastCardKinds.padded(dir + "contractor_cast_hit.png"), pitch)


func test_contractor_fall_and_the_quest_sheets_stay_unpadded() -> void:
	for pitch: String in ["p55", "p70"]:
		var dir: String = "res://features/characters/art/view/%s/" % pitch
		assert_false(CastCardKinds.padded(dir + "contractor_cast_fall.png"), pitch)
		assert_false(CastCardKinds.padded(dir + "contractor_hit.png"), pitch)
		assert_false(CastCardKinds.padded(dir + "contractor_fall.png"), pitch)
		assert_false(CastCardKinds.padded(dir + "contractor_card.png"), pitch)


func test_warden_and_gunner_padding_does_not_move() -> void:
	assert_true(CastCardKinds.padded("res://x/robot_gunner_attack.png"))
	assert_true(CastCardKinds.padded("res://x/appliance_warden_cast_hit.png"))
	assert_false(CastCardKinds.padded("res://x/robot_gunner_fall.png"))
	assert_false(CastCardKinds.padded("res://x/appliance_warden_fall.png"))


func test_gunner_cells_are_tall_but_the_fall_and_other_kinds_are_not() -> void:
	assert_true(CastCardKinds.tall("res://x/robot_gunner_planted8_armed_walk.png"))
	assert_true(CastCardKinds.tall("res://x/robot_gunner_attack.png"))
	assert_true(CastCardKinds.tall("res://x/robot_gunner_hit.png"))
	assert_false(CastCardKinds.tall("res://x/robot_gunner_fall.png"))
	assert_false(CastCardKinds.tall("res://x/robot_thug_attack.png"))
	assert_false(CastCardKinds.tall("res://x/contractor_attack.png"))


func test_a_tall_cell_keeps_the_boot_and_the_texel_size() -> void:
	var walk: String = "res://x/robot_gunner_planted8_run.png"
	assert_almost_eq(CastCardKinds.foot_y(walk, 0.875), 0.9, 1e-6)
	assert_eq(CastCardKinds.foot_y("res://x/robot_thug_attack.png", 0.875), 0.875)
	# 32 texels under the boot in either cell; the same screen size per texel.
	assert_almost_eq((1.0 - CastCardKinds.foot_y(walk, 0.875)) * CastCardKinds.TALL_PX, 32.0, 1e-4)
	var ratio: float = 256.0 / 192.0
	assert_almost_eq(CastCardKinds.cell_ratio(walk, ratio), 320.0 / 192.0, 1e-6)
	assert_almost_eq(CastCardKinds.fill(walk, {}, ratio), 320.0 / 192.0, 1e-6)
	assert_eq(CastCardKinds.cell_ratio("res://x/robot_gunner_fall.png", ratio), ratio)


func test_shipped_gunner_sheets_have_tall_cells() -> void:
	var cards: CastCards = CastCards.shipped()
	for pitch: String in ["p55", "p70"]:
		var sheets: CastCards.Sheets = cards.lookup(&"robot_gunner", pitch)
		if sheets == null:
			continue
		for path: String in [sheets.walk, sheets.run, sheets.attack]:
			var rows: int = StreetCopWalk.rows_of(path)
			var tex: Texture2D = load(path)
			assert_eq(tex.get_height() / rows, int(CastCardKinds.TALL_PX), path)
		var hit: Texture2D = load(sheets.hit)
		assert_eq(hit.get_height(), int(CastCardKinds.TALL_PX), sheets.hit)
