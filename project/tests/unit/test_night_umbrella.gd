extends GutTest


func test_n40_on_implies_n39() -> void:
	var out: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--n40=on"]))
	assert_true(out.has("--n39=on"))


func test_bare_n40_implies_n39() -> void:
	assert_true(NightUmbrella.expand(PackedStringArray(["--n40"])).has("--n39=on"))


func test_explicit_n39_off_wins() -> void:
	var out: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--n40=on", "--n39=off"]))
	assert_false(out.has("--n39=on"))


func test_nothing_without_the_umbrella() -> void:
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n40=off", "--boss=king"])
	)
	assert_eq(out.size(), 2)


func test_launch_args_see_the_implied_night() -> void:
	LaunchArgs.parse(PackedStringArray(["--n40=on"]))
	var n39: bool = LaunchArgs.on("--n39")
	var stack: bool = LaunchArgs.on("--duel-stack")
	LaunchArgs.parse()
	assert_true(n39)
	assert_true(stack)


func test_n41_inherits_both_nights_and_respects_explicit_opt_out() -> void:
	var all_on: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--n41"]))
	assert_true(all_on.has("--n40=on"))
	assert_true(all_on.has("--n39=on"))
	assert_eq(NightUmbrella.expand(all_on), all_on)
	var off: PackedStringArray = PackedStringArray(["--n40=off", "--n41=on"])
	var result: PackedStringArray = NightUmbrella.expand(off)
	assert_false(result.has("--n40=on"))
	assert_false(result.has("--n39=on"))


func test_last_umbrella_value_wins_as_in_launch_args() -> void:
	var args: PackedStringArray = PackedStringArray(["--n41=on", "--n41=off"])
	assert_eq(NightUmbrella.expand(args), args)


func test_n41_lane_overrides_and_utility_flags() -> void:
	var flags: Dictionary = {}
	for kind: String in ["experiment", "dev", "capture", "setting"]:
		flags[kind] = {"flag": "--%s-n41" % kind, "kind": kind}
	var table: String = JSON.stringify({"schema": FlagRegistry.SCHEMA, "flags": flags})
	var registry: FlagRegistry = FlagRegistry.parse(table, "n41 test")
	assert_true(registry.ok())
	var args: PackedStringArray = []
	NightUmbrella._enable_lanes(args, registry)
	assert_eq(args, PackedStringArray(["--experiment-n41=on"]))
	args = PackedStringArray(["--experiment-n41=off"])
	NightUmbrella._enable_lanes(args, registry)
	assert_eq(args, PackedStringArray(["--experiment-n41=off"]))
