extends GutTest
## UX-04: PlayerSettings is a facade over SettingsStore: pull reads every v1 field from the store,
## push writes them back (key rebinds as binding rows) and keeps the pad rows it does not own.


func test_pull_reads_the_store() -> void:
	var store: SettingsStore = SettingsStore.open("", "")
	store.set_value(&"audio_master", 0.3)
	store.set_value(&"hud_enemy_bars", false)
	store.set_value(&"frame_cap", 40)
	store.set_value(&"frame_pacing", "steady")
	store.set_bindings([{"action": "interact", "kind": "key", "physical_keycode": KEY_G}])
	var ps: PlayerSettings = PlayerSettings.new()
	ps.pull(store)
	assert_almost_eq(ps.volume, 0.3, 0.0001)
	assert_false(ps.enemy_bars)
	assert_eq(ps.frame_cap, 40)
	assert_eq(ps.pacing, "steady")
	assert_eq(ps.keys, {"interact": "G"} as Dictionary[String, String])


func test_push_writes_fields_and_keeps_pad_rows() -> void:
	var store: SettingsStore = SettingsStore.open("", "")
	var pad_row: Dictionary = {"action": "dash", "kind": "pad_button", "button_index": 3}
	store.set_bindings([pad_row])
	var ps: PlayerSettings = PlayerSettings.new()
	ps.reduced_motion = true
	ps.rumble = 0.5
	ps.damage_numbers = false
	ps.keys["melee"] = "Q"
	ps.push(store)
	assert_true(store.b(&"reduced_motion"))
	assert_almost_eq(store.f(&"rumble"), 0.5, 0.0001)
	assert_false(store.b(&"hud_damage_numbers"))
	var rows: Array[Dictionary] = store.bindings()
	assert_eq(rows.size(), 2)
	assert_eq(str(rows[0]["action"]), "melee")
	assert_eq(str(rows[1]["kind"]), "pad_button")


func test_shared_follows_the_store() -> void:
	var ps: PlayerSettings = PlayerSettings.shared()
	var before: bool = ps.reduced_motion
	SettingsStore.shared().override(&"reduced_motion", not before)
	assert_eq(ps.reduced_motion, not before, "a store change reaches the facade")
	SettingsStore.shared().override(&"reduced_motion", before)
	assert_eq(ps.reduced_motion, before)
