extends GutTest
## --settings (UX-04): id:value pairs override the shared store in memory, typed by the key
## table; bad pairs are named; `defaults` swaps in a memory store with the table defaults.

var _was: SettingsStore = null


func before_each() -> void:
	_was = SettingsStore.shared()
	SettingsStore.set_shared(SettingsStore.open("", ""))


func after_each() -> void:
	SettingsStore.set_shared(_was)


func test_pairs_override_by_type() -> void:
	var bad: PackedStringArray = SettingsOverrides.apply(
		"hud_enemy_bars:off,audio_master:0.3,frame_cap:40,display_window:fullscreen"
	)
	assert_eq(bad.size(), 0)
	var s: SettingsStore = SettingsStore.shared()
	assert_false(s.b(&"hud_enemy_bars"))
	assert_almost_eq(s.f(&"audio_master"), 0.3, 0.0001)
	assert_eq(s.i(&"frame_cap"), 40)
	assert_eq(s.s(&"display_window"), "fullscreen")
	assert_false(s.pending(), "never saved")


func test_bad_pairs_are_named() -> void:
	var bad: PackedStringArray = SettingsOverrides.apply(
		"nope:1,reduced_motion:maybe,frame_cap:45,x"
	)
	assert_eq(Array(bad), ["nope:1", "reduced_motion:maybe", "frame_cap:45", "x"])


func test_defaults_swaps_in_a_memory_store() -> void:
	SettingsStore.shared().set_value(&"reduced_motion", true)
	assert_eq(SettingsOverrides.apply("defaults").size(), 0)
	assert_false(SettingsStore.shared().b(&"reduced_motion"))
	assert_eq(SettingsStore.shared().device_path, "")


func test_empty_spec_does_nothing() -> void:
	assert_eq(SettingsOverrides.apply("").size(), 0)
