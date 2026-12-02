class_name Quest1PauseShell
extends RefCounted
## UX-02: quest 1 and the prologue pause on the menu shell (ux_pause_menu; off = the card's own
## pause, the before). Quest 1 keeps Quest1Game.set_paused (world and live input off) and the
## Quest1Card signals: Resume = resume_pressed, Restart = continue_pressed (the last checkpoint),
## Quit game = quit_pressed. The prologue has no session pause, so it gets a PauseHost (the tree
## pause): Resume, Options, Quit to title (the title card; its checkpoints are already written)
## and Quit game.


## Shows quest 1's pause page on `card`'s stack; false when the shell is off (the card draws).
static func show(card: Quest1Card, settings_panel: Control) -> bool:
	if not SettingsStore.shared().b(&"ux_pause_menu") or card.stack == null:
		return false
	card.hide_all()
	card.pause_up = true
	var page: PausePage = PausePage.new("", [], true)
	@warning_ignore_start("return_value_discarded")
	page.resume_pressed.connect(card.resume_pressed.emit)
	page.restart_pressed.connect(card.continue_pressed.emit)
	page.quit_pressed.connect(card.quit_pressed.emit)
	page.options_pressed.connect(_options.bind(card.stack, settings_panel))
	@warning_ignore_restore("return_value_discarded")
	card.stack.push(page)
	return true


## UX-06: the generated options page; the quest's settings panel is the before (shell off).
static func _options(stack: MenuStack, _panel: Control) -> void:
	stack.push(OptionsPage.new(SettingsStore.shared(), DeviceProfile.shared().is_handheld()))


## The prologue's pause (tree pause) as a child of `chapter`; null with the shell off.
static func prologue_host(chapter: Node, settings_panel: Callable) -> PauseHost:
	if not SettingsStore.shared().b(&"ux_pause_menu"):
		return null
	var host: PauseHost = PauseHost.new()
	host.name = &"ProloguePause"
	host.leave_text = Loc.t(&"MENU__QUIT_TO_TITLE")
	host.on_leave = func() -> void: chapter.get_tree().reload_current_scene.call_deferred()
	host.on_quit = Game.quit.bind(0)
	host.make_options = _prologue_options.bind(settings_panel)
	chapter.add_child(host)
	return host


static func _prologue_options(_settings_panel: Callable) -> MenuPage:
	return OptionsPage.new(SettingsStore.shared(), DeviceProfile.shared().is_handheld())
