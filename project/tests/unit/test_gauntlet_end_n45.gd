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
	var result: Dictionary = {"stood_s": 61.0, "waves": [{"seconds": 61.0}]}
	assert_eq(Array(RunEndPage.describe(result)), ["Waves cleared: 1, in 1:01"])


func test_a_fall_in_the_first_wave_names_the_time_he_stood() -> void:
	var fall: Dictionary = {"death": {"by": "burn", "wave": 1}, "waves": [{}], "stood_s": 3.0}
	assert_eq(RunEndPage.describe(fall)[1], "Stood for 0:03")
	fall["stood_s"] = 0.3
	assert_eq(RunEndPage.describe(fall).size(), 1, "a time of nothing is not told")


func test_a_fall_before_the_first_wave_names_no_wave() -> void:
	var fall: Dictionary = {"death": {"by": "torque", "wave": 0}}
	assert_eq(Array(RunEndPage.describe(fall)), ["Felled by: Torque"])


func test_scrap_is_told_when_there_is_some() -> void:
	var result: Dictionary = {"scrap": 34, "stood_s": 61.0, "waves": [{"seconds": 61.0}]}
	assert_eq(RunEndPage.describe(result)[1], "Scrap earned: 34")
	result["scrap"] = 0
	assert_eq(RunEndPage.describe(result).size(), 1)


func test_the_panel_rests_only_behind_the_card_and_only_when_he_fell() -> void:
	var hud: GauntletHud = autofree(GauntletHud.new())
	hud.run = GauntletRun.new()
	hud.run.alive = false
	assert_false(hud.still(), "the panel of a run without the card is as before")
	hud.rests = true
	assert_true(hud.still())
	hud.run.alive = true
	assert_false(hud.still())


func test_the_switch_is_off_and_known() -> void:
	assert_true(LaunchArgs.is_known(RunEnd.STREET_FLAG))
	assert_false(LaunchArgs.on(RunEnd.STREET_FLAG))
