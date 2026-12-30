extends GutTest
## 09 CH-03: the sim flags flipped after the hand-kept list (n33-n35) are sim rows now, so a tape
## names them and replays with no command-line flag. Before CH-03 the header lacked them and the
## playback ran typed damage on: the tape diverged.

var _path: String = TestTmp.dir("replay_sim_flags").path_join("take.json")
var _cli: PackedStringArray


func before_each() -> void:
	_cli = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _record(cli: PackedStringArray) -> ReplayLog:
	LaunchArgs.parse(cli)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var loop: SimLoop = SimLoop.new(World.build_context(bus, data, 37))
	ControlsReplay.bind(loop, PlayerActions.shipped())
	loop.start_recording()
	return loop.finish_recording()


func test_a_tape_names_the_n33_to_n35_sim_flags_and_replays_without_them_on_the_cli() -> void:
	var cli: PackedStringArray = [
		"--damage-types=off",
		"--foe-sig=none",
		"--foe-press=off",
		"--foe-wall=hold",
		"--foe-flank=cover",
		"--robot-deaths=off"
	]
	var tape: ReplayLog = _record(cli)
	var flags: Array = tape.to_dict().get("flags", [])
	for arg: String in cli:
		assert_has(flags, arg, "the tape names %s" % arg)
	assert_eq(tape.save(_path), OK)
	LaunchArgs.parse([])
	assert_true(DamageResist.on(), "no flag on the command line: typed damage is on")
	assert_not_null(ControlsReplay.load_for_playback(_path))
	assert_false(DamageResist.on(), "the tape's --damage-types=off wins")
	assert_eq(LaunchArgs.value("--foe-wall"), "hold")
	assert_false(RobotDeathType.on())


func test_the_taped_squad_car_rule_wins_over_the_playback_command_line() -> void:
	for recorded: String in ["on", "off"]:
		var arg: String = "--squad-n41=" + recorded
		var tape: ReplayLog = _record(["--n41=on", arg])
		var flags: Array = tape.to_dict().get("flags", [])
		assert_has(flags, arg)
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--n41=on", "--squad-n41=" + ("off" if recorded == "on" else "on")])
		assert_eq(SquadCarBreak.enabled(), recorded != "on")
		assert_not_null(ControlsReplay.load_for_playback(_path))
		assert_eq(SquadCarBreak.enabled(), recorded == "on")
		assert_eq(SquadCars.new().scatter != null, recorded == "on")


func test_a_taped_parent_squad_veto_survives_the_n41_umbrella() -> void:
	var tape: ReplayLog = _record(["--n41=on", "--squad-n40=off"])
	var flags: Array = tape.to_dict().get("flags", [])
	assert_has(flags, "--squad-n40=off")
	assert_has(flags, "--squad-n41=on")
	assert_eq(tape.save(_path), OK)
	LaunchArgs.parse(["--n41=on", "--squad-n40=on"])
	assert_true(SquadN40.enabled())
	assert_not_null(ControlsReplay.load_for_playback(_path))
	assert_true(SquadCarBreak.enabled())
	assert_false(SquadN40.enabled())


func test_pre_promotion_header_keeps_the_old_profile_and_explicit_lane() -> void:
	LaunchArgs.parse(["--n41=on"])
	assert_true(ReplayFlags.restore({"flags": ["--squad-n41=on"]}, []))
	assert_false(LaunchArgs.on("--n41"))
	assert_false(LaunchArgs.on("--relay-n41"))
	assert_true(LaunchArgs.on("--squad-n41"))


func test_n44_rules_follow_the_header_across_promotion() -> void:
	for mode: String in ["on", "off"]:
		var tape: ReplayLog = _record(["--n44=on", "--solid-n44=" + mode])
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--n44=off" if mode == "on" else "--n44=on"])
		assert_not_null(ControlsReplay.load_for_playback(_path))
		assert_eq(LaunchArgs.value("--solid-n44"), mode)
	LaunchArgs.parse(["--n44=on"])
	assert_true(ReplayFlags.restore({"flags": ["--n43=on"]}, []))
	assert_false(LaunchArgs.on("--solid-n44"))
	assert_true(LaunchArgs.on("--conductor-n43"))


func test_n45_mends_follow_the_header_across_promotion() -> void:
	for mode: String in ["on", "off"]:
		var tape: ReplayLog = _record(["--n44=on", "--walk-in-n45=" + mode])
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--n45=off" if mode == "on" else "--n45=on"])
		assert_not_null(ControlsReplay.load_for_playback(_path))
		assert_eq(LaunchArgs.value("--walk-in-n45"), mode)
	assert_true(ReplayFlags.restore({"flags": ["--n44=on", "--n43=on", "--solid-n44=on"]}, []))
	assert_true(LaunchArgs.on("--solid-n44"))
	for flag: String in ["--street-wrecks-n45", "--torque-walls-n45", "--walk-in-n45"]:
		assert_false(LaunchArgs.on(flag), "a tape from before plays without " + flag)


func test_n43_rules_follow_the_header_across_promotion() -> void:
	for mode: String in ["on", "off"]:
		var tape: ReplayLog = _record(["--n43=on", "--conductor-n43=" + mode])
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--n43=off" if mode == "on" else "--n43=on"])
		assert_not_null(ControlsReplay.load_for_playback(_path))
		assert_eq(LaunchArgs.value("--conductor-n43"), mode)
	LaunchArgs.parse(["--n43=on"])
	assert_true(ReplayFlags.restore({"flags": ["--n42=on"]}, []))
	assert_false(LaunchArgs.on("--conductor-n43"))
	assert_true(LaunchArgs.on("--mind-n42"))


func test_n42_decisions_follow_the_header_across_promotion() -> void:
	for mode: String in ["on", "off"]:
		var tape: ReplayLog = _record(["--n42=on", "--mind-n42=" + mode])
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--n42=off" if mode == "on" else "--n42=on"])
		assert_not_null(ControlsReplay.load_for_playback(_path))
		assert_eq(LaunchArgs.value("--mind-n42"), mode)
	LaunchArgs.parse(["--n42=on"])
	assert_true(ReplayFlags.restore({"flags": ["--n41=on"]}, []))
	assert_false(LaunchArgs.on("--mind-n42"))
	assert_true(LaunchArgs.on("--n41"))
	assert_true(ReplayFlags.restore({"flags": ["--n41=on", "--mind-n42=on"]}, []))
	assert_true(LaunchArgs.on("--mind-n42"))
