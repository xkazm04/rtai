class_name TestModeLaunch
extends RefCounted
## n36 test menu (dev only): the handoff from the test-mode menu to the mode it opens.
## `change_scene_to_file` cannot pass flags, so the menu stores the chosen scene and its flags
## here; survival, the gauntlet and the range read them through `args_for` in addition to the
## command line (a command-line flag wins). A mode opened from the menu returns to it on Esc
## (the `pause` action) and when its run ends; opened any other way it quits as before.

const MENU: String = "res://dev/test_menu/test_menu.tscn"
const SURVIVAL: String = "res://dev/survival/survival.tscn"
const WAVES: String = "res://dev/gauntlet/gauntlet.tscn"
const RANGE: String = "res://dev/range/range.tscn"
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
		var back: Back = Back.new()
		back.name = &"TestModeBack"
		mode.add_child.call_deferred(back)
	return args_for(mode.scene_file_path)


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
	tree.change_scene_to_file.call_deferred(MENU)


## Esc (the `pause` action, or ui_cancel where the game's actions are not installed) leaves.
class Back:
	extends Node

	func _input(event: InputEvent) -> void:
		var action: StringName = &"pause" if InputMap.has_action(&"pause") else &"ui_cancel"
		if event.is_action_pressed(action) and not event.is_echo():
			get_viewport().set_input_as_handled()
			TestModeLaunch.leave(get_parent())
