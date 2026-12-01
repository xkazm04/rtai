extends GutTest
## 09 CH-01: the street entries declare only their own flags and accept every live registry row,
## with values checked by the row (FP-1).

const Street = preload("res://dev/gauntlet/gauntlet.gd")


func _args(list: Array[String]) -> ArenaArgs:
	return ArenaArgs.parse(PackedStringArray(list))


func test_own_flags_and_registry_rows_pass() -> void:
	var ok: Array[String] = ["--foe-sig=none", "--waves=1", "--gun-cadence=old", "--kill-feed"]
	assert_eq(Street.invalid_flag(_args(ok), Street.KNOWN_FLAGS), "")


func test_a_row_value_outside_its_values_is_refused() -> void:
	var bad: ArenaArgs = _args(["--gun-cadence=bogus"])
	assert_eq(Street.invalid_flag(bad, Street.KNOWN_FLAGS), "--gun-cadence=bogus")
	var off_on: ArenaArgs = _args(["--riot-tell=maybe"])
	assert_eq(Street.invalid_flag(off_on, Street.KNOWN_FLAGS), "--riot-tell=maybe")


func test_unknown_flags_and_own_values_are_refused() -> void:
	assert_eq(Street.invalid_flag(_args(["--nope"]), Street.KNOWN_FLAGS), "--nope")
	assert_eq(Street.invalid_flag(_args(["--waves=0"]), Street.KNOWN_FLAGS), "--waves=0")
	assert_eq(Street.invalid_flag(_args(["--bot=wizard"]), Street.KNOWN_FLAGS), "--bot=wizard")


func test_no_game_flag_is_copied_into_an_entry_list() -> void:
	var entry_valued: PackedStringArray = ["--seed", "--bot", "--result"]
	for flag: String in Street.KNOWN_FLAGS:
		var copy: bool = LaunchArgs.is_known(flag) and not entry_valued.has(flag)
		assert_false(copy, "%s is a registry row: drop the copy" % flag)
