extends GutTest

var _path: String = TestTmp.dir("replay_flags").path_join("take.json")
var _cli: PackedStringArray
var _sweep: bool
var _wide: bool
var _police: bool
var _guns: bool
var _blade: StringName


func before_each() -> void:
	_cli = LaunchArgs.unknown()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag):
			@warning_ignore("return_value_discarded")
			_cli.append(flag + "=" + LaunchArgs.value(flag))
	_sweep = MeleeHit.sweep
	_wide = MeleeHit.plasma_wide
	_police = StagePolice.sim_police
	_guns = Quest1Session.table_guns
	_blade = Quest1Session.blade


func after_each() -> void:
	LaunchArgs.parse(_cli)
	MeleeHit.sweep = _sweep
	MeleeHit.plasma_wide = _wide
	StagePolice.sim_police = _police
	Quest1Session.table_guns = _guns
	Quest1Session.blade = _blade


func _record(cli: PackedStringArray) -> ReplayLog:
	LaunchArgs.parse(cli)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var loop: SimLoop = SimLoop.new(World.build_context(bus, data, 37))
	ControlsReplay.bind(loop, PlayerActions.shipped())
	loop.start_recording()
	return loop.finish_recording()


func test_flags_round_trip_sorted_with_bare_switches_and_last_value() -> void:
	var tape: ReplayLog = _record(
		[
			"--plasma-wide",
			"--foe-fire=hot",
			"--controls=wheel",
			"--seed=7",
			"--result=file",
			"--rivet-knock=off",
			"--rivet-reload=off",
			"--bot=expert",
			"--foe-shooters=0.5:2",
			"--foe-fire=calm",
			"--look=ink"
		]
	)
	var expected: Array[String] = [
		"--claw-graze", "--foe-fire=calm", "--foe-shooters=0.5:2", "--plasma-wide"
	]
	var flags: Array = tape.to_dict().get("flags", [])
	assert_eq(flags, TestStateGuard.comparison_flags(expected))
	LaunchArgs.parse(["--bot=novice"])
	assert_eq(tape.save(_path), OK)
	var loaded: ReplayLog = ReplayLog.load_file(_path)
	assert_not_null(loaded)
	if loaded != null:
		assert_eq(loaded.to_dict(), tape.to_dict())
		var schema: String = loaded.to_dict().schema
		assert_eq(schema, "gtai.replay/1")


func test_playback_uses_recorded_statics_and_keeps_cli_tooling() -> void:
	var tape: ReplayLog = _record(
		["--melee-sweep=off", "--plasma-wide", "--vault", "--foe-fire=calm", "--controls=legacy"]
	)
	assert_eq(tape.save(_path), OK)
	LaunchArgs.parse(["--replay=here", "--no-vault", "--foe-fire=hot", "--look=x", "--xyz"])
	MeleeHit.sweep = true
	MeleeHit.plasma_wide = false
	assert_not_null(ControlsReplay.load_for_playback(_path))
	assert_false(MeleeHit.sweep)
	assert_true(MeleeHit.plasma_wide)
	assert_eq(LaunchArgs.value("--foe-fire"), "calm")
	assert_true(LaunchArgs.has("--vault"))
	assert_false(LaunchArgs.has("--no-vault"))
	assert_eq(LaunchArgs.value("--replay"), "here")
	assert_eq(LaunchArgs.value("--look"), "x")
	assert_eq(LaunchArgs.unknown(), PackedStringArray(["--xyz"]))
	assert_eq(ControlsMode.id(), &"legacy")
	assert_string_contains(Log.recent()[-1], "recorded flags win")
	var messages: PackedStringArray = Log.recent()
	assert_not_null(ControlsReplay.load_for_playback(_path))
	assert_eq(Log.recent(), messages, "identical launch options need no override notice")


