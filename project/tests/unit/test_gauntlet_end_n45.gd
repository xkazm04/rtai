extends GutTest
## n45 gauntlet-end: every foe and blast of the street has a name on the end card, a run that
## reached its last wave names nobody, and without a window the switch changes nothing.


func test_what_can_fell_him_on_the_street_has_a_name() -> void:
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var ids: Array = rules.array(rules.raw, "boss_rotation").duplicate()
	ids.append_array([ArenaCarBlasts.WEAPON, ArenaCarRams.WEAPON, &"burn", &"rocket_launcher"])
	for id: Variant in ids:
		assert_ne(RunEndPage.killer(str(id)), "", str(id))
	assert_eq(RunEndPage.killer("torque"), "Torque")


func test_a_run_that_reached_its_last_wave() -> void:
	var lines: PackedStringArray = RunEndPage.describe({"waves": [{"seconds": 61.0}]})
	assert_eq(Array(lines), ["Waves cleared: 1, in 1:01"])


func test_the_switch_is_off_and_known() -> void:
	assert_true(LaunchArgs.is_known(RunEnd.STREET_FLAG))
	assert_false(LaunchArgs.on(RunEnd.STREET_FLAG))
