extends GutTest

const SHIPPED_N43: Array[String] = [
	"bossmind", "claw", "conductor", "halves", "hunt", "hunters", "run", "street", "weight"
]
const SHIPPED_N44: Array[String] = ["impact", "roll", "seen", "solid", "stand", "turns"]


func test_n40_on_implies_n39() -> void:
	var out: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--n40=on"]))
	assert_true(out.has("--n39=on"))


func test_bare_n40_implies_n39() -> void:
	assert_true(NightUmbrella.expand(PackedStringArray(["--n40"])).has("--n39=on"))


func test_explicit_n39_off_wins() -> void:
	var out: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--n40=on", "--n39=off"]))
	assert_false(out.has("--n39=on"))


func test_explicit_earlier_profile_disables_later_defaults() -> void:
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n40=off", "--boss=king"])
	)
	assert_has(out, "--n41=off")
	assert_has(out, "--relay-n41=off")
	assert_has(out, "--boss=king")
	assert_false(out.has("--n39=on"))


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
	assert_has(NightUmbrella.expand(args), "--squad-n41=off")


func test_n41_lane_overrides_and_utility_flags() -> void:
	var flags: Dictionary = {}
	for kind: String in ["experiment", "dev", "capture", "setting"]:
		flags[kind] = {"flag": "--%s-n41" % kind, "kind": kind}
	var table: String = JSON.stringify({"schema": FlagRegistry.SCHEMA, "flags": flags})
	var registry: FlagRegistry = FlagRegistry.parse(table, "n41 test")
	assert_true(registry.ok())
	var args: PackedStringArray = []
	NightUmbrella._set_lanes(args, registry, "on", "-n41")
	assert_eq(args, PackedStringArray(["--experiment-n41=on"]))
	args = PackedStringArray(["--experiment-n41=off"])
	NightUmbrella._set_lanes(args, registry, "on", "-n41")
	assert_eq(args, PackedStringArray(["--experiment-n41=off"]))


func test_shipped_defaults_equal_the_reviewed_profile_and_preserve_switches() -> void:
	var saved: PackedStringArray = TestStateGuard.launch_args()
	var prior: bool = NightUmbrella.comparison
	NightUmbrella.comparison = false
	LaunchArgs.parse([])
	assert_true(NewFoes.on())
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(11))
	assert_has(composer.compose(2), NewFoes.POUNCER)
	assert_true(BossPoseFlag.on())
	assert_true(SoulsN39.on())
	assert_true(SquadN40.enabled())
	assert_true(SquadCarBreak.enabled())
	var defaults: Array[String] = ReplayLog.launch_flags()
	_assert_default_lanes(defaults)
	LaunchArgs.parse(["--n44=on"])
	assert_eq(ReplayLog.launch_flags(), defaults)
	LaunchArgs.parse(["--n44=off"])
	assert_true(LaunchArgs.on("--conductor-n43"))
	assert_false(LaunchArgs.on("--solid-n44"))
	var night: Array[String] = ReplayLog.launch_flags()
	LaunchArgs.parse(["--n43=on"])
	assert_eq(ReplayLog.launch_flags(), night)
	LaunchArgs.parse(["--n43=off"])
	assert_false(LaunchArgs.on("--solid-n44"))
	assert_true(LaunchArgs.on("--mind-n42"))
	assert_false(LaunchArgs.on("--conductor-n43"))
	var before: Array[String] = ReplayLog.launch_flags()
	LaunchArgs.parse(["--n42=on"])
	assert_eq(ReplayLog.launch_flags(), before)
	LaunchArgs.parse(["--n42=off"])
	assert_true(LaunchArgs.on("--n41"))
	assert_false(LaunchArgs.on("--mind-n42"))
	var old: Array[String] = ReplayLog.launch_flags()
	LaunchArgs.parse(["--n41=on"])
	assert_eq(ReplayLog.launch_flags(), old)
	LaunchArgs.parse(["--n41=off", "--rivet-n41=on"])
	assert_false(LaunchArgs.on("--throne-n41"))
	assert_true(LaunchArgs.on("--rivet-n41"))
	NightUmbrella.comparison = prior
	LaunchArgs.parse(saved)


