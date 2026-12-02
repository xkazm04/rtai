extends GutTest
## 09 CH-01: the launch-flag registry (data/tables/launch_flags.json) read by FlagRegistry.

const INT_N36: String = "res://tests/golden/launch_flags/int_n36.json"
const FIXTURE: String = """{"schema": "gtai.launch_flags/1", "flags": {
	"art": {"flag": "--art-", "family": true, "kind": "arm", "area": "05", "sim": false,
		"status": "live", "values": ["off", "on"]},
	"art_old": {"flag": "--art-old-", "family": true, "kind": "arm", "area": "05", "sim": false,
		"status": "retired"},
	"gore": {"flag": "--gore", "kind": "setting", "area": "06", "sim": false, "status": "live",
		"values": ["full", "reduced"], "default": "full"},
	"tape": {"flag": "--tape", "kind": "arm", "area": "04", "sim": true, "status": "live"},
	"gone": {"flag": "--gone", "kind": "arm", "area": "05", "sim": true, "status": "retired"}
}}"""


func _golden() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INT_N36))
	return parsed if parsed is Dictionary else {}


func test_the_shipped_table_loads_and_keeps_every_int_n36_flag() -> void:
	var reg: FlagRegistry = FlagRegistry.shared()
	assert_true(reg.ok(), "the shipped table parses")
	var known: Array = _golden().get("known", [])
	assert_eq(known.size(), 144, "the committed int-n36 fixture")
	for flag: String in known:
		var row: FlagRegistry.Row = reg.row(flag)
		assert_not_null(row, "%s keeps its row" % flag)
		if row != null:
			assert_true(reg.is_known(flag) or row.retired, "%s is known or retired" % flag)


## The old ReplayLog.SIM_FLAGS (24) plus the six n33-n35 sim flags it missed (09 CH-03).
func test_the_sim_rows_are_the_old_sim_flags_list_plus_ch03() -> void:
	var sim: Array = _golden().get("sim", [])
	var want: PackedStringArray = PackedStringArray(sim)
	(
		want
		. append_array(
			[
				"--damage-types",
				"--foe-flank",
				"--foe-press",
				"--foe-sig",
				"--foe-wall",
				"--robot-deaths",
				"--heat-ladder",  # wk 02 CL-15: city sandbox heat (replays hash the meter)
				"--heat-zone",  # wk 02 CL-16
			]
		)
	)
	want.sort()
	assert_eq(FlagRegistry.shared().sim_flags(), want)


func test_rows_families_and_retired_flags() -> void:
	var reg: FlagRegistry = FlagRegistry.parse(FIXTURE, "fixture")
	assert_true(reg.ok())
	assert_eq(reg.known(), PackedStringArray(["--gore", "--tape"]), "exact live rows, sorted")
	assert_eq(reg.sim_flags(), PackedStringArray(["--tape"]), "a retired sim row is not taped")
	assert_true(reg.is_known("--art-rain"), "a family prefix covers its members")
	assert_false(reg.is_known("--art-"), "the bare prefix is not a flag")
	assert_false(reg.is_known("--art-old-cut"), "the longest prefix wins: a retired family")
	assert_false(reg.is_known("--gone"), "a retired row is unknown")
	assert_eq(reg.row("--gore").default_value, "full")
	assert_null(reg.row("--nope"))


func test_invalid_checks_values() -> void:
	var reg: FlagRegistry = FlagRegistry.parse(FIXTURE, "fixture")
	assert_eq(reg.invalid("--gore", "reduced"), "")
	assert_eq(reg.invalid("--gore", "max"), "--gore=max")
	assert_eq(reg.invalid("--gore", ""), "--gore=", 'a bare flag is the value ""')
	assert_eq(reg.invalid("--tape", "anything"), "", "no values: any value")
	assert_eq(reg.invalid("--art-rain", "on"), "", "a family's values apply to every member")
	assert_eq(reg.invalid("--art-rain", "maybe"), "--art-rain=maybe")
	assert_eq(reg.invalid("--gone", "on"), "--gone", "a retired flag is refused")
	assert_eq(reg.invalid("--nope", ""), "--nope")


func test_an_unreadable_table_knows_nothing() -> void:
	for json: String in [
		"[]", '{"schema": "gtai.other/1", "flags": {}}', '{"schema": "gtai.launch_flags/1"}'
	]:
		var reg: FlagRegistry = FlagRegistry.parse(json, "broken")
		assert_false(reg.ok(), json)
		assert_eq(reg.known().size(), 0, json)
		assert_false(reg.is_known("--seed"), json)
	var missing: FlagRegistry = FlagRegistry.parse(
		'{"schema": "gtai.launch_flags/1", "flags": {"x": {"kind": "arm"}}}', "no flag"
	)
	assert_false(missing.ok(), "a row without its flag fails the whole table loudly")
	assert_eq(missing.known().size(), 0)
