class_name SettingsPump
extends Node
## Writes the shared settings 1 s after the last change (SettingsStore.poll) and flushes them when
## the window closes (SAV-10). A child of the Game autoload; runs while the tree is paused (the
## options page changes settings under the pause). Loads nothing: a run that never touched the
## settings has nothing to write.


func _ready() -> void:
	name = &"SettingsPump"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	var store: SettingsStore = SettingsStore.peek()
	if store != null and store.pending():
		store.poll(Time.get_ticks_msec())


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		flush()


static func flush() -> void:
	var store: SettingsStore = SettingsStore.peek()
	if store != null:
		@warning_ignore("return_value_discarded")
		store.flush()