func test_playback_restores_defaults_and_quest_settings_before_world_setup() -> void:
	var tape: ReplayLog = _record(
		["--quest-blade=katana", "--quest-guns=off", "--sim-police", "--plasma-wide=off"]
	)
	assert_eq(tape.save(_path), OK)
	LaunchArgs.parse(["--plasma-wide", "--melee-sweep=off", "--foe-fire=hot"])
	MeleeHit.sweep = false
	MeleeHit.plasma_wide = true
	Quest1Session.table_guns = true
	StagePolice.sim_police = false
	Quest1Session.blade = &""
	assert_not_null(ControlsReplay.load_for_playback(_path))
	assert_true(MeleeHit.sweep)
	assert_false(MeleeHit.plasma_wide)
	assert_false(LaunchArgs.has("--foe-fire"))
	assert_eq(Quest1Session.blade, &"katana")
	assert_false(Quest1Session.table_guns)
	assert_true(StagePolice.sim_police)


func test_absent_flags_keep_launch_options_and_existing_statics() -> void:
	var tape: ReplayLog = _record(
		["--seed=123", "--look=ink", "--wound-hold=off", "--claw-graze=off"]
	)
	# A historical header held controls alone. New recordings always name the profile.
	tape.set_meta(&"record_options", {"controls": {"mode": "wheel"}})
	assert_false(tape.to_dict().has("flags"))
	assert_eq(tape.save(_path), OK)
	LaunchArgs.parse(["--melee-sweep=off", "--foe-fire=hot"])
	MeleeHit.sweep = false
	MeleeHit.plasma_wide = true
	var loaded: ReplayLog = ControlsReplay.load_for_playback(_path)
	assert_not_null(loaded)
	if loaded != null:
		assert_false(loaded.to_dict().has("flags"))
	assert_eq(LaunchArgs.value("--foe-fire"), "hot")
	assert_eq(LaunchArgs.value("--melee-sweep"), "off")
	assert_false(MeleeHit.sweep)
	assert_true(MeleeHit.plasma_wide)


func test_malformed_flags_are_rejected_by_the_log_reader() -> void:
	for invalid: Variant in [null, false, {}, "--vault", ["--vault", 7]]:
		var tape: ReplayLog = ReplayLog.new(37)
		tape.set_meta(&"record_options", {"flags": invalid})
		assert_eq(tape.save(_path), OK)
		assert_null(ReplayLog.load_file(_path), str(invalid))


func test_tape_cannot_override_tooling_or_controls_through_flags() -> void:
	for invalid: String in ["--record=elsewhere", "--controls=legacy", "--bogus"]:
		var tape: ReplayLog = ReplayLog.new(37)
		tape.set_meta(&"record_options", {"flags": ["--plasma-wide", invalid]})
		assert_eq(tape.save(_path), OK)
		LaunchArgs.parse(["--controls=wheel"])
		MeleeHit.plasma_wide = false
		assert_null(ControlsReplay.load_for_playback(_path))
		assert_false(LaunchArgs.has("--record"))
		assert_eq(ControlsMode.id(), &"wheel")
		assert_false(MeleeHit.plasma_wide)


func _graze_after(header: Dictionary) -> bool:
	LaunchArgs.parse([])
	assert_true(ReplayFlags.restore(header, PackedStringArray()))
	return ClawGraze.enabled()


func test_a_tape_from_before_the_flip_replays_with_the_graze_off() -> void:
	assert_false(_graze_after({}), "no flags field")
	assert_false(_graze_after({"flags": []}), "empty flags")
	assert_false(_graze_after({"flags": ["--plasma-wide", "--foe-fire=calm"]}), "other flags only")
	assert_true(LaunchArgs.has("--plasma-wide"), "other switches still restored as recorded")
	assert_eq(LaunchArgs.value("--foe-fire"), "calm")


func test_a_tape_from_after_the_flip_replays_as_recorded() -> void:
	assert_true(_graze_after({"flags": ["--claw-graze", "--plasma-wide"]}))
	assert_true(_graze_after({"flags": ["--claw-graze"]}))
	assert_false(_graze_after({"flags": ["--claw-graze=off"]}))


func test_the_graze_is_recorded_only_when_on() -> void:
	LaunchArgs.parse([])
	assert_eq(ReplayLog.launch_flags(), TestStateGuard.comparison_flags(["--claw-graze"]))
	LaunchArgs.parse(["--claw-graze=off"])
	assert_eq(ReplayLog.launch_flags(), TestStateGuard.comparison_flags())
