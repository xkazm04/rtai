extends GutTest

var _path: String = TestTmp.dir("unit").path_join("checkpoint.json")


func _sample() -> Checkpoint:
	var c: Checkpoint = Checkpoint.new()
	c.quest = "collect-call"
	c.beat = "b4-dock"
	c.tick = 6042
	c.master_seed = 20261102
	c.state_hash = "a".repeat(64)
	c.input_ticks.assign([0, 10, 400])
	c.inputs.assign([TickInput.new().pack(), TickInput.new(1, 127, 0).pack(), 12345678901])
	return c


func test_save_and_load_round_trip() -> void:
	var c: Checkpoint = _sample()
	assert_eq(c.save(_path), OK)
	var back: Checkpoint = Checkpoint.load_file(_path)
	assert_not_null(back)
	assert_eq(JSON.stringify(back.to_dict()), JSON.stringify(c.to_dict()))
	assert_eq(back.inputs[2], 12345678901, "48-bit packed inputs survive JSON")
	Checkpoint.erase(_path)
	assert_false(FileAccess.file_exists(_path))


func test_wrong_schema_or_version_is_refused() -> void:
	var d: Dictionary = _sample().to_dict()
	d["version"] = 2
	assert_null(Checkpoint.from_json(JSON.stringify(d)))
	d["version"] = 1
	d["schema"] = "gtai.replay/1"
	assert_null(Checkpoint.from_json(JSON.stringify(d)))
	assert_null(Checkpoint.from_json("not json"))


func test_mismatched_tape_is_refused() -> void:
	var d: Dictionary = _sample().to_dict()
	d["inputs"] = [1]
	assert_null(Checkpoint.from_json(JSON.stringify(d)))


func test_tape_plays_history_then_records_live() -> void:
	var tape: InputTape = InputTape.new(InputSource.new())
	var ticks: Array[int] = [0, 5]
	var inputs: Array[int] = [TickInput.new(1).pack(), TickInput.new(2).pack()]
	tape.preload_history(ticks, inputs, 8)
	assert_eq(tape.sample(3).buttons, 1)
	assert_eq(tape.sample(7).buttons, 2)
	assert_eq(tape.sample(8).buttons, 0, "live (idle) from play_until on")
	var h: Array[Array] = tape.history_before(8)
	assert_eq(h[0], [0, 5])
	assert_eq(tape.change_ticks, [0, 5, 8] as Array[int])


func test_unknown_or_malformed_cadence_is_refused() -> void:
	for profile: Variant in ["automatic", 1, null, ["old"]]:
		var data: Dictionary = _sample().to_dict()
		data["cadence"] = profile
		assert_null(Checkpoint.from_json(JSON.stringify(data)))


func test_start_cash_rides_only_when_above_zero_and_absent_reads_as_zero() -> void:
	var plain: Dictionary = _sample().to_dict()
	assert_false(plain.has("start_cash"), "a run from 0 writes what it wrote before")
	assert_eq(Checkpoint.from_json(JSON.stringify(plain)).start_cash, 0)
	var banked: Checkpoint = _sample()
	banked.start_cash = 1350
	var back: Checkpoint = Checkpoint.from_json(JSON.stringify(banked.to_dict()))
	assert_eq(back.start_cash, 1350)
	var bad: Dictionary = banked.to_dict()
	for value: Variant in [-5, "1350", null]:
		bad["start_cash"] = value
		assert_null(Checkpoint.from_json(JSON.stringify(bad)), str(value))


func test_the_v1_fixture_reads_with_no_start_cash() -> void:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://tests/saves/v1.sav")
	var d: GtsvContainer.Decoded = GtsvContainer.decode(bytes)
	var body: Dictionary = SaveMigrations.migrate(d.envelope).get("body", {})
	var cp: Checkpoint = CheckpointSlot.read(body)
	assert_not_null(cp)
	assert_eq(cp.start_cash, 0)
	assert_eq(cp.to_dict(), Checkpoint.from_json(JSON.stringify(body)).to_dict())
	assert_false(cp.to_dict().has("start_cash"))
