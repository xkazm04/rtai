extends GutTest
## SettingsStore on SAV-10: defaults, merge, clamp, unknown keys, the corrupt-file rename and
## notice, the 1 s debounce, flush, the SAV-03 write (a failed tmp leaves the old file), binding
## rows and in-memory overrides. Every file lives under TestTmp (user:// is shared).

static var _runs: int = 0

var _dir: String = ""
var _now: int = 0


func before_each() -> void:
	_runs += 1
	_dir = TestTmp.dir("settings_store_%d" % _runs)
	_now = 10000


func after_each() -> void:
	SlotFile.after_tmp = Callable()


func _store() -> SettingsStore:
	var s: SettingsStore = SettingsStore.open(_device(), _profile())
	s.clock = func() -> int: return _now
	return s


func _device() -> String:
	return _dir.path_join("device/settings.json")


func _profile() -> String:
	return _dir.path_join("profile/prefs.json")


func _write(path: String, text: String) -> void:
	assert_eq(DirAccess.make_dir_recursive_absolute(path.get_base_dir()), OK)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert_true(f.store_string(text))
	f.close()


func test_defaults_with_no_file() -> void:
	var s: SettingsStore = _store()
	assert_almost_eq(s.f(&"audio_master"), 0.8, 0.0001)
	assert_false(s.b(&"reduced_motion"))
	assert_eq(s.i(&"frame_cap"), 0)
	assert_eq(s.s(&"frame_pacing"), "efficient")
	assert_eq(s.bindings(), [] as Array[Dictionary])
	assert_eq(s.take_notice(), &"")


func test_merge_over_defaults_clamps_and_ignores_unknown_keys() -> void:
	var dev: String = '{"schema": "gtai.settings/2", "values": {"audio_master": 7.0, "frame_cap": 33, '
	dev += '"display_window": "fullscreen", "nope": 1, "reduced_motion": true}}'
	_write(_device(), dev)
	_write(_profile(), '{"schema": "gtai.prefs/1", "values": {"reduced_motion": true}}')
	var s: SettingsStore = _store()
	assert_almost_eq(s.f(&"audio_master"), 1.0, 0.0001, "clamped to max")
	assert_eq(s.i(&"frame_cap"), 0, "not an option: the default")
	assert_eq(s.s(&"display_window"), "fullscreen")
	assert_true(s.b(&"reduced_motion"), "profile key read from the profile file")
	assert_false(s.keys.has(&"nope"))
	assert_eq(str(s.value(&"nope")), "<null>")


func test_a_key_in_the_wrong_scope_file_is_ignored() -> void:
	_write(_device(), '{"schema": "gtai.settings/2", "values": {"reduced_motion": true}}')
	assert_false(_store().b(&"reduced_motion"))


func test_corrupt_file_is_renamed_defaults_load_and_the_notice_queues_once() -> void:
	_write(_device(), '{"schema": "gtai.settings/2", "values": {"audio_ma')
	var s: SettingsStore = _store()
	assert_almost_eq(s.f(&"audio_master"), 0.8, 0.0001)
	assert_false(FileAccess.file_exists(_device()), "moved aside")
	var aside: PackedStringArray = DirAccess.get_files_at(_device().get_base_dir())
	assert_eq(aside.size(), 1)
	assert_true(aside[0].begins_with("settings.corrupt-") and aside[0].ends_with(".json"), aside[0])
	assert_eq(s.take_notice(), SettingsStore.NOTICE_CORRUPT)
	assert_eq(s.take_notice(), &"", "once")


func test_garbage_profile_is_renamed_too() -> void:
	_write(_profile(), "\u0000\u0001garbage")
	var s: SettingsStore = _store()
	assert_eq(s.take_notice(), SettingsStore.NOTICE_CORRUPT)
	assert_false(FileAccess.file_exists(_profile()))


