extends Node
## Game autoload: run lifecycle (new game, quit). DebugTools is instantiated from dev/ here,
## never registered as an autoload (ARC-02). No per-frame gameplay state lives here (ARC-03).


## L10: the frame limiter at the sim tick rate on a display faster than it (FrameCap).
## L12: the same cap while the window is minimized (MinimizedCap).
## L13: low-processor mode while the slice's title card is up (MenuIdle).
## Loc: our English PO (and the OS locale's, when one ships) for every scene (LOC-02).
## InputTap: the observe-only tap that feeds InputDevice, the last-used device (UX-07).
func _ready() -> void:
	Loc.boot()
	for pair: String in SettingsOverrides.apply(LaunchArgs.value("--settings")):
		Log.warn("settings", "--settings: cannot apply %s" % pair)
	InputTap.mount(get_tree())
	var flag: String = LaunchArgs.value("--frame-cap")
	FrameCap.apply(flag)
	add_child(MinimizedCap.new(flag))
	add_child(MenuIdle.new(LaunchArgs.value("--menu-idle")))
	add_child(SettingsPump.new())


## Every quit path ends here (UX-02/UX-04): the pending autosave and the settings are written
## first (SAV-08, SAV-10), then the tree quits with `code`.
func quit(code: int = 0) -> void:
	Save.flush()
	SettingsPump.flush()
	get_tree().quit(code)


func is_dev_build() -> bool:
	return OS.is_debug_build() or OS.has_feature("devtools")


## Called by "new game" and by tests. Resets every autoload that holds mutable state.
func reset_all() -> void:
	Log.reset()
	Data.reset()
	Save.reset()
	Events.reset()
