extends GutTest
## PF-02 hitch log v2: one file per session (pid in the name), rotation, the header, phase marks.

var _dir: String = TestTmp.dir("hitch_session")


func before_each() -> void:
	for n: String in DirAccess.get_files_at(_dir):
		assert_eq(DirAccess.remove_absolute(_dir.path_join(n)), OK)


func test_session_file_is_per_process() -> void:
	var path: String = HitchSession.default_path()
	assert_true(path.begins_with(HitchSession.DIR + "/"))
	assert_true(
		HitchSession.id().ends_with("-%d" % OS.get_process_id()), "two processes, two files"
	)
	assert_eq(HitchSession.id(), HitchSession.id(), "stable within a process")


func test_header_names_the_run() -> void:
	var h: Dictionary = HitchSession.header()
	for key: String in ["session", "godot", "exe", "main_scene", "device", "driver", "pid", "utc"]:
		assert_true(h.has(key), key)
	var kind: String = h["kind"]
	var pid: int = h["pid"]
	assert_eq(kind, "session")
	assert_eq(pid, OS.get_process_id())


func test_rotation_keeps_the_newest_files() -> void:
	for i: int in 25:
		_file("2026-12-0%dT000000-%02d.jsonl" % [1 + floori(i / 10.0), i], 10)
	var spare: String = _dir.path_join("2026-12-01T000000-00.jsonl")
	var deleted: int = HitchSession.rotate(_dir, 20, 1 << 20, spare)
	assert_eq(deleted, 4, "24 others, 20 kept")
	var left: PackedStringArray = DirAccess.get_files_at(_dir)
	assert_eq(left.size(), 21)
	assert_true(left.has("2026-12-01T000000-00.jsonl"), "the spare (own session) is never deleted")
	assert_false(left.has("2026-12-01T000000-01.jsonl"), "the oldest go first")
	assert_true(left.has("2026-12-01T000000-05.jsonl"))


func test_rotation_keeps_the_byte_budget() -> void:
	for i: int in 6:
		_file("2026-12-01T00000%d-1.jsonl" % i, 1000)
	var deleted: int = HitchSession.rotate(_dir, 20, 2500)
	assert_eq(deleted, 4)
	assert_eq(DirAccess.get_files_at(_dir).size(), 2)


func test_phases_split_a_frame() -> void:
	var phases: HitchPhases = HitchPhases.new()
	add_child_autofree(phases)
	for i: int in 4:
		await get_tree().process_frame
	var split: Dictionary = phases.split_ms()
	for key: String in ["script_ms", "flush_ms", "draw_ms", "pump_ms", "physics_ms"]:
		assert_true(split.has(key), key)
		var v: float = split[key]
		assert_gte(v, 0.0, key)
	assert_gt(phases.first_us, phases.prev_first_us, "the first mark moves every frame")
	assert_gt(phases.last_us, 0)


func test_recorder_mounts_and_frees_its_phases() -> void:
	var host: Node = Node.new()
	add_child_autofree(host)
	var rec: HitchRecorder = HitchRecorder.new()
	rec.log_path = _dir.path_join("x.jsonl")
	rec.start(get_viewport().get_viewport_rid(), func() -> int: return 0, host)
	assert_eq(host.get_child_count(), 1)
	await get_tree().process_frame
	await get_tree().process_frame
	rec.frame(60.0, 0.0)
	rec.stop()
	assert_eq(rec.records.size(), 1)
	assert_true(rec.records[0].has("script_ms"))
	await get_tree().process_frame
	assert_eq(host.get_child_count(), 0)


func _file(name: String, bytes: int) -> void:
	var f: FileAccess = FileAccess.open(_dir.path_join(name), FileAccess.WRITE)
	assert_true(f.store_buffer(_bytes(bytes)))
	f.close()


static func _bytes(n: int) -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	b.resize(n)
	return b
