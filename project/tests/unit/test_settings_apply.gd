extends GutTest
## UX-05 SettingsApply: per-bus user gain composes with the table level (design dB + user dB),
## the window mode through its seam, and the pad aim assist policy (device / on / off).

const MIX: Dictionary = {
	"buses": [{"id": "ux05_test_bus", "parent": "", "volume_db": -6.0}],
	"duck": {"buses": [], "duck_db": {}},
}


func test_user_gain_adds_to_the_table_level() -> void:
	var buses: AudioBuses = AudioBuses.new(MIX)
	buses.ensure()
	buses.set_user_gain(&"ux05_test_bus", 0.5)
	var idx: int = AudioServer.get_bus_index(&"ux05_test_bus")
	assert_almost_eq(AudioServer.get_bus_volume_db(idx), -6.0 + linear_to_db(0.5), 0.01)


func test_audio_reads_the_four_keys() -> void:
	var store: SettingsStore = SettingsStore.open("", "")
	store.set_value(&"audio_music", 0.5)
	var buses: AudioBuses = AudioBuses.new({"buses": [], "duck": {}})
	SettingsApply.audio(buses, store)
	assert_almost_eq(buses._user_db[&"music"], linear_to_db(0.5), 0.01)
	assert_almost_eq(buses._user_db[&"sfx"], 0.0, 0.01, "1.0 = 0 dB, the before")


func test_window_modes() -> void:
	assert_eq(SettingsApply.window_mode("windowed"), DisplayServer.WINDOW_MODE_WINDOWED)
	assert_eq(SettingsApply.window_mode("borderless"), DisplayServer.WINDOW_MODE_FULLSCREEN)
	assert_eq(
		SettingsApply.window_mode("fullscreen"), DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)


func test_aim_assist_policy() -> void:
	var store: SettingsStore = SettingsStore.open("", "")
	assert_true(SettingsApply.aim_assist(true, store), "device keeps the row's own")
	assert_false(SettingsApply.aim_assist(false, store))
	store.set_value(&"pad_aim_assist", "on")
	assert_true(SettingsApply.aim_assist(false, store), "on wires the desktop row")
	store.set_value(&"pad_aim_assist", "off")
	assert_false(SettingsApply.aim_assist(true, store))
