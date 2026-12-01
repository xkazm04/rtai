extends GutTest
## UX-02 in the test modes: TestModeLaunch.attach mounts the pause menu when ux_pause_menu is on
## and n36's Esc-leaves listener when it is off (the before); leave unpauses before the scene
## change.

var _was: Variant = null


func before_each() -> void:
	_was = SettingsStore.shared().overrides().get(&"ux_pause_menu")


func after_each() -> void:
	TestModeLaunch.clear()
	get_tree().paused = false
	SettingsStore.shared().override(
		&"ux_pause_menu",
		_was if _was != null else SettingsStore.shared().keys.default_of(&"ux_pause_menu")
	)


func _mode() -> Node:
	var mode: Node = Node.new()
	mode.scene_file_path = TestModeLaunch.SURVIVAL
	add_child_autofree(mode)
	TestModeLaunch.choose(TestModeLaunch.SURVIVAL, 4)
	return mode


func test_pause_menu_on_mounts_a_pause_host() -> void:
	SettingsStore.shared().override(&"ux_pause_menu", true)
	var mode: Node = _mode()
	assert_not_null(TestModeLaunch.attach(mode))
	await wait_process_frames(1)
	var host: PauseHost = mode.get_node_or_null(^"TestModePause") as PauseHost
	assert_not_null(host)
	assert_null(mode.get_node_or_null(^"TestModeBack"))
	assert_eq(host.leave_text, Loc.t(&"MENU__BACK_TO_TEST_MENU"))


func test_pause_menu_off_keeps_the_n36_listener() -> void:
	SettingsStore.shared().override(&"ux_pause_menu", false)
	var mode: Node = _mode()
	assert_not_null(TestModeLaunch.attach(mode))
	await wait_process_frames(1)
	assert_not_null(mode.get_node_or_null(^"TestModeBack"))
	assert_null(mode.get_node_or_null(^"TestModePause"))


func test_settings_page_holds_the_settings_card() -> void:
	var page: MenuPage = autofree(TestModePause.settings_page())
	assert_not_null(page.first_focus())
