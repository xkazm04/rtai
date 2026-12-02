class_name TestModeLaunch
extends RefCounted
## n36 test menu (dev only): the handoff from the test-mode menu to the mode it opens.
## `change_scene_to_file` cannot pass flags, so the menu stores the chosen scene and its flags
## here; survival, the gauntlet and the range read them through `args_for` in addition to the
## command line (a command-line flag wins). A mode opened from the menu returns to it on Esc
## (the `pause` action) and when its run ends; opened any other way it quits as before. UX-02:
## with the ux_pause_menu setting on, Esc / Start pause instead (TestModePause).

const MENU: String = "res://dev/test_menu/test_menu.tscn"
const SURVIVAL: String = "res://dev/survival/survival.tscn"
const WAVES: String = "res://dev/gauntlet/gauntlet.tscn"
const RANGE: String = "res://dev/range/range.tscn"
const ARENA: String = "res://dev/arena/arena.tscn"
const CITY: String = "res://dev/sim/city_drive.tscn"
const WORKSHOP: String = "res://dev/gauntlet/workshop_panel.tscn"  # 02 CL-13
const PAUSE_SCRIPT: String = "res://dev/test_menu/test_mode_pause.gd"
## The live-play flags every menu choice passes (the combo view and wheel controls).
const PLAY_FLAGS: PackedStringArray = ["--pick-view", "--controls=wheel"]

## The scene the menu opened ("" = no handoff: the mode was launched directly).
static var scene: String = ""
## Its flags, in ArenaArgs form (`--flag` or `--flag=value`).
static var flags: PackedStringArray = []
static var _leaving: bool = false


## Hands `p_scene` its flags (PLAY_FLAGS plus the seed); the caller changes the scene.
static func choose(p_scene: String, seed_value: int) -> void:
	scene = p_scene
	flags = PLAY_FLAGS + PackedStringArray(["--seed=%d" % seed_value])
	_leaving = false


static func clear() -> void:
	scene = ""
	flags = PackedStringArray()
	_leaving = false


## True when `path` is the scene the menu handed off to.
static func handed(path: String) -> bool:
	return not scene.is_empty() and path == scene


## The handoff flags under the command line's (a command-line flag wins), for the scene at
## `path`; only the command line when the menu did not open that scene.
static func args_for(
	path: String, cmdline: PackedStringArray = OS.get_cmdline_user_args()
) -> ArenaArgs:
	var merged: PackedStringArray = flags.duplicate() if handed(path) else PackedStringArray()
	merged.append_array(cmdline)
	return ArenaArgs.parse(merged)


## The mode's own entry read: its args, and (when the menu opened it) the Esc-back listener.
static func attach(mode: Node) -> ArenaArgs:
	if handed(mode.scene_file_path):
		mode.add_child.call_deferred(_back_for(mode))
	return args_for(mode.scene_file_path)


## UX-02: the pause menu (setting ux_pause_menu on), else n36's Esc-leaves listener (the before).
static func _back_for(mode: Node) -> Node:
	if SettingsStore.shared().b(&"ux_pause_menu"):
		# loaded at run time: the -s flow script compiles this file before the autoloads exist
		var pause: GDScript = load(PAUSE_SCRIPT)
		return pause.call(&"make", mode)
	var back: Back = Back.new()
	back.name = &"TestModeBack"
	return back


## Re-opens the mode with the same handoff (the same seed); unpauses first.
static func restart(mode: Node) -> void:
	var tree: SceneTree = mode.get_tree()
	if tree != null:
		_leaving = false
		tree.paused = false
		tree.reload_current_scene.call_deferred()


## Ends a mode: back to the menu when the menu opened it (once), else `quit(code)`.
static func leave(mode: Node, code: int = 0) -> void:
	var tree: SceneTree = mode.get_tree()
	if tree == null:
		return
	if not handed(mode.scene_file_path):
		tree.quit(code)
		return
	if _leaving:
		return
	_leaving = true
	var run: Object = mode.get(&"run")  # a GauntletRun; not named: -s scripts compile this file
	if SettingsStore.shared().b(&"ux_results") and run != null and run.has_method(&"to_result"):
		var results: GDScript = load(PAUSE_SCRIPT)  # UX-03: the run-end card first
		results.call(&"show_results", mode)
		return
	back_to_menu(tree)


## Unpaused (a scene change while paused would open the menu paused), back to the test menu.
static func back_to_menu(tree: SceneTree) -> void:
	open_scene(tree, MENU)


## Unpaused, to `path` (the menu, or 02's workshop).
static func open_scene(tree: SceneTree, path: String) -> void:
	tree.paused = false
	tree.change_scene_to_file.call_deferred(path)


## Esc (the `pause` action, or ui_cancel where the game's actions are not installed) leaves.
class Back:
	extends Node

	func _input(event: InputEvent) -> void:
		var action: StringName = &"pause" if InputMap.has_action(&"pause") else &"ui_cancel"
		if event.is_action_pressed(action) and not event.is_echo():
			get_viewport().set_input_as_handled()
			TestModeLaunch.leave(get_parent())