func test_n42_inherits_and_preserves_individual_overrides() -> void:
	var args: PackedStringArray = ["--n42", "--acting-n42=shape", "--mind-n42=off"]
	var out: PackedStringArray = NightUmbrella.expand(args)
	for night: int in [39, 40, 41]:
		assert_has(out, "--n%d=on" % night)
	assert_has(out, "--contact-n42=on")
	assert_has(out, "--finales-n42=on")
	assert_has(out, "--acting-n42=shape")
	assert_false(out.has("--acting-n42=on"))
	assert_has(out, "--mind-n42=off")
	assert_false(out.has("--mind-n42=on"))
	assert_eq(NightUmbrella.expand(out), out)


func test_n43_builds_on_n42_and_leaves_the_held_light_off() -> void:
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n43=on", "--claw-n43=off"])
	)
	for night: int in [39, 40, 41, 42]:
		assert_has(out, "--n%d=on" % night)
	assert_has(out, "--conductor-n43=on")
	assert_has(out, "--claw-n43=off")
	assert_false(out.has("--claw-n43=on"))
	assert_has(out, "--light-n43=off")
	assert_has(NightUmbrella.expand(PackedStringArray(["--light-n43=on"])), "--light-n43=on")
	assert_eq(NightUmbrella.expand(out), out)


func test_n44_builds_on_n43_and_leaves_the_slide_off() -> void:
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n44=on", "--turns-n44=off"])
	)
	for want: String in ["--n43=on", "--conductor-n43=on", "--solid-n44=on", "--turns-n44=off"]:
		assert_has(out, want)
	for held: String in ["--light-n43=off", "--slide-n44=off"]:
		assert_has(out, held)
	assert_has(NightUmbrella.expand(PackedStringArray(["--slide-n44=on"])), "--slide-n44=on")
	assert_eq(NightUmbrella.expand(out), out)


func test_n45_is_opt_in_and_builds_on_n44() -> void:
	for arg: String in NightUmbrella.expand(PackedStringArray([])):
		assert_false(arg.contains("n45"), arg)
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n45=on", "--traffic-n45=off"])
	)
	for want: String in ["--n44=on", "--n43=on", "--boss-beat-n45=on", "--traffic-n45=off"]:
		assert_has(out, want)
	assert_has(out, "--slide-n44=off")
	assert_has(out, "--painted-neck-n45=off")
	assert_eq(NightUmbrella.expand(out), out)


func _assert_default_lanes(defaults: Array[String]) -> void:
	for id: String in SHIPPED_N43:
		assert_eq(LaunchArgs.value("--%s-n43" % id), "on", id)
	for id: String in SHIPPED_N44:
		assert_eq(LaunchArgs.value("--%s-n44" % id), "on", id)
	assert_false(LaunchArgs.on("--slide-n44"))
	assert_false(LightN43.on())
	assert_false(LaunchArgs.on("--hunters-plans"))
	for id: String in ["acting", "contact", "mind", "finales"]:
		assert_eq(LaunchArgs.value("--%s-n42" % id), "on", id)
		if id != "mind":
			assert_false(defaults.has("--%s-n42=on" % id))
	for id: String in ["dent", "printworks", "squad", "rivet", "kronk", "meter", "relay", "throne"]:
		assert_true(LaunchArgs.on("--%s-n41" % id), id)
	for flag: String in [
		"--n42=on",
		"--mind-n42=on",
		"--n41=on",
		"--n40=on",
		"--n39=on",
		"--street-cars=on",
		"--relay-n41=on",
		"--meter-n41=on",
		"--squad-n41=on"
	]:
		assert_has(defaults, flag)
