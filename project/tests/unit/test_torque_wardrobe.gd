extends GutTest
## Torque's own sheets (TorqueWardrobe): a file of his own by the thug sheet's name replaces it,
## and with none he wears the thug's.


func test_without_sheets_of_his_own_he_wears_the_thugs() -> void:
	var dir: String = TorqueWardrobe.ART_DIR + "p70/"
	assert_eq(TorqueWardrobe.own_or(dir, ""), "", "no sheet stays no sheet")
	var missing: String = "res://features/characters/art/view/p70/no_such_sheet.png"
	assert_eq(
		TorqueWardrobe.own_or(dir, missing), missing, "nothing of his own by that name: the thug's"
	)
	var base: CastCards.Sheets = CastCards.shipped().lookup(TorqueCard.ID, "p70")
	var worn: CastCards.Sheets = TorqueWardrobe.dressed(base)
	assert_eq(worn.fall, base.fall)
	assert_eq(worn.body_scale, base.body_scale)
	for path: String in [worn.walk, worn.attack, worn.hit]:
		assert_true(ResourceLoader.exists(path), "%s loads" % path)


func test_his_own_sheets_replace_the_thugs_and_stand_in_under_the_boss_camera() -> void:
	var base: CastCards.Sheets = CastCards.shipped().lookup(TorqueCard.ID, "p70")
	var worn: CastCards.Sheets = TorqueWardrobe.dressed(base)
	var own: String = TorqueWardrobe.ART_DIR + "p70/"
	assert_eq(worn.walk, own + base.walk.get_file(), "his own walk at 70 degrees")
	assert_eq(worn.attack, own + base.attack.get_file())
	assert_eq(worn.hit, own + base.hit.get_file())
	var low: String = TorqueWardrobe.ART_DIR + "p55/"
	var thug55: String = "res://features/characters/art/view/p55/" + base.walk.get_file()
	assert_eq(
		TorqueWardrobe.own_or(low, thug55),
		own + base.walk.get_file(),
		"no 55-degree sheet of his own: the 70-degree one stands in, not the thug's"
	)
	assert_gt(
		TorqueWardrobe.OWN_K, 1.0, "his lean frame is drawn larger to stand at Rivet's height"
	)
