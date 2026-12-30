extends Node
## User args after `--`. Boot warns about each misspelt flag returned by unknown().
## The known flags are the live rows of data/tables/launch_flags.json (FlagRegistry, 09 CH-01): a
## new flag is one row there, never a line here (tools/flags/README.md, FP-1).

var _values: Dictionary[String, String] = {}
var _unknown: Array[String] = []
## n9-handheld: a device row was picked (`--device=`, or a Steam Deck seen by itself).
var _device_on: bool = false


func _init() -> void:
	parse()
	# d9-handheld: selected here, before the main scene's initializers read it
	var want: String = value("--device") if has("--device") else _auto_device()
	_device_on = has("--device") or want != ""
	if _device_on:
		var profile: DeviceProfile = DeviceProfile.select(want)
		profile.fill_screen = not has("--device")  # picked by itself: the real device's screen


## n9/n10-handheld: with no `--device=`, a handheld picks its row (DeviceProfile.auto_pick). The
## screen is only asked once Steam or the firmware model names a handheld, so an ordinary desktop
## path stops here. Platform is the autoload before this one: its backend is already up.
static func _auto_device() -> String:
	if DisplayServer.get_name() == "headless":
		return ""
	var env: String = OS.get_environment("SteamDeck")
	var model: String = OS.get_model_name()
	var hw: PlatformBackend.Hardware = Platform.hardware()
	if (
		env == ""
		and hw == PlatformBackend.Hardware.DESKTOP
		and DeviceProfile.model_row(model) == ""
	):
		return ""
	var screen: Vector2i = DisplayServer.screen_get_size()
	var want: String = DeviceProfile.auto_pick(env, screen, model, hw)
	var picked: String = want if want != "" else "desktop"
	Log.info(
		"device",
		(
			"SteamDeck=%s, hardware %d, model %s, a %s screen: the %s row"
			% [env, hw, model, screen, picked]
		)
	)
	return want


## d9-handheld: the menu pad buttons (every run); a `--device=` profile sets the window and the
## frame cap before the main scene.
func _ready() -> void:
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()  # every run: a pad presses the cards' buttons (A) too
	PlayerActions.shipped().install()  # n45: every first page names the bound keys, not "[melee]"
	if _device_on:
		var profile: DeviceProfile = DeviceProfile.shared()
		profile.apply(get_window())
		if profile.is_handheld():
			add_child(HandheldFocusPause.new())
		if profile.rumble > 0.0:
			add_child(HandheldRumble.new(profile.rumble))


## n9-perf: the ENGINE ran with `--fixed-fps` (each frame a fixed delta, not the wall clock).
func engine_fixed_fps() -> bool:
	return OS.get_cmdline_args().has("--fixed-fps")


func parse(args: PackedStringArray = OS.get_cmdline_user_args()) -> void:
	args = NightUmbrella.expand(args)  # n40: --n40=on also turns the shipped n39 night on
	_values.clear()
	_unknown.clear()
	for arg: String in args:
		var flag: String = arg.get_slice("=", 0)
		if not FlagRegistry.shared().is_known(flag):
			_unknown.append(arg)
			continue
		_values[flag] = arg.substr(flag.length() + 1) if arg.contains("=") else ""
	DuelStack.imply(args, _values)  # n39 unify: --duel-stack / --n39 imply the boss duel flags
	SoulsStreetCars.imply(args, _values)  # n39 ghosts r4: --n39 parks the street cars


func has(flag: String) -> bool:
	return _values.has(flag)


func value(flag: String) -> String:
	return _values.get(flag, "")


func unknown() -> PackedStringArray:
	return PackedStringArray(_unknown)


## The live flags of the registry, sorted (family rows are matched by is_known(), not listed).
func known() -> PackedStringArray:
	return FlagRegistry.shared().known()


func is_known(flag: String) -> bool:
	return FlagRegistry.shared().is_known(flag)


## The registry row of `flag` (null when it has none).
func row(flag: String) -> FlagRegistry.Row:
	return FlagRegistry.shared().row(flag)


## FP-4: the flag's after is live (its row's default unless the arg names its before).
func on(flag: String) -> bool:
	return FlagRegistry.shared().on(flag, has(flag), value(flag))


## "" when `flag=value` is allowed by the flag's row (`values`), else what to report.
func invalid(flag: String, flag_value: String) -> String:
	return FlagRegistry.shared().invalid(flag, flag_value)
