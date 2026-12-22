class_name ReplayFlags
extends RefCounted
## The launch options that a SIM-05 input tape needs when reconstructing its world.
## Controls and seed already have header fields. Bot decisions are on the input tape.


static func _cli(with_sim: bool) -> PackedStringArray:
	var args: PackedStringArray = LaunchArgs.unknown()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag) and (with_sim or not FlagRegistry.shared().sim_flags().has(flag)):
			var value: String = LaunchArgs.value(flag)
			@warning_ignore("return_value_discarded")
			args.append(flag if value.is_empty() else flag + "=" + value)
	return args


## A present flags header describes the entire set, including switches left at their defaults.
## A tape without that field keeps the CLI's sim options and the caller's existing statics.
static func restore(header: Dictionary, controls: PackedStringArray) -> bool:
	var has_flags: bool = header.has("flags")
	var saved: Array = header.get("flags", [])
	var flags: PackedStringArray = PackedStringArray(saved)
	for arg: String in flags:
		if not FlagRegistry.shared().sim_flags().has(arg.get_slice("=", 0)):
			return false
	if has_flags and flags != PackedStringArray(ReplayLog.launch_flags()):
		Log.info("replay", "recorded flags win: %s" % str(flags))
	# A tape recorded before the 04g-e flip names no graze: it replays with the graze off.
	var graze: PackedStringArray = PackedStringArray(
		[] if flags.has("--claw-graze") else ["--claw-graze=off"]
	)
	# Header-bearing tapes predating promotion omitted the disabled night.
	var previous: PackedStringArray = []
	if has_flags and not flags.has("--n44") and not flags.has("--n44=on"):
		previous = PackedStringArray(["--n44=off"])
	if has_flags and not flags.has("--n43") and not flags.has("--n43=on"):
		previous += PackedStringArray(["--n43=off"])
	if has_flags and not flags.has("--n42") and not flags.has("--n42=on"):
		previous += PackedStringArray(["--n42=off"])
		if not flags.has("--n41") and not flags.has("--n41=on"):
			previous += PackedStringArray(["--n41=off"])
	LaunchArgs.parse(_cli(not has_flags) + controls + previous + flags + graze)
	if has_flags:
		_apply_statics(flags)
	return true


static func _apply_statics(flags: PackedStringArray) -> void:
	MeleeHit.sweep = not flags.has("--melee-sweep=off")
	MeleeHit.plasma_wide = flags.has("--plasma-wide")
	# Quest1Game.boot reads these before it opens the replay.
	StagePolice.sim_police = LaunchArgs.has("--sim-police")
	Quest1Session.table_guns = LaunchArgs.value("--quest-guns") != "off"
	Quest1Session.blade = Quest1Game.blade_of(LaunchArgs.value("--quest-blade"))
