class_name SettingsApply
extends RefCounted
## UX-05: the settings that act outside one view, applied from the store.
## - audio_music / sfx / voice / ui: a user gain per bus through AudioBuses.set_user_gain, on top
##   of the table level and the duck (audio_master stays PlayerSettings.apply on Master);
## - display_window (desktop rows only): windowed / borderless / fullscreen through a seam;
## - pad_aim_assist: device = the row's own, on / off forced.
## Every default reproduces the before (gains 1.0 = 0 dB, windowed, the device's assist).

const BUS_KEYS: Dictionary[StringName, StringName] = {
	&"music": &"audio_music", &"sfx": &"audio_sfx", &"voice": &"audio_voice", &"ui": &"audio_ui"
}

## Test seam: sets the window mode (the real one by default).
static var set_window_mode: Callable = func(mode: DisplayServer.WindowMode) -> void:
	DisplayServer.window_set_mode(mode)


static func audio(buses: AudioBuses, store: SettingsStore = SettingsStore.shared()) -> void:
	for bus: StringName in BUS_KEYS:
		buses.set_user_gain(bus, store.f(BUS_KEYS[bus]))


## The window mode the setting asks for; no change on a handheld row or headless.
static func display(store: SettingsStore = SettingsStore.shared()) -> void:
	if DeviceProfile.shared().is_handheld() or DisplayServer.get_name() == "headless":
		return
	set_window_mode.call(window_mode(store.s(&"display_window")))


static func window_mode(setting: String) -> DisplayServer.WindowMode:
	match setting:
		"borderless":
			return DisplayServer.WINDOW_MODE_FULLSCREEN
		"fullscreen":
			return DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	return DisplayServer.WINDOW_MODE_WINDOWED


## Whether the pad aim assist is on: the setting forces it, `device` keeps the row's own.
static func aim_assist(row_default: bool, store: SettingsStore = SettingsStore.shared()) -> bool:
	match store.s(&"pad_aim_assist"):
		"on":
			return true
		"off":
			return false
	return row_default
