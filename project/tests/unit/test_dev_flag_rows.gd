extends GutTest
## DevFlagRows answers as the registry does: an -s main script cannot ask LaunchArgs (it compiles
## before the autoloads exist), so dev/flag_rows.gd reads the table itself.


func test_every_row_of_the_real_table_is_judged_as_the_registry_judges_it() -> void:
	var reg: FlagRegistry = FlagRegistry.shared()
	var differ: PackedStringArray = []
	for row: Dictionary in DevFlagRows.rows():
		var flag: String = str(row.get("flag", ""))
		for probe: String in [flag, flag + "x", flag + "-more"]:
			if DevFlagRows.is_known(probe) != reg.is_known(probe):
				@warning_ignore("return_value_discarded")
				differ.append(probe)
	assert_gt(DevFlagRows.rows().size(), 100)
	assert_eq(differ, PackedStringArray())


func test_a_live_row_is_known_and_a_misspelt_flag_is_not() -> void:
	assert_true(DevFlagRows.is_known("--seed"))
	assert_false(DevFlagRows.is_known("--no-such-flag-xyz"))
	assert_false(DevFlagRows.is_known(""))


func test_a_table_without_flag_rows_knows_nothing() -> void:
	assert_eq(DevFlagRows.rows("res://data/tables/bosses.json").size(), 0)
	assert_false(DevFlagRows.is_known("--seed", "res://data/tables/bosses.json"))
