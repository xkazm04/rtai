class_name TestModePause
extends RefCounted
## UX-02 (dev only): the pause menu a test mode gets from TestModeLaunch.attach. Resume, Restart
## (same seed), Options (OptionsPage), Back to the test
## menu and Quit game, on a PauseHost (the tree pause). UX-03: the run-end card, after the death
## beat, with the tree paused: Retry (same seed), Next seed, Back to the test menu.


## A PauseHost for `mode` with the test-mode actions wired.
static func make(mode: Node, extra: Array = []) -> PauseHost:
	var host: PauseHost = PauseHost.new()
	host.name = &"TestModePause"
	host.leave_text = Loc.t(&"MENU__BACK_TO_TEST_MENU")
	var own: Variant = mode.get(&"pause_rows")  # UX-11: the range's rows
	host.extra_rows = extra if own == null else own
	host.on_restart = TestModeLaunch.restart.bind(mode)
	host.on_leave = func() -> void: TestModeLaunch.back_to_menu(mode.get_tree())
	host.on_quit = Game.quit.bind(0)
	host.make_options = settings_page
	return host


## UX-06: the options page (the generated one; today's settings card was the before).
static func settings_page() -> MenuPage:
	return OptionsPage.new(SettingsStore.shared(), DeviceProfile.shared().is_handheld())


## The death beat (combat.json rivet.death_beat_s), then the tree pause and the results card.
static func show_results(mode: Node) -> void:
	var tree: SceneTree = mode.get_tree()
	var beat: float = CombatTuning.shipped().rivet.get("death_beat_s", 1.0)
	await tree.create_timer(beat, true, false, true).timeout
	if not is_instance_valid(mode) or not mode.is_inside_tree():
		return
	var run: GauntletRun = mode.get(&"run")
	var stack: MenuStack = MenuStack.new()
	mode.add_child(stack)
	tree.paused = true
	var page: ResultsPage = ResultsPage.new(run.to_result(), _mode_name(mode), true)
	@warning_ignore_start("return_value_discarded")
	page.retry_pressed.connect(TestModeLaunch.restart.bind(mode))
	page.next_pressed.connect(next_seed.bind(mode, run.seed))
	page.back_pressed.connect(TestModeLaunch.back_to_menu.bind(tree))
	page.workshop_pressed.connect(TestModeLaunch.open_scene.bind(tree, TestModeLaunch.WORKSHOP))
	@warning_ignore_restore("return_value_discarded")
	stack.push(page)


static func next_seed(mode: Node, seed_value: int) -> void:
	TestModeLaunch.choose(mode.scene_file_path, seed_value + 1)
	TestModeLaunch.restart(mode)


static func _mode_name(mode: Node) -> String:
	match mode.scene_file_path:
		TestModeLaunch.SURVIVAL:
			return Loc.t(&"MENU__MODE_SURVIVAL")
		TestModeLaunch.WAVES:
			return Loc.t(&"MENU__MODE_WAVES")
	return ""
