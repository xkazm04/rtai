extends GutTest

const GUNS: Array[StringName] = [
	&"pistol",
	&"machine_pistol",
	&"flamethrower",
	&"rocket_launcher",
	&"electro_gun",
	&"molotov",
	&"gloria",
	&"plasma_rifle",
	&"hand_cannon",
	&"ray_gun",
	&"homing_shard",
	&"mini_nuke",
	&"gatling",
	&"shotgun",
]


func test_every_weapon_table_row_has_a_known_type() -> void:
	var table: WeaponTable = WeaponTable.shipped()
	for w: WeaponSpec in table.weapons.values():
		assert_true(DamageTypes.known(DamageTypes.of_weapon(w.id)), String(w.id))
	for id: StringName in MeleeTable.weapon_ids():
		assert_true(DamageTypes.known(DamageTypes.of_weapon(id)), String(id))
	for id: StringName in GUNS:
		assert_true(DamageTypes.known(DamageTypes.of_weapon(id)), String(id))


func test_unknown_weapon_is_untyped() -> void:
	assert_eq(DamageTypes.of_weapon(&"no_such_gun"), DamageTypes.NONE)
	assert_eq(DamageTypes.of_weapon(&"kerf_slice"), DamageTypes.NONE)
	assert_eq(DamageTypes.of_weapon(&"deploy_ohm"), DamageTypes.NONE)
	assert_false(DamageTypes.known(DamageTypes.NONE))


func test_blades_read_their_rows() -> void:
	assert_eq(DamageTypes.of_weapon(&"chainsaw"), DamageTypes.REND)
	assert_eq(DamageTypes.of_weapon(&"plasma_sword"), DamageTypes.PLASMA)
	assert_eq(DamageTypes.of_weapon(&"katana"), DamageTypes.SLASH)
	assert_eq(DamageTypes.of_weapon(&"electro_baton"), DamageTypes.ELECTRIC)
	assert_eq(DamageTypes.of_weapon(MeleeTable.CLAW), DamageTypes.SLASH)
	assert_eq(DamageTypes.of_weapon(DamageTypes.SHOCK_ID), DamageTypes.ELECTRIC)


func test_guns_quest_rifle_and_burn() -> void:
	assert_eq(DamageTypes.of_weapon(&"pistol"), DamageTypes.PIERCE)
	assert_eq(DamageTypes.of_weapon(&"hand_cannon"), DamageTypes.BLUNT)
	assert_eq(DamageTypes.of_weapon(&"rocket_launcher"), DamageTypes.BLAST)
	assert_eq(DamageTypes.of_weapon(&"ray_gun"), DamageTypes.PLASMA)
	assert_eq(DamageTypes.of_weapon(&"molotov"), DamageTypes.FIRE)
	assert_eq(DamageTypes.of_weapon(&"assault-rifle"), DamageTypes.PIERCE)
	assert_eq(DamageTypes.of_weapon(&"burn"), DamageTypes.FIRE)


func test_read_tables_drops_unknown_types() -> void:
	var dir: String = TestTmp.dir("damage_types") + "/"
	_write(dir + "combat.json", {"schema": "gtai.combat/1", "weapons": {"rifle": {}}})
	_write(
		dir + "rivet_melee.json", {"schema": "gtai.rivet-melee/1", "claw": {"damage_type": "rend"}}
	)
	_write(dir + "melee_weapons.json", {"schema": "gtai.melee-weapons/1", "weapons": {}})
	var guns: Array = [
		{"id": "laser", "damage_type": "laser"}, {"id": "nail", "damage_type": "pierce"}
	]
	_write(dir + "weapons.json", {"schema": "gtai.weapons/1", "weapons": guns})
	var map: Dictionary[StringName, StringName] = DamageTypes.read_tables(dir)
	assert_eq(map.size(), DamageTypes.ALIASES.size() + DamageTypes.GHOSTS.size() + 2)
	assert_false(map.has(&"laser"))
	assert_false(map.has(&"rifle"))
	assert_false(map.has(DamageTypes.SHOCK_ID))
	var claw: StringName = map.get(MeleeTable.CLAW, DamageTypes.NONE)
	var nail: StringName = map.get(&"nail", DamageTypes.NONE)
	assert_eq(claw, DamageTypes.REND)
	assert_eq(nail, DamageTypes.PIERCE)


func _write(path: String, data: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert_not_null(f, path)
	if f != null:
		@warning_ignore("return_value_discarded")
		f.store_string(JSON.stringify(data))
		f.close()


func test_ghost_moves_carry_a_type_but_are_never_resisted() -> void:
	assert_eq(DamageTypes.of_weapon(&"stomp"), DamageTypes.BLUNT)
	assert_eq(DamageTypes.of_weapon(&"stomp_wave"), DamageTypes.BLUNT)
	assert_eq(DamageTypes.of_weapon(&"ram"), DamageTypes.BLUNT)
	assert_eq(DamageTypes.of_weapon(&"deploy_tonnage"), DamageTypes.BLUNT)
	assert_eq(DamageTypes.of_weapon(&"dent_blast"), DamageTypes.BLAST)
	assert_eq(DamageTypes.resisted_type(&"ram"), DamageTypes.NONE)
	assert_eq(DamageTypes.resisted_type(&"dent_blast"), DamageTypes.NONE)
	assert_eq(DamageTypes.resisted_type(&"chainsaw"), DamageTypes.REND)
	assert_eq(DamageTypes.resisted_type(&"burn"), DamageTypes.FIRE)
