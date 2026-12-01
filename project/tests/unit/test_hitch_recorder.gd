extends GutTest
## TEL-03 hitch log: frames over 25 ms are recorded, attributed and written as JSONL.

var _path: String = TestTmp.dir("hitches").path_join("hitches.jsonl")


func before_each() -> void:
	if FileAccess.file_exists(_path):
		assert_eq(DirAccess.remove_absolute(_path), OK)


func test_attribution_rule() -> void:
	var base: Dictionary = {
		"wall_ms": 60.0,
		"canary_gap_ms": 1.0,
		"pipelines": 0,
		"game_ms": 1.0,
		"render_cpu_ms": 1.0,
		"render_gpu_ms": 0.5,
	}
	assert_eq(HitchRecorder.attribute(base), "unexplained")
	assert_eq(HitchRecorder.attribute(_with(base, "canary_gap_ms", 55.0)), "outside")
	assert_eq(HitchRecorder.attribute(_with(base, "pipelines", 2)), "pipeline")
	assert_eq(HitchRecorder.attribute(_with(base, "game_ms", 40.0)), "game")
	assert_eq(HitchRecorder.attribute(_with(base, "render_gpu_ms", 45.0)), "render")
	assert_eq(HitchRecorder.attribute(_with(base, "draw_ms", 40.0)), "present")
	assert_eq(HitchRecorder.attribute(_with(base, "script_ms", 31.0)), "script")
	assert_eq(HitchRecorder.attribute(_with(base, "flush_ms", 30.0)), "flush")
	assert_eq(HitchRecorder.attribute(_with(base, "pump_ms", 29.0)), "unexplained")
	assert_eq(
		HitchRecorder.attribute(_with(_with(base, "pump_ms", 29.0), "physics_ms", 1.0)), "pump"
	)
	assert_eq(HitchRecorder.attribute_v1(_with(base, "script_ms", 31.0)), "unexplained")
	var split: Dictionary = _with(_with(base, "script_ms", 16.0), "flush_ms", 15.0)
	assert_eq(HitchRecorder.attribute(split), "script", "the pass and its flush are script work")


func test_v1_causes_come_before_the_phases() -> void:
	var rec: Dictionary = {
		"wall_ms": 60.0,
		"canary_gap_ms": 1.0,
		"pipelines": 1,
		"game_ms": 1.0,
		"render_cpu_ms": 1.0,
		"render_gpu_ms": 0.5,
		"script_ms": 50.0,
	}
	assert_eq(HitchRecorder.attribute(rec), "pipeline")
	rec["pipelines"] = 0
	rec["game_ms"] = 40.0
	assert_eq(HitchRecorder.attribute(rec), "game", "the World's loop is inside script: game first")


func test_only_long_frames_are_recorded_and_written() -> void:
	var rec: HitchRecorder = HitchRecorder.new()
	rec.log_path = _path
	rec.start(get_viewport().get_viewport_rid(), func() -> int: return 42)
	rec.frame(16.0, 1.0)
	rec.frame(30.0, 25.0)
	rec.stop()
	assert_eq(rec.records.size(), 1)
	var first: Dictionary = rec.records[0]
	var cause: String = first["cause"]
	var tick: int = first["tick"]
	assert_eq(cause, "game")
	assert_eq(tick, 42)
	var lines: PackedStringArray = FileAccess.get_file_as_string(_path).strip_edges().split("\n")
	assert_eq(lines.size(), 2, "the session header, then the record")
	assert_string_contains(lines[0], '"kind":"session"')
	assert_string_contains(lines[1], '"cause":"game"')
	assert_string_contains(lines[1], '"session":"%s"' % HitchSession.id())
	assert_string_contains(lines[1], '"pump_ms":')


func test_one_header_per_session_file() -> void:
	for i: int in 2:
		var rec: HitchRecorder = HitchRecorder.new()
		rec.log_path = _path
		rec.start(get_viewport().get_viewport_rid(), func() -> int: return i)
		rec.frame(40.0, 1.0)
		rec.frame(40.0, 1.0)
		rec.stop()
	var lines: PackedStringArray = FileAccess.get_file_as_string(_path).strip_edges().split("\n")
	assert_eq(lines.size(), 5)
	var headers: int = 0
	for line: String in lines:
		headers += 1 if line.contains('"kind":"session"') else 0
	assert_eq(headers, 1)


func test_below_the_threshold_costs_little_and_writes_nothing() -> void:
	var rec: HitchRecorder = HitchRecorder.new()
	rec.log_path = _path
	rec.start(get_viewport().get_viewport_rid(), func() -> int: return 0)
	var t0: int = Time.get_ticks_usec()
	for i: int in 2000:
		rec.frame(16.0, 1.0)
	var mean_us: float = (Time.get_ticks_usec() - t0) / 2000.0
	rec.stop()
	gut.p("hitch recorder below threshold: %.2f us a frame" % mean_us)
	assert_eq(rec.records.size(), 0)
	assert_false(FileAccess.file_exists(_path), "no file without a hitch")
	assert_lt(mean_us, 200.0, "PF-02 budget is 20 us; 10x for a busy machine")


func test_canary_sees_a_whole_process_gap_only_when_it_is_blocked() -> void:
	var canary: FrameCanary = FrameCanary.new()
	canary.start()
	OS.delay_msec(30)
	var gap: float = canary.take_max_gap_ms()
	canary.stop()
	assert_lt(gap, 25.0, "a busy main thread does not stop the canary thread")


static func _with(d: Dictionary, key: String, value: Variant) -> Dictionary:
	var out: Dictionary = d.duplicate()
	out[key] = value
	return out
