extends GutTest
## n34 chores C2: every card the gauntlet can deal has a picture (an icon, a ghost face, or a
## number), and rank 2 of an effect shows rank 1's file.

const TABLE: String = "res://data/tables/gauntlet_bonuses.json"


func _rows() -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	var rows: Array = data["rows"]
	return rows


func test_every_dealable_card_has_a_picture() -> void:
	var art: WeaponArt = WeaponArt.new()
	for row: Dictionary in _rows():
		var ref: StringName = StringName(str(row["ref"]))
		var name: String = str(row["id"])
		match str(row["kind"]):
			"stat":
				assert_true(row.has("k"), "%s draws its gain number" % name)
			"weapon":
				assert_not_null(art.icon_texture(ref), "%s weapon icon" % name)
				assert_true(art.has(ref), "%s has an art row" % name)
			"effect":
				var tex: Texture2D = GauntletEffectIcon.icon(ref)
				assert_not_null(tex, "%s effect icon" % name)
				if tex != null:
					assert_gt(tex.get_size().x, 0.0, "%s icon is not empty" % name)
			"ghost", "mastery":
				assert_not_null(GhostChipFace.face(ref), "%s ghost face" % name)
			_:
				fail_test("%s: card kind %s has no picture rule" % [name, row["kind"]])


func test_rank_two_shares_the_rank_one_file() -> void:
	assert_eq(GauntletEffectIcon.base_of(&"overkill_carry_2"), "overkill_carry")
	assert_eq(GauntletEffectIcon.base_of(&"overkill_carry"), "overkill_carry")
	var two: String = GauntletEffectIcon.path_of(&"overkill_carry_2")
	assert_eq(two, GauntletEffectIcon.path_of(&"overkill_carry"))
	assert_eq(GauntletEffectIcon.base_of(&"a_b_3"), "a_b")
	assert_eq(GauntletEffectIcon.base_of(&"a_2"), "a", "a one-letter base still loses its rank")
	assert_eq(GauntletEffectIcon.base_of(&"_2"), "_2", "no base left: unchanged")
