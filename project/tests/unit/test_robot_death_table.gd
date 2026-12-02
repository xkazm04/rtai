extends GutTest
## n36 routes R1: robot_deaths.json declares the robot type deaths the game plays. The shipped
## table round-trips the n35 deaths exactly (the constants and dispatch it replaced are pinned
## here), and a broken row is reported, never played.

## n35's RobotDeathType.KINDS, BLADES, KIND_TYPES and RobotDeaths.make, as they were in code.
const N35_KINDS: Dictionary[StringName, StringName] = {
	&"pierce": &"robot_riddled",
	&"slash": &"robot_cut",
	&"rend": &"robot_torn",
	&"plasma": &"robot_melted",
	&"fire": &"robot_burnt",
	&"blast": &"robot_blown",
	&"blunt": &"robot_crumpled",
}
const N35_DRAWS: Dictionary[StringName, StringName] = {
	&"robot_riddled": &"fall",
	&"robot_cut": &"cut",
	&"robot_torn": &"burst",
	&"robot_melted": &"hole",
	&"robot_burnt": &"fall",
	&"robot_blown": &"burst",
	&"robot_crumpled": &"fall",
}
const N35_BLADES: Array[StringName] = [&"katana", &"plasma_sword", &"chainsaw"]
const N35_KIND_TYPES: Dictionary[StringName, StringName] = {&"burned": &"fire", &"blown": &"blast"}


func _parse(json: String) -> RobotDeathTable:
	return RobotDeathTable.from_table(DataTable.parse(json, RobotDeathTable.SCHEMA, "t.json"))


func test_the_shipped_table_reads_clean() -> void:
	var t: RobotDeathTable = RobotDeathTable.load_table()
	assert_eq(t.problems, [] as Array[String])


func test_every_type_plays_its_n35_death() -> void:
	for type: StringName in DamageTypes.ALL:
		var want: StringName = N35_KINDS.get(type, RobotDeathType.STANDARD)
		assert_eq(RobotDeathType.kind_of(type, true), want, String(type))
	assert_eq(RobotDeathType.kinds(), N35_KINDS)
	assert_eq(RobotDeathType.kind_of(DamageTypes.ELECTRIC, true), &"death_robot")


func test_every_death_is_drawn_by_its_n35_fx() -> void:
	var t: RobotDeathTable = RobotDeathTable.shipped()
	for death: StringName in N35_DRAWS:
		assert_eq(t.draw_of(death), N35_DRAWS[death], String(death))
	assert_true(RobotDeaths.make(&"robot_cut") is RobotDeathCut)
	assert_true(RobotDeaths.make(&"robot_melted") is RobotDeathHole)
	assert_true(RobotDeaths.make(&"robot_torn") is RobotDeathBurst)
	assert_true(RobotDeaths.make(&"robot_blown") is RobotDeathBurst)
	assert_true(RobotDeaths.make(&"robot_burnt") is RobotDeathFall)
	assert_true(RobotDeaths.make(&"robot_riddled") is RobotDeathFall)
	assert_true(RobotDeaths.make(&"robot_crumpled") is RobotDeathFall)
	assert_true(RobotDeaths.make(&"nope") is RobotDeathFall, "unknown: the fall")


func test_blades_kind_types_and_the_boss_are_n35s() -> void:
	var blades: Array[StringName] = RobotDeathType.blades().duplicate()
	blades.sort()
	var want: Array[StringName] = N35_BLADES.duplicate()
	want.sort()
	assert_eq(blades, want)
	assert_eq(RobotDeathType.kind_types(), N35_KIND_TYPES)
	var t: RobotDeathTable = RobotDeathTable.shipped()
	assert_true(t.boss(&"war_machine"), "the war machine draws at boss scale")
	for kind: StringName in [&"robot_thug", &"robot_gunner", &"sentry_turret", &"shield_robot"]:
		assert_false(t.boss(kind), String(kind))
	assert_eq(t.finishes[&"war_machine"], [&"blast", &"rend"] as Array[StringName])


func test_each_boss_finish_is_a_burst() -> void:
	var t: RobotDeathTable = RobotDeathTable.shipped()
	for boss: StringName in t.finishes:
		for type: StringName in t.finishes[boss]:
			assert_eq(t.draw_of(t.death_of(type, &"")), &"burst", "%s %s" % [boss, type])


func test_a_broken_row_is_reported_and_not_played() -> void:
	var t: RobotDeathTable = _parse(
		(
			'{"schema": "gtai.robot_deaths/1", "blades": [], "kind_types": {"x": "acid"},'
			+ ' "bosses": {}, "deaths": {"acid": {"death": "robot_x", "draw": "fall"},'
			+ ' "fire": {"death": "robot_y", "draw": "melt"}}}'
		)
	)
	assert_eq(t.problems.size(), 3, str(t.problems))
	assert_false(t.deaths.has(&"acid"), "an unknown type plays nothing")
	assert_false(t.deaths.has(&"fire"), "an unknown draw plays nothing")
	assert_eq(t.death_of(&"acid", &"std"), &"std")
	assert_eq(t.kind_types[&"x"], DamageTypes.NONE)


func test_a_wrong_schema_reads_empty() -> void:
	var t: RobotDeathTable = _parse('{"schema": "gtai.other/1", "deaths": {}}')
	assert_false(t.problems.is_empty())
	assert_true(t.deaths.is_empty())
	assert_eq(t.death_of(&"fire", &"death_robot"), &"death_robot")


func test_a_blade_finish_names_a_type_death_or_keeps_the_cut() -> void:
	var t: RobotDeathTable = _parse(
		(
			'{"schema": "gtai.robot_deaths/1", "blades": ["chainsaw"], "kind_types": {},'
			+ ' "deaths": {"rend": {"death": "robot_torn", "draw": "burst"}},'
			+ ' "bosses": {"boss": {"finishes": ["rend"], "blade_finishes": {"chainsaw": "rend"}}}}'
		)
	)
	assert_eq(t.problems, [] as Array[String])
	assert_eq(t.blade_finish(&"boss", &"chainsaw", &"robot_cut"), &"robot_torn")
	assert_eq(t.blade_finish(&"boss", &"katana", &"robot_cut"), &"robot_cut")
	assert_eq(t.blade_finish(&"robot_thug", &"chainsaw", &"robot_cut"), &"robot_cut")
