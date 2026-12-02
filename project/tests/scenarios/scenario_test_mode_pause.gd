extends Scenario
## UX-02: pause where n36 had none. The prologue (opened by the real title Start through
## PrologueMenuDrive) and a test mode (TestModePause, as TestModeLaunch.attach mounts it) each get
## a pause host: a pad Start press pauses the tree with the pause page focused on Resume, the
## mode stops processing, pad B resumes and processing comes back; leaving runs unpaused. TST-05:
## a leave that skips the host (the planted fault) is caught still paused.

const MENU: PackedScene = preload("res://boot/quest1.tscn")


func run(tree: SceneTree) -> String:
	var was: Variant = SettingsStore.shared().overrides().get(&"ux_pause_menu")
	SettingsStore.shared().override(&"ux_pause_menu", true)
	PlayerActions.shipped().install()
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()
	var issue: String = _prologue(tree)
	if issue == "":
		issue = _test_mode(tree)
	if issue == "":
		issue = _planted(tree)
	tree.paused = false
	SettingsStore.shared().override(&"ux_pause_menu", was if was != null else true)
	return issue


func _prologue(tree: SceneTree) -> String:
	var game: Quest1Game = MENU.instantiate() as Quest1Game
	game.new_game_path.campaign_menu = true
	game.settings_path = ""
	game.save_path = ""
	tree.root.add_child(game)
	game.boot()
	var drive: PrologueMenuDrive = PrologueMenuDrive.new()
	var issue: String = drive.press(game)
	var chapter: PrologueGame = game.new_game_path.prologue
	var host: PauseHost = chapter.get_node_or_null(^"ProloguePause") if chapter != null else null
	if issue == "" and host == null:
		issue = "the prologue has no pause host"
	if issue == "":
		issue = _cycle(tree, host, chapter, "prologue")
	if chapter != null:
		chapter.release()
	game.free()
	return issue


func _test_mode(tree: SceneTree) -> String:
	var mode: Node = Node.new()
	tree.root.add_child(mode)
	var pause: GDScript = load(TestModeLaunch.PAUSE_SCRIPT)
	var host: PauseHost = pause.call(&"make", mode)
	mode.add_child(host)
	var left: Array[bool] = []
	host.on_leave = func() -> void: left.append(tree.paused)
	var issue: String = _cycle(tree, host, mode, "test mode")
	if issue == "":
		host.open()
		host.page.leave_pressed.emit()
		if left.size() != 1 or left[0]:
			issue = "test mode: leave ran while the tree was paused (%s)" % [left]
	mode.free()
	return issue


## Start pauses (Resume focused, the mode stops), B resumes (the mode runs as before).
func _cycle(tree: SceneTree, host: PauseHost, mode: Node, what: String) -> String:
	var ran: bool = mode.can_process()
	if tree.paused:
		return "%s: the tree was paused before the press" % what
	host._unhandled_input(_pad(JOY_BUTTON_START))
	var focus: Control = host.page.first_focus() if host.page != null else null
	var paused: bool = tree.paused and not mode.can_process()
	var info: String = "%s: Start -> paused %s (tree %s, open %s, in tree %s), focus %s"
	Log.info(
		"scenario", info % [what, paused, tree.paused, host.is_open(), host.is_inside_tree(), focus]
	)
	if not paused or host.page == null or focus != host.page.resume_button:
		return "%s: pad Start did not pause with Resume focused" % what
	host.stack._unhandled_input(_pad(JOY_BUTTON_B))
	if tree.paused or mode.can_process() != ran or host.is_open():
		return "%s: pad B did not resume" % what
	return ""


## TST-05: leaving around the host (no resume) is caught as still paused.
func _planted(tree: SceneTree) -> String:
	var host: PauseHost = PauseHost.new()
	tree.root.add_child(host)
	host.open()
	host.stack.clear()
	var caught: bool = tree.paused
	tree.paused = false
	host.free()
	return "" if caught else "the planted leave-without-unpause was not caught"


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var e: InputEventJoypadButton = InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	return e
