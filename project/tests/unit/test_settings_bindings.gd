extends GutTest
## SettingsStore binding rows (SAV-10: plain data per key, mouse button, pad button, pad axis;
## malformed rows dropped) and the list-typed key. Files under TestTmp (user:// is shared).

static var _runs: int = 0


func _store() -> SettingsStore:
	_runs += 1
	var dir: String = TestTmp.dir("settings_bindings_%d" % _runs)
	return SettingsStore.open(dir.path_join("device/settings.json"), dir.path_join("prefs.json"))


func test_binding_rows_round_trip_for_key_mouse_pad_button_and_axis() -> void:
	var rows: Array[Dictionary] = [
		{"action": "dash", "kind": "key", "physical_keycode": KEY_SPACE},
		{"action": "fire", "kind": "mouse", "button_index": MOUSE_BUTTON_LEFT},
		{"action": "interact", "kind": "pad_button", "button_index": JOY_BUTTON_A},
		{"action": "fire", "kind": "pad_axis", "axis": JOY_AXIS_TRIGGER_RIGHT, "axis_value": 1.0},
		{"action": "bad", "kind": "telepathy", "button_index": 1},
		{"kind": "key", "physical_keycode": KEY_A},
	]
	var s: SettingsStore = _store()
	s.set_bindings(rows)
	assert_eq(s.bindings().size(), 4, "malformed rows dropped")
	assert_eq(s.flush(), OK)
	var back: Array[Dictionary] = SettingsStore.open(s.device_path, s.profile_path).bindings()
	assert_eq(back.size(), 4)
	assert_eq(_int(back[0], "physical_keycode"), KEY_SPACE)
	assert_eq(_int(back[1], "button_index"), MOUSE_BUTTON_LEFT)
	assert_eq(str(back[2]["kind"]), "pad_button")
	assert_eq(_int(back[3], "axis"), JOY_AXIS_TRIGGER_RIGHT)


func test_list_key_keeps_strings_only() -> void:
	var s: SettingsStore = _store()
	s.set_value(&"hints_done", ["move", 3, &"dash"])
	var done: Array = s.value(&"hints_done")
	assert_eq(done, ["move", "dash"])


func _int(row: Dictionary, k: String) -> int:
	var v: float = row[k]
	return int(v)


func test_set_bindings_emits_changed() -> void:
	var s: SettingsStore = _store()
	watch_signals(s)
	s.set_bindings([{"action": "dash", "kind": "key", "physical_keycode": KEY_Q}])
	assert_signal_emitted_with_parameters(s, "changed", [&"bindings"])


func test_resetting_one_key_keeps_the_bindings() -> void:
	var s: SettingsStore = _store()
	s.set_bindings([{"action": "dash", "kind": "key", "physical_keycode": KEY_Q}])
	s.reset(&"audio_music")
	assert_eq(s.bindings().size(), 1)
