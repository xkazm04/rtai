extends GutTest
## The v1 settings (gtai.player-settings/1) migrate to the v2 store with the same values, the v1
## file untouched; and the store's key table parses with legal defaults and unique ids.

const FIXTURE: String = "res://tests/saves/settings_v1.json"
const PLAN_KEYS: Array[StringName] = [
	&"audio_master",
	&"audio_music",
	&"audio_sfx",
	&"audio_voice",
	&"audio_ui",
	&"display_window",
	&"frame_pacing",
	&"frame_cap",
	&"rumble",
	&"pad_aim_assist",
	&"input_glyphs",
	&"pause_on_focus_loss",
	&"reduced_motion",
	&"hit_reaction",
	&"hud_enemy_bars",
	&"hud_damage_numbers",
	&"hud_vitals",
	&"hints_enabled",
	&"subtitle_size",
	&"hints_done",
	&"ux_pause_menu",
	&"ux_results",
	&"ux_title",
]


func test_v1_fixture_migrates_to_the_same_values() -> void:
	var dir: String = TestTmp.dir("settings_migrate")
	var v1: String = dir.path_join("settings.json")
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(FIXTURE)
	var f: FileAccess = FileAccess.open(v1, FileAccess.WRITE)
	assert_true(f.store_buffer(bytes))
	f.close()
	var dev: String = dir.path_join("device/settings.json")
	var prof: String = dir.path_join("profile/prefs.json")
	var s: SettingsStore = SettingsStore.open(dev, prof)
	assert_true(SettingsMigrate.from_v1_file(s, v1))
	assert_eq(FileAccess.get_file_as_bytes(v1), bytes, "v1 untouched")
	var back: SettingsStore = SettingsStore.open(dev, prof)
	assert_almost_eq(back.f(&"audio_master"), 0.3, 0.0001)
	assert_true(back.b(&"reduced_motion"))
	assert_eq(back.i(&"frame_cap"), 40)
	assert_almost_eq(back.f(&"rumble"), 0.5, 0.0001)
	assert_eq(back.s(&"frame_pacing"), "steady")
	assert_true(back.b(&"hud_enemy_bars"))
	assert_false(back.b(&"hud_damage_numbers"))
	assert_false(back.b(&"hit_reaction"))
	var rows: Array[Dictionary] = back.bindings()
	assert_eq(rows.size(), 3)
	assert_eq(str(rows[0]["action"]), "car")
	assert_eq(_code(rows[0]), KEY_C)
	assert_eq(str(rows[1]["action"]), "interact")
	assert_eq(_code(rows[1]), KEY_F)
	assert_eq(_code(rows[2]), KEY_UP)


func test_other_schema_or_no_file_migrates_nothing() -> void:
	var s: SettingsStore = SettingsStore.open("", "")
	assert_false(SettingsMigrate.apply_v1(s, {"schema": "gtai.player-settings/9", "volume": 0.1}))
	assert_false(
		SettingsMigrate.from_v1_file(s, TestTmp.dir("settings_migrate").path_join("x.json"))
	)
	assert_almost_eq(s.f(&"audio_master"), 0.8, 0.0001)


func test_unknown_key_names_are_dropped() -> void:
	var rows: Array[Dictionary] = SettingsMigrate.key_rows({"a": "NoSuchKey", "b": 3, "c": "G"})
	assert_eq(rows.size(), 1)
	assert_eq(str(rows[0]["action"]), "c")


func test_key_table_parses_with_unique_ids_and_legal_defaults() -> void:
	var keys: SettingsKeys = SettingsKeys.shipped()
	assert_true(keys.ok)
	var seen: Dictionary = {}
	for id: StringName in keys.ids:
		assert_false(seen.has(id), "unique %s" % id)
		seen[id] = true
		var d: Variant = keys.default_of(id)
		var legal: Variant = keys.clamp_value(id, d)
		assert_eq(str(legal), str(d), "default of %s is legal" % id)
	for id: StringName in PLAN_KEYS:
		assert_true(keys.has(id), "the UX-04 table names %s" % id)


func test_every_ui_row_names_a_known_tab_and_a_loc_key() -> void:
	var keys: SettingsKeys = SettingsKeys.shipped()
	for id: StringName in keys.ids:
		var ui: Variant = keys.rows[id].get("ui")
		if ui == null:
			continue
		assert_true(keys.tabs.has(str(ui["tab"])), "%s tab" % id)
		assert_eq(str(ui["label"]), "SETTINGS__ROW__" + String(id).to_upper())
		assert_ne(Loc.lookup(StringName(str(ui["label"]))), "", "%s has English in en.po" % id)


func _code(row: Dictionary) -> int:
	var code: float = row["physical_keycode"]
	return int(code)
