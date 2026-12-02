extends GutTest
## wk 02 CL-11: the progress pair keeps every SAV-09 cold path of the quest slots, on its own root.

var root: String
var store: ProgressStore


func before_each() -> void:
	root = SaveKit.scratch().path_join("progress_profile")
	SaveKit.wipe(root)
	store = ProgressStore.new(root)


func after_all() -> void:
	SaveKit.wipe(SaveKit.scratch())


func _data(n: int) -> Dictionary:
	return {"salvage": n}


func _n(data: Dictionary) -> int:
	return GtsvContainer.as_int(data.get("salvage", -1))


func _save(n: int) -> void:
	assert_true(store.save(_data(n)))
	store.flush()


func _path(i: int) -> String:
	return store.slots.slot_path(i)


func test_round_trip_lives_under_progress_and_alternates() -> void:
	_save(1)
	_save(2)
	assert_eq(_n(store.read()), 2)
	assert_true(_path(0).begins_with(root.path_join("progress")))
	var files: Array[String] = SaveKit.census(root)
	assert_eq(
		files,
		(
			["progress/auto_a/state.sav", "progress/auto_b/state.sav", "progress/meta.json"]
			as Array[String]
		)
	)


func test_truncated_flipped_and_zero_length_newest_fall_back_to_the_other_slot() -> void:
	for poke: int in 3:
		SaveKit.wipe(root)
		store = ProgressStore.new(root)
		_save(1)
		_save(2)
		match poke:
			0:
				SaveKit.truncate(_path(1), 20)
			1:
				SaveKit.flip(_path(1), 40)
			2:
				SaveKit.put(_path(1), PackedByteArray())
		assert_eq(_n(store.read()), 1, "poke %d" % poke)
		assert_true(FileAccess.file_exists(_path(1) + ".corrupt"))


func test_missing_slot_and_leftover_tmp() -> void:
	_save(5)
	assert_eq(_n(store.read()), 5)
	SaveKit.put(SlotFile.tmp_path(_path(1)), PackedByteArray([1, 2, 3]))
	assert_eq(_n(store.read()), 5)
	assert_false(FileAccess.file_exists(SlotFile.tmp_path(_path(1))))


func test_a_newer_body_is_refused_kept_and_never_written_over() -> void:
	_save(1)
	var future: Dictionary = {
		"save_version": 1,
		"seq": 9,
		"point": "progress",
		"body": {"schema": ProgressMigrations.SCHEMA, "version": 99, "data": {"salvage": 999}}
	}
	SaveKit.put(_path(1), GtsvContainer.encode(future))
	var kept: PackedByteArray = SaveKit.bytes_of(_path(1))
	assert_eq(store.read(), {})
	assert_true(store.read_only)
	assert_false(store.save(_data(3)))
	store.flush()
	assert_eq(SaveKit.bytes_of(_path(1)), kept)
	assert_false(FileAccess.file_exists(_path(1) + ".corrupt"))


func test_both_slots_corrupt_quarantines_both_and_starts_fresh_with_a_notice() -> void:
	_save(1)
	_save(2)
	SaveKit.flip(_path(0), 40)
	SaveKit.flip(_path(1), 40)
	assert_eq(store.read(), {})
	assert_ne(store.notice, "")
	assert_true(FileAccess.file_exists(_path(0) + ".corrupt"))
	assert_true(FileAccess.file_exists(_path(1) + ".corrupt"))


func test_a_thousand_alternating_writes_leave_exactly_two_slot_files() -> void:
	for n: int in 1000:
		var body: Dictionary = {"schema": ProgressMigrations.SCHEMA, "version": 1, "data": _data(n)}
		var r: SaveWorker.Result = store.worker.write_now({"point": "progress", "body": body})
		assert_eq(r.error, OK)
	assert_eq(
		SaveKit.census(store.slots.root),
		["auto_a/state.sav", "auto_b/state.sav", "meta.json"] as Array[String]
	)
	assert_eq(_n(store.read()), 999)


func test_the_v1_fixture_loads() -> void:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://tests/saves/progress_v1.sav")
	assert_gt(bytes.size(), 0)
	SaveKit.put(_path(0), bytes)
	var book: ProgressLedger = ProgressLedger.shipped().from_dict(store.read())
	assert_eq(book.salvage, 42)
	assert_eq(book.owned, ["hull_1"] as Array[String])
	assert_eq(book.known_weapons, ["chainsaw"] as Array[String])
	assert_eq(book.campaign_unlocks, ["weapon:pistol"] as Array[String])


func test_the_save_autoload_owns_one_lazy_store_per_root() -> void:
	var before: ProgressStore = Save.progress()
	assert_eq(Save.progress(), before)
	Save.use_root(root)
	assert_ne(Save.progress(), before)
	assert_true(Save.progress().slots.root.begins_with(root))
	Save.use_root(Save.DEFAULT_ROOT)