func test_ten_changes_within_a_second_give_one_write_after_the_last() -> void:
	var s: SettingsStore = _store()
	for n: int in 10:
		_now += 90
		s.set_value(&"audio_master", 0.1 * n)
		s.poll(_now)
	assert_eq(s.writes, 0)
	var last: int = _now
	s.poll(last + SettingsStore.DEBOUNCE_MS - 1)
	assert_eq(s.writes, 0, "not before 1 s after the last change")
	s.poll(last + SettingsStore.DEBOUNCE_MS)
	assert_eq(s.writes, 1)
	assert_true(FileAccess.file_exists(_device()))
	assert_false(FileAccess.file_exists(_profile()), "only the dirty scope")
	s.poll(last + 5000)
	assert_eq(s.writes, 1, "nothing dirty, nothing written")


func test_flush_writes_at_once_and_round_trips() -> void:
	var s: SettingsStore = _store()
	s.set_value(&"audio_sfx", 0.4)
	s.set_value(&"subtitle_size", "large")
	assert_eq(s.flush(), OK)
	assert_eq(s.writes, 2)
	var back: SettingsStore = _store()
	assert_almost_eq(back.f(&"audio_sfx"), 0.4, 0.0001)
	assert_eq(back.s(&"subtitle_size"), "large")


func test_same_value_is_not_a_change() -> void:
	var s: SettingsStore = _store()
	watch_signals(s)
	s.set_value(&"reduced_motion", false)
	assert_signal_not_emitted(s, "changed")
	assert_false(s.pending())
	s.set_value(&"reduced_motion", true)
	assert_signal_emitted_with_parameters(s, "changed", [&"reduced_motion"])
	assert_true(s.pending())


func test_illegal_values_are_ignored() -> void:
	var s: SettingsStore = _store()
	s.set_value(&"reduced_motion", "yes")
	s.set_value(&"display_window", "huge")
	s.set_value(&"no_such_key", true)
	assert_false(s.b(&"reduced_motion"))
	assert_eq(s.s(&"display_window"), "windowed")
	assert_false(s.pending())


func test_failed_tmp_leaves_the_old_file_byte_identical() -> void:
	var s: SettingsStore = _store()
	s.set_value(&"audio_master", 0.5)
	assert_eq(s.flush(), OK)
	var before: PackedByteArray = FileAccess.get_file_as_bytes(_device())
	SlotFile.after_tmp = func(tmp: String) -> void:
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		@warning_ignore("return_value_discarded")
		f.store_string("x")
		f.close()
	s.set_value(&"audio_master", 0.2)
	assert_ne(s.flush(), OK)
	assert_eq(FileAccess.get_file_as_bytes(_device()), before)


func test_override_wins_in_memory_and_is_never_saved() -> void:
	var s: SettingsStore = _store()
	s.override(&"hud_enemy_bars", false)
	assert_false(s.b(&"hud_enemy_bars"))
	assert_false(s.pending(), "an override arms no write")
	s.set_value(&"audio_master", 0.1)
	assert_eq(s.flush(), OK)
	assert_true(_store().b(&"hud_enemy_bars"), "the file keeps the saved value")
	s.set_value(&"hud_enemy_bars", true)
	assert_true(s.overrides().is_empty(), "a player change clears the override")


func test_reset_one_and_all() -> void:
	var s: SettingsStore = _store()
	s.set_value(&"audio_music", 0.2)
	s.set_value(&"reduced_motion", true)
	s.set_bindings([{"action": "dash", "kind": "key", "physical_keycode": KEY_Q}])
	s.reset(&"audio_music")
	assert_almost_eq(s.f(&"audio_music"), 1.0, 0.0001)
	assert_true(s.b(&"reduced_motion"))
	s.reset()
	assert_false(s.b(&"reduced_motion"))
	assert_eq(s.bindings().size(), 0)


func test_memory_store_never_writes() -> void:
	var s: SettingsStore = SettingsStore.open("", "")
	s.set_value(&"audio_master", 0.1)
	assert_eq(s.flush(), OK)
	assert_eq(s.writes, 0)
