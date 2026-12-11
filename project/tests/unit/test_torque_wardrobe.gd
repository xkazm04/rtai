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
