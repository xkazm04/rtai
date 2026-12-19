extends GutTest
## SIM-05 log mechanics: sparse input, lookup, JSON round trip, refusal of a foreign schema.

var _path: String = TestTmp.dir("replay_log").path_join("log.json")


func before_all() -> void:
	assert_eq(DirAccess.make_dir_recursive_absolute(_path.get_base_dir()), OK)


func test_input_is_packed_losslessly() -> void:
	var input: TickInput = TickInput.new(0b1011, -127, 99)
	var back: TickInput = TickInput.unpack(input.pack())
	assert_eq([back.buttons, back.move_x, back.move_y], [0b1011, -127, 99])
	assert_true(back.is_pressed(3))
	assert_false(back.is_pressed(2))


func test_only_changes_are_stored_and_lookup_holds_between() -> void:
	var log: ReplayLog = ReplayLog.new(3)
	for tick: int in 10:
		log.record_input(tick, TickInput.new(1 if tick >= 4 else 0))
	assert_eq(log.input_changes(), 1)
	assert_eq(log.input_at(3).buttons, 0)
	assert_eq(log.input_at(4).buttons, 1)
	assert_eq(log.input_at(9).buttons, 1)


func test_json_round_trip() -> void:
	var log: ReplayLog = ReplayLog.new(0xDEADBEEF)
	log.record_input(2, TickInput.new(3, 10, -10))
	log.ticks = 120
	log.final_hash = "abc"
	log.checkpoints.assign(["h1", "h2"])
	log.timeline.assign(["5 wanted_changed [1]"])
	assert_eq(log.save(_path), OK)
	var back: ReplayLog = ReplayLog.load_file(_path)
	assert_not_null(back)
	assert_eq(log.first_divergence(back), "")
	assert_eq(back.input_at(2).move_y, -10)


func test_divergence_is_reported() -> void:
	var a: ReplayLog = ReplayLog.new(1)
	var b: ReplayLog = ReplayLog.new(1)
	a.checkpoints.assign(["x", "y"])
	b.checkpoints.assign(["x", "z"])
	assert_eq(a.first_divergence(b), "state hash differs at tick 120")
	b.build = "other"
	assert_string_starts_with(a.first_divergence(b), "build ")


func test_world_without_controls_binding_takes_its_flags_at_creation() -> void:
	LaunchArgs.parse(["--traffic-yields", "--look=ink", "--bikes=0", "--bikes=1"])
	var tape: ReplayLog = ReplayLog.new(7)
	LaunchArgs.parse()
	var expected: Array[String] = ["--bikes=1", "--claw-graze", "--traffic-yields"]
	var flags: Array = tape.to_dict().get("flags", [])
	assert_eq(flags, TestStateGuard.comparison_flags(expected))
	assert_eq(tape.save(_path), OK)
	assert_eq(ReplayLog.load_file(_path).to_dict(), tape.to_dict())
	tape.set_meta(&"record_options", {"controls": {"mode": "wheel"}})
	assert_false(tape.to_dict().has("flags"), "an explicitly bound unflagged session wins")


func test_foreign_schema_is_refused() -> void:
	var file: FileAccess = FileAccess.open(_path, FileAccess.WRITE)
	assert_true(file.store_string('{"schema": "gtai.other/1", "tick_rate": 60}'))
	file.close()
	assert_null(ReplayLog.load_file(_path))


## 09 CH-12 survivors: valid JSON that is not an object is refused; a non-number field reads as -1.
func test_a_json_array_is_refused_and_a_non_number_reads_minus_one() -> void:
	var file: FileAccess = FileAccess.open(_path, FileAccess.WRITE)
	assert_true(file.store_string("[1, 2]"))
	file.close()
	assert_null(ReplayLog.load_file(_path), "an array is not a log")
	var log: ReplayLog = ReplayLog.new(5)
	assert_eq(log.save(_path), OK)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_path))
	var d: Dictionary = parsed if parsed is Dictionary else {}
	d["ticks"] = "many"
	file = FileAccess.open(_path, FileAccess.WRITE)
	assert_true(file.store_string(JSON.stringify(d)))
	file.close()
	var loaded: ReplayLog = ReplayLog.load_file(_path)
	assert_not_null(loaded)
	if loaded != null:
		assert_eq(loaded.ticks, -1, "anything that is not a number reads as -1")


func test_tampering_past_the_last_change_inserts_it() -> void:
	var log: ReplayLog = ReplayLog.new(3)
	log.record_input(2, TickInput.new(1))
	log.tamper_input(9, TickInput.new(4))
	assert_eq(log.input_changes(), 2)
	assert_eq(log.input_at(9).buttons, 4)
	assert_eq(log.input_at(5).buttons, 1)


func test_a_saved_tape_keeps_its_start_cash_and_an_old_one_has_none() -> void:
	var log: ReplayLog = ReplayLog.new(7)
	log.set_meta(&"record_options", {"start_cash": 1350})
	assert_eq(log.save(_path), OK)
	var back: ReplayLog = ReplayLog.load_file(_path)
	var header: Dictionary = back.get_meta(&"record_options", {})
	assert_eq(Quest1Externals.start_cash_of(header), 1350)
	var plain: ReplayLog = ReplayLog.new(7)
	assert_eq(plain.save(_path), OK)
	var old: Dictionary = ReplayLog.load_file(_path).get_meta(&"record_options", {})
	assert_false(old.has("start_cash"))
	assert_eq(Quest1Externals.start_cash_of(old), 0)
