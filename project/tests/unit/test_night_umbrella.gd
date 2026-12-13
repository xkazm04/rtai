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
