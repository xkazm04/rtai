extends GutTest


func test_known_weapons_map_to_known_types() -> void:
	for weapon: StringName in DamageTypes.MAP:
		assert_true(DamageTypes.known(DamageTypes.of_weapon(weapon)), String(weapon))


func test_unknown_weapon_is_untyped() -> void:
	assert_eq(DamageTypes.of_weapon(&"no_such_gun"), DamageTypes.NONE)
	assert_false(DamageTypes.known(DamageTypes.NONE))


func test_chainsaw_rends_and_plasma_sword_is_plasma() -> void:
	assert_eq(DamageTypes.of_weapon(&"chainsaw"), DamageTypes.REND)
	assert_eq(DamageTypes.of_weapon(&"plasma_sword"), DamageTypes.PLASMA)
